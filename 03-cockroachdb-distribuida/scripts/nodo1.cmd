@echo off
chcp 65001 >nul
title NODO 1 - localhost:26257 (Ciudad de Mexico)
echo ===== NODO 1  -  localhost:26257  -  Ciudad de Mexico =====
echo.
echo cockroach start --insecure --store=node1 --listen-addr=localhost:26257 --http-addr=localhost:8080 --join=localhost:26257,localhost:26258,localhost:26259 --locality=pais=mx,ciudad=cdmx
echo.
ssh -t -L 8080:localhost:8080 -i "%USERPROFILE%\.ssh\taller_cockroach" -o StrictHostKeyChecking=accept-new USUARIO@IP_DE_TU_VM "cockroach start --insecure --store=node1 --listen-addr=localhost:26257 --http-addr=localhost:8080 --join=localhost:26257,localhost:26258,localhost:26259 --locality=pais=mx,ciudad=cdmx"