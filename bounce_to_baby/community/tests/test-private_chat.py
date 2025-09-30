import pytest
from rest_framework.test import APIClient
from community.models import PrivateMessage, PrivateChat
from django.contrib.auth import get_user_model

User = get_user_model()


@pytest.fixture
def api_client():
    return APIClient()


@pytest.fixture
def create_users():
    user1 = User.objects.create_user(username="alice", password="pass123")
    user2 = User.objects.create_user(username="bob", password="pass123")
    return user1, user2


@pytest.mark.django_db
def test_send_private_message(api_client, create_users):
    user1, user2 = create_users
    api_client.login(username="alice", password="pass123")

    # first start chat
    chat_resp = api_client.post(f"/api/community/chats/start/{user2.id}/")
    assert chat_resp.status_code == 201
    chat_id = chat_resp.json()["id"]

    response = api_client.post(f"/api/community/chats/{chat_id}/send/", {"text": "Hello Bob!"})
    assert response.status_code == 201
    assert PrivateMessage.objects.count() == 1
    msg = PrivateMessage.objects.first()
    assert msg.sender == user1
    assert msg.chat.participants.filter(id=user2.id).exists()


@pytest.mark.django_db
def test_list_private_messages(api_client, create_users):
    user1, user2 = create_users
    chat = PrivateChat.objects.create()
    chat.participants.set([user1, user2])
    PrivateMessage.objects.create(chat=chat, sender=user1, text="Message 1")
    PrivateMessage.objects.create(chat=chat, sender=user2, text="Message 2")

    api_client.login(username="alice", password="pass123")
    response = api_client.get(f"/api/community/chats/{chat.id}/messages/")
    assert response.status_code == 200
    assert len(response.json()["results"]) == 2


@pytest.mark.django_db
def test_cannot_access_others_chat(api_client, create_users):
    user1, user2 = create_users
    stranger = User.objects.create_user(username="charlie", password="pass123")
    chat = PrivateChat.objects.create()
    chat.participants.set([user1, user2])
    PrivateMessage.objects.create(chat=chat, sender=user1, text="Secret!")

    api_client.login(username="charlie", password="pass123")
    response = api_client.get(f"/api/community/chats/{chat.id}/messages/")
    assert response.status_code == 403  # stranger blocked
