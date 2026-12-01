# -*- coding: utf-8 -*-
"""
USE CASE 4: Offline Sync Buffering & Idempotent Queue Management
- When farmers return from fields, thousands of batch requests arrive simultaneously
- Redis Queue (LPUSH / RPOP) buffers the incoming surge to protect SQL/MongoDB
- Redis Key Deduplication (SETNX / Exists) guarantees Idempotency (syncs each item exactly once)
"""

import time
import json
from typing import Dict, Any, List
from ..redis_client import redis_client

class OfflineSyncQueueService:

    QUEUE_KEY = "queue:offline_sync:pending"
    PROCESSED_KEY = "queue:offline_sync:processed"

    @staticmethod
    def enqueue_batch(farmer_id: str, items: List[Dict[str, Any]]) -> Dict[str, Any]:
        """Enqueues batch sync items into Redis with UUID-level idempotency protection."""
        accepted_items = []
        skipped_duplicates = []
        
        for item in items:
            item_uuid = item.get("uniqueId") or item.get("id")
            if not item_uuid:
                continue
                
            dedup_key = f"sync:dedup:{item_uuid}"
            
            # Check if this exact UUID was already queued/processed in the last 7 days (604800s)
            already_processed = redis_client.get(dedup_key)
            if already_processed:
                skipped_duplicates.append(item_uuid)
                continue
                
            # Mark deduplication key in Redis
            redis_client.setex(dedup_key, 604800, "1")
            
            # Pack item with farmer metadata and enqueue via LPUSH
            queue_payload = {
                "farmer_id": farmer_id,
                "item_uuid": item_uuid,
                "item_type": item.get("type", "generic_sync"),
                "payload": item.get("payload", item),
                "queued_at": time.time()
            }
            redis_client.lpush(OfflineSyncQueueService.QUEUE_KEY, queue_payload)
            accepted_items.append(item_uuid)
            
        queue_depth = redis_client.llen(OfflineSyncQueueService.QUEUE_KEY)
        
        return {
            "status": "BATCH_QUEUED",
            "farmer_id": farmer_id,
            "total_submitted": len(items),
            "enqueued_count": len(accepted_items),
            "skipped_duplicates_count": len(skipped_duplicates),
            "enqueued_uuids": accepted_items,
            "current_queue_depth": queue_depth
        }

    @staticmethod
    def process_next_batch_item() -> Dict[str, Any]:
        """Worker function: RPOP item from Redis queue and simulate atomic background processing."""
        raw_item = redis_client.rpop(OfflineSyncQueueService.QUEUE_KEY)
        if not raw_item:
            return {"status": "EMPTY_QUEUE", "message": "No pending offline items to sync."}
            
        job = json.loads(raw_item) if isinstance(raw_item, str) else raw_item
        
        # Mark as processed
        redis_client.lpush(OfflineSyncQueueService.PROCESSED_KEY, {
            "job": job,
            "processed_at": time.time(),
            "status": "SYNCED_TO_MAIN_DATABASE"
        })
        
        remaining = redis_client.llen(OfflineSyncQueueService.QUEUE_KEY)
        return {
            "status": "PROCESSED_SUCCESSFULLY",
            "job": job,
            "remaining_in_queue": remaining
        }

    @staticmethod
    def get_queue_status() -> Dict[str, Any]:
        return {
            "pending_count": redis_client.llen(OfflineSyncQueueService.QUEUE_KEY),
            "processed_count": redis_client.llen(OfflineSyncQueueService.PROCESSED_KEY)
        }
