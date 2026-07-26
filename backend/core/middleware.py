from django.utils import translation


class ForceArabicMiddleware:
    def __init__(self, get_response):
        self.get_response = get_response

    def __call__(self, request):
        translation.activate('ar')
        request.LANGUAGE_CODE = 'ar'
        response = self.get_response(request)
        response.set_cookie('django_language', 'ar')
        return response
