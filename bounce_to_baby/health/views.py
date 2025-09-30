from django.shortcuts import render
from rest_framework import viewsets
from rest_framework.response import Response
from datetime import date
from difflib import get_close_matches
# Create your views here.
from rest_framework import generics, permissions,filters
from rest_framework.views import APIView
from .models import Appointment,FAQ,NutritionAdvice,HealthChat
from .serializers import AppointmentSerializer,FAQSerializer, NutritionAdviceSerializer,HealthChatSerializer
from pregnancy.models import Pregnancy

class AppointmentListCreateView(generics.ListCreateAPIView):
    serializer_class = AppointmentSerializer
    permission_classes = [permissions.IsAuthenticated]

    def get_queryset(self):
        return Appointment.objects.filter(user=self.request.user).order_by("date")

    def perform_create(self, serializer):
        serializer.save(user=self.request.user)


class AppointmentDetailView(generics.RetrieveUpdateDestroyAPIView):
    serializer_class = AppointmentSerializer
    permission_classes = [permissions.IsAuthenticated]

    def get_queryset(self):
        return Appointment.objects.filter(user=self.request.user)

class FAQListView(generics.ListAPIView):
    queryset=FAQ.objects.all().order_by("-created_at")
    serializer_class=FAQSerializer
    filter_backends=[filters.SearchFilter]
    search_fields=['question','answer']
    permission_classes=[permissions.IsAuthenticated]

class FAQViewSet(viewsets.ModelViewSet):
    queryset=FAQ.objects.all().order_by("-created_at")
    serializer_class=FAQSerializer


class NutritionAdviceView(APIView):
    permission_classes = [permissions.IsAuthenticated]

    def get(self, request):
        try:
            pregnancy = request.user.pregnancy
        except Pregnancy.DoesNotExist:
            return Response({"error": "Pregnancy not found"}, status=404)

        weeks = pregnancy.get_weeks_pregnant()
        trimester = pregnancy.get_trimester_number()

        if not trimester:
            return Response({
                "weeks": weeks,
                "trimester": "Completed / Overdue",
                "advice": "No advice available for overdue pregnancy."
            })

        try:
            advice = NutritionAdvice.objects.get(trimester=trimester)
            serializer = NutritionAdviceSerializer(advice)
            return Response({
                "weeks": weeks,
                "trimester": trimester,
                "advice": serializer.data["advice"]
            })
        except NutritionAdvice.DoesNotExist:
            return Response({
                "weeks": weeks,
                "trimester": trimester,
                "advice": "No advice found for this trimester."
            })


class HealthChatView(APIView):
    permission_classes = [permissions.IsAuthenticated]

    def get(self, request):
        chats = HealthChat.objects.filter(user=request.user).order_by("timestamp")
        serializer = HealthChatSerializer(chats, many=True)
        return Response(serializer.data)

    def post(self, request):
        serializer = HealthChatSerializer(data=request.data)
        if serializer.is_valid():
            chat = serializer.save(user=request.user)

            # Generate AI/FAQ response
            ai_response = self.generate_ai_response(chat.message)

            chat.response = ai_response
            chat.save()

            return Response(HealthChatSerializer(chat).data, status=201)
        return Response(serializer.errors, status=400)

    def generate_ai_response(self, message: str) -> str:
        text = message.lower()

        # 🔹 Step 1: Try FAQ matching
        faqs = FAQ.objects.all()
        questions = [faq.question.lower() for faq in faqs]

        match = get_close_matches(text, questions, n=1, cutoff=0.3)  # similarity check
        if match:
            faq = faqs.filter(question__iexact=match[0]).first()
            if faq:
                return faq.answer

        # 🔹 Step 2: Keyword-based fallback
        if "nutrition" in text:
            return (
                "During pregnancy, focus on proteins, vegetables, fruits, whole grains, and hydration. "
                "Avoid raw fish, unpasteurized dairy, and too much caffeine."
            )
        elif "exercise" in text:
            return (
                "Gentle walking, swimming, and prenatal yoga are usually safe. "
                "Avoid heavy lifting or risky sports. Always consult your doctor first."
            )
        elif "labour" in text or "labor" in text:
            return (
                "Labour signs include regular contractions, back pain, and water breaking. "
                "If you notice these, prepare to go to the hospital."
            )
        elif "medicine" in text or "drugs" in text:
            return "Always consult your doctor before taking any medicine during pregnancy."
        elif "sleep" in text:
            return "Try side sleeping, especially on your left side. Use pillows for comfort."
        elif "stress" in text or "anxiety" in text:
            return "Deep breathing, meditation, light walks, or talking to loved ones can help manage stress."

        # 🔹 Step 3: Final fallback
        return "I’m your health assistant 🤖. For personalized medical advice, consult your doctor."