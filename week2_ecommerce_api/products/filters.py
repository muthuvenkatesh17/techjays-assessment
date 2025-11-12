import django_filters
from django_filters import rest_framework as filters
from .models import Product, Category, Brand


class ProductFilter(filters.FilterSet):
    name = filters.CharFilter(lookup_expr='icontains')
    category = filters.ModelChoiceFilter(queryset=Category.objects.all())
    brand = filters.ModelChoiceFilter(queryset=Brand.objects.all())
    min_price = filters.NumberFilter(field_name='price', lookup_expr='gte')
    max_price = filters.NumberFilter(field_name='price', lookup_expr='lte')
    min_rating = filters.NumberFilter(method='filter_by_rating')
    in_stock = filters.BooleanFilter(method='filter_in_stock')
    is_featured = filters.BooleanFilter()
    status = filters.CharFilter()
    
    class Meta:
        model = Product
        fields = ['category', 'brand', 'status', 'is_featured']

    def filter_by_rating(self, queryset, name, value):
        # This would require a more complex query with aggregation
        # For now, we'll filter by products that have reviews with average rating >= value
        from django.db.models import Avg
        from reviews.models import Review
        
        products_with_rating = Review.objects.filter(
            is_approved=True
        ).values('product').annotate(
            avg_rating=Avg('rating')
        ).filter(avg_rating__gte=value).values_list('product', flat=True)
        
        return queryset.filter(id__in=products_with_rating)

    def filter_in_stock(self, queryset, name, value):
        if value:
            return queryset.filter(stock_quantity__gt=0)
        return queryset.filter(stock_quantity=0)


class CategoryFilter(filters.FilterSet):
    name = filters.CharFilter(lookup_expr='icontains')
    parent = filters.ModelChoiceFilter(queryset=Category.objects.all())
    is_active = filters.BooleanFilter()

    class Meta:
        model = Category
        fields = ['parent', 'is_active']