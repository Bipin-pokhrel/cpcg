@echo off
cd /d "%~dp0"
echo Starting local website server...
echo.
echo Public website: http://localhost:8000/
echo Admin panel:    http://localhost:8000/admin.html
echo.
echo Keep this window open while editing the website.
echo Press Ctrl+C to stop the server.
echo.
start "" http://localhost:8000/
start "" http://localhost:8000/admin.html
python -m http.server 8000
