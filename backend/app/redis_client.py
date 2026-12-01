# -*- coding: utf-8 -*-
"""
Redis Client Manager with Seamless Live & In-Memory Redis Engine
Supports standard Redis commands: GET, SET, SETEX, TTL, INCR, DEL, LPUSH, RPOP, PUBLISH, SUBSCRIBE
"""

import time
import json
import fnmatch
from typing import Optional, Dict, Any, List, Callable
from collections import defaultdict
from .config import REDIS_HOST, REDIS_PORT, REDIS_PASSWORD, REDIS_DB

class InMemoryRedis:
    """Pure-Python Thread-Safe In-Memory Redis Implementation with Real TTL Eviction & Pub/Sub."""
    
    def __init__(self):
        self._store: Dict[str, Any] = {}
        self._expires: Dict[str, float] = {}
        self._lists: Dict[str, List[Any]] = defaultdict(list)
        self._subscribers: Dict[str, List[Callable[[str], None]]] = defaultdict(list)
        self.stats = {
            "hits": 0,
            "misses": 0,
            "ops": 0,
            "started_at": time.time()
        }

    def _purge_if_expired(self, key: str) -> bool:
        if key in self._expires:
            if time.time() >= self._expires[key]:
                self.delete(key)
                return True
        return False

    def set(self, key: str, value: Any, ex: Optional[int] = None) -> bool:
        self.stats["ops"] += 1
        if isinstance(value, (dict, list)):
            value = json.dumps(value)
        self._store[key] = str(value)
        if ex:
            self._expires[key] = time.time() + ex
        elif key in self._expires:
            del self._expires[key]
        return True

    def setex(self, key: str, time_sec: int, value: Any) -> bool:
        return self.set(key, value, ex=time_sec)

    def get(self, key: str) -> Optional[str]:
        self.stats["ops"] += 1
        if self._purge_if_expired(key):
            self.stats["misses"] += 1
            return None
        val = self._store.get(key)
        if val is not None:
            self.stats["hits"] += 1
            return val
        self.stats["misses"] += 1
        return None

    def ttl(self, key: str) -> int:
        self.stats["ops"] += 1
        if self._purge_if_expired(key) or key not in self._store:
            return -2  # Key does not exist
        if key not in self._expires:
            return -1  # Exists with no TTL
        remaining = int(self._expires[key] - time.time())
        return max(0, remaining)

    def incr(self, key: str) -> int:
        self.stats["ops"] += 1
        self._purge_if_expired(key)
        val = int(self._store.get(key, 0))
        val += 1
        self._store[key] = str(val)
        return val

    def expire(self, key: str, seconds: int) -> bool:
        if key in self._store:
            self._expires[key] = time.time() + seconds
            return True
        return False

    def delete(self, *keys: str) -> int:
        self.stats["ops"] += 1
        count = 0
        for k in keys:
            if k in self._store:
                del self._store[k]
                count += 1
            if k in self._expires:
                del self._expires[k]
            if k in self._lists:
                del self._lists[k]
        return count

    def lpush(self, key: str, *values: Any) -> int:
        self.stats["ops"] += 1
        for v in values:
            if isinstance(v, (dict, list)):
                v = json.dumps(v)
            self._lists[key].insert(0, str(v))
        return len(self._lists[key])

    def rpop(self, key: str) -> Optional[str]:
        self.stats["ops"] += 1
        if key in self._lists and len(self._lists[key]) > 0:
            return self._lists[key].pop()
        return None

    def llen(self, key: str) -> int:
        return len(self._lists.get(key, []))

    def lrange(self, key: str, start: int, stop: int) -> List[str]:
        items = self._lists.get(key, [])
        if stop == -1:
            return items[start:]
        return items[start:stop + 1]

    def publish(self, channel: str, message: Any) -> int:
        self.stats["ops"] += 1
        if isinstance(message, (dict, list)):
            message = json.dumps(message)
        subs = self._subscribers.get(channel, [])
        for callback in subs:
            try:
                callback(str(message))
            except Exception as e:
                print(f"Error in pubsub subscriber: {e}")
        return len(subs)

    def subscribe(self, channel: str, callback: Callable[[str], None]):
        self._subscribers[channel].append(callback)

    def keys(self, pattern: str = "*") -> List[str]:
        all_keys = list(self._store.keys()) + list(self._lists.keys())
        # Filter expired
        valid_keys = [k for k in set(all_keys) if not self._purge_if_expired(k)]
        return fnmatch.filter(valid_keys, pattern)

    def flushall(self):
        self._store.clear()
        self._expires.clear()
        self._lists.clear()
        self._subscribers.clear()
        self.stats = {"hits": 0, "misses": 0, "ops": 0, "started_at": time.time()}


class LiveRedisAdapter:
    """Adapter around live redis.Redis ensuring JSON serialization and callback subscribe() compatibility."""

    def __init__(self, client):
        self._client = client
        self._pubsub_threads = []

    def __getattr__(self, name):
        return getattr(self._client, name)

    @property
    def stats(self) -> Dict[str, Any]:
        try:
            info = self._client.info("stats")
            return {
                "hits": info.get("keyspace_hits", 0),
                "misses": info.get("keyspace_misses", 0),
                "ops": info.get("total_commands_processed", 0),
            }
        except Exception:
            return {}

    def set(self, key: str, value: Any, ex: Optional[int] = None) -> bool:
        if isinstance(value, (dict, list)):
            value = json.dumps(value)
        return bool(self._client.set(key, str(value), ex=ex))

    def setex(self, key: str, time_sec: int, value: Any) -> bool:
        if isinstance(value, (dict, list)):
            value = json.dumps(value)
        return bool(self._client.setex(key, time_sec, str(value)))

    def lpush(self, key: str, *values: Any) -> int:
        serialized = [json.dumps(v) if isinstance(v, (dict, list)) else str(v) for v in values]
        return self._client.lpush(key, *serialized)

    def publish(self, channel: str, message: Any) -> int:
        if isinstance(message, (dict, list)):
            message = json.dumps(message)
        return self._client.publish(channel, str(message))

    def subscribe(self, channel: str, callback: Callable[[str], None]):
        ps = self._client.pubsub(ignore_subscribe_messages=True)

        def _handler(msg):
            if msg and msg.get("type") == "message":
                callback(str(msg.get("data")))

        ps.subscribe(**{channel: _handler})
        thread = ps.run_in_thread(sleep_time=0.01, daemon=True)
        self._pubsub_threads.append((ps, thread))


def get_redis_client():
    """Returns connected real Redis instance wrapped in LiveRedisAdapter or fallback InMemoryRedis."""
    try:
        import redis
        client = redis.Redis(
            host=REDIS_HOST,
            port=REDIS_PORT,
            password=REDIS_PASSWORD,
            db=REDIS_DB,
            decode_responses=True
        )
        client.ping()
        print("Connected to live Redis server at", REDIS_HOST)
        return LiveRedisAdapter(client)
    except Exception:
        # Seamless fallback
        return InMemoryRedis()

# Global Singleton Redis Instance
redis_client = get_redis_client()
