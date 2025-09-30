from django.db import models
from django.conf import settings
from datetime import timedelta

from django.conf import settings
from django.db import models
from datetime import timedelta, date

from datetime import date

class Pregnancy(models.Model):
    user = models.OneToOneField(
        settings.AUTH_USER_MODEL,
        on_delete=models.CASCADE,
        related_name="pregnancy"
    )
    start_date = models.DateField(null=True, blank=True)
    weeks_pregnant = models.IntegerField(null=True, blank=True)
    due_date = models.DateField(null=True, blank=True)
    trimester = models.CharField(max_length=50, null=True, blank=True)
    created_at = models.DateTimeField(auto_now_add=True)

    def save(self, *args, **kwargs):
        if self.start_date:
            self.due_date = self.start_date + timedelta(weeks=40)

            delta = date.today() - self.start_date
            self.weeks_pregnant = max(0, delta.days // 7)

            if self.weeks_pregnant < 13:
                self.trimester = "First Trimester"
            elif 13 <= self.weeks_pregnant < 27:
                self.trimester = "Second Trimester"
            elif 27 <= self.weeks_pregnant < 42:
                self.trimester = "Third Trimester"
            else:
                self.trimester = "Completed / Overdue"

        super().save(*args, **kwargs)

    # 🔹 Helper methods
    def get_weeks_pregnant(self):
        if not self.start_date:
            return None
        return (date.today() - self.start_date).days // 7

    def get_trimester_number(self):
        weeks = self.get_weeks_pregnant()
        if weeks is None:
            return None
        if weeks < 13:
            return 1
        elif weeks < 27:
            return 2
        elif weeks < 42:
            return 3
        return None  # overdue / completed

    def __str__(self):
        return f"Pregnancy of {self.user.username}"


    class Meta:
        verbose_name = "Pregnancy"
        verbose_name_plural = "Pregnancies"


class JournalEntry(models.Model):
    MOOD_CHOICES = [
        ("happy", "Happy 😊"),
        ("tired", "Tired 😴"),
        ("anxious", "Anxious 😟"),
        ("excited", "Excited 🎉"),
        ("neutral", "Neutral 😐"),
    ]

    user = models.ForeignKey(
        settings.AUTH_USER_MODEL,
        on_delete=models.CASCADE,
        related_name="journal_entries"
    )
    pregnancy = models.ForeignKey(
        "Pregnancy",
        on_delete=models.CASCADE,
        related_name="entries",
        null=True, blank=True  # auto-filled in save()
    )
    entry_date = models.DateField(default=date.today)
    mood = models.CharField(
        max_length=50,
        choices=MOOD_CHOICES,
        blank=True
    )
    symptoms = models.TextField(blank=True)
    notes = models.TextField(blank=True)
    created_at = models.DateTimeField(auto_now_add=True)

    class Meta:
        ordering = ["-entry_date", "-created_at"]
        verbose_name = "Journal Entry"
        verbose_name_plural = "Journal Entries"

    def save(self, *args, **kwargs):
        # Auto-assign pregnancy if not set but user has one
        if not self.pregnancy and hasattr(self.user, "pregnancy"):
            self.pregnancy = self.user.pregnancy
        super().save(*args, **kwargs)

    def __str__(self):
        pregnancy_info = f" ({self.pregnancy.trimester})" if self.pregnancy else ""
        return f"Journal Entry - {self.user.username} on {self.entry_date}{pregnancy_info}"
