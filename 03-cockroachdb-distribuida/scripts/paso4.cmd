@echo off
chcp 65001 >nul
title CLIENTE - Paso 4: Registrar una venta desde el nodo 3
echo ===== CLIENTE - PASO 4: Registrar una venta desde el nodo 3 =====
echo.
echo $ cockroach sql --insecure --format=table --echo-sql --host=localhost:26259 -f pasos/p4_insertar_nodo3.sql
ssh -i "%USERPROFILE%\.ssh\taller_cockroach" -o StrictHostKeyChecking=accept-new USUARIO@IP_DE_TU_VM "cockroach sql --insecure --format=table --echo-sql --host=localhost:26259 -f pasos/p4_insertar_nodo3.sql"
echo.
