from django.urls import path
from .views import (
    PostListCreateView,
    PostDetailView,
    CategoryListCreateView,
    CategoryDetailView,
    PostCommentsView,
    CommentDetailView,
    api_overview
)

urlpatterns = [
    path('', api_overview, name='api-overview'),
    path('categories/', CategoryListCreateView.as_view(), name='category-list'),
    path('categories/<int:pk>/', CategoryDetailView.as_view(), name='category-detail'),
    path('posts/', PostListCreateView.as_view(), name='post-list'),
    path('posts/<int:pk>/', PostDetailView.as_view(), name='post-detail'),
    path('posts/<int:post_id>/comments/', PostCommentsView.as_view(), name='post-comments'),
    path('posts/<int:post_id>/comments/<int:pk>/', CommentDetailView.as_view(), name='comment-detail'),
]