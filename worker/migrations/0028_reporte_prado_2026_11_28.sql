-- Reporte en papel de Hostal Prado Alto del 28/11/2026 (Brenda). Nombres con iniciales porque el repositorio es público.
-- Huéspedes en la habitación ahora: quedan ocupando y salen el 29/11 a las 11:00.
-- No se carga una habitación ocupada o que ya tenga otra estadía en esas fechas (si recepción ya la registró en la app).

-- Hab. 6
INSERT INTO stays (hotel_id, room_id, guest, kind, check_in_at, due_out_at, nights, hours, rate, created_by, room_type, company)
  SELECT 'prado', r.id, 'Gerson D.', 'noche', 1795896000000, 1795971600000, 1, 0, 1550, NULL, 'Doble', NULL
  FROM rooms r WHERE r.hotel_id = 'prado' AND r.number = '6' AND r.status = 'libre' AND r.current_stay_id IS NULL
    AND NOT EXISTS (SELECT 1 FROM stays s WHERE s.room_id = r.id AND s.checkout_mode IS NOT 'cancelada' AND s.check_in_at < 1795971600000 AND COALESCE(s.checked_out_at, s.due_out_at) > 1795896000000);
INSERT INTO sales (hotel_id, local_date, ts, concept, room, stay_id, kind, nights, hours, amount, pay, created_by, room_type, company)
  SELECT 'prado', '2026-11-28', 1795896000000, 'Hab. 6 · Gerson D.', '6', s.id, 'hospedaje', 1, 0, 1550, 'Efectivo', NULL, 'Doble', NULL
  FROM stays s JOIN rooms r ON r.id = s.room_id WHERE r.hotel_id = 'prado' AND r.number = '6' AND s.guest = 'Gerson D.' AND s.check_in_at = 1795896000000
    AND NOT EXISTS (SELECT 1 FROM sales x WHERE x.stay_id = s.id);
UPDATE rooms SET status = 'ocupada', updated_at = 1795896000000,
  current_stay_id = (SELECT s.id FROM stays s WHERE s.room_id = rooms.id AND s.guest = 'Gerson D.' AND s.check_in_at = 1795896000000)
  WHERE hotel_id = 'prado' AND number = '6' AND status = 'libre' AND current_stay_id IS NULL
    AND EXISTS (SELECT 1 FROM stays s WHERE s.room_id = rooms.id AND s.guest = 'Gerson D.' AND s.check_in_at = 1795896000000 AND s.checked_out_at IS NULL);

-- Hab. 9
INSERT INTO stays (hotel_id, room_id, guest, kind, check_in_at, due_out_at, nights, hours, rate, created_by, room_type, company)
  SELECT 'prado', r.id, 'Cinia B.', 'noche', 1795896060000, 1795971600000, 1, 0, 1250, NULL, 'Sencilla', NULL
  FROM rooms r WHERE r.hotel_id = 'prado' AND r.number = '9' AND r.status = 'libre' AND r.current_stay_id IS NULL
    AND NOT EXISTS (SELECT 1 FROM stays s WHERE s.room_id = r.id AND s.checkout_mode IS NOT 'cancelada' AND s.check_in_at < 1795971600000 AND COALESCE(s.checked_out_at, s.due_out_at) > 1795896060000);
INSERT INTO sales (hotel_id, local_date, ts, concept, room, stay_id, kind, nights, hours, amount, pay, created_by, room_type, company)
  SELECT 'prado', '2026-11-28', 1795896060000, 'Hab. 9 · Cinia B.', '9', s.id, 'hospedaje', 1, 0, 1250, 'Tarjeta', NULL, 'Sencilla', NULL
  FROM stays s JOIN rooms r ON r.id = s.room_id WHERE r.hotel_id = 'prado' AND r.number = '9' AND s.guest = 'Cinia B.' AND s.check_in_at = 1795896060000
    AND NOT EXISTS (SELECT 1 FROM sales x WHERE x.stay_id = s.id);
UPDATE rooms SET status = 'ocupada', updated_at = 1795896060000,
  current_stay_id = (SELECT s.id FROM stays s WHERE s.room_id = rooms.id AND s.guest = 'Cinia B.' AND s.check_in_at = 1795896060000)
  WHERE hotel_id = 'prado' AND number = '9' AND status = 'libre' AND current_stay_id IS NULL
    AND EXISTS (SELECT 1 FROM stays s WHERE s.room_id = rooms.id AND s.guest = 'Cinia B.' AND s.check_in_at = 1795896060000 AND s.checked_out_at IS NULL);

-- Hab. 11
INSERT INTO stays (hotel_id, room_id, guest, kind, check_in_at, due_out_at, nights, hours, rate, created_by, room_type, company)
  SELECT 'prado', r.id, 'Edwin R.', 'noche', 1795896120000, 1795971600000, 1, 0, 1400, NULL, 'Sencilla', 'Grupo Comidas'
  FROM rooms r WHERE r.hotel_id = 'prado' AND r.number = '11' AND r.status = 'libre' AND r.current_stay_id IS NULL
    AND NOT EXISTS (SELECT 1 FROM stays s WHERE s.room_id = r.id AND s.checkout_mode IS NOT 'cancelada' AND s.check_in_at < 1795971600000 AND COALESCE(s.checked_out_at, s.due_out_at) > 1795896120000);
INSERT INTO sales (hotel_id, local_date, ts, concept, room, stay_id, kind, nights, hours, amount, pay, created_by, room_type, company)
  SELECT 'prado', '2026-11-28', 1795896120000, 'Hab. 11 · Edwin R. · Grupo Comidas', '11', s.id, 'hospedaje', 1, 0, 1400, 'Pendiente', NULL, 'Sencilla', 'Grupo Comidas'
  FROM stays s JOIN rooms r ON r.id = s.room_id WHERE r.hotel_id = 'prado' AND r.number = '11' AND s.guest = 'Edwin R.' AND s.check_in_at = 1795896120000
    AND NOT EXISTS (SELECT 1 FROM sales x WHERE x.stay_id = s.id);
UPDATE rooms SET status = 'ocupada', updated_at = 1795896120000,
  current_stay_id = (SELECT s.id FROM stays s WHERE s.room_id = rooms.id AND s.guest = 'Edwin R.' AND s.check_in_at = 1795896120000)
  WHERE hotel_id = 'prado' AND number = '11' AND status = 'libre' AND current_stay_id IS NULL
    AND EXISTS (SELECT 1 FROM stays s WHERE s.room_id = rooms.id AND s.guest = 'Edwin R.' AND s.check_in_at = 1795896120000 AND s.checked_out_at IS NULL);

-- Hab. 12
INSERT INTO stays (hotel_id, room_id, guest, kind, check_in_at, due_out_at, nights, hours, rate, created_by, room_type, company)
  SELECT 'prado', r.id, 'Erick S.', 'noche', 1795896180000, 1795971600000, 1, 0, 1250, NULL, 'Sencilla', NULL
  FROM rooms r WHERE r.hotel_id = 'prado' AND r.number = '12' AND r.status = 'libre' AND r.current_stay_id IS NULL
    AND NOT EXISTS (SELECT 1 FROM stays s WHERE s.room_id = r.id AND s.checkout_mode IS NOT 'cancelada' AND s.check_in_at < 1795971600000 AND COALESCE(s.checked_out_at, s.due_out_at) > 1795896180000);
INSERT INTO sales (hotel_id, local_date, ts, concept, room, stay_id, kind, nights, hours, amount, pay, created_by, room_type, company)
  SELECT 'prado', '2026-11-28', 1795896180000, 'Hab. 12 · Erick S.', '12', s.id, 'hospedaje', 1, 0, 1250, 'Tarjeta', NULL, 'Sencilla', NULL
  FROM stays s JOIN rooms r ON r.id = s.room_id WHERE r.hotel_id = 'prado' AND r.number = '12' AND s.guest = 'Erick S.' AND s.check_in_at = 1795896180000
    AND NOT EXISTS (SELECT 1 FROM sales x WHERE x.stay_id = s.id);
UPDATE rooms SET status = 'ocupada', updated_at = 1795896180000,
  current_stay_id = (SELECT s.id FROM stays s WHERE s.room_id = rooms.id AND s.guest = 'Erick S.' AND s.check_in_at = 1795896180000)
  WHERE hotel_id = 'prado' AND number = '12' AND status = 'libre' AND current_stay_id IS NULL
    AND EXISTS (SELECT 1 FROM stays s WHERE s.room_id = rooms.id AND s.guest = 'Erick S.' AND s.check_in_at = 1795896180000 AND s.checked_out_at IS NULL);

-- Hab. 14
INSERT INTO stays (hotel_id, room_id, guest, kind, check_in_at, due_out_at, nights, hours, rate, created_by, room_type, company)
  SELECT 'prado', r.id, 'Drebyn A.', 'noche', 1795896240000, 1795971600000, 1, 0, 750, NULL, 'Sencilla', NULL
  FROM rooms r WHERE r.hotel_id = 'prado' AND r.number = '14' AND r.status = 'libre' AND r.current_stay_id IS NULL
    AND NOT EXISTS (SELECT 1 FROM stays s WHERE s.room_id = r.id AND s.checkout_mode IS NOT 'cancelada' AND s.check_in_at < 1795971600000 AND COALESCE(s.checked_out_at, s.due_out_at) > 1795896240000);
INSERT INTO sales (hotel_id, local_date, ts, concept, room, stay_id, kind, nights, hours, amount, pay, created_by, room_type, company)
  SELECT 'prado', '2026-11-28', 1795896240000, 'Hab. 14 · Drebyn A.', '14', s.id, 'hospedaje', 1, 0, 750, 'Efectivo', NULL, 'Sencilla', NULL
  FROM stays s JOIN rooms r ON r.id = s.room_id WHERE r.hotel_id = 'prado' AND r.number = '14' AND s.guest = 'Drebyn A.' AND s.check_in_at = 1795896240000
    AND NOT EXISTS (SELECT 1 FROM sales x WHERE x.stay_id = s.id);
UPDATE rooms SET status = 'ocupada', updated_at = 1795896240000,
  current_stay_id = (SELECT s.id FROM stays s WHERE s.room_id = rooms.id AND s.guest = 'Drebyn A.' AND s.check_in_at = 1795896240000)
  WHERE hotel_id = 'prado' AND number = '14' AND status = 'libre' AND current_stay_id IS NULL
    AND EXISTS (SELECT 1 FROM stays s WHERE s.room_id = rooms.id AND s.guest = 'Drebyn A.' AND s.check_in_at = 1795896240000 AND s.checked_out_at IS NULL);

INSERT INTO audit (action, entity, entity_id, detail, ts) SELECT 'carga_reporte', 'reporte', '2026-11-28', '{"hotel":"prado","por":"Brenda"}', 1795896000000
  WHERE NOT EXISTS (SELECT 1 FROM audit WHERE action = 'carga_reporte' AND entity_id = '2026-11-28' AND detail LIKE '%prado%');
