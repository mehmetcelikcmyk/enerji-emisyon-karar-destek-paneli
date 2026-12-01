@echo off
chcp 65001 > nul
start "" /min "C:\Program Files\MATLAB\R2023b\bin\matlab.exe" -nosplash -nodesktop -sd "%~dp0" -r arka_planda_ac
