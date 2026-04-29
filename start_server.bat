@echo off
echo ========================================
echo  Farg'ona Wedding Hall - Django Server
echo ========================================
echo.

cd /d "C:\Users\Shaxriyor\StudioProjects\wedding_hall_full\fargana_wedding_hall"

echo [1/4] Virtual environment yoqilmoqda...
call venv\Scripts\activate.bat

echo [2/4] Paketlar tekshirilmoqda...
pip install django-cors-headers --quiet
pip install djangorestframework --quiet
pip install djangorestframework-simplejwt --quiet

echo [3/4] Migrate qilinmoqda...
python manage.py migrate --run-syncdb

echo [4/4] Server ishga tushirilmoqda...
echo.
echo Server manzili: http://127.0.0.1:8000
echo Swagger UI:     http://127.0.0.1:8000/api/schema/swagger-ui/
echo.
echo Serverni to'xtatish uchun: Ctrl+C
echo ========================================
python manage.py runserver 127.0.0.1:8000
pause
