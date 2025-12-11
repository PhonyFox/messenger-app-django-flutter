from django.urls import re_path
from . import consumers  # import consumers باید relative باشه

# فقط URL patterns برای وب‌سوکت
websocket_urlpatterns = [
    re_path(r'ws/chat/(?P<partner_uid>[^/]+)/$', consumers.ChatConsumer.as_asgi()),
]
