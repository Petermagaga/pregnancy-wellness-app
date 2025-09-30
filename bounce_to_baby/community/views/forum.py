from rest_framework import generics, permissions
from rest_framework.pagination import PageNumberPagination
from django.db.models import Q
from ..models import ForumMessage
from ..serializers import ForumMessageSerializer


class ForumMessagePagination(PageNumberPagination):
    page_size = 20
    page_size_query_param = "page_size"
    max_page_size = 100


class ForumMessageListCreateView(generics.ListCreateAPIView):
    queryset = ForumMessage.objects.all().order_by("-created_at")
    serializer_class = ForumMessageSerializer
    permission_classes = [permissions.IsAuthenticated]
    pagination_class = ForumMessagePagination

    def get_queryset(self):
        hashtag = self.request.query_params.get("hashtag")
        query = self.request.query_params.get("q")

        qs = ForumMessage.objects.all().order_by("-created_at")

        if hashtag:
            qs = qs.filter(hashtag=hashtag)
        if query:
            qs = qs.filter(Q(text__icontains=query) | Q(hashtag__icontains=query))
        return qs

    def perform_create(self, serializer):
        serializer.save(user=self.request.user)
