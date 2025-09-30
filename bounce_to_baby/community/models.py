from django.db import models
from django.utils import timezone
from django.conf import settings


class FriendRequest(models.Model):
    from_user = models.ForeignKey(
        settings.AUTH_USER_MODEL,
        related_name="sent_friend_requests",
        on_delete=models.CASCADE
    )
    to_user = models.ForeignKey(
        settings.AUTH_USER_MODEL,
        related_name="received_friend_requests",
        on_delete=models.CASCADE
    )
    status = models.CharField(
        max_length=20,
        choices=[
            ("pending", "pending"),
            ("accepted", "accepted"),
            ("rejected", "rejected"),
        ],
        default="pending"
    )
    created_at = models.DateTimeField(auto_now_add=True)

    def __str__(self):
        return f"{self.from_user} → {self.to_user} ({self.status})"


class CommunityMessage(models.Model):
    TRIMESTER_CHOICES = [
        ("first", "First Trimester"),
        ("second", "Second Trimester"),
        ("third", "Third Trimester"),
        ("general", "General"),
    ]

    user = models.ForeignKey(settings.AUTH_USER_MODEL, on_delete=models.CASCADE)
    message = models.TextField()
    trimester = models.CharField(
        max_length=10, choices=TRIMESTER_CHOICES, default="general"
    )
    hashtags = models.CharField(
        max_length=200, blank=True, help_text="Comma-separated hashtags"
    )
    created_at = models.DateTimeField(default=timezone.now)

    class Meta:
        ordering = ["-created_at"]

    def hashtag_list(self):
        return [tag.strip() for tag in self.hashtags.split(",") if tag.strip()]

    def __str__(self):
        return f"{self.user}: {self.message[:30]} [{self.trimester}]"


class PrivateChat(models.Model):
    participants = models.ManyToManyField(
        settings.AUTH_USER_MODEL, related_name="private_chats"
    )
    created_at = models.DateField(auto_now_add=True)

    def __str__(self):
        return f"Chat {self.id}"


class PrivateMessage(models.Model):  # ✅ keep only one definition!
    chat = models.ForeignKey(
        PrivateChat, on_delete=models.CASCADE, related_name="messages"
    )
    sender = models.ForeignKey(
        settings.AUTH_USER_MODEL, on_delete=models.CASCADE, related_name="sent_messages"
    )
    text = models.TextField(blank=True, null=True)
    timestamp = models.DateTimeField(auto_now_add=True)
    is_read = models.BooleanField(default=False)

    def __str__(self):
        return f"Message from {self.sender} in chat {self.chat.id}"

class ForumMessage(models.Model):
    user = models.ForeignKey(settings.AUTH_USER_MODEL, on_delete=models.CASCADE, related_name="forum_messages")
    text = models.TextField()
    hashtag = models.CharField(max_length=50, blank=True, null=True)  # e.g., #trimester1, #nutrition
    created_at = models.DateTimeField(auto_now_add=True)

    class Meta:
        ordering = ["-created_at"]

    def __str__(self):
        return f"{self.user} - {self.text[:30]}"