@echo off
chcp 65001 >nul
title Encender maquina virtual de Azure
echo Encendiendo vm-cockroach (tarda 1-2 minutos)...
call "C:\Program Files\Microsoft SDKs\Azure\CLI2\wbin\az.cmd" vm start -g rg-taller-cockroach -n vm-cockroach
echo.
echo Lista. Siguiente paso: 0_permitir_mi_ip.cmd si estas en otra red (escuela, celular).
pause
