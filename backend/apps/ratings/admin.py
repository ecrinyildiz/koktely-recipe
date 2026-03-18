from django.contrib import admin
from apps.ratings.models import Rating


@admin.register(Rating)
class RatingAdmin(admin.ModelAdmin):
    list_display = ('id', 'recipe', 'user', 'score', 'created_at', 'updated_at')
    list_filter = ('score', 'created_at')
    search_fields = ('recipe__title', 'user__email')
    ordering = ('-created_at',)
