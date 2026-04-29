@echo off
echo ========================================
echo  Flutter - Chrome (CORS disabled)
echo ========================================
echo.
cd /d "C:\Users\Shaxriyor\StudioProjects\wedding_hall_full\flutter_app"
echo Flutter ishga tushirilmoqda (CORS o'chirilgan)...
echo.
flutter run -d chrome --web-browser-flag="--disable-web-security"
pause
