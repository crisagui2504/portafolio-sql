@echo off
chcp 65001 >nul
title CLIENTE - Paso 8: Recuperacion: el nodo vuelve a unirse al cluster
echo ===== CLIENTE - PASO 8: Recuperacion: el nodo vuelve a unirse al cluster =====
echo.
echo $ bash pasos/nodos.sh 26257
ssh -i "%USERPROFILE%\.ssh\taller_cockroach" -o StrictHostKeyChecking=accept-new USUARIO@IP_DE_TU_VM "bash pasos/nodos.sh 26257"
echo.
