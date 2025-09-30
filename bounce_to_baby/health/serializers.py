from rest_framework import serializers
from .models import Appointment,FAQ,NutritionAdvice,HealthChat

class AppointmentSerializer(serializers.ModelSerializer):
    class Meta:
        model = Appointment
        fields = ["id", "title", "description", "date", "status", "doctor", "created_at", "updated_at"]
        read_only_fields = ["id", "created_at", "updated_at"]

class FAQSerializer(serializers.ModelSerializer):
    class Meta:
        model=FAQ
        fields=["id","question","answer","created_at"]

class NutritionAdviceSerializer(serializers.ModelSerializer):
    class Meta:
        model=NutritionAdvice
        fields=["trimester","advice"]

class HealthChatSerializer(serializers.ModelSerializer):
    class Meta:
        model=HealthChat
        fields=["id","message","response","timestamp"]
        read_only_fields=["id","response","timestamp"]
