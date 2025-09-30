from django.urls import path
from rest_framework.routers import DefaultRouter
from .views import AppointmentListCreateView,NutritionAdviceView, AppointmentDetailView,FAQListView,FAQViewSet,HealthChatView

router=DefaultRouter()
router.register(r'fags',FAQViewSet,basename='faq')

urlpatterns = [
    path("appointments/", AppointmentListCreateView.as_view(), name="appointments"),
    path("appointments/<int:pk>/", AppointmentDetailView.as_view(), name="appointment-detail"),
    path("faqs/",FAQListView.as_view(),name='faq-list'),
    path("nutrition/",NutritionAdviceView.as_view(),name="nutrition"),
    path("healthchat/",HealthChatView.as_view(),name="health-chat")
]
urlpatterns +=router.urls