@echo off
chcp 65001 >nul
title NODO 2 - localhost:26258 (Guadalajara)
echo ===== NODO 2  -  localhost:26258  -  Guadalajara =====
echo.
echo cockroach start --insecure --store=node2 --listen-addr=localhost:26258 --http-addr=localhost:8081 --join=localhost:26257,localhost:26258,localhost:26259 --locality=pais=mx,ciudad=guadalajara
echo.
ssh -t -i "%USERPROFILE%\.ssh\taller_cockroach" -o StrictHostKeyChecking=accept-new USUARIO@IP_DE_TU_VM "cockroach start --insecure --store=node2 --listen-addr=localhost:26258 --http-addr=localhost:8081 --join=localhost:26257,localhost:26258,localhost:26259 --locality=pais=mx,ciudad=guadalajara"