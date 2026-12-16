@echo off
chcp 65001 >nul
title NODO 3 - localhost:26259 (Monterrey)
echo ===== NODO 3  -  localhost:26259  -  Monterrey =====
echo.
echo cockroach start --insecure --store=node3 --listen-addr=localhost:26259 --http-addr=localhost:8082 --join=localhost:26257,localhost:26258,localhost:26259 --locality=pais=mx,ciudad=monterrey
echo.
ssh -t -i "%USERPROFILE%\.ssh\taller_cockroach" -o StrictHostKeyChecking=accept-new USUARIO@IP_DE_TU_VM "cockroach start --insecure --store=node3 --listen-addr=localhost:26259 --http-addr=localhost:8082 --join=localhost:26257,localhost:26258,localhost:26259 --locality=pais=mx,ciudad=monterrey"