import pytest
from rest_framework.test import APIClient
from community.models import FriendRequest
from django.contrib.auth import get_user_model

User = get_user_model()


@pytest.fixture
def api_client():
    return APIClient()


@pytest.fixture
def create_users():
    user1 = User.objects.create_user(username="alice", password="pass123")
    user2 = User.objects.create_user(username="bob", password="pass123")
    user3 = User.objects.create_user(username="charlie", password="pass123")
    return user1, user2, user3


@pytest.mark.django_db
def test_send_friend_request(api_client, create_users):
    user1, user2, _ = create_users
    api_client.login(username="alice", password="pass123")

    response = api_client.post("/api/community/friend-requests/send/", {"to_user": user2.id})
    assert response.status_code == 201
    assert FriendRequest.objects.count() == 1
    fr = FriendRequest.objects.first()
    assert fr.from_user == user1
    assert fr.to_user == user2


@pytest.mark.django_db
def test_cannot_send_request_to_self(api_client, create_users):
    user1, _, _ = create_users
    api_client.login(username="alice", password="pass123")

    response = api_client.post("/api/community/friend-requests/send/", {"to_user": user1.id})
    assert response.status_code == 400


@pytest.mark.django_db
def test_accept_friend_request(api_client, create_users):
    user1, user2, _ = create_users
    FriendRequest.objects.create(from_user=user1, to_user=user2)

    api_client.login(username="bob", password="pass123")
    fr = FriendRequest.objects.first()
    response = api_client.post(f"/api/community/friend-requests/respond/{fr.id}/", {"status": "accepted"})
    assert response.status_code == 200
    fr.refresh_from_db()
    assert fr.status == "accepted"


@pytest.mark.django_db
def test_reject_friend_request(api_client, create_users):
    user1, user2, _ = create_users
    FriendRequest.objects.create(from_user=user1, to_user=user2)

    api_client.login(username="bob", password="pass123")
    fr = FriendRequest.objects.first()
    response = api_client.post(f"/api/community/friend-requests/respond/{fr.id}/", {"status": "rejected"})
    assert response.status_code == 200
    fr.refresh_from_db()
    assert fr.status == "rejected"


@pytest.mark.django_db
def test_list_friend_requests(api_client, create_users):
    user1, user2, _ = create_users
    FriendRequest.objects.create(from_user=user1, to_user=user2)

    api_client.login(username="bob", password="pass123")
    response = api_client.get("/api/community/friend-requests/pending/")
    assert response.status_code == 200
    assert len(response.json()) == 1


@pytest.mark.django_db
def test_friend_suggestions(api_client, create_users):
    user1, _, user3 = create_users
    api_client.login(username="alice", password="pass123")

    response = api_client.get("/api/community/friends/suggestions/")
    assert response.status_code == 200
    suggestions = [s["id"] for s in response.json()]
    assert user3.id in suggestions
