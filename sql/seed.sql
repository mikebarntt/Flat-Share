USE flatshare;

-- Hash de prueba (la contraseña real da igual, nadie va a entrar con estos usuarios)
INSERT INTO personas (nombre, email, password_hash, telefono) VALUES
  ('Michael', 'michael@example.com', '$2y$10$e0MYzXyjpJS7Pd0RVvHwHe1HlCS4bZJ18JuywdBESZsMEvoLQZHnG', '600111222'),
  ('Lucia',   'lucia@example.com',   '$2y$10$e0MYzXyjpJS7Pd0RVvHwHe1HlCS4bZJ18JuywdBESZsMEvoLQZHnG', '600333444'),
  ('Dani',    'dani@example.com',    '$2y$10$e0MYzXyjpJS7Pd0RVvHwHe1HlCS4bZJ18JuywdBESZsMEvoLQZHnG', '600555666'),
  ('Sara',    'sara@example.com',    '$2y$10$e0MYzXyjpJS7Pd0RVvHwHe1HlCS4bZJ18JuywdBESZsMEvoLQZHnG', '600777888');

INSERT INTO pisos (nombre, direccion) VALUES
  ('Piso Lavapies', 'Calle Mesón de Paredes 14, 3B');

INSERT INTO convivientes (fecha_alta, personaId, pisoId) VALUES
  ('2026-09-01', 1, 1),
  ('2026-09-01', 2, 1),
  ('2026-09-01', 3, 1),
  ('2026-10-15', 4, 1);

-- Gasto 1: alquiler, paga Michael, a partes iguales entre los 4. Divide exacto.
INSERT INTO gastos (concepto, importe, fecha, categoria, tipo_reparto, pagadorId, pisoId) VALUES
  ('Alquiler noviembre', 1200.00, '2026-11-01', 'alquiler', 'igual', 1, 1);
INSERT INTO reparto (parte_importe, personaId, gastoId) VALUES
  (300.00, 1, 1), (300.00, 2, 1), (300.00, 3, 1), (300.00, 4, 1);

-- Gasto 2: luz, paga Lucia, por porcentajes (30/30/20/20). Divide exacto.
INSERT INTO gastos (concepto, importe, fecha, categoria, tipo_reparto, pagadorId, pisoId) VALUES
  ('Factura de luz', 85.50, '2026-11-03', 'suministros', 'porcentaje', 2, 1);
INSERT INTO reparto (parte_importe, personaId, gastoId) VALUES
  (25.65, 1, 2), (25.65, 2, 2), (17.10, 3, 2), (17.10, 4, 2);

-- Gasto 3: compra, paga Dani, igual entre 3 (Lucia no participa).
-- 10000 centimos / 3 = 3333 resto 1 -> el centimo sobrante va al id mas bajo.
INSERT INTO gastos (concepto, importe, fecha, categoria, tipo_reparto, pagadorId, pisoId) VALUES
  ('Compra semanal', 100.00, '2026-11-04', 'compra', 'igual', 3, 1);
INSERT INTO reparto (parte_importe, personaId, gastoId) VALUES
  (33.34, 1, 3), (33.33, 3, 3), (33.33, 4, 3);

-- Gasto 4: cena, paga Sara, importes exactos, solo dos participantes.
INSERT INTO gastos (concepto, importe, fecha, categoria, tipo_reparto, pagadorId, pisoId) VALUES
  ('Cena del sabado', 47.00, '2026-11-07', 'ocio', 'exacto', 4, 1);
INSERT INTO reparto (parte_importe, personaId, gastoId) VALUES
  (20.00, 1, 4), (27.00, 4, 4);

-- Gasto 5: internet, paga Michael, igual entre 4.
-- 3990 centimos / 4 = 997 resto 2 -> los dos centimos van a los ids 1 y 2.
INSERT INTO gastos (concepto, importe, fecha, categoria, tipo_reparto, pagadorId, pisoId) VALUES
  ('Internet noviembre', 39.90, '2026-11-05', 'suministros', 'igual', 1, 1);
INSERT INTO reparto (parte_importe, personaId, gastoId) VALUES
  (9.98, 1, 5), (9.98, 2, 5), (9.97, 3, 5), (9.97, 4, 5);

-- Gasto 6: Lucia PAGA pero NO participa (invita a los demas al cine).
INSERT INTO gastos (concepto, importe, fecha, categoria, tipo_reparto, pagadorId, pisoId) VALUES
  ('Entradas de cine', 30.00, '2026-11-08', 'ocio', 'igual', 2, 1);
INSERT INTO reparto (parte_importe, personaId, gastoId) VALUES
  (10.00, 1, 6), (10.00, 3, 6), (10.00, 4, 6);

-- Liquidaciones: transferencias entre personas, sin ligar a ningun gasto.
INSERT INTO liquidaciones (importe, fecha, concepto, pagadorId, receptorId) VALUES
  (150.00, '2026-11-09', 'A cuenta del alquiler', 3, 1),
  (100.00, '2026-11-09', 'A cuenta del alquiler', 4, 1);


  -- =============================================================
-- SALDOS ESPERADOS CON ESTOS DATOS
-- =============================================================
-- Son el caso de prueba de la consulta de
-- saldos: si despues de tocar algo no salen estos numeros,
-- hay un fallo.
--
--   saldo = pagado - le_corresponde + enviado - recibido
--
-- persona   pagado   le_corresp.  enviado  recibido     saldo
-- -------   -------  -----------  -------  --------  ---------
-- Michael   1239.90       398.97     0.00    250.00    +590.93
-- Lucia      115.50       335.63     0.00      0.00    -220.13
-- Dani       100.00       370.40   150.00      0.00    -120.40
-- Sara        47.00       397.40   100.00      0.00    -250.40
-- -------   -------  -----------  -------  --------  ---------
-- TOTAL     1502.40      1502.40   250.00    250.00       0.00

-- Dos invariantes que deben cumplirse siempre:
--   1. La suma de los saldos da 0.
--   2. El total pagado y el total repartido coinciden (1502.40),
--      o sea que el reparto con decimales no pierde ni inventa
--      centimos.
-- ========