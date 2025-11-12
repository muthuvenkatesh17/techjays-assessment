from rest_framework import generics, permissions, status
from rest_framework.response import Response
from rest_framework.decorators import api_view, permission_classes
from django.shortcuts import get_object_or_404
from django_filters.rest_framework import DjangoFilterBackend
from rest_framework.filters import SearchFilter, OrderingFilter
from .models import Post, Category, Comment
from .serializers import (
    PostSerializer, 
    PostListSerializer, 
    CategorySerializer, 
    CommentSerializer
)
from .permissions import IsAuthorOrReadOnly


class CategoryListCreateView(generics.ListCreateAPIView):
    queryset = Category.objects.all()
    serializer_class = CategorySerializer
    permission_classes = [permissions.IsAuthenticatedOrReadOnly]


class CategoryDetailView(generics.RetrieveUpdateDestroyAPIView):
    queryset = Category.objects.all()
    serializer_class = CategorySerializer
    permission_classes = [permissions.IsAuthenticatedOrReadOnly]


class PostListCreateView(generics.ListCreateAPIView):
    serializer_class = PostListSerializer
    permission_classes = [permissions.IsAuthenticatedOrReadOnly]
    filter_backends = [DjangoFilterBackend, SearchFilter, OrderingFilter]
    filterset_fields = ['status', 'categories', 'author']
    search_fields = ['title', 'content', 'excerpt']
    ordering_fields = ['created_at', 'updated_at', 'published_at']
    ordering = ['-created_at']

    def get_queryset(self):
        queryset = Post.objects.select_related('author').prefetch_related('categories', 'comments')
        if self.request.user.is_authenticated:
            return queryset
        return queryset.filter(status='published')

    def get_serializer_class(self):
        if self.request.method == 'POST':
            return PostSerializer
        return PostListSerializer

    def perform_create(self, serializer):
        serializer.save(author=self.request.user)


class PostDetailView(generics.RetrieveUpdateDestroyAPIView):
    serializer_class = PostSerializer
    permission_classes = [IsAuthorOrReadOnly]

    def get_queryset(self):
        queryset = Post.objects.select_related('author').prefetch_related('categories', 'comments__author')
        if self.request.user.is_authenticated:
            return queryset
        return queryset.filter(status='published')


class PostCommentsView(generics.ListCreateAPIView):
    serializer_class = CommentSerializer
    permission_classes = [permissions.IsAuthenticatedOrReadOnly]

    def get_queryset(self):
        post_id = self.kwargs['post_id']
        return Comment.objects.filter(post_id=post_id, is_approved=True).select_related('author')

    def get_serializer_context(self):
        context = super().get_serializer_context()
        context['post_id'] = self.kwargs['post_id']
        return context

    def perform_create(self, serializer):
        post = get_object_or_404(Post, id=self.kwargs['post_id'])
        serializer.save(author=self.request.user, post=post)


class CommentDetailView(generics.RetrieveUpdateDestroyAPIView):
    serializer_class = CommentSerializer
    permission_classes = [IsAuthorOrReadOnly]

    def get_queryset(self):
        return Comment.objects.filter(post_id=self.kwargs['post_id']).select_related('author')


@api_view(['GET'])
@permission_classes([permissions.AllowAny])
def api_overview(request):
    """
    API Overview - Lists all available endpoints
    """
    api_urls = {
        'Authentication': {
            'Register': '/api/auth/register/',
            'Login': '/api/auth/login/',
            'Token Refresh': '/api/auth/token/refresh/',
            'User Profile': '/api/auth/profile/',
        },
        'Categories': {
            'List/Create': '/api/categories/',
            'Detail': '/api/categories/{id}/',
        },
        'Posts': {
            'List/Create': '/api/posts/',
            'Detail': '/api/posts/{id}/',
            'Comments': '/api/posts/{post_id}/comments/',
        },
        'Comments': {
            'Detail': '/api/posts/{post_id}/comments/{id}/',
        }
    }
    return Response(api_urls)