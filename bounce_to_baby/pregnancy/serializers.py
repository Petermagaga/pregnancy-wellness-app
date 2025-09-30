from rest_framework import serializers
from .models import Pregnancy, JournalEntry


class PregnancySerializer(serializers.ModelSerializer):
    class Meta:
        model = Pregnancy
        fields = [
            "id",
            "user",
            "start_date",
            "due_date",
            "weeks_pregnant",
            "trimester",
            "created_at",
        ]
        read_only_fields = ["user", "due_date", "weeks_pregnant", "trimester", "created_at"]

    def create(self, validated_data):
        user = self.context["request"].user
        validated_data["user"] = user
        return super().create(validated_data)

    def update(self, instance, validated_data):
        # Explicitly reset start_date if provided, model.save() will recalc the rest
        if "start_date" in validated_data:
            instance.start_date = validated_data["start_date"]
        instance.save()
        return instance


class JournalEntrySerializer(serializers.ModelSerializer):
    class Meta:
        model = JournalEntry
        fields = [
            "id",
            "user",
            "pregnancy",
            "entry_date",
            "mood",
            "symptoms",
            "notes",
            "created_at",
        ]
        read_only_fields = ["user", "pregnancy", "created_at", "entry_date"]

    def create(self, validated_data):
        user = self.context["request"].user
        validated_data["user"] = user
        # pregnancy will auto-fill in model.save() if not provided
        return super().create(validated_data)
