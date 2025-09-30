from django.contrib.auth import get_user_model
from .utils import create_notification

User = get_user_model()

def daily_reminder():
    for user in User.objects.all():
        create_notification(
            user=user,
            title="Daily Journal Reminder",
            message="Remember to log your thoughts today 📝",
            type="journal",
            action_url="/journal"
        )
