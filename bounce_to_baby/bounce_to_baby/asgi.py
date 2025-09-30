import os
from django.core.asgi import get_asgi_application
from channels.routing import ProtocolTypeRouter, URLRouter
from channels.auth import AuthMiddlewareStack
from django.core.asgi import get_asgi_application


django_asgi_app=get_asgi_application()


import community.routing
import health.routing

os.environ.setdefault("DJANGO_SETTINGS_MODULE", "bounce_to_baby.settings")

application = ProtocolTypeRouter({
    "http": get_asgi_application(),
    "websocket": AuthMiddlewareStack(
        URLRouter(
            community.routing.websocket_urlpatterns +
            health.routing.websocket_urlpatterns
        )
    ),
})
