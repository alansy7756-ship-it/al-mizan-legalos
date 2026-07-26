import os
import logging

from django.conf import settings

logger = logging.getLogger(__name__)

try:
    import pytesseract
    from PIL import Image
    PYTESSERACT_AVAILABLE = True
except ImportError:
    PYTESSERACT_AVAILABLE = False
    logger.warning('pytesseract or Pillow not installed — OCR unavailable')


def extract_text_from_image(image_path: str) -> dict:
    if not PYTESSERACT_AVAILABLE:
        return {
            'success': False,
            'error': 'مكتبة التعرف على النصوص (pytesseract) غير مثبتة على الخادم',
        }

    tesseract_cmd = getattr(settings, 'TESSERACT_CMD', None) or os.environ.get('TESSERACT_CMD')
    if tesseract_cmd:
        pytesseract.pytesseract.tesseract_cmd = tesseract_cmd

    try:
        if not os.path.exists(image_path):
            return {'success': False, 'error': 'ملف الصورة غير موجود'}

        image = Image.open(image_path)
        text = pytesseract.image_to_string(image, lang='ara+eng')

        if not text.strip():
            return {
                'success': True,
                'text': '',
                'warning': 'لم يتم التعرف على أي نصوص في الصورة',
            }

        return {
            'success': True,
            'text': text.strip(),
            'language': 'ara+eng',
        }

    except FileNotFoundError:
        return {
            'success': False,
            'error': 'برنامج Tesseract OCR غير مثبت على الخادم. يرجى تثبيته أو الاتصال بالدعم الفني.',
        }
    except Exception as e:
        logger.exception('OCR processing failed')
        return {'success': False, 'error': f'فشل التعرف على النص: {str(e)}'}
