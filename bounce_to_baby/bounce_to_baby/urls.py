
from django.contrib import admin
from django.urls import path,include
from django.conf import settings
from django.conf.urls.static import static

urlpatterns = [
    path('admin/', admin.site.urls),
    path('api/',include('core.urls')),
    path ("api/",include("pregnancy.urls")),
    path("api/",include("community.urls")),
    path("api/", include("health.urls")),
    path('api/notifications/',include('notifications.urls')),

]

if settings.DEBUG:
    urlpatterns+=static(settings.MEDIA_URL,document_root=settings.MEDIA_ROOT)