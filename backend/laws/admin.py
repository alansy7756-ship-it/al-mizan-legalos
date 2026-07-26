from django.contrib import admin
from .models import Law, Article

@admin.register(Law)
class LawAdmin(admin.ModelAdmin):
    list_display = ['title', 'law_number', 'year', 'category', 'is_active']
    list_filter = ['category', 'year', 'is_active']
    search_fields = ['title', 'law_number']

@admin.register(Article)
class ArticleAdmin(admin.ModelAdmin):
    list_display = ['number', 'law', 'title', 'chapter', 'is_active']
    list_filter = ['law', 'chapter', 'is_active']
    search_fields = ['number', 'title', 'content']
