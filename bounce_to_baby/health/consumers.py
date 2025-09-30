import json
from channels.generic.websocket import AsyncWebsocketConsumer
from django.contrib.auth.models import AnonymousUser
from channels.db import database_sync_to_async
from rest_framework_simplejwt.tokens import UntypedToken
from django.contrib.auth import get_user_model
from jwt import decode as jwt_decode, InvalidTokenError
from django.conf import settings

from .models import FAQ, NutritionAdvice, HealthChat  # <- add your chat model

User = get_user_model()


class ChatConsumer(AsyncWebsocketConsumer):
    async def connect(self):
        """
        Authenticate user via JWT passed in querystring (?token=...)
        """
        self.user = await self._get_user_from_token()

        if not self.user or isinstance(self.user, AnonymousUser):
            await self.close()
            return

        self.room_name = self.scope["url_route"]["kwargs"]["room_name"]
        self.room_group_name = f"chat_{self.room_name}"
        await self.channel_layer.group_add(self.room_group_name, self.channel_name)
        await self.accept()

    async def disconnect(self, close_code):
        await self.channel_layer.group_discard(self.room_group_name, self.channel_name)

    async def receive(self, text_data):
        """
        Receive user message, save to DB, process AI logic, save response, send back.
        """
        text = text_data.strip()

        # Save user message
        chat = await database_sync_to_async(HealthChat.objects.create)(
            user=self.user,
            message=text,
        )

        # AI logic
        reply = await self._generate_reply(text)

        # Save bot response
        chat.response = reply
        await database_sync_to_async(chat.save)()

        # Send reply to user
        await self.send(text_data=json.dumps({
            "role": "bot",
            "text": reply
        }))

    # ---------------------------
    # Helpers
    # ---------------------------
    async def _get_user_from_token(self):
        """
        Extract JWT token from ?token=... and return authenticated user.
        """
        try:
            query_string = self.scope.get("query_string", b"").decode()
            token = None
            if query_string.startswith("token="):
                token = query_string.split("token=")[-1]

            if not token:
                return AnonymousUser()

            # Validate token
            decoded = jwt_decode(token, settings.SECRET_KEY, algorithms=["HS256"])
            user_id = decoded.get("user_id")
            return await database_sync_to_async(User.objects.get)(id=user_id)
        except (User.DoesNotExist, InvalidTokenError, Exception):
            return AnonymousUser()

    async def _generate_reply(self, text: str) -> str:
        """
        Simple AI logic: FAQ -> Nutrition -> Fallback
        """
        lower_text = text.lower()

        # FAQ check
        faq = await database_sync_to_async(
            FAQ.objects.filter(question__icontains=lower_text).first
        )()
        if faq:
            return faq.answer

        # Trimester nutrition
        if "trimester" in lower_text:
            trimester = None
            if "1" in lower_text:
                trimester = 1
            elif "2" in lower_text:
                trimester = 2
            elif "3" in lower_text:
                trimester = 3

            if trimester:
                advice = await database_sync_to_async(
                    NutritionAdvice.objects.filter(trimester=trimester).first
                )()
                return advice.advice if advice else "I couldn’t find advice for that trimester."

        # Small talk / keywords
        if "hello" in lower_text or "hi" in lower_text:
            return "Hi 👋 I’m your pregnancy assistant! Ask me about nutrition, exercise, or labour."
        if "exercise" in lower_text:
            return "Gentle walking and prenatal yoga are usually safe. Always consult your doctor."
        if "labour" in lower_text:
            return "Labour signs include contractions, back pain, and water breaking. Please visit your hospital immediately."

        # Fallback
        return "🤖 Sorry, I don't understand. Try asking about FAQs, trimester nutrition, or pregnancy tips."
