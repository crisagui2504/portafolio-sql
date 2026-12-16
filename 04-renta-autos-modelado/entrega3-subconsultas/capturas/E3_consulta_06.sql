-- ENTREGA 3
-- 6. Autos que no han sido reservados
SELECT placas, marca, modelo, color
FROM AUTO
WHERE placas NOT IN (
        SELECT placas
        FROM RESERVACION_AUTO);
