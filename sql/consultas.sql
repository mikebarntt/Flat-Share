-- =============================================================
-- Flat Share - consultas de trabajo
-- Base de datos: flatshare (MariaDB)
--
-- Este archivo NO modifica datos: solo contiene SELECT.
-- Requiere haber ejecutado antes schema.sql y seed.sql.
-- =============================================================


-- -------------------------------------------------------------
-- 1. PAGADO - cuanto ha puesto cada persona
-- -------------------------------------------------------------
-- Suma de los gastos en los que la persona figura como pagadora.
-- Es dinero que adelanto, por eso suma en el saldo.

SELECT p.personaId,
       p.nombre,
       SUM(g.importe) AS cantidad_pagada
FROM personas p
JOIN gastos g ON g.pagadorId = p.personaId
GROUP BY p.personaId, p.nombre
ORDER BY cantidad_pagada DESC;


-- -------------------------------------------------------------
-- 2. PARTICIPADO - cuanto le corresponde a cada persona
-- -------------------------------------------------------------
-- Suma de sus partes en la tabla reparto.
-- Es lo que le toca pagar, por eso resta en el saldo.
--
-- Invariante: el total de esta consulta debe coincidir con la
-- suma de todos los gastos. Si no cuadra, hay un reparto mal
-- calculado (normalmente un problema de redondeo).

SELECT p.personaId,
       p.nombre,
       SUM(r.parte_importe) AS le_corresponde
FROM personas p
JOIN reparto r ON r.personaId = p.personaId
GROUP BY p.personaId, p.nombre
ORDER BY le_corresponde DESC;


-- -------------------------------------------------------------
-- 3. ENVIADO - liquidaciones que ha hecho cada persona
-- -------------------------------------------------------------
-- Transferencias en las que la persona es la pagadora.
-- Salda deuda, por eso suma en el saldo.

SELECT p.personaId,
       p.nombre,
       SUM(l.importe) AS enviado
FROM personas p
JOIN liquidaciones l ON l.pagadorId = p.personaId
GROUP BY p.personaId, p.nombre;


-- -------------------------------------------------------------
-- 4. RECIBIDO - liquidaciones que ha cobrado cada persona
-- -------------------------------------------------------------
-- Transferencias en las que la persona es la receptora.
-- Cobra lo que se le debia, por eso resta en el saldo.

SELECT p.personaId,
       p.nombre,
       SUM(l.importe) AS recibido
FROM personas p
JOIN liquidaciones l ON l.receptorId = p.personaId
GROUP BY p.personaId, p.nombre;


-- =============================================================
-- SALDO POR PERSONA  (consulta principal)
-- =============================================================
-- Es la consulta central de la aplicacion: de aqui sale el panel
-- de saldos y sobre estos numeros trabaja la liquidacion
-- simplificada.
--
--   saldo = pagado - participado + enviado - recibido
--
-- Saldo positivo = le deben. Saldo negativo = debe.
-- La suma de todos los saldos debe dar siempre 0.
--

WITH pagado AS (
    SELECT g.pagadorId AS personaId,
           SUM(g.importe) AS total
    FROM gastos g
    GROUP BY g.pagadorId
),
participado AS (
    SELECT r.personaId,
           SUM(r.parte_importe) AS total
    FROM reparto r
    GROUP BY r.personaId
),
enviado AS (
    SELECT l.pagadorId AS personaId,
           SUM(l.importe) AS total
    FROM liquidaciones l
    GROUP BY l.pagadorId
),
recibido AS (
    SELECT l.receptorId AS personaId,
           SUM(l.importe) AS total
    FROM liquidaciones l
    GROUP BY l.receptorId
)
SELECT p.personaId,
       p.nombre,
       COALESCE(pg.total, 0)  AS pagado,
       COALESCE(pt.total, 0)  AS le_corresponde,
       COALESCE(en.total, 0)  AS enviado,
       COALESCE(rc.total, 0)  AS recibido,
       COALESCE(pg.total, 0)
       - COALESCE(pt.total, 0)
       + COALESCE(en.total, 0)
       - COALESCE(rc.total, 0) AS saldo
FROM personas p
LEFT JOIN pagado      pg ON pg.personaId = p.personaId
LEFT JOIN participado pt ON pt.personaId = p.personaId
LEFT JOIN enviado     en ON en.personaId = p.personaId
LEFT JOIN recibido    rc ON rc.personaId = p.personaId
ORDER BY saldo DESC;


-- -------------------------------------------------------------
-- TESTING: la suma de todos los saldos tiene que dar 0
-- -------------------------------------------------------------
-- Si da cualquier otra cosa, hay dinero que aparece o desaparece
-- y el fallo esta en los datos o en la consulta de arriba.

WITH pagado AS (
    SELECT g.pagadorId AS personaId, SUM(g.importe) AS total
    FROM gastos g GROUP BY g.pagadorId
),
participado AS (
    SELECT r.personaId, SUM(r.parte_importe) AS total
    FROM reparto r GROUP BY r.personaId
),
enviado AS (
    SELECT l.pagadorId AS personaId, SUM(l.importe) AS total
    FROM liquidaciones l GROUP BY l.pagadorId
),
recibido AS (
    SELECT l.receptorId AS personaId, SUM(l.importe) AS total
    FROM liquidaciones l GROUP BY l.receptorId
)
SELECT SUM(COALESCE(pg.total, 0)
         - COALESCE(pt.total, 0)
         + COALESCE(en.total, 0)
         - COALESCE(rc.total, 0)) AS suma_saldos
FROM personas p
LEFT JOIN pagado      pg ON pg.personaId = p.personaId
LEFT JOIN participado pt ON pt.personaId = p.personaId
LEFT JOIN enviado     en ON en.personaId = p.personaId
LEFT JOIN recibido    rc ON rc.personaId = p.personaId;

