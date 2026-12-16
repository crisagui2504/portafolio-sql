@echo off
chcp 65001 >nul
title CLIENTE - Paso 2: Conectar al nodo 1 y crear la base de datos con datos
echo ===== CLIENTE - PASO 2: Conectar al nodo 1 y crear la base de datos con datos =====
echo.
echo $ cockroach sql --insecure --host=localhost:26257 --format=table -f tienda_distribuida.sql
ssh -i "%USERPROFILE%\.ssh\taller_cockroach" -o StrictHostKeyChecking=accept-new USUARIO@IP_DE_TU_VM "cockroach sql --insecure --host=localhost:26257 --format=table -f tienda_distribuida.sql"
echo.
echo $ cockroach sql --insecure --format=table --echo-sql --host=localhost:26257 -f pasos/p2_verificar_nodo1.sql
ssh -i "%USERPROFILE%\.ssh\taller_cockroach" -o StrictHostKeyChecking=accept-new USUARIO@IP_DE_TU_VM "cockroach sql --insecure --format=table --echo-sql --host=localhost:26257 -f pasos/p2_verificar_nodo1.sql"
echo.
