import pytest
from rest_framework.test import APIClient
from community.models import ForumMessage
from django.contrib.auth import get_user_model

User = get_user_model()


@pytest.fixture
def api_client():
    return APIClient()


@pytest.fixture
def create_user():
    return User.objects.create_user(username="alice", password="pass123")


@pytest.mark.django_db
def test_forum_requires_authentication(api_client):
    response = api_client.get("/api/community/forum/messages/")
    assert response.status_code == 403


@pytest.mark.django_db
def test_forum_list(api_client, create_user):
    ForumMessage.objects.create(user=create_user, text="Hello World")

    api_client.login(username="alice", password="pass123")
    response = api_client.get("/api/community/forum/messages/")
    assert response.status_code == 200
    assert response.json()["results"][0]["text"] == "Hello World"
