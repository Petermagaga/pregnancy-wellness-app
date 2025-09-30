from rest_framework import generics, permissions
from rest_framework.response import Response
from rest_framework.views import APIView
from django.contrib.auth import get_user_model
from ..models import PrivateChat, PrivateMessage
from ..serializers import PrivateChatSerializer, PrivateMessageSerializer

User = get_user_model()


class StartChatView(APIView):
    permission_classes = [permissions.IsAuthenticated]

    def post(self, request, user_id):
        friend = User.objects.get(id=user_id)
        chat = (
            PrivateChat.objects.filter(participants=request.user)
            .filter(participants=friend)
            .first()
        )
        if not chat:
            chat = PrivateChat.objects.create()
            chat.participants.set([request.user, friend])

        return Response(PrivateChatSerializer(chat).data)


class MyChatsView(generics.ListAPIView):
    serializer_class = PrivateChatSerializer
    permission_classes = [permissions.IsAuthenticated]

    def get_queryset(self):
        return PrivateChat.objects.filter(participants=self.request.user)


class SendMessageView(APIView):
    permission_classes = [permissions.IsAuthenticated]

    def post(self, request, chat_id):
        chat = PrivateChat.objects.get(id=chat_id, participants=request.user)
        msg = PrivateMessage.objects.create(
            chat=chat, sender=request.user, text=request.data.get("text", "")
        )
        return Response(PrivateMessageSerializer(msg).data)


class ChatMessagesView(generics.ListAPIView):
    serializer_class = PrivateMessageSerializer
    permission_classes = [permissions.IsAuthenticated]

    def get_queryset(self):
        chat_id = self.kwargs["chat_id"]
        return PrivateMessage.objects.filter(
            chat_id=chat_id, chat__participants=self.request.user
        )


class MarkAsReadView(APIView):
    permission_classes = [permissions.IsAuthenticated]

    def post(self, request, message_id):
        msg = PrivateMessage.objects.get(id=message_id, chat__participants=request.user)
        msg.is_read = True
        msg.save()
        return Response({"status": "read"})
