from django.urls import path
from .views import TestView, pair_users, UploadAvatar
from .views import get_messages

urlpatterns = [
    path('test/', TestView.as_view(), name='api-test'),
    path('pair/', pair_users, name='pair-users'),
    path('upload-avatar/', UploadAvatar.as_view(), name='upload_avatar'),
    path('get-messages/<str:partner_uid>/', get_messages, name='get-messages'),
]
