from django.contrib.auth.models import User
from rest_framework.decorators import api_view, parser_classes
from rest_framework.parsers import MultiPartParser, FormParser
from rest_framework.views import APIView
from rest_framework.response import Response
from rest_framework import status, parsers
from .models import Profile, Message
from . import firebase_config
from firebase_admin import auth
import random
import string

# ======= Helpers =======
def generate_unique_code(length=6):
    return ''.join(random.choices(string.ascii_uppercase + string.digits, k=length))

def get_or_create_profile(decoded_token):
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
        defaults={
            'user': user,
            'display_name': user.username
        }
    )
    if not profile.pair_code:
        code = generate_unique_code()
        while Profile.objects.filter(pair_code=code).exists():
            code = generate_unique_code()
        profile.pair_code = code
        profile.save()
    return profile

# ======= Test Endpoint =======
class TestView(APIView):
    permission_classes = []

    def get(self, request):
        return Response({"ok": "pong"}, status=status.HTTP_200_OK)

# ======= Pair Users =======
@api_view(['POST'])
def pair_users(request):
    token = request.headers.get('Authorization', '').split('Bearer ')[-1]
    decoded = auth.verify_id_token(token)
    uid = decoded['uid']

    user, _ = User.objects.get_or_create(
        username=uid,
        defaults={
            'email': decoded.get('email', ''),
            'first_name': decoded.get('name', '')
        }
    )

    profile, _ = Profile.objects.get_or_create(
        uid=uid,
        defaults={
            'user': user,
            'display_name': user.username
        }
    )

    if not profile.pair_code:
        code = generate_unique_code()
        while Profile.objects.filter(pair_code=code).exists():
            code = generate_unique_code()
        profile.pair_code = code
        profile.save()

    partner_code = request.data.get('partner_code')
    if partner_code:
        try:
            partner = Profile.objects.get(pair_code=partner_code)
            if not partner.paired_user and not profile.paired_user:
                profile.paired_user = partner
                partner.paired_user = profile
                profile.save()
                partner.save()
        except Profile.DoesNotExist:
            return Response({'status': 'partner not found'}, status=status.HTTP_404_NOT_FOUND)

    partner = profile.paired_user
    if partner:
        avatar_url = partner.avatar.url if partner.avatar else None
        return Response({
            'status': 'paired',
            'partner_uid': partner.uid,
            'partner_email': partner.user.email,
            'partner_display_name': partner.display_name,
            'partner_avatar': avatar_url,
            'pair_code': profile.pair_code
        })
    else:
        return Response({'status': 'waiting', 'pair_code': profile.pair_code})


# ======= Upload Avatar =======
class UploadAvatar(APIView):
    parser_classes = [parsers.MultiPartParser]
    permission_classes = []

    def post(self, request):
        token = request.headers.get('Authorization', '').split('Bearer ')[-1]
        decoded = auth.verify_id_token(token)
        profile = get_or_create_profile(decoded)

        avatar_file = request.FILES.get('avatar')
        if not avatar_file:
            return Response({'error': 'No file uploaded'}, status=status.HTTP_400_BAD_REQUEST)

        profile.avatar = avatar_file
        profile.save()
        return Response({'status': 'success', 'avatar_url': profile.avatar.url})

# ======= Get Messages (History) =======
from rest_framework.decorators import api_view
from rest_framework.response import Response
from rest_framework import status
from firebase_admin import auth
from .models import Profile, Message
from django.contrib.auth.models import User

@api_view(['GET'])
def get_messages(request, partner_uid):
    token = request.headers.get('Authorization', '').split('Bearer ')[-1]
    try:
        decoded = auth.verify_id_token(token)
        my_uid = decoded['uid']
    except Exception as e:
        return Response({"error": f"Invalid token: {e}"}, status=status.HTTP_401_UNAUTHORIZED)

    try:
        my_profile = Profile.objects.get(uid=my_uid)
    except Profile.DoesNotExist:
        return Response({"error": "Current user profile not found"}, status=404)

    try:
        partner_profile = Profile.objects.get(uid=partner_uid)
    except Profile.DoesNotExist:
        return Response({"error": "Partner not found"}, status=404)

    messages = Message.objects.filter(
        sender__in=[my_profile.user, partner_profile.user],
        receiver__in=[my_profile.user, partner_profile.user]
    ).order_by('timestamp')

    messages_list = [{
        'sender': m.sender.username,
        'receiver': m.receiver.username,
        'text': m.text,
        'timestamp': m.timestamp
    } for m in messages]

    return Response(messages_list)
