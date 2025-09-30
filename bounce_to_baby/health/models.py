from django.db import models
from django.conf import settings

class Appointment(models.Model):
    STATUS_CHOICES = [
        ("scheduled", "Scheduled"),
        ("completed", "Completed"),
        ("cancelled", "Cancelled"),
    ]

    user = models.ForeignKey(settings.AUTH_USER_MODEL, on_delete=models.CASCADE, related_name="appointments")
    title = models.CharField(max_length=255)
    description = models.TextField(blank=True, null=True)
    date = models.DateTimeField()
    status = models.CharField(max_length=20, choices=STATUS_CHOICES, default="scheduled")
    doctor = models.CharField(max_length=255, blank=True, null=True)  # optional field

    created_at = models.DateTimeField(auto_now_add=True)
    updated_at = models.DateTimeField(auto_now=True)

    def __str__(self):
        return f"{self.title} - {self.user.username} ({self.date})"

class FAQ(models.Model):
    question=models.CharField(max_length=255)
    answer=models.TextField()
    created_at=models.DateTimeField(auto_now_add=True)

    def __str__(self):
        return self.question
    
class NutritionAdvice(models.Model):
    trimester=models.IntegerField(choices=[(1,"First"),(2,"Second"),(3,"Third")],
                                  unique=True)
    advice=models.TextField()
    
    def __str__(self):
        return f"Trimester {self.trimester}"
    
class HealthChat(models.Model):
    user= models.ForeignKey(settings.AUTH_USER_MODEL,on_delete=models.CASCADE,related_name="health_chats")
    message=models.TextField()
    response=models.TextField(blank=True,null=True)
    timestamp=models.DateTimeField(auto_now_add=True)

    def __str__(self):
        return f"{self.user.username}: {self.message[:30]}...."