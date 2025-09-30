from rest_framework import generics, permissions
from .models import Pregnancy, JournalEntry
from .serializers import PregnancySerializer, JournalEntrySerializer


class PregnancyView(generics.RetrieveUpdateAPIView):
    serializer_class = PregnancySerializer
    permission_classes = [permissions.IsAuthenticated]

    def get_object(self):
        # Ensure each user always has a Pregnancy record
        pregnancy, created = Pregnancy.objects.get_or_create(user=self.request.user)
        return pregnancy


class JournalEntryListCreateView(generics.ListCreateAPIView):
    serializer_class = JournalEntrySerializer
    permission_classes = [permissions.IsAuthenticated]

    def get_queryset(self):
        return JournalEntry.objects.filter(user=self.request.user).order_by("-entry_date")

    def perform_create(self, serializer):
        serializer.save(user=self.request.user)


class JournalEntryDetailView(generics.RetrieveUpdateDestroyAPIView):
    serializer_class = JournalEntrySerializer
    permission_classes = [permissions.IsAuthenticated]

    def get_queryset(self):
        # Prevent access to other users’ entries
        return JournalEntry.objects.filter(user=self.request.user)
