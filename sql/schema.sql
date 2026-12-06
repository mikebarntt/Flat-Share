CREATE OR REPLACE DATABASE flatshare;
USE flatshare;

CREATE TABLE personas (
  personaId INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  nombre VARCHAR(255) NOT NULL,
  email VARCHAR(255) UNIQUE NOT NULL,
  password_hash VARCHAR(255) NOT NULL,
  telefono VARCHAR(50) NOT NULL,
  fecha_registro DATETIME DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE pisos (
  pisoId INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  nombre VARCHAR(255) NOT NULL,
  direccion VARCHAR(255) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE gastos (
  gastoId INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  concepto VARCHAR(255) NOT NULL,
  importe DECIMAL(10,2) NOT NULL CHECK (importe > 0),
  fecha DATE NOT NULL,
  categoria    ENUM('alquiler','suministros','compra','ocio','otros') NOT NULL,
  tipo_reparto ENUM('igual','porcentaje','exacto') NOT NULL,
  pagadorId INT UNSIGNED NOT NULL,
  pisoId INT UNSIGNED NOT NULL,
  FOREIGN KEY (pagadorId) REFERENCES personas(personaId) ON DELETE RESTRICT,
  FOREIGN KEY (pisoId) REFERENCES pisos(pisoId) ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE liquidaciones (
  liquidacionId INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  importe DECIMAL(10,2) NOT NULL CHECK (importe > 0),
  fecha DATE NOT NULL,
  concepto VARCHAR(255) NOT NULL,
  pagadorId INT UNSIGNED NOT NULL,
  receptorId INT UNSIGNED NOT NULL,
  FOREIGN KEY (pagadorId) REFERENCES personas(personaId) ON DELETE RESTRICT,
  FOREIGN KEY (receptorId) REFERENCES personas(personaId) ON DELETE RESTRICT,
  CHECK (pagadorId <> receptorId)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE convivientes (
  fecha_alta DATE NOT NULL DEFAULT (CURRENT_DATE),
  fecha_baja DATE,
  personaId INT UNSIGNED NOT NULL,
  pisoId INT UNSIGNED NOT NULL,
  FOREIGN KEY (personaId) REFERENCES personas(personaId) ON DELETE CASCADE,
  FOREIGN KEY (pisoId) REFERENCES pisos(pisoId) ON DELETE CASCADE,
  PRIMARY KEY (personaId, pisoId)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE reparto (
  parte_importe DECIMAL(10,2) NOT NULL CHECK (parte_importe > 0),
  personaId INT UNSIGNED NOT NULL,
  gastoId INT UNSIGNED NOT NULL,
  FOREIGN KEY (personaId) REFERENCES personas(personaId) ON DELETE RESTRICT,
  FOREIGN KEY (gastoId) REFERENCES gastos(gastoId) ON DELETE CASCADE,
  PRIMARY KEY (personaId, gastoId)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

create view saldos as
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