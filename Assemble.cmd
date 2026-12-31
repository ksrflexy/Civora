@echo off
setlocal
cd /d "%~dp0"
copy /b parts\Civora-0.2-Windows-x64.zip.000+parts\Civora-0.2-Windows-x64.zip.001+parts\Civora-0.2-Windows-x64.zip.002+parts\Civora-0.2-Windows-x64.zip.003+parts\Civora-0.2-Windows-x64.zip.004+parts\Civora-0.2-Windows-x64.zip.005+parts\Civora-0.2-Windows-x64.zip.006+parts\Civora-0.2-Windows-x64.zip.007+parts\Civora-0.2-Windows-x64.zip.008 "Civora-0.2-Windows-x64.zip.tmp" /y >nul || goto fail
certutil -hashfile "Civora-0.2-Windows-x64.zip.tmp" SHA256 | findstr /i "83804b7eb8eea844a27aa531afc93c4216892ac796af5ec1d059b2694af8ce70" >nul || goto fail
if exist "Civora-0.2-Windows-x64.zip" (del "Civora-0.2-Windows-x64.zip.tmp") else (ren "Civora-0.2-Windows-x64.zip.tmp" "Civora-0.2-Windows-x64.zip")
echo Verified parts for Civora-0.2-Windows-x64.zip
copy /b parts\Civora-40s-EN.mp4.000+parts\Civora-40s-EN.mp4.001+parts\Civora-40s-EN.mp4.002+parts\Civora-40s-EN.mp4.003+parts\Civora-40s-EN.mp4.004+parts\Civora-40s-EN.mp4.005+parts\Civora-40s-EN.mp4.006+parts\Civora-40s-EN.mp4.007+parts\Civora-40s-EN.mp4.008+parts\Civora-40s-EN.mp4.009+parts\Civora-40s-EN.mp4.010+parts\Civora-40s-EN.mp4.011+parts\Civora-40s-EN.mp4.012+parts\Civora-40s-EN.mp4.013+parts\Civora-40s-EN.mp4.014 "Civora-40s-EN.mp4.tmp" /y >nul || goto fail
certutil -hashfile "Civora-40s-EN.mp4.tmp" SHA256 | findstr /i "19c0dec99cae2d778d0a9a90e619a8ecf7e726faf6fd968173f1ccfcca26bcf2" >nul || goto fail
if exist "Civora-40s-EN.mp4" (del "Civora-40s-EN.mp4.tmp") else (ren "Civora-40s-EN.mp4.tmp" "Civora-40s-EN.mp4")
echo Verified parts for Civora-40s-EN.mp4
copy /b parts\Civora-Story-TR.mp4.000+parts\Civora-Story-TR.mp4.001+parts\Civora-Story-TR.mp4.002+parts\Civora-Story-TR.mp4.003+parts\Civora-Story-TR.mp4.004+parts\Civora-Story-TR.mp4.005 "Civora-Story-TR.mp4.tmp" /y >nul || goto fail
certutil -hashfile "Civora-Story-TR.mp4.tmp" SHA256 | findstr /i "941c824d725aacf62c1064445db7957fceb31a9d4bf0e699c7980661177ac53e" >nul || goto fail
if exist "Civora-Story-TR.mp4" (del "Civora-Story-TR.mp4.tmp") else (ren "Civora-Story-TR.mp4.tmp" "Civora-Story-TR.mp4")
echo Verified parts for Civora-Story-TR.mp4
echo Complete. Existing files were left untouched.
pause
exit /b 0
:fail
echo Error. Check that you extracted all parts.
pause
exit /b 1
