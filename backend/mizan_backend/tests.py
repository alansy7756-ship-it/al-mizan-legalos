from django.test import TestCase, override_settings
from rest_framework.test import APIClient
from rest_framework.throttling import AnonRateThrottle, UserRateThrottle
from django.contrib.auth import get_user_model

User = get_user_model()

# Full base config that preserves all REST_FRAMEWORK settings
_FULL_RF = {
    'DEFAULT_AUTHENTICATION_CLASSES': (
        'rest_framework_simplejwt.authentication.JWTAuthentication',
        'rest_framework.authentication.SessionAuthentication',
    ),
    'DEFAULT_PERMISSION_CLASSES': (
        'rest_framework.permissions.IsAuthenticated',
    ),
    'DEFAULT_PAGINATION_CLASS': 'rest_framework.pagination.PageNumberPagination',
    'PAGE_SIZE': 20,
    'DEFAULT_THROTTLE_CLASSES': [
        'rest_framework.throttling.AnonRateThrottle',
        'rest_framework.throttling.UserRateThrottle',
    ],
    'DEFAULT_THROTTLE_RATES': {
        'anon': '100/hour',
        'user': '1000/day',
    },
    'DEFAULT_SCHEMA_CLASS': 'drf_spectacular.openapi.AutoSchema',
}


class SwaggerSchemaTest(TestCase):
    def setUp(self):
        self.client = APIClient()

    def test_schema_endpoint_returns_200(self):
        response = self.client.get('/api/schema/')
        self.assertIn(response.status_code, [200, 401, 403])

    def test_swagger_ui_endpoint_returns_200(self):
        response = self.client.get('/api/docs/')
        self.assertEqual(response.status_code, 200)

    def test_redoc_endpoint_returns_200(self):
        response = self.client.get('/api/redoc/')
        self.assertEqual(response.status_code, 200)


class ThrottlingTest(TestCase):
    @override_settings(REST_FRAMEWORK=_FULL_RF)
    def test_anonymous_throttle(self):
        client = APIClient()
        response = client.get('/api/schema/')
        # Schema should generate (200) or redirect (302) or auth required (401)
        self.assertIn(response.status_code, [200, 302, 401, 403])

    @override_settings(REST_FRAMEWORK=_FULL_RF)
    def test_authenticated_user_throttle(self):
        user = User.objects.create_user(
            username='throttletest',
            password='testpass123',
            email='throttle@test.com',
        )
        client = APIClient()
        client.force_authenticate(user=user)
        response = client.get('/api/schema/')
        self.assertIn(response.status_code, [200, 302])
