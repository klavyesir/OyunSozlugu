@echo off
setlocal
set "AppDir=%~dp0"
if not exist "%AppDir%OyunSozlugu.ps1" goto extract
if not exist "%AppDir%Arayuz.ps1" goto extract
if not exist "%AppDir%OyunArastirma.ps1" goto extract
if not exist "%AppDir%Baslangic.ps1" goto extract
if not exist "%AppDir%KisiselTerimler.ps1" goto extract
if not exist "%AppDir%Windows.cs" goto extract
pushd "%AppDir%" || goto extract
"%SystemRoot%\System32\WindowsPowerShell\v1.0\powershell.exe" -NoProfile -ExecutionPolicy Bypass -STA -File "%AppDir%OyunSozlugu.ps1" %*
set "Result=%errorlevel%"
popd
if not "%Result%"=="0" (
  echo.
  echo Oyun Sozlugu acilamadi. Hata ayrintisi yukarida.
  if "%~1"=="" pause
)
exit /b %Result%

:extract
echo Baslat.cmd ayni klasordeki diger uygulama dosyalarini bulamadi.
echo ZIP dosyasina sag tiklayip Tumunu Ayikla secenegini kullan.
echo Ayiklanan klasorden Baslat.cmd dosyasini cift tikla. Yonetici izni gerekmez.
if "%~1"=="" pause
exit /b 2
