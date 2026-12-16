@echo off
chcp 65001 >nul
title CLIENTE - Paso 1: Arrancar el cluster (init) y ver sus nodos
echo ===== CLIENTE - PASO 1: Arrancar el cluster (init) y ver sus nodos =====
echo.
echo $ cockroach init --insecure --host=localhost:26257
ssh -i "%USERPROFILE%\.ssh\taller_cockroach" -o StrictHostKeyChecking=accept-new USUARIO@IP_DE_TU_VM "cockroach init --insecure --host=localhost:26257"
echo.
echo $ bash pasos/nodos.sh 26257
ssh -i "%USERPROFILE%\.ssh\taller_cockroach" -o StrictHostKeyChecking=accept-new USUARIO@IP_DE_TU_VM "bash pasos/nodos.sh 26257"
echo.
