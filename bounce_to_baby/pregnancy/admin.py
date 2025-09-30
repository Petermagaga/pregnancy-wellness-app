from django.contrib import admin

# Register your models here.
from django.contrib import admin
from .models import Pregnancy

@admin.register(Pregnancy)
class PregnancyAdmin(admin.ModelAdmin):
    list_display = ('id', 'user', 'start_date', 'due_date', 'trimester')
    search_fields = ('user__username',)
