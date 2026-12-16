@echo off
chcp 65001 >nul
title Permitir SSH desde mi IP actual
for /f %%i in ('powershell -NoProfile -Command "(Invoke-RestMethod https://api.ipify.org)"') do set MIIP=%%i
echo Tu IP publica actual es %MIIP%
call "C:\Program Files\Microsoft SDKs\Azure\CLI2\wbin\az.cmd" network nsg rule update -g rg-taller-cockroach --nsg-name vm-cockroachNSG -n default-allow-ssh --source-address-prefixes %MIIP%/32 --query sourceAddressPrefix -o tsv
echo Listo: la maquina acepta SSH desde %MIIP%
pause
