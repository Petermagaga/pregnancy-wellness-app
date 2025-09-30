# community/consumers.py
import json
from channels.generic.websocket import AsyncJsonWebsocketConsumer,AsyncWebsocketConsumer
from channels.db import database_sync_to_async
from django.utils import timezone
from django.contrib.auth.models import AnonymousUser

from .models import PrivateChat, PrivateMessage, CommunityMessage,ForumMessage
from .utils import get_user_from_scope
from .serializers import ForumMessageSerializer

class BaseAuthConsumer(AsyncJsonWebsocketConsumer):
    """
    Base consumer that authenticates user from token on connect.
    """

    async def connect(self):
        # authenticate
        self.user = await database_sync_to_async(get_user_from_scope)(self.scope)
        if self.user is None:
            await self.close(code=4001)  # unauthorized
            return
        # update last_seen on connect (optional)
        await database_sync_to_async(self._update_last_seen)()
        await self.accept()

    def _update_last_seen(self):
        # If your user has profile with last_seen, update it
        try:
            profile = getattr(self.user, "profile", None)
            if profile is not None:
                profile.last_seen = timezone.now()
                profile.save()
        except Exception:
            pass


class PrivateChatConsumer(BaseAuthConsumer):
    async def connect(self):
        # get chat id from URL route kwargs
        self.chat_id = self.scope["url_route"]["kwargs"].get("chat_id")
        # call base connect (auth)
        await super().connect()
        if not hasattr(self, "user") or self.user is None:
            return

        # verify the chat exists and user is a participant
        allowed = await self._user_in_chat(self.user.id, self.chat_id)
        if not allowed:
            await self.close(code=4003)
            return

        self.room_group_name = f"private_chat_{self.chat_id}"
        await self.channel_layer.group_add(self.room_group_name, self.channel_name)
        await self.accept()

    async def disconnect(self, close_code):
        try:
            await self.channel_layer.group_discard(self.room_group_name, self.channel_name)
        except Exception:
            pass

    async def receive_json(self, content, **kwargs):
        """
        Expected JSON:
        {"type":"message","text":"hello"}
        """
        msg_type = content.get("type")
        if msg_type == "message":
            text = content.get("text", "").strip()
            if not text:
                return
            # save message to DB
            msg = await database_sync_to_async(self._create_message)(self.user.id, self.chat_id, text)
            payload = {
                "type": "chat.message",
                "message_id": msg.id,
                "chat_id": self.chat_id,
                "sender_id": self.user.id,
                "sender_username": self.user.username,
                "text": msg.text,
                "timestamp": msg.timestamp.isoformat(),
            }
            # broadcast to group
            await self.channel_layer.group_send(self.room_group_name, payload)

    async def chat_message(self, event):
        # relay message to WebSocket
        await self.send_json(event)

    @database_sync_to_async
    def _user_in_chat(self, user_id, chat_id):
        try:
            chat = PrivateChat.objects.get(id=chat_id)
            return chat.participants.filter(id=user_id).exists()
        except PrivateChat.DoesNotExist:
            return False

    def _create_message(self, user, chat_id, text):
        chat = PrivateChat.objects.get(id=chat_id)
        from django.contrib.auth import get_user_model
        User = get_user_model()
        sender = User.objects.get(id=user)
        msg = PrivateMessage.objects.create(chat=chat, sender=sender, text=text)
        return msg


class CommunityChatConsumer(BaseAuthConsumer):
    async def connect(self):
        await super().connect()
        if not hasattr(self, "user") or self.user is None:
            return
        self.room_group_name = "community_global"
        await self.channel_layer.group_add(self.room_group_name, self.channel_name)
        await self.accept()

    async def disconnect(self, close_code):
        try:
            await self.channel_layer.group_discard(self.room_group_name, self.channel_name)
        except Exception:
            pass

    async def receive_json(self, content, **kwargs):
        """
        Expected JSON:
        {"type":"message","text":"hello","trimester":"general","hashtags":"help,pain"}
        """
        if content.get("type") != "message":
            return
        text = content.get("text", "").strip()
        if not text:
            return

        trimester = content.get("trimester", "general")
        hashtags = content.get("hashtags", "")

        # save to DB
        msg = await database_sync_to_async(self._create_community_message)(self.user, text, trimester, hashtags)

        payload = {
            "type": "community.message",
            "message_id": msg.id,
            "user_id": self.user.id,
            "username": self.user.username,
            "text": msg.message,
            "trimester": msg.trimester,
            "hashtags": msg.hashtags,
            "created_at": msg.created_at.isoformat(),
        }
        await self.channel_layer.group_send(self.room_group_name, payload)

    async def community_message(self, event):
        await self.send_json(event)

    def _create_community_message(self, user, text, trimester, hashtags):
        msg = CommunityMessage.objects.create(user=user, message=text, trimester=trimester, hashtags=hashtags)
        return msg


class ForumConsumer(AsyncWebsocketConsumer):
    async def connect(self):
        await self.channel_layer.group_add("forum", self.channel_name)
        await self.accept()

    async def disconnect(self, close_code):
        await self.channel_layer.group_discard("forum", self.channel_name)

    async def receive(self, text_data=None, bytes_data=None):
        data = json.loads(text_data)
        await self.channel_layer.group_send(
            "forum",
            {"type": "chat_message", "message": data.get("message")}
        )

    async def chat_message(self, event):
        await self.send(text_data=json.dumps({"message": event["message"]}))

    
    import json
from channels.generic.websocket import AsyncWebsocketConsumer
from django.contrib.auth import get_user_model

User = get_user_model()


class ForumChatConsumer(AsyncWebsocketConsumer):
    async def connect(self):
        self.room_group_name = "forum"
        await self.channel_layer.group_add(self.room_group_name, self.channel_name)
        await self.accept()

    async def disconnect(self, close_code):
        await self.channel_layer.group_discard(self.room_group_name, self.channel_name)

    async def receive(self, text_data=None, bytes_data=None):
        data = json.loads(text_data)
        message = data.get("message")
        sender = self.scope["user"].username if self.scope["user"].is_authenticated else "anon"

        await self.channel_layer.group_send(
            self.room_group_name,
            {
                "type": "chat_message",
                "message": message,
                "sender": sender,
            }
        )

    async def chat_message(self, event):
        await self.send(text_data=json.dumps({
            "message": event["message"],
            "sender": event["sender"],
        }))


class PrivateChatConsumer(AsyncWebsocketConsumer):
    async def connect(self):
        other_user_id = self.scope["url_route"]["kwargs"]["user_id"]
        self.room_group_name = f"private_{min(self.scope['user'].id, int(other_user_id))}_{max(self.scope['user'].id, int(other_user_id))}"

        await self.channel_layer.group_add(self.room_group_name, self.channel_name)
        await self.accept()

    async def disconnect(self, close_code):
        await self.channel_layer.group_discard(self.room_group_name, self.channel_name)

    async def receive(self, text_data=None, bytes_data=None):
        data = json.loads(text_data)
        message = data.get("message")
        sender = self.scope["user"].username

        await self.channel_layer.group_send(
            self.room_group_name,
            {
                "type": "chat_message",
                "message": message,
                "sender": sender,
            }
        )

    async def chat_message(self, event):
        await self.send(text_data=json.dumps({
            "message": event["message"],
            "sender": event["sender"],
        }))
