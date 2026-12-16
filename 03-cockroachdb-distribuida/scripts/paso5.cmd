@echo off
chcp 65001 >nul
title CLIENTE - Paso 5: Leer desde el nodo 1 la venta del nodo 3
echo ===== CLIENTE - PASO 5: Leer desde el nodo 1 la venta del nodo 3 =====
echo.
echo $ cockroach sql --insecure --format=table --echo-sql --host=localhost:26257 -f pasos/p5_leer_nodo1.sql
ssh -i "%USERPROFILE%\.ssh\taller_cockroach" -o StrictHostKeyChecking=accept-new USUARIO@IP_DE_TU_VM "cockroach sql --insecure --format=table --echo-sql --host=localhost:26257 -f pasos/p5_leer_nodo1.sql"
echo.
