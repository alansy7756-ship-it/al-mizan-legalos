import os
import json
import requests
from django.conf import settings
from rest_framework import permissions, status
from rest_framework.response import Response
from rest_framework.decorators import api_view, permission_classes

SYSTEM_PROMPT = '''
أنت مساعد قانوني متخصص في النظام القانوني اليمني.
أجب على الأسئلة القانونية بناءً على القوانين اليمنية.
إذا كان السؤال خارج نطاق القانون اليمني، أخبر المستخدم بلطف.
قدم إجابات دقيقة ومختصرة باللغة العربية.
When the user asks in English, answer in English.
'''

OPENAI_API_URL = 'https://api.openai.com/v1/chat/completions'


@api_view(['POST'])
@permission_classes([permissions.IsAuthenticated])
def chat(request):
    api_key = getattr(settings, 'OPENAI_API_KEY', '')
    if not api_key or api_key.startswith('sk-proj-your'):
        return Response(
            {'detail': 'خدمة المساعد الذكي غير مفعّلة حالياً. يرجى مراسلة مزود الخدمة لتفعيل المفتاح.'},
            status=status.HTTP_503_SERVICE_UNAVAILABLE,
        )

    message = request.data.get('message', '')
    if not message:
        return Response({'detail': 'Message is required'}, status=status.HTTP_400_BAD_REQUEST)

    model = request.data.get('model', 'gpt-3.5-turbo')

    try:
        response = requests.post(
            OPENAI_API_URL,
            headers={
                'Authorization': f'Bearer {api_key}',
                'Content-Type': 'application/json',
            },
            json={
                'model': model,
                'messages': [
                    {'role': 'system', 'content': SYSTEM_PROMPT},
                    {'role': 'user', 'content': message},
                ],
                'temperature': 0.7,
                'max_tokens': 1024,
            },
            timeout=30,
        )

        if response.status_code == 200:
            data = response.json()
            choices = data.get('choices', [])
            if choices:
                content = choices[0].get('message', {}).get('content', '')
                return Response({'content': content})
            return Response({'content': 'No response from AI'})

        if response.status_code == 401:
            return Response(
                {'detail': 'OpenAI API key is invalid'},
                status=status.HTTP_502_BAD_GATEWAY,
            )
        if response.status_code == 429:
            return Response(
                {'detail': 'OpenAI rate limit exceeded. Please try again later.'},
                status=status.HTTP_429_TOO_MANY_REQUESTS,
            )

        return Response(
            {'detail': f'OpenAI error: {response.status_code}'},
            status=status.HTTP_502_BAD_GATEWAY,
        )

    except requests.exceptions.Timeout:
        return Response(
            {'detail': 'OpenAI request timed out'},
            status=status.HTTP_504_GATEWAY_TIMEOUT,
        )
    except requests.exceptions.ConnectionError:
        return Response(
            {'detail': 'Failed to connect to OpenAI'},
            status=status.HTTP_502_BAD_GATEWAY,
        )
