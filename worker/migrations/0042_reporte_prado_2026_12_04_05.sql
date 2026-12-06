-- Reportes en papel de Hostal Prado Alto del 04/12 y 05/12/2026 (ya terminados: quedan como historial).
-- 04/12 hab. 13: la agregó el dueño (sencilla, L 1,250 con tarjeta; en el cierre del POS sale el 05/12 00:17). 05/12 hab. 14: por hora L 750 efectivo (dato del dueño).
-- Josefina Canales (04/12): pagó L 4,000 en efectivo; se carga la noche a L 1,000 y L 3,000 aparte hasta confirmar qué noches cubre.
-- Orlin: 3 de 4 reportes dicen 'Orlin Rodríguez'; se corrige 'Orlin Regalado' de la carga anterior.

UPDATE stays SET guest = 'Orlin Rodríguez' WHERE hotel_id = 'prado' AND guest = 'Orlin Regalado';
UPDATE sales SET concept = replace(concept, 'Orlin Regalado', 'Orlin Rodríguez') WHERE hotel_id = 'prado' AND concept LIKE '%Orlin Regalado%';

-- ===== 2026-12-04 ===== (efectivo L 5,950 · tarjeta L 1,250 + hab. 13 L 1,250)
-- 2026-12-04 · Hab. 4 · Carlos Agüero
INSERT INTO stays (hotel_id, room_id, guest, kind, check_in_at, due_out_at, nights, hours, rate, created_by, room_type, company, checked_out_at, checkout_mode)
  SELECT 'prado', r.id, 'Carlos Agüero', 'noche', 1796414400000, 1796490000000, 1, 0, 1400, NULL, 'Sencilla', 'Grupo Comidas', 1796490000000, 'historico'
  FROM rooms r WHERE r.hotel_id = 'prado' AND r.number = '4'
    AND NOT EXISTS (SELECT 1 FROM stays s WHERE s.room_id = r.id AND s.checkout_mode IS NOT 'cancelada' AND s.check_in_at < 1796490000000 AND COALESCE(s.checked_out_at, s.due_out_at) > 1796414400000);
INSERT INTO sales (hotel_id, local_date, ts, concept, room, stay_id, kind, nights, hours, amount, pay, created_by, room_type, company)
  SELECT 'prado', '2026-12-04', 1796414400000, 'Hab. 4 · Carlos Agüero · Grupo Comidas', '4', s.id, 'hospedaje', 1, 0, 1400, 'Pendiente', NULL, 'Sencilla', 'Grupo Comidas'
  FROM stays s JOIN rooms r ON r.id = s.room_id WHERE r.hotel_id = 'prado' AND r.number = '4' AND s.guest = 'Carlos Agüero' AND s.check_in_at = 1796414400000
    AND NOT EXISTS (SELECT 1 FROM sales x WHERE x.stay_id = s.id);

-- 2026-12-04 · Hab. 8 · Orlin Rodríguez
INSERT INTO stays (hotel_id, room_id, guest, kind, check_in_at, due_out_at, nights, hours, rate, created_by, room_type, company, checked_out_at, checkout_mode)
  SELECT 'prado', r.id, 'Orlin Rodríguez', 'noche', 1796414460000, 1796490000000, 1, 0, 1400, NULL, 'Sencilla', 'Grupo Comidas', 1796490000000, 'historico'
  FROM rooms r WHERE r.hotel_id = 'prado' AND r.number = '8'
    AND NOT EXISTS (SELECT 1 FROM stays s WHERE s.room_id = r.id AND s.checkout_mode IS NOT 'cancelada' AND s.check_in_at < 1796490000000 AND COALESCE(s.checked_out_at, s.due_out_at) > 1796414460000);
INSERT INTO sales (hotel_id, local_date, ts, concept, room, stay_id, kind, nights, hours, amount, pay, created_by, room_type, company)
  SELECT 'prado', '2026-12-04', 1796414460000, 'Hab. 8 · Orlin Rodríguez · Grupo Comidas', '8', s.id, 'hospedaje', 1, 0, 1400, 'Pendiente', NULL, 'Sencilla', 'Grupo Comidas'
  FROM stays s JOIN rooms r ON r.id = s.room_id WHERE r.hotel_id = 'prado' AND r.number = '8' AND s.guest = 'Orlin Rodríguez' AND s.check_in_at = 1796414460000
    AND NOT EXISTS (SELECT 1 FROM sales x WHERE x.stay_id = s.id);

-- 2026-12-04 · Hab. 10 · Josefina Canales
INSERT INTO stays (hotel_id, room_id, guest, kind, check_in_at, due_out_at, nights, hours, rate, created_by, room_type, company, checked_out_at, checkout_mode)
  SELECT 'prado', r.id, 'Josefina Canales', 'noche', 1796414520000, 1796490000000, 1, 0, 1000, NULL, 'Sencilla', NULL, 1796490000000, 'historico'
  FROM rooms r WHERE r.hotel_id = 'prado' AND r.number = '10'
    AND NOT EXISTS (SELECT 1 FROM stays s WHERE s.room_id = r.id AND s.checkout_mode IS NOT 'cancelada' AND s.check_in_at < 1796490000000 AND COALESCE(s.checked_out_at, s.due_out_at) > 1796414520000);
INSERT INTO sales (hotel_id, local_date, ts, concept, room, stay_id, kind, nights, hours, amount, pay, created_by, room_type, company)
  SELECT 'prado', '2026-12-04', 1796414520000, 'Hab. 10 · Josefina Canales', '10', s.id, 'hospedaje', 1, 0, 1000, 'Efectivo', NULL, 'Sencilla', NULL
  FROM stays s JOIN rooms r ON r.id = s.room_id WHERE r.hotel_id = 'prado' AND r.number = '10' AND s.guest = 'Josefina Canales' AND s.check_in_at = 1796414520000
    AND NOT EXISTS (SELECT 1 FROM sales x WHERE x.stay_id = s.id);

INSERT INTO sales (hotel_id, local_date, ts, concept, room, stay_id, kind, nights, hours, amount, pay, created_by)
  SELECT 'prado', '2026-12-04', 1796414580000, 'Hab. 10 · Josefina Canales · resto de su pago de L 4,000 (noches por confirmar)', '10', s.id, 'extra', 0, 0, 3000, 'Efectivo', NULL
    FROM stays s JOIN rooms r ON r.id = s.room_id WHERE r.hotel_id = 'prado' AND r.number = '10' AND s.guest = 'Josefina Canales' AND s.check_in_at = 1796414520000
     AND NOT EXISTS (SELECT 1 FROM sales x WHERE x.kind = 'extra' AND x.hotel_id = 'prado' AND x.local_date = '2026-12-04' AND x.room = '10');

-- 2026-12-04 · Hab. 11 · Irene Palacio
INSERT INTO stays (hotel_id, room_id, guest, kind, check_in_at, due_out_at, nights, hours, rate, created_by, room_type, company, checked_out_at, checkout_mode)
  SELECT 'prado', r.id, 'Irene Palacio', 'noche', 1796414580000, 1796490000000, 1, 0, 1250, NULL, 'Sencilla', NULL, 1796490000000, 'historico'
  FROM rooms r WHERE r.hotel_id = 'prado' AND r.number = '11'
    AND NOT EXISTS (SELECT 1 FROM stays s WHERE s.room_id = r.id AND s.checkout_mode IS NOT 'cancelada' AND s.check_in_at < 1796490000000 AND COALESCE(s.checked_out_at, s.due_out_at) > 1796414580000);
INSERT INTO sales (hotel_id, local_date, ts, concept, room, stay_id, kind, nights, hours, amount, pay, created_by, room_type, company)
  SELECT 'prado', '2026-12-04', 1796414580000, 'Hab. 11 · Irene Palacio', '11', s.id, 'hospedaje', 1, 0, 1250, 'Efectivo', NULL, 'Sencilla', NULL
  FROM stays s JOIN rooms r ON r.id = s.room_id WHERE r.hotel_id = 'prado' AND r.number = '11' AND s.guest = 'Irene Palacio' AND s.check_in_at = 1796414580000
    AND NOT EXISTS (SELECT 1 FROM sales x WHERE x.stay_id = s.id);

-- 2026-12-04 · Hab. 12 · Ada Márquez
INSERT INTO stays (hotel_id, room_id, guest, kind, check_in_at, due_out_at, nights, hours, rate, created_by, room_type, company, checked_out_at, checkout_mode)
  SELECT 'prado', r.id, 'Ada Márquez', 'noche', 1796414640000, 1796490000000, 1, 0, 1250, NULL, 'Sencilla', NULL, 1796490000000, 'historico'
  FROM rooms r WHERE r.hotel_id = 'prado' AND r.number = '12'
    AND NOT EXISTS (SELECT 1 FROM stays s WHERE s.room_id = r.id AND s.checkout_mode IS NOT 'cancelada' AND s.check_in_at < 1796490000000 AND COALESCE(s.checked_out_at, s.due_out_at) > 1796414640000);
INSERT INTO sales (hotel_id, local_date, ts, concept, room, stay_id, kind, nights, hours, amount, pay, created_by, room_type, company)
  SELECT 'prado', '2026-12-04', 1796414640000, 'Hab. 12 · Ada Márquez', '12', s.id, 'hospedaje', 1, 0, 1250, 'Tarjeta', NULL, 'Sencilla', NULL
  FROM stays s JOIN rooms r ON r.id = s.room_id WHERE r.hotel_id = 'prado' AND r.number = '12' AND s.guest = 'Ada Márquez' AND s.check_in_at = 1796414640000
    AND NOT EXISTS (SELECT 1 FROM sales x WHERE x.stay_id = s.id);

-- 2026-12-04 · Hab. 13 · Huésped hab. 13
INSERT INTO stays (hotel_id, room_id, guest, kind, check_in_at, due_out_at, nights, hours, rate, created_by, room_type, company, checked_out_at, checkout_mode)
  SELECT 'prado', r.id, 'Huésped hab. 13', 'noche', 1796414700000, 1796490000000, 1, 0, 1250, NULL, 'Sencilla', NULL, 1796490000000, 'historico'
  FROM rooms r WHERE r.hotel_id = 'prado' AND r.number = '13'
    AND NOT EXISTS (SELECT 1 FROM stays s WHERE s.room_id = r.id AND s.checkout_mode IS NOT 'cancelada' AND s.check_in_at < 1796490000000 AND COALESCE(s.checked_out_at, s.due_out_at) > 1796414700000);
INSERT INTO sales (hotel_id, local_date, ts, concept, room, stay_id, kind, nights, hours, amount, pay, created_by, room_type, company)
  SELECT 'prado', '2026-12-04', 1796414700000, 'Hab. 13 · Huésped hab. 13', '13', s.id, 'hospedaje', 1, 0, 1250, 'Tarjeta', NULL, 'Sencilla', NULL
  FROM stays s JOIN rooms r ON r.id = s.room_id WHERE r.hotel_id = 'prado' AND r.number = '13' AND s.guest = 'Huésped hab. 13' AND s.check_in_at = 1796414700000
    AND NOT EXISTS (SELECT 1 FROM sales x WHERE x.stay_id = s.id);

-- 2026-12-04 · Hab. 14 · Don Gustavo
INSERT INTO stays (hotel_id, room_id, guest, kind, check_in_at, due_out_at, nights, hours, rate, created_by, room_type, company, checked_out_at, checkout_mode)
  SELECT 'prado', r.id, 'Don Gustavo', 'noche', 1796414760000, 1796490000000, 1, 0, 700, NULL, 'Sencilla', NULL, 1796490000000, 'historico'
  FROM rooms r WHERE r.hotel_id = 'prado' AND r.number = '14'
    AND NOT EXISTS (SELECT 1 FROM stays s WHERE s.room_id = r.id AND s.checkout_mode IS NOT 'cancelada' AND s.check_in_at < 1796490000000 AND COALESCE(s.checked_out_at, s.due_out_at) > 1796414760000);
INSERT INTO sales (hotel_id, local_date, ts, concept, room, stay_id, kind, nights, hours, amount, pay, created_by, room_type, company)
  SELECT 'prado', '2026-12-04', 1796414760000, 'Hab. 14 · Don Gustavo', '14', s.id, 'hospedaje', 1, 0, 700, 'Efectivo', NULL, 'Sencilla', NULL
  FROM stays s JOIN rooms r ON r.id = s.room_id WHERE r.hotel_id = 'prado' AND r.number = '14' AND s.guest = 'Don Gustavo' AND s.check_in_at = 1796414760000
    AND NOT EXISTS (SELECT 1 FROM sales x WHERE x.stay_id = s.id);

INSERT INTO audit (action, entity, entity_id, detail, ts) SELECT 'carga_reporte', 'reporte', '2026-12-04', '{"hotel":"prado","por":"Brenda"}', 1796414400000
  WHERE NOT EXISTS (SELECT 1 FROM audit WHERE action = 'carga_reporte' AND entity_id = '2026-12-04' AND detail LIKE '%prado%');

-- ===== 2026-12-05 ===== (tarjeta L 3,400 + hab. 6 L 1,550 · efectivo hab. 14 L 750)
-- 2026-12-05 · Hab. 4 · Carlos Agüero
INSERT INTO stays (hotel_id, room_id, guest, kind, check_in_at, due_out_at, nights, hours, rate, created_by, room_type, company, checked_out_at, checkout_mode)
  SELECT 'prado', r.id, 'Carlos Agüero', 'noche', 1796500800000, 1796576400000, 1, 0, 1400, NULL, 'Sencilla', 'Grupo Comidas', 1796576400000, 'historico'
  FROM rooms r WHERE r.hotel_id = 'prado' AND r.number = '4'
    AND NOT EXISTS (SELECT 1 FROM stays s WHERE s.room_id = r.id AND s.checkout_mode IS NOT 'cancelada' AND s.check_in_at < 1796576400000 AND COALESCE(s.checked_out_at, s.due_out_at) > 1796500800000);
INSERT INTO sales (hotel_id, local_date, ts, concept, room, stay_id, kind, nights, hours, amount, pay, created_by, room_type, company)
  SELECT 'prado', '2026-12-05', 1796500800000, 'Hab. 4 · Carlos Agüero · Grupo Comidas', '4', s.id, 'hospedaje', 1, 0, 1400, 'Pendiente', NULL, 'Sencilla', 'Grupo Comidas'
  FROM stays s JOIN rooms r ON r.id = s.room_id WHERE r.hotel_id = 'prado' AND r.number = '4' AND s.guest = 'Carlos Agüero' AND s.check_in_at = 1796500800000
    AND NOT EXISTS (SELECT 1 FROM sales x WHERE x.stay_id = s.id);

-- 2026-12-05 · Hab. 6 · José Paredes
INSERT INTO stays (hotel_id, room_id, guest, kind, check_in_at, due_out_at, nights, hours, rate, created_by, room_type, company, checked_out_at, checkout_mode)
  SELECT 'prado', r.id, 'José Paredes', 'noche', 1796500860000, 1796576400000, 1, 0, 1550, NULL, 'Doble', NULL, 1796576400000, 'historico'
  FROM rooms r WHERE r.hotel_id = 'prado' AND r.number = '6'
    AND NOT EXISTS (SELECT 1 FROM stays s WHERE s.room_id = r.id AND s.checkout_mode IS NOT 'cancelada' AND s.check_in_at < 1796576400000 AND COALESCE(s.checked_out_at, s.due_out_at) > 1796500860000);
INSERT INTO sales (hotel_id, local_date, ts, concept, room, stay_id, kind, nights, hours, amount, pay, created_by, room_type, company)
  SELECT 'prado', '2026-12-05', 1796500860000, 'Hab. 6 · José Paredes', '6', s.id, 'hospedaje', 1, 0, 1550, 'Tarjeta', NULL, 'Doble', NULL
  FROM stays s JOIN rooms r ON r.id = s.room_id WHERE r.hotel_id = 'prado' AND r.number = '6' AND s.guest = 'José Paredes' AND s.check_in_at = 1796500860000
    AND NOT EXISTS (SELECT 1 FROM sales x WHERE x.stay_id = s.id);

-- 2026-12-05 · Hab. 8 · Orlin Rodríguez
INSERT INTO stays (hotel_id, room_id, guest, kind, check_in_at, due_out_at, nights, hours, rate, created_by, room_type, company, checked_out_at, checkout_mode)
  SELECT 'prado', r.id, 'Orlin Rodríguez', 'noche', 1796500920000, 1796576400000, 1, 0, 1400, NULL, 'Sencilla', 'Grupo Comidas', 1796576400000, 'historico'
  FROM rooms r WHERE r.hotel_id = 'prado' AND r.number = '8'
    AND NOT EXISTS (SELECT 1 FROM stays s WHERE s.room_id = r.id AND s.checkout_mode IS NOT 'cancelada' AND s.check_in_at < 1796576400000 AND COALESCE(s.checked_out_at, s.due_out_at) > 1796500920000);
INSERT INTO sales (hotel_id, local_date, ts, concept, room, stay_id, kind, nights, hours, amount, pay, created_by, room_type, company)
  SELECT 'prado', '2026-12-05', 1796500920000, 'Hab. 8 · Orlin Rodríguez · Grupo Comidas', '8', s.id, 'hospedaje', 1, 0, 1400, 'Pendiente', NULL, 'Sencilla', 'Grupo Comidas'
  FROM stays s JOIN rooms r ON r.id = s.room_id WHERE r.hotel_id = 'prado' AND r.number = '8' AND s.guest = 'Orlin Rodríguez' AND s.check_in_at = 1796500920000
    AND NOT EXISTS (SELECT 1 FROM sales x WHERE x.stay_id = s.id);

-- 2026-12-05 · Hab. 9 · Rigoberto
INSERT INTO stays (hotel_id, room_id, guest, kind, check_in_at, due_out_at, nights, hours, rate, created_by, room_type, company, checked_out_at, checkout_mode)
  SELECT 'prado', r.id, 'Rigoberto', 'noche', 1796500980000, 1796576400000, 1, 0, 1250, NULL, 'Sencilla', NULL, 1796576400000, 'historico'
  FROM rooms r WHERE r.hotel_id = 'prado' AND r.number = '9'
    AND NOT EXISTS (SELECT 1 FROM stays s WHERE s.room_id = r.id AND s.checkout_mode IS NOT 'cancelada' AND s.check_in_at < 1796576400000 AND COALESCE(s.checked_out_at, s.due_out_at) > 1796500980000);
INSERT INTO sales (hotel_id, local_date, ts, concept, room, stay_id, kind, nights, hours, amount, pay, created_by, room_type, company)
  SELECT 'prado', '2026-12-05', 1796500980000, 'Hab. 9 · Rigoberto', '9', s.id, 'hospedaje', 1, 0, 1250, 'Tarjeta', NULL, 'Sencilla', NULL
  FROM stays s JOIN rooms r ON r.id = s.room_id WHERE r.hotel_id = 'prado' AND r.number = '9' AND s.guest = 'Rigoberto' AND s.check_in_at = 1796500980000
    AND NOT EXISTS (SELECT 1 FROM sales x WHERE x.stay_id = s.id);

-- 2026-12-05 · Hab. 11 · Alejandro Reyes
INSERT INTO stays (hotel_id, room_id, guest, kind, check_in_at, due_out_at, nights, hours, rate, created_by, room_type, company, checked_out_at, checkout_mode)
  SELECT 'prado', r.id, 'Alejandro Reyes', 'noche', 1796501040000, 1796576400000, 1, 0, 1250, NULL, 'Sencilla', NULL, 1796576400000, 'historico'
  FROM rooms r WHERE r.hotel_id = 'prado' AND r.number = '11'
    AND NOT EXISTS (SELECT 1 FROM stays s WHERE s.room_id = r.id AND s.checkout_mode IS NOT 'cancelada' AND s.check_in_at < 1796576400000 AND COALESCE(s.checked_out_at, s.due_out_at) > 1796501040000);
INSERT INTO sales (hotel_id, local_date, ts, concept, room, stay_id, kind, nights, hours, amount, pay, created_by, room_type, company)
  SELECT 'prado', '2026-12-05', 1796501040000, 'Hab. 11 · Alejandro Reyes', '11', s.id, 'hospedaje', 1, 0, 1250, 'Tarjeta', NULL, 'Sencilla', NULL
  FROM stays s JOIN rooms r ON r.id = s.room_id WHERE r.hotel_id = 'prado' AND r.number = '11' AND s.guest = 'Alejandro Reyes' AND s.check_in_at = 1796501040000
    AND NOT EXISTS (SELECT 1 FROM sales x WHERE x.stay_id = s.id);

-- 2026-12-05 · Hab. 12 · Ada Márquez
INSERT INTO stays (hotel_id, room_id, guest, kind, check_in_at, due_out_at, nights, hours, rate, created_by, room_type, company, checked_out_at, checkout_mode)
  SELECT 'prado', r.id, 'Ada Márquez', 'noche', 1796501100000, 1796576400000, 1, 0, 900, NULL, 'Sencilla', NULL, 1796576400000, 'historico'
  FROM rooms r WHERE r.hotel_id = 'prado' AND r.number = '12'
    AND NOT EXISTS (SELECT 1 FROM stays s WHERE s.room_id = r.id AND s.checkout_mode IS NOT 'cancelada' AND s.check_in_at < 1796576400000 AND COALESCE(s.checked_out_at, s.due_out_at) > 1796501100000);
INSERT INTO sales (hotel_id, local_date, ts, concept, room, stay_id, kind, nights, hours, amount, pay, created_by, room_type, company)
  SELECT 'prado', '2026-12-05', 1796501100000, 'Hab. 12 · Ada Márquez', '12', s.id, 'hospedaje', 1, 0, 900, 'Tarjeta', NULL, 'Sencilla', NULL
  FROM stays s JOIN rooms r ON r.id = s.room_id WHERE r.hotel_id = 'prado' AND r.number = '12' AND s.guest = 'Ada Márquez' AND s.check_in_at = 1796501100000
    AND NOT EXISTS (SELECT 1 FROM sales x WHERE x.stay_id = s.id);

-- 2026-12-05 · Hab. 14 · Huésped hab. 14
INSERT INTO stays (hotel_id, room_id, guest, kind, check_in_at, due_out_at, nights, hours, rate, created_by, room_type, company, checked_out_at, checkout_mode)
  SELECT 'prado', r.id, 'Huésped hab. 14', 'hora', 1796508000000, 1796518800000, 0, 0, NULL, NULL, 'Sencilla', NULL, 1796518800000, 'historico'
  FROM rooms r WHERE r.hotel_id = 'prado' AND r.number = '14'
    AND NOT EXISTS (SELECT 1 FROM stays s WHERE s.room_id = r.id AND s.checkout_mode IS NOT 'cancelada' AND s.check_in_at < 1796518800000 AND COALESCE(s.checked_out_at, s.due_out_at) > 1796508000000);
INSERT INTO sales (hotel_id, local_date, ts, concept, room, stay_id, kind, nights, hours, amount, pay, created_by, room_type, company)
  SELECT 'prado', '2026-12-05', 1796508000000, 'Hab. 14 · Huésped hab. 14 (por hora)', '14', s.id, 'hora', 0, 0, 750, 'Efectivo', NULL, 'Sencilla', NULL
  FROM stays s JOIN rooms r ON r.id = s.room_id WHERE r.hotel_id = 'prado' AND r.number = '14' AND s.guest = 'Huésped hab. 14' AND s.check_in_at = 1796508000000
    AND NOT EXISTS (SELECT 1 FROM sales x WHERE x.stay_id = s.id);

INSERT INTO audit (action, entity, entity_id, detail, ts) SELECT 'carga_reporte', 'reporte', '2026-12-05', '{"hotel":"prado"}', 1796500800000
  WHERE NOT EXISTS (SELECT 1 FROM audit WHERE action = 'carga_reporte' AND entity_id = '2026-12-05' AND detail LIKE '%prado%');
