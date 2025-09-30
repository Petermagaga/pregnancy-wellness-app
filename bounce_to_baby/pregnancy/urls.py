from django.urls import path
from .views import PregnancyView, JournalEntryListCreateView, JournalEntryDetailView

urlpatterns = [
    path("pregnancy/", PregnancyView.as_view(), name="pregnancy"),
    path("journal/", JournalEntryListCreateView.as_view(), name="journal"),
    path("journal/<int:pk>/", JournalEntryDetailView.as_view(), name="journal_detail"),
]
