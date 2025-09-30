from django.urls import re_path
from . import consumers

websocket_urlpatterns = [
    # Forum chat room (public)
    re_path(r"^ws/community/forum/$", consumers.ForumChatConsumer.as_asgi()),

    # Private 1-to-1 chat (user ID in URL)
    re_path(r"^ws/community/private/(?P<user_id>\d+)/$", consumers.PrivateChatConsumer.as_asgi()),
]
