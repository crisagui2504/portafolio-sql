@echo off
chcp 65001 >nul
title CLIENTE - Paso 3: Conectar al nodo 2 y consultar (SELECT * FROM ...)
echo ===== CLIENTE - PASO 3: Conectar al nodo 2 y consultar (SELECT * FROM ...) =====
echo.
echo $ cockroach sql --insecure --format=table --echo-sql --host=localhost:26258 -f pasos/p3_consultar_nodo2.sql
ssh -i "%USERPROFILE%\.ssh\taller_cockroach" -o StrictHostKeyChecking=accept-new USUARIO@IP_DE_TU_VM "cockroach sql --insecure --format=table --echo-sql --host=localhost:26258 -f pasos/p3_consultar_nodo2.sql"
echo.
