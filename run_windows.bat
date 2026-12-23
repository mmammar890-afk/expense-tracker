@echo off
cd /d "%~dp0"
echo === Platform folders bana raha hoon ===
call flutter create .
echo === Packages download ===
call flutter pub get
echo === App chala raha hoon (Windows) ===
call flutter run -d windows
pause
