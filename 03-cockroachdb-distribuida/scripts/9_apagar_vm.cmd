@echo off
chcp 65001 >nul
title Apagar maquina virtual de Azure
echo Desasignando vm-cockroach: deja de cobrar el computo (el disco y la IP se conservan)...
call "C:\Program Files\Microsoft SDKs\Azure\CLI2\wbin\az.cmd" vm deallocate -g rg-taller-cockroach -n vm-cockroach
echo Maquina apagada.
pause
