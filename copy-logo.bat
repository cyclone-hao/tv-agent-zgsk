@echo off
chcp 65001 >nul
powershell -Command "Copy-Item 'F:\广电 logo.png' -Destination 'F:\1MyDify\tv-agent-web\public\china-broadnet-logo.png' -Force" && echo ✓ Logo 复制成功！
pause
