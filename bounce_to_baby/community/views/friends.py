from rest_framework import generics, permissions
from rest_framework.response import Response
from django.db import models
from django.contrib.auth import get_user_model
from ..models import FriendRequest
from ..serializers import FriendRequestSerializer, UserSerializer

User = get_user_model()


def get_friend_ids(user):
    """Return list of user IDs who are friends with given user."""
    accepted = FriendRequest.objects.filter(
        status="accepted"
    ).filter(models.Q(from_user=user) | models.Q(to_user=user))

    friend_ids = []
    for fr in accepted:
        friend_ids.append(fr.to_user.id if fr.from_user == user else fr.from_user.id)
    return friend_ids


class SendFriendRequestView(generics.CreateAPIView):
    serializer_class = FriendRequestSerializer
    permission_classes = [permissions.IsAuthenticated]

    def create(self, request, *args, **kwargs):
        to_user_id = request.data.get("to_user_id")
        if not to_user_id:
            return Response({"error": "Missing to_user_id"}, status=400)

        if int(to_user_id) == request.user.id:
            return Response({"error": "You cannot add yourself"}, status=400)

        to_user = User.objects.filter(id=to_user_id).first()
        if not to_user:
            return Response({"error": "User not found"}, status=404)

        existing = FriendRequest.objects.filter(
            from_user=request.user, to_user=to_user
        ).first()
        if existing:
            return Response({"error": "Request already sent"}, status=400)

        friend_request = FriendRequest.objects.create(
            from_user=request.user, to_user=to_user
        )
        serializer = self.get_serializer(friend_request)
        return Response(serializer.data, status=201)


class RespondFriendRequestView(generics.UpdateAPIView):
    serializer_class = FriendRequestSerializer
    permission_classes = [permissions.IsAuthenticated]
    queryset = FriendRequest.objects.all()

    def update(self, request, *args, **kwargs):
        instance = self.get_object()
        action = request.data.get("action")  # "accept" / "reject"

        if instance.to_user != request.user:
            return Response({"error": "Not authorized"}, status=403)

        if action == "accept":
            instance.status = "accepted"
        elif action == "reject":
            instance.status = "rejected"
        else:
            return Response({"error": "Invalid action"}, status=400)

        instance.save()
        return Response(self.get_serializer(instance).data)


class MyFriendsView(generics.ListAPIView):
    serializer_class = UserSerializer
    permission_classes = [permissions.IsAuthenticated]

    def get_queryset(self):
        return User.objects.filter(id__in=get_friend_ids(self.request.user))


class PendingRequestsView(generics.ListAPIView):
    serializer_class = FriendRequestSerializer
    permission_classes = [permissions.IsAuthenticated]

    def get_queryset(self):
        return FriendRequest.objects.filter(
            to_user=self.request.user, status="pending"
        )


class FriendSuggestionsView(generics.ListAPIView):
    serializer_class = UserSerializer
    permission_classes = [permissions.IsAuthenticated]

    def get_queryset(self):
        user = self.request.user
        location = getattr(user.profile, "location", None)
        exclude_ids = get_friend_ids(user) + [user.id]

        qs = User.objects.exclude(id__in=exclude_ids)
        if location:
            qs = qs.filter(profile__location=location)
        return qs
