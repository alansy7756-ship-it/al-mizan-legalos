@echo off
cd /d "%~dp0"
echo بدء خادم الميزان القانوني...
echo.
echo API: http://localhost:8000/api/v1/
echo Admin: http://localhost:8000/admin/
echo.
python manage.py runserver 0.0.0.0:8000
pause
