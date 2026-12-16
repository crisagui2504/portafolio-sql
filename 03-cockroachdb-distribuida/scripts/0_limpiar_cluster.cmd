@echo off
chcp 65001 >nul
title Reiniciar el cluster desde cero
echo Detiene los nodos y borra sus datos para repetir la practica desde el paso 1.
ssh -i "%USERPROFILE%\.ssh\taller_cockroach" -o StrictHostKeyChecking=accept-new USUARIO@IP_DE_TU_VM "pkill -x cockroach; sleep 8; pkill -9 -x cockroach; rm -rf node1 node2 node3; echo Cluster limpio"
pause
