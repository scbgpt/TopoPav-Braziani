@echo off
setlocal
where flutter >nul 2>nul
if errorlevel 1 (
  echo Flutter nao encontrado no PATH.
  echo Instale o Flutter e Android Studio antes de continuar.
  exit /b 1
)
if not exist android (
  echo Criando arquivos de plataforma Android...
  call flutter create --platforms=android . || exit /b 1
)
call flutter pub get || exit /b 1
call flutter test || exit /b 1
call flutter build apk --release || exit /b 1
echo.
echo APK gerado em build\app\outputs\flutter-apk\app-release.apk
endlocal
