@echo off
chcp 65001 >nul
title CLIENTE - Paso 6: Replicas: en que nodos esta cada dato
echo ===== CLIENTE - PASO 6: Replicas: en que nodos esta cada dato =====
echo.
echo $ cockroach sql --insecure --format=table --echo-sql --host=localhost:26257 -f pasos/p6_replicas.sql
ssh -i "%USERPROFILE%\.ssh\taller_cockroach" -o StrictHostKeyChecking=accept-new USUARIO@IP_DE_TU_VM "cockroach sql --insecure --format=table --echo-sql --host=localhost:26257 -f pasos/p6_replicas.sql"
echo.
