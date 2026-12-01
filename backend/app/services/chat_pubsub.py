# -*- coding: utf-8 -*-
"""
USE CASE 2: Real-time Chat & Purchase Offer Notifications via Redis Pub/Sub
- Traders publish purchase offers -> Farmer subscribers receive instant alerts
- WebSocket connection binds to Redis channel for live chat streaming
"""

import time
import json
from typing import Dict, Any, Callable
from ..redis_client import redis_client

class ChatPubSubService:

    @staticmethod
    def send_purchase_offer(
        farmer_id: str,
        trader_name: str,
        crop_name: str,
        price_per_kg: float,
        quantity_kg: float,
        message: str
    ) -> Dict[str, Any]:
        """Trader sends purchase request -> Redis Publishes to Farmer's personal notification channel."""
        channel_name = f"channel:farmer:{farmer_id}:offers"
        
        offer_payload = {
            "event": "NEW_PURCHASE_OFFER",
            "trader_name": trader_name,
            "crop_name": crop_name,
            "offered_price_per_kg": price_per_kg,
            "quantity_kg": quantity_kg,
            "total_value_inr": round(price_per_kg * quantity_kg, 2),
            "message": message,
            "timestamp": time.strftime("%Y-%m-%d %H:%M:%S")
        }
        
        # Publish to Redis channel
        subscriber_count = redis_client.publish(channel_name, offer_payload)
        
        # Also store latest 5 offers in a Redis List for quick preview
        recent_key = f"farmer:{farmer_id}:recent_offers"
        redis_client.lpush(recent_key, offer_payload)
        
        return {
            "status": "PUBLISHED",
            "channel": channel_name,
            "delivered_to_live_subscribers": subscriber_count,
            "payload": offer_payload
        }

    @staticmethod
    def broadcast_chat_message(
        thread_id: str,
        sender_name: str,
        message_text: str,
        is_counter_offer: bool = False,
        counter_rate: float = None
    ) -> Dict[str, Any]:
        """Publish real-time message to active chat thread channel."""
        channel_name = f"channel:chat:{thread_id}"
        
        msg_payload = {
            "event": "NEW_MESSAGE",
            "thread_id": thread_id,
            "sender": sender_name,
            "text": message_text,
            "is_counter_offer": is_counter_offer,
            "counter_rate": counter_rate,
            "timestamp": time.strftime("%I:%M %p")
        }
        
        subscriber_count = redis_client.publish(channel_name, msg_payload)
        
        # Cache chat history in Redis List (capped at 50 messages)
        history_key = f"chat:history:{thread_id}"
        redis_client.lpush(history_key, msg_payload)
        
        return {
            "status": "DELIVERED",
            "channel": channel_name,
            "active_listeners": subscriber_count,
            "message": msg_payload
        }

    @staticmethod
    def subscribe_farmer_notifications(farmer_id: str, callback: Callable[[str], None]):
        """Binds a live listener/WebSocket handler to farmer's Redis channel."""
        channel_name = f"channel:farmer:{farmer_id}:offers"
        redis_client.subscribe(channel_name, callback)
