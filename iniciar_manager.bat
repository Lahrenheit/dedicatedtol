@echo off
cd /d "%~dp0"
where pythonw >nul 2>nul && (start "" pythonw tol_server_manager.py) || (python tol_server_manager.py)
