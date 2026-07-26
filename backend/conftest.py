import pytest
from rest_framework.test import APIClient
from django.contrib.auth import get_user_model
from firms.models import Firm

User = get_user_model()


@pytest.fixture
def api_client():
    return APIClient()


@pytest.fixture
def test_firm():
    return Firm.objects.create(
        name="مكتب تجريبي",
        subscription="premium",
        is_active=True,
        max_users=10,
    )


@pytest.fixture
def test_user(test_firm):
    user = User.objects.create_user(
        username="testuser",
        email="test@example.com",
        password="testpass123",
        role="engineer",
        first_name="اختبار",
        last_name="مستخدم",
    )
    user.firm = test_firm
    user.save(update_fields=["firm"])
    return user


@pytest.fixture
def auth_client(api_client, test_user):
    api_client.force_authenticate(user=test_user)
    return api_client
