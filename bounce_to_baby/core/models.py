from django.contrib.auth.models import AbstractUser
from django.db import models
from django.db.models.signals import post_save
from django.dispatch import receiver

class User(AbstractUser):
    age = models.PositiveIntegerField(null=True, blank=True)  # Changed to PositiveIntegerField
    location = models.CharField(max_length=120, blank=True)
    profile_picture = models.ImageField(upload_to='profile_pics/', null=True, blank=True)

    def __str__(self):
        return self.username


class UserProfile(models.Model):
    user = models.OneToOneField(User, on_delete=models.CASCADE, related_name="profile")
    bio = models.TextField(blank=True, null=True)  # Optional extra info
    job_type = models.CharField(max_length=120, blank=True, null=True)
    health_conditions = models.TextField(blank=True, null=True)
    

    def __str__(self):
        return f"{self.user.username} Profile"

    def completion_percentage(self):
        fields=[
            self.user.username,
            self.user.email,
            self.user.age,
            self.user.location,
            self.user.profile_picture,

        ]
        filled=sum(1 for f in fields if f not in [None, "",0])
        return int(filled/len(fields)*100)

@receiver(post_save, sender=User)
def create_user_profile(sender,instance,created,**kwargs):
    if created:
        UserProfile.objects.create(user=instance)


@receiver(post_save,sender=User)
def save_user_profile(sender,instance,**kwargs):
    instance.profile.save()
    

