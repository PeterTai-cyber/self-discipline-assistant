@echo off
cd /d C:\Users\user\Desktop\projects\new_my_flutter_app

echo === Step 1: Start Flutter Clean ===
pause
flutter clean
echo === Flutter Clean Done ===
pause

echo === Step 2: Run Flutter Pub Get ===
pause
flutter pub get
echo === Flutter Pub Get Done ===
pause

echo === Step 3: Run App on Device ===
pause
flutter run
echo === Flutter Run Finished ===
pause