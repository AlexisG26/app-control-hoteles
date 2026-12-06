-- Reportes en papel de Hostal Prado Alto del 01/12, 02/12 y 03/12/2026 (ya terminados: quedan como historial).
-- Hab. 1, 8 y 14 del 01/12: L 2,500 = 2 noches (01 y 02/12) a L 1,250; el reporte del 02/12 dice 'pagó 2 noches' / 'pagado'.
-- 03/12: hab. 8 dice 'Orlin Rodrig.' (G. Comida); se carga como Orlin Regalado, el mismo huésped de G. Comida del 02/12.
-- 03/12: hab. 14 David Zúniga (Pelsa) sin precio ni pago: queda pendiente a L 1,250 hasta confirmar.
-- No se carga una habitación que ya tenga otra estadía en esas fechas (si recepción ya la registró en la app).

-- ===== 2026-12-01 ===== (efectivo L 12,000 · tarjeta L 900 · total L 12,900)
-- 2026-12-01 · Hab. 1 · José Villanueva
INSERT INTO stays (hotel_id, room_id, guest, kind, check_in_at, due_out_at, nights, hours, rate, created_by, room_type, company, checked_out_at, checkout_mode)
  SELECT 'prado', r.id, 'José Villanueva', 'noche', 1796155200000, 1796317200000, 2, 0, 1250, NULL, 'Sencilla', NULL, 1796317200000, 'historico'
  FROM rooms r WHERE r.hotel_id = 'prado' AND r.number = '1'
    AND NOT EXISTS (SELECT 1 FROM stays s WHERE s.room_id = r.id AND s.checkout_mode IS NOT 'cancelada' AND s.check_in_at < 1796317200000 AND COALESCE(s.checked_out_at, s.due_out_at) > 1796155200000);
INSERT INTO sales (hotel_id, local_date, ts, concept, room, stay_id, kind, nights, hours, amount, pay, created_by, room_type, company)
  SELECT 'prado', '2026-12-01', 1796155200000, 'Hab. 1 · José Villanueva', '1', s.id, 'hospedaje', 2, 0, 2500, 'Efectivo', NULL, 'Sencilla', NULL
  FROM stays s JOIN rooms r ON r.id = s.room_id WHERE r.hotel_id = 'prado' AND r.number = '1' AND s.guest = 'José Villanueva' AND s.check_in_at = 1796155200000
    AND NOT EXISTS (SELECT 1 FROM sales x WHERE x.stay_id = s.id);

-- 2026-12-01 · Hab. 4 · María García
INSERT INTO stays (hotel_id, room_id, guest, kind, check_in_at, due_out_at, nights, hours, rate, created_by, room_type, company, checked_out_at, checkout_mode)
  SELECT 'prado', r.id, 'María García', 'noche', 1796155260000, 1796230800000, 1, 0, 1250, NULL, 'Sencilla', NULL, 1796230800000, 'historico'
  FROM rooms r WHERE r.hotel_id = 'prado' AND r.number = '4'
    AND NOT EXISTS (SELECT 1 FROM stays s WHERE s.room_id = r.id AND s.checkout_mode IS NOT 'cancelada' AND s.check_in_at < 1796230800000 AND COALESCE(s.checked_out_at, s.due_out_at) > 1796155260000);
INSERT INTO sales (hotel_id, local_date, ts, concept, room, stay_id, kind, nights, hours, amount, pay, created_by, room_type, company)
  SELECT 'prado', '2026-12-01', 1796155260000, 'Hab. 4 · María García (cobrada como sencilla)', '4', s.id, 'hospedaje', 1, 0, 1250, 'Efectivo', NULL, 'Sencilla', NULL
  FROM stays s JOIN rooms r ON r.id = s.room_id WHERE r.hotel_id = 'prado' AND r.number = '4' AND s.guest = 'María García' AND s.check_in_at = 1796155260000
    AND NOT EXISTS (SELECT 1 FROM sales x WHERE x.stay_id = s.id);

-- 2026-12-01 · Hab. 8 · Ezequiel
INSERT INTO stays (hotel_id, room_id, guest, kind, check_in_at, due_out_at, nights, hours, rate, created_by, room_type, company, checked_out_at, checkout_mode)
  SELECT 'prado', r.id, 'Ezequiel', 'noche', 1796155320000, 1796317200000, 2, 0, 1250, NULL, 'Sencilla', NULL, 1796317200000, 'historico'
  FROM rooms r WHERE r.hotel_id = 'prado' AND r.number = '8'
    AND NOT EXISTS (SELECT 1 FROM stays s WHERE s.room_id = r.id AND s.checkout_mode IS NOT 'cancelada' AND s.check_in_at < 1796317200000 AND COALESCE(s.checked_out_at, s.due_out_at) > 1796155320000);
INSERT INTO sales (hotel_id, local_date, ts, concept, room, stay_id, kind, nights, hours, amount, pay, created_by, room_type, company)
  SELECT 'prado', '2026-12-01', 1796155320000, 'Hab. 8 · Ezequiel', '8', s.id, 'hospedaje', 2, 0, 2500, 'Efectivo', NULL, 'Sencilla', NULL
  FROM stays s JOIN rooms r ON r.id = s.room_id WHERE r.hotel_id = 'prado' AND r.number = '8' AND s.guest = 'Ezequiel' AND s.check_in_at = 1796155320000
    AND NOT EXISTS (SELECT 1 FROM sales x WHERE x.stay_id = s.id);

-- 2026-12-01 · Hab. 9 · Huésped hab. 9
INSERT INTO stays (hotel_id, room_id, guest, kind, check_in_at, due_out_at, nights, hours, rate, created_by, room_type, company, checked_out_at, checkout_mode)
  SELECT 'prado', r.id, 'Huésped hab. 9', 'noche', 1796155380000, 1796230800000, 1, 0, 1250, NULL, 'Sencilla', NULL, 1796230800000, 'historico'
  FROM rooms r WHERE r.hotel_id = 'prado' AND r.number = '9'
    AND NOT EXISTS (SELECT 1 FROM stays s WHERE s.room_id = r.id AND s.checkout_mode IS NOT 'cancelada' AND s.check_in_at < 1796230800000 AND COALESCE(s.checked_out_at, s.due_out_at) > 1796155380000);
INSERT INTO sales (hotel_id, local_date, ts, concept, room, stay_id, kind, nights, hours, amount, pay, created_by, room_type, company)
  SELECT 'prado', '2026-12-01', 1796155380000, 'Hab. 9 · Huésped hab. 9 (sin nombre en el reporte)', '9', s.id, 'hospedaje', 1, 0, 1250, 'Pendiente', NULL, 'Sencilla', NULL
  FROM stays s JOIN rooms r ON r.id = s.room_id WHERE r.hotel_id = 'prado' AND r.number = '9' AND s.guest = 'Huésped hab. 9' AND s.check_in_at = 1796155380000
    AND NOT EXISTS (SELECT 1 FROM sales x WHERE x.stay_id = s.id);

-- 2026-12-01 · Hab. 10 · Iveth Medina
INSERT INTO stays (hotel_id, room_id, guest, kind, check_in_at, due_out_at, nights, hours, rate, created_by, room_type, company, checked_out_at, checkout_mode)
  SELECT 'prado', r.id, 'Iveth Medina', 'noche', 1796155440000, 1796230800000, 1, 0, 900, NULL, 'Sencilla', NULL, 1796230800000, 'historico'
  FROM rooms r WHERE r.hotel_id = 'prado' AND r.number = '10'
    AND NOT EXISTS (SELECT 1 FROM stays s WHERE s.room_id = r.id AND s.checkout_mode IS NOT 'cancelada' AND s.check_in_at < 1796230800000 AND COALESCE(s.checked_out_at, s.due_out_at) > 1796155440000);
INSERT INTO sales (hotel_id, local_date, ts, concept, room, stay_id, kind, nights, hours, amount, pay, created_by, room_type, company)
  SELECT 'prado', '2026-12-01', 1796155440000, 'Hab. 10 · Iveth Medina', '10', s.id, 'hospedaje', 1, 0, 900, 'Tarjeta', NULL, 'Sencilla', NULL
  FROM stays s JOIN rooms r ON r.id = s.room_id WHERE r.hotel_id = 'prado' AND r.number = '10' AND s.guest = 'Iveth Medina' AND s.check_in_at = 1796155440000
    AND NOT EXISTS (SELECT 1 FROM sales x WHERE x.stay_id = s.id);

-- 2026-12-01 · Hab. 11 · Edwin Rodríguez
INSERT INTO stays (hotel_id, room_id, guest, kind, check_in_at, due_out_at, nights, hours, rate, created_by, room_type, company, checked_out_at, checkout_mode)
  SELECT 'prado', r.id, 'Edwin Rodríguez', 'noche', 1796155500000, 1796230800000, 1, 0, 1400, NULL, 'Sencilla', 'Grupo Comidas', 1796230800000, 'historico'
  FROM rooms r WHERE r.hotel_id = 'prado' AND r.number = '11'
    AND NOT EXISTS (SELECT 1 FROM stays s WHERE s.room_id = r.id AND s.checkout_mode IS NOT 'cancelada' AND s.check_in_at < 1796230800000 AND COALESCE(s.checked_out_at, s.due_out_at) > 1796155500000);
INSERT INTO sales (hotel_id, local_date, ts, concept, room, stay_id, kind, nights, hours, amount, pay, created_by, room_type, company)
  SELECT 'prado', '2026-12-01', 1796155500000, 'Hab. 11 · Edwin Rodríguez · Grupo Comidas', '11', s.id, 'hospedaje', 1, 0, 1400, 'Pendiente', NULL, 'Sencilla', 'Grupo Comidas'
  FROM stays s JOIN rooms r ON r.id = s.room_id WHERE r.hotel_id = 'prado' AND r.number = '11' AND s.guest = 'Edwin Rodríguez' AND s.check_in_at = 1796155500000
    AND NOT EXISTS (SELECT 1 FROM sales x WHERE x.stay_id = s.id);

-- 2026-12-01 · Hab. 12 · José Villanueva
INSERT INTO stays (hotel_id, room_id, guest, kind, check_in_at, due_out_at, nights, hours, rate, created_by, room_type, company, checked_out_at, checkout_mode)
  SELECT 'prado', r.id, 'José Villanueva', 'noche', 1796155560000, 1796230800000, 1, 0, 1250, NULL, 'Sencilla', NULL, 1796230800000, 'historico'
  FROM rooms r WHERE r.hotel_id = 'prado' AND r.number = '12'
    AND NOT EXISTS (SELECT 1 FROM stays s WHERE s.room_id = r.id AND s.checkout_mode IS NOT 'cancelada' AND s.check_in_at < 1796230800000 AND COALESCE(s.checked_out_at, s.due_out_at) > 1796155560000);
INSERT INTO sales (hotel_id, local_date, ts, concept, room, stay_id, kind, nights, hours, amount, pay, created_by, room_type, company)
  SELECT 'prado', '2026-12-01', 1796155560000, 'Hab. 12 · José Villanueva', '12', s.id, 'hospedaje', 1, 0, 1250, 'Efectivo', NULL, 'Sencilla', NULL
  FROM stays s JOIN rooms r ON r.id = s.room_id WHERE r.hotel_id = 'prado' AND r.number = '12' AND s.guest = 'José Villanueva' AND s.check_in_at = 1796155560000
    AND NOT EXISTS (SELECT 1 FROM sales x WHERE x.stay_id = s.id);

-- 2026-12-01 · Hab. 13 · José Villanueva
INSERT INTO stays (hotel_id, room_id, guest, kind, check_in_at, due_out_at, nights, hours, rate, created_by, room_type, company, checked_out_at, checkout_mode)
  SELECT 'prado', r.id, 'José Villanueva', 'noche', 1796155620000, 1796230800000, 1, 0, 1250, NULL, 'Sencilla', NULL, 1796230800000, 'historico'
  FROM rooms r WHERE r.hotel_id = 'prado' AND r.number = '13'
    AND NOT EXISTS (SELECT 1 FROM stays s WHERE s.room_id = r.id AND s.checkout_mode IS NOT 'cancelada' AND s.check_in_at < 1796230800000 AND COALESCE(s.checked_out_at, s.due_out_at) > 1796155620000);
INSERT INTO sales (hotel_id, local_date, ts, concept, room, stay_id, kind, nights, hours, amount, pay, created_by, room_type, company)
  SELECT 'prado', '2026-12-01', 1796155620000, 'Hab. 13 · José Villanueva', '13', s.id, 'hospedaje', 1, 0, 1250, 'Efectivo', NULL, 'Sencilla', NULL
  FROM stays s JOIN rooms r ON r.id = s.room_id WHERE r.hotel_id = 'prado' AND r.number = '13' AND s.guest = 'José Villanueva' AND s.check_in_at = 1796155620000
    AND NOT EXISTS (SELECT 1 FROM sales x WHERE x.stay_id = s.id);

-- 2026-12-01 · Hab. 14 · David Roma
INSERT INTO stays (hotel_id, room_id, guest, kind, check_in_at, due_out_at, nights, hours, rate, created_by, room_type, company, checked_out_at, checkout_mode)
  SELECT 'prado', r.id, 'David Roma', 'hora', 1796140800000, 1796151600000, 0, 0, NULL, NULL, 'Sencilla', NULL, 1796151600000, 'historico'
  FROM rooms r WHERE r.hotel_id = 'prado' AND r.number = '14'
    AND NOT EXISTS (SELECT 1 FROM stays s WHERE s.room_id = r.id AND s.checkout_mode IS NOT 'cancelada' AND s.check_in_at < 1796151600000 AND COALESCE(s.checked_out_at, s.due_out_at) > 1796140800000);
INSERT INTO sales (hotel_id, local_date, ts, concept, room, stay_id, kind, nights, hours, amount, pay, created_by, room_type, company)
  SELECT 'prado', '2026-12-01', 1796140800000, 'Hab. 14 · David Roma (por hora)', '14', s.id, 'hora', 0, 0, 750, 'Efectivo', NULL, 'Sencilla', NULL
  FROM stays s JOIN rooms r ON r.id = s.room_id WHERE r.hotel_id = 'prado' AND r.number = '14' AND s.guest = 'David Roma' AND s.check_in_at = 1796140800000
    AND NOT EXISTS (SELECT 1 FROM sales x WHERE x.stay_id = s.id);

-- 2026-12-01 · Hab. 14 · Ezequiel
INSERT INTO stays (hotel_id, room_id, guest, kind, check_in_at, due_out_at, nights, hours, rate, created_by, room_type, company, checked_out_at, checkout_mode)
  SELECT 'prado', r.id, 'Ezequiel', 'noche', 1796155680000, 1796317200000, 2, 0, 1250, NULL, 'Sencilla', NULL, 1796317200000, 'historico'
  FROM rooms r WHERE r.hotel_id = 'prado' AND r.number = '14'
    AND NOT EXISTS (SELECT 1 FROM stays s WHERE s.room_id = r.id AND s.checkout_mode IS NOT 'cancelada' AND s.check_in_at < 1796317200000 AND COALESCE(s.checked_out_at, s.due_out_at) > 1796155680000);
INSERT INTO sales (hotel_id, local_date, ts, concept, room, stay_id, kind, nights, hours, amount, pay, created_by, room_type, company)
  SELECT 'prado', '2026-12-01', 1796155680000, 'Hab. 14 · Ezequiel', '14', s.id, 'hospedaje', 2, 0, 2500, 'Efectivo', NULL, 'Sencilla', NULL
  FROM stays s JOIN rooms r ON r.id = s.room_id WHERE r.hotel_id = 'prado' AND r.number = '14' AND s.guest = 'Ezequiel' AND s.check_in_at = 1796155680000
    AND NOT EXISTS (SELECT 1 FROM sales x WHERE x.stay_id = s.id);

INSERT INTO audit (action, entity, entity_id, detail, ts) SELECT 'carga_reporte', 'reporte', '2026-12-01', '{"hotel":"prado"}', 1796155200000
  WHERE NOT EXISTS (SELECT 1 FROM audit WHERE action = 'carga_reporte' AND entity_id = '2026-12-01' AND detail LIKE '%prado%');

-- ===== 2026-12-02 ===== (efectivo L 2,500 · tarjeta L 4,350 · total L 6,850)
-- 2026-12-02 · Hab. 2 · Gregorio Barrera
INSERT INTO stays (hotel_id, room_id, guest, kind, check_in_at, due_out_at, nights, hours, rate, created_by, room_type, company, checked_out_at, checkout_mode)
  SELECT 'prado', r.id, 'Gregorio Barrera', 'noche', 1796241600000, 1796317200000, 1, 0, 1850, NULL, 'Triple', NULL, 1796317200000, 'historico'
  FROM rooms r WHERE r.hotel_id = 'prado' AND r.number = '2'
    AND NOT EXISTS (SELECT 1 FROM stays s WHERE s.room_id = r.id AND s.checkout_mode IS NOT 'cancelada' AND s.check_in_at < 1796317200000 AND COALESCE(s.checked_out_at, s.due_out_at) > 1796241600000);
INSERT INTO sales (hotel_id, local_date, ts, concept, room, stay_id, kind, nights, hours, amount, pay, created_by, room_type, company)
  SELECT 'prado', '2026-12-02', 1796241600000, 'Hab. 2 · Gregorio Barrera', '2', s.id, 'hospedaje', 1, 0, 1850, 'Tarjeta', NULL, 'Triple', NULL
  FROM stays s JOIN rooms r ON r.id = s.room_id WHERE r.hotel_id = 'prado' AND r.number = '2' AND s.guest = 'Gregorio Barrera' AND s.check_in_at = 1796241600000
    AND NOT EXISTS (SELECT 1 FROM sales x WHERE x.stay_id = s.id);

-- 2026-12-02 · Hab. 4 · Carlos Agüero
INSERT INTO stays (hotel_id, room_id, guest, kind, check_in_at, due_out_at, nights, hours, rate, created_by, room_type, company, checked_out_at, checkout_mode)
  SELECT 'prado', r.id, 'Carlos Agüero', 'noche', 1796241660000, 1796317200000, 1, 0, 1400, NULL, 'Sencilla', 'Grupo Comidas', 1796317200000, 'historico'
  FROM rooms r WHERE r.hotel_id = 'prado' AND r.number = '4'
    AND NOT EXISTS (SELECT 1 FROM stays s WHERE s.room_id = r.id AND s.checkout_mode IS NOT 'cancelada' AND s.check_in_at < 1796317200000 AND COALESCE(s.checked_out_at, s.due_out_at) > 1796241660000);
INSERT INTO sales (hotel_id, local_date, ts, concept, room, stay_id, kind, nights, hours, amount, pay, created_by, room_type, company)
  SELECT 'prado', '2026-12-02', 1796241660000, 'Hab. 4 · Carlos Agüero · Grupo Comidas', '4', s.id, 'hospedaje', 1, 0, 1400, 'Pendiente', NULL, 'Sencilla', 'Grupo Comidas'
  FROM stays s JOIN rooms r ON r.id = s.room_id WHERE r.hotel_id = 'prado' AND r.number = '4' AND s.guest = 'Carlos Agüero' AND s.check_in_at = 1796241660000
    AND NOT EXISTS (SELECT 1 FROM sales x WHERE x.stay_id = s.id);

-- 2026-12-02 · Hab. 5 · Rigoberto Paredes
INSERT INTO stays (hotel_id, room_id, guest, kind, check_in_at, due_out_at, nights, hours, rate, created_by, room_type, company, checked_out_at, checkout_mode)
  SELECT 'prado', r.id, 'Rigoberto Paredes', 'noche', 1796241720000, 1796317200000, 1, 0, 1250, NULL, 'Sencilla', NULL, 1796317200000, 'historico'
  FROM rooms r WHERE r.hotel_id = 'prado' AND r.number = '5'
    AND NOT EXISTS (SELECT 1 FROM stays s WHERE s.room_id = r.id AND s.checkout_mode IS NOT 'cancelada' AND s.check_in_at < 1796317200000 AND COALESCE(s.checked_out_at, s.due_out_at) > 1796241720000);
INSERT INTO sales (hotel_id, local_date, ts, concept, room, stay_id, kind, nights, hours, amount, pay, created_by, room_type, company)
  SELECT 'prado', '2026-12-02', 1796241720000, 'Hab. 5 · Rigoberto Paredes', '5', s.id, 'hospedaje', 1, 0, 1250, 'Tarjeta', NULL, 'Sencilla', NULL
  FROM stays s JOIN rooms r ON r.id = s.room_id WHERE r.hotel_id = 'prado' AND r.number = '5' AND s.guest = 'Rigoberto Paredes' AND s.check_in_at = 1796241720000
    AND NOT EXISTS (SELECT 1 FROM sales x WHERE x.stay_id = s.id);

-- 2026-12-02 · Hab. 6 · Rodolfo Quintanilla
INSERT INTO stays (hotel_id, room_id, guest, kind, check_in_at, due_out_at, nights, hours, rate, created_by, room_type, company, checked_out_at, checkout_mode)
  SELECT 'prado', r.id, 'Rodolfo Quintanilla', 'noche', 1796241780000, 1796317200000, 1, 0, 1250, NULL, 'Sencilla', NULL, 1796317200000, 'historico'
  FROM rooms r WHERE r.hotel_id = 'prado' AND r.number = '6'
    AND NOT EXISTS (SELECT 1 FROM stays s WHERE s.room_id = r.id AND s.checkout_mode IS NOT 'cancelada' AND s.check_in_at < 1796317200000 AND COALESCE(s.checked_out_at, s.due_out_at) > 1796241780000);
INSERT INTO sales (hotel_id, local_date, ts, concept, room, stay_id, kind, nights, hours, amount, pay, created_by, room_type, company)
  SELECT 'prado', '2026-12-02', 1796241780000, 'Hab. 6 · Rodolfo Quintanilla', '6', s.id, 'hospedaje', 1, 0, 1250, 'Efectivo', NULL, 'Sencilla', NULL
  FROM stays s JOIN rooms r ON r.id = s.room_id WHERE r.hotel_id = 'prado' AND r.number = '6' AND s.guest = 'Rodolfo Quintanilla' AND s.check_in_at = 1796241780000
    AND NOT EXISTS (SELECT 1 FROM sales x WHERE x.stay_id = s.id);

-- 2026-12-02 · Hab. 9 · Orlin Regalado
INSERT INTO stays (hotel_id, room_id, guest, kind, check_in_at, due_out_at, nights, hours, rate, created_by, room_type, company, checked_out_at, checkout_mode)
  SELECT 'prado', r.id, 'Orlin Regalado', 'noche', 1796241840000, 1796317200000, 1, 0, 1400, NULL, 'Sencilla', 'Grupo Comidas', 1796317200000, 'historico'
  FROM rooms r WHERE r.hotel_id = 'prado' AND r.number = '9'
    AND NOT EXISTS (SELECT 1 FROM stays s WHERE s.room_id = r.id AND s.checkout_mode IS NOT 'cancelada' AND s.check_in_at < 1796317200000 AND COALESCE(s.checked_out_at, s.due_out_at) > 1796241840000);
INSERT INTO sales (hotel_id, local_date, ts, concept, room, stay_id, kind, nights, hours, amount, pay, created_by, room_type, company)
  SELECT 'prado', '2026-12-02', 1796241840000, 'Hab. 9 · Orlin Regalado · Grupo Comidas', '9', s.id, 'hospedaje', 1, 0, 1400, 'Pendiente', NULL, 'Sencilla', 'Grupo Comidas'
  FROM stays s JOIN rooms r ON r.id = s.room_id WHERE r.hotel_id = 'prado' AND r.number = '9' AND s.guest = 'Orlin Regalado' AND s.check_in_at = 1796241840000
    AND NOT EXISTS (SELECT 1 FROM sales x WHERE x.stay_id = s.id);

-- 2026-12-02 · Hab. 11 · Edwin Rodríguez
INSERT INTO stays (hotel_id, room_id, guest, kind, check_in_at, due_out_at, nights, hours, rate, created_by, room_type, company, checked_out_at, checkout_mode)
  SELECT 'prado', r.id, 'Edwin Rodríguez', 'noche', 1796241900000, 1796317200000, 1, 0, 1400, NULL, 'Sencilla', 'Grupo Comidas', 1796317200000, 'historico'
  FROM rooms r WHERE r.hotel_id = 'prado' AND r.number = '11'
    AND NOT EXISTS (SELECT 1 FROM stays s WHERE s.room_id = r.id AND s.checkout_mode IS NOT 'cancelada' AND s.check_in_at < 1796317200000 AND COALESCE(s.checked_out_at, s.due_out_at) > 1796241900000);
INSERT INTO sales (hotel_id, local_date, ts, concept, room, stay_id, kind, nights, hours, amount, pay, created_by, room_type, company)
  SELECT 'prado', '2026-12-02', 1796241900000, 'Hab. 11 · Edwin Rodríguez · Grupo Comidas', '11', s.id, 'hospedaje', 1, 0, 1400, 'Pendiente', NULL, 'Sencilla', 'Grupo Comidas'
  FROM stays s JOIN rooms r ON r.id = s.room_id WHERE r.hotel_id = 'prado' AND r.number = '11' AND s.guest = 'Edwin Rodríguez' AND s.check_in_at = 1796241900000
    AND NOT EXISTS (SELECT 1 FROM sales x WHERE x.stay_id = s.id);

-- 2026-12-02 · Hab. 12 · José Villanueva
INSERT INTO stays (hotel_id, room_id, guest, kind, check_in_at, due_out_at, nights, hours, rate, created_by, room_type, company, checked_out_at, checkout_mode)
  SELECT 'prado', r.id, 'José Villanueva', 'noche', 1796241960000, 1796317200000, 1, 0, 1250, NULL, 'Sencilla', NULL, 1796317200000, 'historico'
  FROM rooms r WHERE r.hotel_id = 'prado' AND r.number = '12'
    AND NOT EXISTS (SELECT 1 FROM stays s WHERE s.room_id = r.id AND s.checkout_mode IS NOT 'cancelada' AND s.check_in_at < 1796317200000 AND COALESCE(s.checked_out_at, s.due_out_at) > 1796241960000);
INSERT INTO sales (hotel_id, local_date, ts, concept, room, stay_id, kind, nights, hours, amount, pay, created_by, room_type, company)
  SELECT 'prado', '2026-12-02', 1796241960000, 'Hab. 12 · José Villanueva', '12', s.id, 'hospedaje', 1, 0, 1250, 'Tarjeta', NULL, 'Sencilla', NULL
  FROM stays s JOIN rooms r ON r.id = s.room_id WHERE r.hotel_id = 'prado' AND r.number = '12' AND s.guest = 'José Villanueva' AND s.check_in_at = 1796241960000
    AND NOT EXISTS (SELECT 1 FROM sales x WHERE x.stay_id = s.id);

-- 2026-12-02 · Hab. 13 · José Villanueva
INSERT INTO stays (hotel_id, room_id, guest, kind, check_in_at, due_out_at, nights, hours, rate, created_by, room_type, company, checked_out_at, checkout_mode)
  SELECT 'prado', r.id, 'José Villanueva', 'noche', 1796242020000, 1796317200000, 1, 0, 1250, NULL, 'Sencilla', NULL, 1796317200000, 'historico'
  FROM rooms r WHERE r.hotel_id = 'prado' AND r.number = '13'
    AND NOT EXISTS (SELECT 1 FROM stays s WHERE s.room_id = r.id AND s.checkout_mode IS NOT 'cancelada' AND s.check_in_at < 1796317200000 AND COALESCE(s.checked_out_at, s.due_out_at) > 1796242020000);
INSERT INTO sales (hotel_id, local_date, ts, concept, room, stay_id, kind, nights, hours, amount, pay, created_by, room_type, company)
  SELECT 'prado', '2026-12-02', 1796242020000, 'Hab. 13 · José Villanueva', '13', s.id, 'hospedaje', 1, 0, 1250, 'Efectivo', NULL, 'Sencilla', NULL
  FROM stays s JOIN rooms r ON r.id = s.room_id WHERE r.hotel_id = 'prado' AND r.number = '13' AND s.guest = 'José Villanueva' AND s.check_in_at = 1796242020000
    AND NOT EXISTS (SELECT 1 FROM sales x WHERE x.stay_id = s.id);

INSERT INTO audit (action, entity, entity_id, detail, ts) SELECT 'carga_reporte', 'reporte', '2026-12-02', '{"hotel":"prado","por":"Brenda"}', 1796241600000
  WHERE NOT EXISTS (SELECT 1 FROM audit WHERE action = 'carga_reporte' AND entity_id = '2026-12-02' AND detail LIKE '%prado%');

-- ===== 2026-12-03 ===== (efectivo L 1,550 · tarjeta L 5,000 · total L 6,550)
-- 2026-12-03 · Hab. 1 · José Salas
INSERT INTO stays (hotel_id, room_id, guest, kind, check_in_at, due_out_at, nights, hours, rate, created_by, room_type, company, checked_out_at, checkout_mode)
  SELECT 'prado', r.id, 'José Salas', 'noche', 1796328000000, 1796403600000, 1, 0, 1400, NULL, 'Sencilla', 'Grupo Comidas', 1796403600000, 'historico'
  FROM rooms r WHERE r.hotel_id = 'prado' AND r.number = '1'
    AND NOT EXISTS (SELECT 1 FROM stays s WHERE s.room_id = r.id AND s.checkout_mode IS NOT 'cancelada' AND s.check_in_at < 1796403600000 AND COALESCE(s.checked_out_at, s.due_out_at) > 1796328000000);
INSERT INTO sales (hotel_id, local_date, ts, concept, room, stay_id, kind, nights, hours, amount, pay, created_by, room_type, company)
  SELECT 'prado', '2026-12-03', 1796328000000, 'Hab. 1 · José Salas · Grupo Comidas', '1', s.id, 'hospedaje', 1, 0, 1400, 'Pendiente', NULL, 'Sencilla', 'Grupo Comidas'
  FROM stays s JOIN rooms r ON r.id = s.room_id WHERE r.hotel_id = 'prado' AND r.number = '1' AND s.guest = 'José Salas' AND s.check_in_at = 1796328000000
    AND NOT EXISTS (SELECT 1 FROM sales x WHERE x.stay_id = s.id);

-- 2026-12-03 · Hab. 3 · Francisco Funez
INSERT INTO stays (hotel_id, room_id, guest, kind, check_in_at, due_out_at, nights, hours, rate, created_by, room_type, company, checked_out_at, checkout_mode)
  SELECT 'prado', r.id, 'Francisco Funez', 'noche', 1796328060000, 1796403600000, 1, 0, 1250, NULL, 'Sencilla', NULL, 1796403600000, 'historico'
  FROM rooms r WHERE r.hotel_id = 'prado' AND r.number = '3'
    AND NOT EXISTS (SELECT 1 FROM stays s WHERE s.room_id = r.id AND s.checkout_mode IS NOT 'cancelada' AND s.check_in_at < 1796403600000 AND COALESCE(s.checked_out_at, s.due_out_at) > 1796328060000);
INSERT INTO sales (hotel_id, local_date, ts, concept, room, stay_id, kind, nights, hours, amount, pay, created_by, room_type, company)
  SELECT 'prado', '2026-12-03', 1796328060000, 'Hab. 3 · Francisco Funez', '3', s.id, 'hospedaje', 1, 0, 1250, 'Tarjeta', NULL, 'Sencilla', NULL
  FROM stays s JOIN rooms r ON r.id = s.room_id WHERE r.hotel_id = 'prado' AND r.number = '3' AND s.guest = 'Francisco Funez' AND s.check_in_at = 1796328060000
    AND NOT EXISTS (SELECT 1 FROM sales x WHERE x.stay_id = s.id);

-- 2026-12-03 · Hab. 4 · Carlos Agüero
INSERT INTO stays (hotel_id, room_id, guest, kind, check_in_at, due_out_at, nights, hours, rate, created_by, room_type, company, checked_out_at, checkout_mode)
  SELECT 'prado', r.id, 'Carlos Agüero', 'noche', 1796328120000, 1796403600000, 1, 0, 1400, NULL, 'Sencilla', 'Grupo Comidas', 1796403600000, 'historico'
  FROM rooms r WHERE r.hotel_id = 'prado' AND r.number = '4'
    AND NOT EXISTS (SELECT 1 FROM stays s WHERE s.room_id = r.id AND s.checkout_mode IS NOT 'cancelada' AND s.check_in_at < 1796403600000 AND COALESCE(s.checked_out_at, s.due_out_at) > 1796328120000);
INSERT INTO sales (hotel_id, local_date, ts, concept, room, stay_id, kind, nights, hours, amount, pay, created_by, room_type, company)
  SELECT 'prado', '2026-12-03', 1796328120000, 'Hab. 4 · Carlos Agüero · Grupo Comidas', '4', s.id, 'hospedaje', 1, 0, 1400, 'Pendiente', NULL, 'Sencilla', 'Grupo Comidas'
  FROM stays s JOIN rooms r ON r.id = s.room_id WHERE r.hotel_id = 'prado' AND r.number = '4' AND s.guest = 'Carlos Agüero' AND s.check_in_at = 1796328120000
    AND NOT EXISTS (SELECT 1 FROM sales x WHERE x.stay_id = s.id);

-- 2026-12-03 · Hab. 6 · Selvin Funez
INSERT INTO stays (hotel_id, room_id, guest, kind, check_in_at, due_out_at, nights, hours, rate, created_by, room_type, company, checked_out_at, checkout_mode)
  SELECT 'prado', r.id, 'Selvin Funez', 'noche', 1796328180000, 1796403600000, 1, 0, 1550, NULL, 'Doble', NULL, 1796403600000, 'historico'
  FROM rooms r WHERE r.hotel_id = 'prado' AND r.number = '6'
    AND NOT EXISTS (SELECT 1 FROM stays s WHERE s.room_id = r.id AND s.checkout_mode IS NOT 'cancelada' AND s.check_in_at < 1796403600000 AND COALESCE(s.checked_out_at, s.due_out_at) > 1796328180000);
INSERT INTO sales (hotel_id, local_date, ts, concept, room, stay_id, kind, nights, hours, amount, pay, created_by, room_type, company)
  SELECT 'prado', '2026-12-03', 1796328180000, 'Hab. 6 · Selvin Funez', '6', s.id, 'hospedaje', 1, 0, 1550, 'Efectivo', NULL, 'Doble', NULL
  FROM stays s JOIN rooms r ON r.id = s.room_id WHERE r.hotel_id = 'prado' AND r.number = '6' AND s.guest = 'Selvin Funez' AND s.check_in_at = 1796328180000
    AND NOT EXISTS (SELECT 1 FROM sales x WHERE x.stay_id = s.id);

-- 2026-12-03 · Hab. 8 · Orlin Regalado
INSERT INTO stays (hotel_id, room_id, guest, kind, check_in_at, due_out_at, nights, hours, rate, created_by, room_type, company, checked_out_at, checkout_mode)
  SELECT 'prado', r.id, 'Orlin Regalado', 'noche', 1796328240000, 1796403600000, 1, 0, 1400, NULL, 'Sencilla', 'Grupo Comidas', 1796403600000, 'historico'
  FROM rooms r WHERE r.hotel_id = 'prado' AND r.number = '8'
    AND NOT EXISTS (SELECT 1 FROM stays s WHERE s.room_id = r.id AND s.checkout_mode IS NOT 'cancelada' AND s.check_in_at < 1796403600000 AND COALESCE(s.checked_out_at, s.due_out_at) > 1796328240000);
INSERT INTO sales (hotel_id, local_date, ts, concept, room, stay_id, kind, nights, hours, amount, pay, created_by, room_type, company)
  SELECT 'prado', '2026-12-03', 1796328240000, 'Hab. 8 · Orlin Regalado · Grupo Comidas', '8', s.id, 'hospedaje', 1, 0, 1400, 'Pendiente', NULL, 'Sencilla', 'Grupo Comidas'
  FROM stays s JOIN rooms r ON r.id = s.room_id WHERE r.hotel_id = 'prado' AND r.number = '8' AND s.guest = 'Orlin Regalado' AND s.check_in_at = 1796328240000
    AND NOT EXISTS (SELECT 1 FROM sales x WHERE x.stay_id = s.id);

-- 2026-12-03 · Hab. 9 · Marvin Cardona
INSERT INTO stays (hotel_id, room_id, guest, kind, check_in_at, due_out_at, nights, hours, rate, created_by, room_type, company, checked_out_at, checkout_mode)
  SELECT 'prado', r.id, 'Marvin Cardona', 'noche', 1796328300000, 1796403600000, 1, 0, 1250, NULL, 'Sencilla', NULL, 1796403600000, 'historico'
  FROM rooms r WHERE r.hotel_id = 'prado' AND r.number = '9'
    AND NOT EXISTS (SELECT 1 FROM stays s WHERE s.room_id = r.id AND s.checkout_mode IS NOT 'cancelada' AND s.check_in_at < 1796403600000 AND COALESCE(s.checked_out_at, s.due_out_at) > 1796328300000);
INSERT INTO sales (hotel_id, local_date, ts, concept, room, stay_id, kind, nights, hours, amount, pay, created_by, room_type, company)
  SELECT 'prado', '2026-12-03', 1796328300000, 'Hab. 9 · Marvin Cardona', '9', s.id, 'hospedaje', 1, 0, 1250, 'Tarjeta', NULL, 'Sencilla', NULL
  FROM stays s JOIN rooms r ON r.id = s.room_id WHERE r.hotel_id = 'prado' AND r.number = '9' AND s.guest = 'Marvin Cardona' AND s.check_in_at = 1796328300000
    AND NOT EXISTS (SELECT 1 FROM sales x WHERE x.stay_id = s.id);

-- 2026-12-03 · Hab. 11 · Edwin Rodríguez
INSERT INTO stays (hotel_id, room_id, guest, kind, check_in_at, due_out_at, nights, hours, rate, created_by, room_type, company, checked_out_at, checkout_mode)
  SELECT 'prado', r.id, 'Edwin Rodríguez', 'noche', 1796328360000, 1796403600000, 1, 0, 1400, NULL, 'Sencilla', 'Grupo Comidas', 1796403600000, 'historico'
  FROM rooms r WHERE r.hotel_id = 'prado' AND r.number = '11'
    AND NOT EXISTS (SELECT 1 FROM stays s WHERE s.room_id = r.id AND s.checkout_mode IS NOT 'cancelada' AND s.check_in_at < 1796403600000 AND COALESCE(s.checked_out_at, s.due_out_at) > 1796328360000);
INSERT INTO sales (hotel_id, local_date, ts, concept, room, stay_id, kind, nights, hours, amount, pay, created_by, room_type, company)
  SELECT 'prado', '2026-12-03', 1796328360000, 'Hab. 11 · Edwin Rodríguez · Grupo Comidas', '11', s.id, 'hospedaje', 1, 0, 1400, 'Pendiente', NULL, 'Sencilla', 'Grupo Comidas'
  FROM stays s JOIN rooms r ON r.id = s.room_id WHERE r.hotel_id = 'prado' AND r.number = '11' AND s.guest = 'Edwin Rodríguez' AND s.check_in_at = 1796328360000
    AND NOT EXISTS (SELECT 1 FROM sales x WHERE x.stay_id = s.id);

-- 2026-12-03 · Hab. 12 · Raúl Fuentes
INSERT INTO stays (hotel_id, room_id, guest, kind, check_in_at, due_out_at, nights, hours, rate, created_by, room_type, company, checked_out_at, checkout_mode)
  SELECT 'prado', r.id, 'Raúl Fuentes', 'noche', 1796328420000, 1796403600000, 1, 0, 1250, NULL, 'Sencilla', NULL, 1796403600000, 'historico'
  FROM rooms r WHERE r.hotel_id = 'prado' AND r.number = '12'
    AND NOT EXISTS (SELECT 1 FROM stays s WHERE s.room_id = r.id AND s.checkout_mode IS NOT 'cancelada' AND s.check_in_at < 1796403600000 AND COALESCE(s.checked_out_at, s.due_out_at) > 1796328420000);
INSERT INTO sales (hotel_id, local_date, ts, concept, room, stay_id, kind, nights, hours, amount, pay, created_by, room_type, company)
  SELECT 'prado', '2026-12-03', 1796328420000, 'Hab. 12 · Raúl Fuentes', '12', s.id, 'hospedaje', 1, 0, 1250, 'Tarjeta', NULL, 'Sencilla', NULL
  FROM stays s JOIN rooms r ON r.id = s.room_id WHERE r.hotel_id = 'prado' AND r.number = '12' AND s.guest = 'Raúl Fuentes' AND s.check_in_at = 1796328420000
    AND NOT EXISTS (SELECT 1 FROM sales x WHERE x.stay_id = s.id);

-- 2026-12-03 · Hab. 13 · Raúl Fuentes
INSERT INTO stays (hotel_id, room_id, guest, kind, check_in_at, due_out_at, nights, hours, rate, created_by, room_type, company, checked_out_at, checkout_mode)
  SELECT 'prado', r.id, 'Raúl Fuentes', 'noche', 1796328480000, 1796403600000, 1, 0, 1250, NULL, 'Sencilla', NULL, 1796403600000, 'historico'
  FROM rooms r WHERE r.hotel_id = 'prado' AND r.number = '13'
    AND NOT EXISTS (SELECT 1 FROM stays s WHERE s.room_id = r.id AND s.checkout_mode IS NOT 'cancelada' AND s.check_in_at < 1796403600000 AND COALESCE(s.checked_out_at, s.due_out_at) > 1796328480000);
INSERT INTO sales (hotel_id, local_date, ts, concept, room, stay_id, kind, nights, hours, amount, pay, created_by, room_type, company)
  SELECT 'prado', '2026-12-03', 1796328480000, 'Hab. 13 · Raúl Fuentes', '13', s.id, 'hospedaje', 1, 0, 1250, 'Tarjeta', NULL, 'Sencilla', NULL
  FROM stays s JOIN rooms r ON r.id = s.room_id WHERE r.hotel_id = 'prado' AND r.number = '13' AND s.guest = 'Raúl Fuentes' AND s.check_in_at = 1796328480000
    AND NOT EXISTS (SELECT 1 FROM sales x WHERE x.stay_id = s.id);

-- 2026-12-03 · Hab. 14 · David Zúniga
INSERT INTO stays (hotel_id, room_id, guest, kind, check_in_at, due_out_at, nights, hours, rate, created_by, room_type, company, checked_out_at, checkout_mode)
  SELECT 'prado', r.id, 'David Zúniga', 'noche', 1796328540000, 1796403600000, 1, 0, 1250, NULL, 'Sencilla', 'Pelsa', 1796403600000, 'historico'
  FROM rooms r WHERE r.hotel_id = 'prado' AND r.number = '14'
    AND NOT EXISTS (SELECT 1 FROM stays s WHERE s.room_id = r.id AND s.checkout_mode IS NOT 'cancelada' AND s.check_in_at < 1796403600000 AND COALESCE(s.checked_out_at, s.due_out_at) > 1796328540000);
INSERT INTO sales (hotel_id, local_date, ts, concept, room, stay_id, kind, nights, hours, amount, pay, created_by, room_type, company)
  SELECT 'prado', '2026-12-03', 1796328540000, 'Hab. 14 · David Zúniga · Pelsa', '14', s.id, 'hospedaje', 1, 0, 1250, 'Pendiente', NULL, 'Sencilla', 'Pelsa'
  FROM stays s JOIN rooms r ON r.id = s.room_id WHERE r.hotel_id = 'prado' AND r.number = '14' AND s.guest = 'David Zúniga' AND s.check_in_at = 1796328540000
    AND NOT EXISTS (SELECT 1 FROM sales x WHERE x.stay_id = s.id);

INSERT INTO audit (action, entity, entity_id, detail, ts) SELECT 'carga_reporte', 'reporte', '2026-12-03', '{"hotel":"prado"}', 1796328000000
  WHERE NOT EXISTS (SELECT 1 FROM audit WHERE action = 'carga_reporte' AND entity_id = '2026-12-03' AND detail LIKE '%prado%');
