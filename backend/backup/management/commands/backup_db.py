from django.core.management.base import BaseCommand
from django.core.management import call_command
from django.conf import settings
from django.utils import timezone
from pathlib import Path
import shutil, os

class Command(BaseCommand):
    help = 'النسخ الاحتياطي لقاعدة البيانات والملفات'

    def add_arguments(self, parser):
        parser.add_argument('--output', type=str, help='مجلد الإخراج')

    def handle(self, *args, **options):
        backup_dir = Path(options.get('output') or settings.BASE_DIR / 'backups')
        backup_dir.mkdir(parents=True, exist_ok=True)
        timestamp = timezone.now().strftime('%Y%m%d_%H%M%S')

        # نسخ SQLite
        db_path = settings.BASE_DIR / 'db.sqlite3'
        if db_path.exists():
            dest = backup_dir / f'db_{timestamp}.sqlite3'
            shutil.copy2(db_path, dest)
            self.stdout.write(self.style.SUCCESS(f'قاعدة البيانات: {dest}'))

        # نسخ الملفات المرفوعة
        media_dir = settings.BASE_DIR / 'media'
        if media_dir.exists():
            dest = backup_dir / f'media_{timestamp}'
            shutil.copytree(media_dir, dest)
            self.stdout.write(self.style.SUCCESS(f'الملفات: {dest}'))

        # حذف القديم (أكثر من 30 يوماً)
        cutoff = timezone.now() - timezone.timedelta(days=30)
        for f in backup_dir.iterdir():
            if f.is_file() and f.stat().st_mtime < cutoff.timestamp():
                f.unlink()
                self.stdout.write(f'  حذف قديم: {f.name}')

        self.stdout.write(self.style.SUCCESS(f'تم النسخ الاحتياطي في: {backup_dir}'))
