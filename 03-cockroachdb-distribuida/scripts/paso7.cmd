@echo off
chcp 65001 >nul
title CLIENTE - Paso 7: Tolerancia a fallas: apagar el nodo 3 y seguir consultando
echo ===== CLIENTE - PASO 7: Tolerancia a fallas: apagar el nodo 3 y seguir consultando =====
echo.
echo $ cockroach node drain --self --insecure --host=localhost:26259 --shutdown
ssh -i "%USERPROFILE%\.ssh\taller_cockroach" -o StrictHostKeyChecking=accept-new USUARIO@IP_DE_TU_VM "cockroach node drain --self --insecure --host=localhost:26259 --shutdown"
echo.
echo $ sleep 20
ssh -i "%USERPROFILE%\.ssh\taller_cockroach" -o StrictHostKeyChecking=accept-new USUARIO@IP_DE_TU_VM "sleep 20"
echo.
echo $ bash pasos/nodos.sh 26257
ssh -i "%USERPROFILE%\.ssh\taller_cockroach" -o StrictHostKeyChecking=accept-new USUARIO@IP_DE_TU_VM "bash pasos/nodos.sh 26257"
echo.
echo $ cockroach sql --insecure --format=table --echo-sql --host=localhost:26257 -f pasos/p7_tolerancia.sql
ssh -i "%USERPROFILE%\.ssh\taller_cockroach" -o StrictHostKeyChecking=accept-new USUARIO@IP_DE_TU_VM "cockroach sql --insecure --format=table --echo-sql --host=localhost:26257 -f pasos/p7_tolerancia.sql"
echo.
