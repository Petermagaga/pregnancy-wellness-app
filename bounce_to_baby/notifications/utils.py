from .models import Notification

def create_notification(user, title, message, type="general", action_url=None):
    Notification.objects.create(
        user=user,
        title=title,
        message=message,
        type=type,
        action_url=action_url
    )
