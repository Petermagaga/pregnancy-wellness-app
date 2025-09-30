# community/urls.py
from django.urls import path
from . import views

urlpatterns = [
    # ---- Friend System ----
    path("friends/", views.MyFriendsView.as_view(), name="friend-list"),
    path("friends/suggestions/", views.FriendSuggestionsView.as_view(), name="friend-suggestions"),
    path("friend-requests/pending/", views.PendingRequestsView.as_view(), name="friend-requests"),
    path("friend-requests/send/", views.SendFriendRequestView.as_view(), name="send-friend-request"),
    path("friend-requests/respond/<int:pk>/", views.RespondFriendRequestView.as_view(), name="respond-friend-request"),

    # ---- Private Chats ----
    path("chats/", views.MyChatsView.as_view(), name="chat-list"),
    path("chats/start/<int:user_id>/", views.StartChatView.as_view(), name="start-chat"),
    path("chats/<int:chat_id>/messages/", views.ChatMessagesView.as_view(), name="chat-messages"),
    path("chats/<int:chat_id>/send/", views.SendMessageView.as_view(), name="send-message"),
    path("messages/<int:message_id>/read/", views.MarkAsReadView.as_view(), name="mark-as-read"),

    # ---- Community Forum ----
    path("forum/messages/", views.ForumMessageListCreateView.as_view(), name="forum-messages"),
]
