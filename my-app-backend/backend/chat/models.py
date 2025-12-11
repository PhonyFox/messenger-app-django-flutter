from django.db import models
from django.contrib.auth.models import User
import uuid

def generate_pair_code():
    return uuid.uuid4().hex[:8].upper()


class Profile(models.Model):
    user = models.OneToOneField(User, on_delete=models.CASCADE)
    uid = models.CharField(max_length=20, unique=True, default='TEMPUID')
    uuid = models.UUIDField(default=uuid.uuid4, editable=False, unique=True)
    display_name = models.CharField(max_length=100)
    avatar = models.ImageField(upload_to='avatars/', blank=True, null=True)
    pair_code = models.CharField(max_length=10, unique=True, default=generate_pair_code)
    paired_user = models.ForeignKey('self', on_delete=models.SET_NULL, null=True, blank=True, related_name='paired_with')

    def __str__(self):
        return self.display_name


class Message(models.Model):
    sender = models.ForeignKey(User, related_name='sent_messages', on_delete=models.CASCADE)
    receiver = models.ForeignKey(User, related_name='received_messages', on_delete=models.CASCADE)
    text = models.TextField()
    timestamp = models.DateTimeField(auto_now_add=True)

    def __str__(self):
        sender_profile = getattr(self.sender, 'profile', None)
        sender_display_name = sender_profile.display_name if sender_profile else self.sender.username
        return f"{sender_display_name}: {self.text[:20]}..."
