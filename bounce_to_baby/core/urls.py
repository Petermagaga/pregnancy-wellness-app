from django.urls import path
from rest_framework_simplejwt.views import TokenObtainPairView, TokenRefreshView
from .views import RegisterView, UserView,ProfileView,ChangePasswordView,ProfileCompletionView,ProfilePictureUploadView

urlpatterns = [
    path('register/', RegisterView.as_view(), name='register'),
    path('token/', TokenObtainPairView.as_view(), name='token_obtain_pair'),
    path('token/refresh/', TokenRefreshView.as_view(), name='token_refresh'),
    path('user/', UserView.as_view(), name='user'),
    path("profile/",ProfileView.as_view(),name="profile"),

    path("profile/change-password/", ChangePasswordView.as_view(), name="change_password"),
    path("profile/completion/", ProfileCompletionView.as_view(), name="profile_completion"),
    path("profile/upload-picture/", ProfilePictureUploadView.as_view(), name="upload_picture"),

]
