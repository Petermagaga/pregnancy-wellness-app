import pytest
from channels.testing import WebsocketCommunicator

from bounce_to_baby.asgi import application
from channels.db import database_sync_to_async
from django.contrib.auth import get_user_model
User = get_user_model()



@pytest.mark.asyncio
@pytest.mark.django_db(transaction=True)
async def test_forum_chat_ws():
    # Create two users
    user1 = await database_sync_to_async(User.objects.create_user)(
        username="alice", password="pass123"
    )
    user2 = await database_sync_to_async(User.objects.create_user)(
        username="bob", password="pass123"
    )

    # Both connect to forum chat
    comm1 = WebsocketCommunicator(application, "/ws/community/forum/")
    comm1.scope["user"] = user1
    connected1, _ = await comm1.connect()
    assert connected1

    comm2 = WebsocketCommunicator(application, "/ws/community/forum/")
    comm2.scope["user"] = user2
    connected2, _ = await comm2.connect()
    assert connected2

    # Alice posts a forum message
    await comm1.send_json_to({"message": "Hello everyone!"})

    # Bob should receive it
    response = await comm2.receive_json_from()
    assert response["message"] == "Hello everyone!"
    assert response["user"] == "alice"

    # Cleanup
    await comm1.disconnect()
    await comm2.disconnect()
