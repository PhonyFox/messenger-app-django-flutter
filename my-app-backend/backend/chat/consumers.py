import json
from channels.db import database_sync_to_async
from channels.generic.websocket import AsyncWebsocketConsumer
from firebase_admin import auth
from .models import Message, Profile
from django.contrib.auth.models import User

class ChatConsumer(AsyncWebsocketConsumer):
    def __init__(self, *args, **kwargs):
        super().__init__(*args, **kwargs)
        self.token = None
        self.sender_profile = None
        self.partner_profile = None
        self.partner_uid = None
        self.room_group_name = None

    async def connect(self):
        print("Connecting WebSocket...")
        print("Full scope:", self.scope)
        print("Query string:", self.scope['query_string'].decode())
        print("URL kwargs:", self.scope['url_route']['kwargs'])

        self.token = self.scope['query_string'].decode().split('token=')[-1]
        try:
            decoded = auth.verify_id_token(self.token)
            self.sender_profile = await self.get_or_create_profile(decoded)
            print("Firebase token verified successfully:", decoded)
        except Exception as e:
            print("Firebase auth failed:", e)
            await self.close(code=4001)
            return

        self.partner_uid = self.scope['url_route']['kwargs']['partner_uid']
        try:
            self.partner_profile = await self.get_profile_by_uid(self.partner_uid)
            print("Partner profile found:", self.partner_profile)
        except Profile.DoesNotExist:
            print("Partner profile not found!")
            await self.close(code=4004)
            return

        uids = sorted([self.sender_profile.uid, self.partner_profile.uid])
        self.room_group_name = f"chat_{uids[0]}_{uids[1]}"

        await self.channel_layer.group_add(
            self.room_group_name,
            self.channel_name
        )

        await self.accept()

    async def disconnect(self, close_code):
        if self.room_group_name:
            await self.channel_layer.group_discard(
                self.room_group_name,
                self.channel_name
            )

    async def receive(self, text_data):
        data = json.loads(text_data)
        message_text = data.get('message')
        if not message_text:
            return

        sender_user = await self.get_user_from_profile(self.sender_profile)
        partner_user = await self.get_user_from_profile(self.partner_profile)
        await self.create_message(sender_user, partner_user, message_text)

        if self.room_group_name:
            await self.channel_layer.group_send(
                self.room_group_name,
                {
                    'type': 'chat_message',
                    'message': message_text,
                    'sender_uid': self.sender_profile.uid
                }
            )

    async def chat_message(self, event):
        await self.send(text_data=json.dumps({
            'message': event['message'],
            'sender_uid': event['sender_uid']
        }))

    @database_sync_to_async
    def get_or_create_profile(self, decoded_token):
        uid = decoded_token['uid']
        user, _ = User.objects.get_or_create(
            username=uid,
            defaults={
                'email': decoded_token.get('email', ''),
                'first_name': decoded_token.get('name', '')
            }
        )
        profile, _ = Profile.objects.get_or_create(
            uid=uid,
            defaults={'user': user, 'display_name': user.username}
        )
        return profile

    @database_sync_to_async
    def get_profile_by_uid(self, uid):
        return Profile.objects.get(uid=uid)

    @database_sync_to_async
    def get_user_from_profile(self, profile):
        return profile.user

    @database_sync_to_async
    def create_message(self, sender_user, receiver_user, text):
        return Message.objects.create(sender=sender_user, receiver=receiver_user, text=text)
