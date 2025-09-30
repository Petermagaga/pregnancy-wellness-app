from django.urls import path
from .views import NotificationListView, UnreadNotificationCount, MarkAsRead,ClearAllNotificationsView

urlpatterns = [
    path("", NotificationListView.as_view(), name="notifications"),
    path("unread-count/", UnreadNotificationCount.as_view(), name="unread-count"),
    path("<int:pk>/read/", MarkAsRead.as_view(), name="mark-as-read"),
    path("clear/",ClearAllNotificationsView.as_view(),name='notifications-clear'),
]
