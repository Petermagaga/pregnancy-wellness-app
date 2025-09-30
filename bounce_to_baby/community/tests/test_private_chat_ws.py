import pytest
import json
from channels.testing import WebsocketCommunicator
from bounce_to_baby.asgi import application
from channels.db import database_sync_to_async
from django.contrib.auth import get_user_model

User = get_user_model()


@pytest.mark.asyncio
@pytest.mark.django_db(transaction=True)
async def test_private_chat_ws():
    user1 = await database_sync_to_async(User.objects.create_user)(username="alice", password="pass123")
    user2 = await database_sync_to_async(User.objects.create_user)(username="bob", password="pass123")

    comm1 = WebsocketCommunicator(application, f"/ws/community/private/{user2.id}/")
    comm1.scope["user"] = user1
    connected1, _ = await comm1.connect()
    assert connected1

    comm2 = WebsocketCommunicator(application, f"/ws/community/private/{user1.id}/")
    comm2.scope["user"] = user2
    connected2, _ = await comm2.connect()
    assert connected2

    await comm1.send_json_to({"message": "Hello Bob!"})

    response = await comm2.receive_json_from()
    assert response["message"] == "Hello Bob!"
    assert response["sender"] == "alice"

    await comm1.disconnect()
    await comm2.disconnect()
