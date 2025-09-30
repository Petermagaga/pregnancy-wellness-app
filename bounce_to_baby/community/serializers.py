from rest_framework import serializers

from .models import FriendRequest,PrivateChat,PrivateMessage,ForumMessage
from django.contrib.auth import get_user_model
User=get_user_model()

class UserSerializer(serializers.ModelSerializer):
    class Meta:
        model=User
        fields=["id","username","email","location"]


class FriendRequestSerializer(serializers.ModelSerializer):
    from_user =UserSerializer(read_only=True)
    to_user=UserSerializer(read_only=True)


    class Meta:
        model=FriendRequest
        fields =["id","from_user","to_user","status","created_at"]


User = get_user_model()


class PrivateMessageSerializer(serializers.ModelSerializer):
    sender_username = serializers.CharField(source="sender.username", read_only=True)

    class Meta:
        model = PrivateMessage
        fields = ["id", "chat", "sender", "sender_username", "text", "timestamp", "is_read"]


class PrivateChatSerializer(serializers.ModelSerializer):
    participants = serializers.SlugRelatedField(
        slug_field="username", many=True, queryset=User.objects.all()
    )
    last_message = serializers.SerializerMethodField()

    class Meta:
        model = PrivateChat
        fields = ["id", "participants", "created_at", "last_message"]

    def get_last_message(self, obj):
        last = obj.messages.order_by("-timestamp").first()
        return PrivateMessageSerializer(last).data if last else None


class ForumMessageSerializer(serializers.ModelSerializer):
    username=serializers.CharField(source="user.username",read_only=True)

    class Meta:
        model = ForumMessage
        fields = ["id","user","username","text","hashtag","created_at"]
        read_only_fields=["id","user","username","created_at"]