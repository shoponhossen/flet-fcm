# Django Backend Integration Guide for `flet-fcm`

To send notifications from your Django backend to your Flet application (whether the app is open in the foreground, running in the background, or terminated/closed), you can use Python's `firebase-admin` SDK or direct HTTP v1 requests to FCM.

## 1. Install Firebase Admin in Django

In your Django project environment:
```bash
pip install firebase-admin
```

## 2. Initialize Firebase in Django (e.g. in `settings.py` or apps startup)

```python
import firebase_admin
from firebase_admin import credentials, messaging

cred = credentials.path("path/to/your/firebase-service-account-key.json")
firebase_admin.initialize_app(cred)
```

## 3. Send Notification Function in Django

To ensure notifications wake up the device and show even when the app is in the background or terminated, construct a message containing both `notification` and `data` payloads with high priority:

```python
def send_fcm_notification(device_fcm_token: str, title: str, body: str, data_payload: dict = None):
    # Ensure data values are strings
    str_data = {str(k): str(v) for k, v in (data_payload or {}).items()}
    
    message = messaging.Message(
        notification=messaging.Notification(
            title=title,
            body=body,
        ),
        data=str_data,
        token=device_fcm_token,
        android=messaging.AndroidConfig(
            priority='high',
            notification=messaging.AndroidNotification(
                channel_id='high_importance_channel',
                sound='default',
                default_sound=True,
                default_vibrate_timings=True,
            ),
        ),
    )

    try:
        response = messaging.send(message)
        print('Successfully sent message:', response)
        return True
    except Exception as e:
        print('Error sending message:', e)
        return False
```

## 4. Django REST Framework (DRF) Endpoint to Save Device Tokens

When your Flet app starts up, it captures the FCM Token and sends it to your Django backend so you know which token belongs to which user.

**`models.py`:**
```python
from django.db import models
from django.contrib.auth.models import User

class DeviceToken(models.Model):
    user = models.ForeignKey(User, on_delete=models.CASCADE, null=True, blank=True)
    token = models.CharField(max_length=255, unique=True)
    created_at = models.DateTimeField(auto_now_add=True)
```

**`serializers.py`:**
```python
from rest_framework import serializers
from .models import DeviceToken

class DeviceTokenSerializer(serializers.ModelSerializer):
    class Metadata:
        model = DeviceToken
        fields = ['token']
```

**`views.py`:**
```python
from rest_framework.views import APIView
from rest_framework.response import Response
from rest_framework import status
from .models import DeviceToken

class RegisterDeviceTokenView(APIView):
    def post(self, request):
        token = request.data.get('token')
        if not token:
            return Response({'error': 'Token is required'}, status=status.HTTP_400_BAD_REQUEST)
        
        DeviceToken.objects.update_or_create(
            token=token,
            defaults={'user': request.user if request.user.is_authenticated else None}
        )
        return Response({'status': 'success'}, status=status.HTTP_200_OK)
```
