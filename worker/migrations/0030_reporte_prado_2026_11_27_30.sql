-- Reportes en papel de Hostal Prado Alto del 27, 29 y 30/11/2026.
-- 27 y 29: noches pasadas (histórico). 30: huéspedes en la habitación ahora, salen el 01/12 a las 11:00.
-- No se carga una habitación que ya tenga otra estadía en esas fechas (si recepción ya la registró en la app).

-- ===== 2026-11-27 =====
-- 2026-11-27 · Hab. 8
INSERT INTO stays (hotel_id, room_id, guest, kind, check_in_at, due_out_at, nights, hours, rate, created_by, room_type, company, checked_out_at, checkout_mode)
  SELECT 'prado', r.id, 'Zabaleta', 'noche', 1795809600000, 1795885200000, 1, 0, 1250, NULL, 'Sencilla', NULL, 1795885200000, 'historico'
  FROM rooms r WHERE r.hotel_id = 'prado' AND r.number = '8'
    AND NOT EXISTS (SELECT 1 FROM stays s WHERE s.room_id = r.id AND s.checkout_mode IS NOT 'cancelada' AND s.check_in_at < 1795885200000 AND COALESCE(s.checked_out_at, s.due_out_at) > 1795809600000);
INSERT INTO sales (hotel_id, local_date, ts, concept, room, stay_id, kind, nights, hours, amount, pay, created_by, room_type, company)
  SELECT 'prado', '2026-11-27', 1795809600000, 'Hab. 8 · Zabaleta', '8', s.id, 'hospedaje', 1, 0, 1250, 'Pendiente', NULL, 'Sencilla', NULL
  FROM stays s JOIN rooms r ON r.id = s.room_id WHERE r.hotel_id = 'prado' AND r.number = '8' AND s.guest = 'Zabaleta' AND s.check_in_at = 1795809600000
    AND NOT EXISTS (SELECT 1 FROM sales x WHERE x.stay_id = s.id);

-- 2026-11-27 · Hab. 9
INSERT INTO stays (hotel_id, room_id, guest, kind, check_in_at, due_out_at, nights, hours, rate, created_by, room_type, company, checked_out_at, checkout_mode)
  SELECT 'prado', r.id, 'Rubén Reyes', 'noche', 1795809660000, 1795885200000, 1, 0, 1400, NULL, 'Sencilla', 'Emsula', 1795885200000, 'historico'
  FROM rooms r WHERE r.hotel_id = 'prado' AND r.number = '9'
    AND NOT EXISTS (SELECT 1 FROM stays s WHERE s.room_id = r.id AND s.checkout_mode IS NOT 'cancelada' AND s.check_in_at < 1795885200000 AND COALESCE(s.checked_out_at, s.due_out_at) > 1795809660000);
INSERT INTO sales (hotel_id, local_date, ts, concept, room, stay_id, kind, nights, hours, amount, pay, created_by, room_type, company)
  SELECT 'prado', '2026-11-27', 1795809660000, 'Hab. 9 · Rubén Reyes · Emsula', '9', s.id, 'hospedaje', 1, 0, 1400, 'Pendiente', NULL, 'Sencilla', 'Emsula'
  FROM stays s JOIN rooms r ON r.id = s.room_id WHERE r.hotel_id = 'prado' AND r.number = '9' AND s.guest = 'Rubén Reyes' AND s.check_in_at = 1795809660000
    AND NOT EXISTS (SELECT 1 FROM sales x WHERE x.stay_id = s.id);

-- 2026-11-27 · Hab. 11
INSERT INTO stays (hotel_id, room_id, guest, kind, check_in_at, due_out_at, nights, hours, rate, created_by, room_type, company, checked_out_at, checkout_mode)
  SELECT 'prado', r.id, 'Edwin Rodríguez', 'noche', 1795809720000, 1795885200000, 1, 0, 1400, NULL, 'Sencilla', 'Grupo Comidas', 1795885200000, 'historico'
  FROM rooms r WHERE r.hotel_id = 'prado' AND r.number = '11'
    AND NOT EXISTS (SELECT 1 FROM stays s WHERE s.room_id = r.id AND s.checkout_mode IS NOT 'cancelada' AND s.check_in_at < 1795885200000 AND COALESCE(s.checked_out_at, s.due_out_at) > 1795809720000);
INSERT INTO sales (hotel_id, local_date, ts, concept, room, stay_id, kind, nights, hours, amount, pay, created_by, room_type, company)
  SELECT 'prado', '2026-11-27', 1795809720000, 'Hab. 11 · Edwin Rodríguez · Grupo Comidas', '11', s.id, 'hospedaje', 1, 0, 1400, 'Pendiente', NULL, 'Sencilla', 'Grupo Comidas'
  FROM stays s JOIN rooms r ON r.id = s.room_id WHERE r.hotel_id = 'prado' AND r.number = '11' AND s.guest = 'Edwin Rodríguez' AND s.check_in_at = 1795809720000
    AND NOT EXISTS (SELECT 1 FROM sales x WHERE x.stay_id = s.id);

-- 2026-11-27 · Hab. 12
INSERT INTO stays (hotel_id, room_id, guest, kind, check_in_at, due_out_at, nights, hours, rate, created_by, room_type, company, checked_out_at, checkout_mode)
  SELECT 'prado', r.id, 'Nelson López', 'noche', 1795809780000, 1795885200000, 1, 0, 1400, NULL, 'Sencilla', 'Grupo Comidas', 1795885200000, 'historico'
  FROM rooms r WHERE r.hotel_id = 'prado' AND r.number = '12'
    AND NOT EXISTS (SELECT 1 FROM stays s WHERE s.room_id = r.id AND s.checkout_mode IS NOT 'cancelada' AND s.check_in_at < 1795885200000 AND COALESCE(s.checked_out_at, s.due_out_at) > 1795809780000);
INSERT INTO sales (hotel_id, local_date, ts, concept, room, stay_id, kind, nights, hours, amount, pay, created_by, room_type, company)
  SELECT 'prado', '2026-11-27', 1795809780000, 'Hab. 12 · Nelson López · Grupo Comidas', '12', s.id, 'hospedaje', 1, 0, 1400, 'Pendiente', NULL, 'Sencilla', 'Grupo Comidas'
  FROM stays s JOIN rooms r ON r.id = s.room_id WHERE r.hotel_id = 'prado' AND r.number = '12' AND s.guest = 'Nelson López' AND s.check_in_at = 1795809780000
    AND NOT EXISTS (SELECT 1 FROM sales x WHERE x.stay_id = s.id);

INSERT INTO audit (action, entity, entity_id, detail, ts) SELECT 'carga_reporte', 'reporte', '2026-11-27', '{"hotel":"prado"}', 1795809600000
  WHERE NOT EXISTS (SELECT 1 FROM audit WHERE action = 'carga_reporte' AND entity_id = '2026-11-27' AND detail LIKE '%prado%');

-- ===== 2026-11-29 =====
-- 2026-11-29 · Hab. 8
INSERT INTO stays (hotel_id, room_id, guest, kind, check_in_at, due_out_at, nights, hours, rate, created_by, room_type, company, checked_out_at, checkout_mode)
  SELECT 'prado', r.id, 'Zabaleta', 'noche', 1795982400000, 1796058000000, 1, 0, 1250, NULL, 'Sencilla', NULL, 1796058000000, 'historico'
  FROM rooms r WHERE r.hotel_id = 'prado' AND r.number = '8'
    AND NOT EXISTS (SELECT 1 FROM stays s WHERE s.room_id = r.id AND s.checkout_mode IS NOT 'cancelada' AND s.check_in_at < 1796058000000 AND COALESCE(s.checked_out_at, s.due_out_at) > 1795982400000);
INSERT INTO sales (hotel_id, local_date, ts, concept, room, stay_id, kind, nights, hours, amount, pay, created_by, room_type, company)
  SELECT 'prado', '2026-11-29', 1795982400000, 'Hab. 8 · Zabaleta', '8', s.id, 'hospedaje', 1, 0, 1250, 'Tarjeta', NULL, 'Sencilla', NULL
  FROM stays s JOIN rooms r ON r.id = s.room_id WHERE r.hotel_id = 'prado' AND r.number = '8' AND s.guest = 'Zabaleta' AND s.check_in_at = 1795982400000
    AND NOT EXISTS (SELECT 1 FROM sales x WHERE x.stay_id = s.id);

-- 2026-11-29 · Hab. 9
INSERT INTO stays (hotel_id, room_id, guest, kind, check_in_at, due_out_at, nights, hours, rate, created_by, room_type, company, checked_out_at, checkout_mode)
  SELECT 'prado', r.id, 'Cinia Benítez', 'noche', 1795982460000, 1796058000000, 1, 0, 1300, NULL, 'Sencilla', NULL, 1796058000000, 'historico'
  FROM rooms r WHERE r.hotel_id = 'prado' AND r.number = '9'
    AND NOT EXISTS (SELECT 1 FROM stays s WHERE s.room_id = r.id AND s.checkout_mode IS NOT 'cancelada' AND s.check_in_at < 1796058000000 AND COALESCE(s.checked_out_at, s.due_out_at) > 1795982460000);
INSERT INTO sales (hotel_id, local_date, ts, concept, room, stay_id, kind, nights, hours, amount, pay, created_by, room_type, company)
  SELECT 'prado', '2026-11-29', 1795982460000, 'Hab. 9 · Cinia Benítez', '9', s.id, 'hospedaje', 1, 0, 1300, 'Tarjeta', NULL, 'Sencilla', NULL
  FROM stays s JOIN rooms r ON r.id = s.room_id WHERE r.hotel_id = 'prado' AND r.number = '9' AND s.guest = 'Cinia Benítez' AND s.check_in_at = 1795982460000
    AND NOT EXISTS (SELECT 1 FROM sales x WHERE x.stay_id = s.id);

-- 2026-11-29 · Hab. 11
INSERT INTO stays (hotel_id, room_id, guest, kind, check_in_at, due_out_at, nights, hours, rate, created_by, room_type, company, checked_out_at, checkout_mode)
  SELECT 'prado', r.id, 'Edwin Rodríguez', 'noche', 1795982520000, 1796058000000, 1, 0, 1400, NULL, 'Sencilla', 'Grupo Comidas', 1796058000000, 'historico'
  FROM rooms r WHERE r.hotel_id = 'prado' AND r.number = '11'
    AND NOT EXISTS (SELECT 1 FROM stays s WHERE s.room_id = r.id AND s.checkout_mode IS NOT 'cancelada' AND s.check_in_at < 1796058000000 AND COALESCE(s.checked_out_at, s.due_out_at) > 1795982520000);
INSERT INTO sales (hotel_id, local_date, ts, concept, room, stay_id, kind, nights, hours, amount, pay, created_by, room_type, company)
  SELECT 'prado', '2026-11-29', 1795982520000, 'Hab. 11 · Edwin Rodríguez · Grupo Comidas', '11', s.id, 'hospedaje', 1, 0, 1400, 'Pendiente', NULL, 'Sencilla', 'Grupo Comidas'
  FROM stays s JOIN rooms r ON r.id = s.room_id WHERE r.hotel_id = 'prado' AND r.number = '11' AND s.guest = 'Edwin Rodríguez' AND s.check_in_at = 1795982520000
    AND NOT EXISTS (SELECT 1 FROM sales x WHERE x.stay_id = s.id);

-- 2026-11-29 · Hab. 14
INSERT INTO stays (hotel_id, room_id, guest, kind, check_in_at, due_out_at, nights, hours, rate, created_by, room_type, company, checked_out_at, checkout_mode)
  SELECT 'prado', r.id, 'Cristopher', 'hora', 1795982580000, 1795993380000, 0, 0, NULL, NULL, 'Sencilla', NULL, 1795993380000, 'historico'
  FROM rooms r WHERE r.hotel_id = 'prado' AND r.number = '14'
    AND NOT EXISTS (SELECT 1 FROM stays s WHERE s.room_id = r.id AND s.checkout_mode IS NOT 'cancelada' AND s.check_in_at < 1795993380000 AND COALESCE(s.checked_out_at, s.due_out_at) > 1795982580000);
INSERT INTO sales (hotel_id, local_date, ts, concept, room, stay_id, kind, nights, hours, amount, pay, created_by, room_type, company)
  SELECT 'prado', '2026-11-29', 1795982580000, 'Hab. 14 · Cristopher (por hora)', '14', s.id, 'hora', 0, 0, 750, 'Tarjeta', NULL, 'Sencilla', NULL
  FROM stays s JOIN rooms r ON r.id = s.room_id WHERE r.hotel_id = 'prado' AND r.number = '14' AND s.guest = 'Cristopher' AND s.check_in_at = 1795982580000
    AND NOT EXISTS (SELECT 1 FROM sales x WHERE x.stay_id = s.id);

-- Zabaleta (hab. 8): pagó L 5,000 con tarjeta el 29/11. L 1,250 son la noche del 29 (arriba);
-- el resto se abona a lo que debía, de la noche más vieja a la más nueva: 24/11 (L 420), 26/11 (L 1,250), 27/11 (L 1,250).
-- Sobran L 830: quedan como saldo a favor del cliente.
INSERT INTO sales (hotel_id, local_date, ts, concept, room, stay_id, kind, nights, hours, amount, pay, created_by, parent_id, paid_nights)
  SELECT x.hotel_id, '2026-11-29', 1795983000000, 'Pago de Hab. 8 · Zabaleta · noche del 24/11', x.room, x.stay_id, 'abono', 0, 0, 420, 'Tarjeta', NULL, x.id, 1
    FROM sales x JOIN stays s ON s.id = x.stay_id
   WHERE s.hotel_id = 'prado' AND s.guest = 'Zabaleta' AND x.local_date = '2026-11-24' AND x.pay = 'Pendiente' AND x.voided_at IS NULL AND x.kind = 'hospedaje'
     AND x.paid_amount + 420 = x.amount
     AND NOT EXISTS (SELECT 1 FROM sales a WHERE a.parent_id = x.id AND a.kind = 'abono' AND a.local_date = '2026-11-29');
UPDATE sales SET paid_amount = amount, paid_nights = nights, settled_at = 1795983000000
  WHERE id = (SELECT x.id FROM sales x JOIN stays s ON s.id = x.stay_id WHERE s.hotel_id = 'prado' AND s.guest = 'Zabaleta' AND x.local_date = '2026-11-24' AND x.pay = 'Pendiente' AND x.voided_at IS NULL AND x.kind = 'hospedaje')
    AND paid_amount < amount AND EXISTS (SELECT 1 FROM sales a WHERE a.parent_id = sales.id AND a.kind = 'abono' AND a.local_date = '2026-11-29' AND a.amount = 420);
INSERT INTO sales (hotel_id, local_date, ts, concept, room, stay_id, kind, nights, hours, amount, pay, created_by, parent_id, paid_nights)
  SELECT x.hotel_id, '2026-11-29', 1795983001000, 'Pago de Hab. 8 · Zabaleta · noche del 26/11', x.room, x.stay_id, 'abono', 0, 0, 1250, 'Tarjeta', NULL, x.id, 1
    FROM sales x JOIN stays s ON s.id = x.stay_id
   WHERE s.hotel_id = 'prado' AND s.guest = 'Zabaleta' AND x.local_date = '2026-11-26' AND x.pay = 'Pendiente' AND x.voided_at IS NULL AND x.kind = 'hospedaje'
     AND x.paid_amount + 1250 = x.amount
     AND NOT EXISTS (SELECT 1 FROM sales a WHERE a.parent_id = x.id AND a.kind = 'abono' AND a.local_date = '2026-11-29');
UPDATE sales SET paid_amount = amount, paid_nights = nights, settled_at = 1795983001000
  WHERE id = (SELECT x.id FROM sales x JOIN stays s ON s.id = x.stay_id WHERE s.hotel_id = 'prado' AND s.guest = 'Zabaleta' AND x.local_date = '2026-11-26' AND x.pay = 'Pendiente' AND x.voided_at IS NULL AND x.kind = 'hospedaje')
    AND paid_amount < amount AND EXISTS (SELECT 1 FROM sales a WHERE a.parent_id = sales.id AND a.kind = 'abono' AND a.local_date = '2026-11-29' AND a.amount = 1250);
INSERT INTO sales (hotel_id, local_date, ts, concept, room, stay_id, kind, nights, hours, amount, pay, created_by, parent_id, paid_nights)
  SELECT x.hotel_id, '2026-11-29', 1795983002000, 'Pago de Hab. 8 · Zabaleta · noche del 27/11', x.room, x.stay_id, 'abono', 0, 0, 1250, 'Tarjeta', NULL, x.id, 1
    FROM sales x JOIN stays s ON s.id = x.stay_id
   WHERE s.hotel_id = 'prado' AND s.guest = 'Zabaleta' AND x.local_date = '2026-11-27' AND x.pay = 'Pendiente' AND x.voided_at IS NULL AND x.kind = 'hospedaje'
     AND x.paid_amount + 1250 = x.amount
     AND NOT EXISTS (SELECT 1 FROM sales a WHERE a.parent_id = x.id AND a.kind = 'abono' AND a.local_date = '2026-11-29');
UPDATE sales SET paid_amount = amount, paid_nights = nights, settled_at = 1795983002000
  WHERE id = (SELECT x.id FROM sales x JOIN stays s ON s.id = x.stay_id WHERE s.hotel_id = 'prado' AND s.guest = 'Zabaleta' AND x.local_date = '2026-11-27' AND x.pay = 'Pendiente' AND x.voided_at IS NULL AND x.kind = 'hospedaje')
    AND paid_amount < amount AND EXISTS (SELECT 1 FROM sales a WHERE a.parent_id = sales.id AND a.kind = 'abono' AND a.local_date = '2026-11-29' AND a.amount = 1250);
INSERT INTO sales (hotel_id, local_date, ts, concept, room, stay_id, kind, nights, hours, amount, pay, created_by)
  SELECT 'prado', '2026-11-29', 1795983005000, 'Hab. 8 · Zabaleta · saldo a favor (pagó 5 noches con L 5,000)', '8', s.id, 'extra', 0, 0, 830, 'Tarjeta', NULL
    FROM stays s JOIN rooms r ON r.id = s.room_id WHERE r.hotel_id = 'prado' AND r.number = '8' AND s.guest = 'Zabaleta' AND s.check_in_at = 1795982400000
     AND NOT EXISTS (SELECT 1 FROM sales x WHERE x.kind = 'extra' AND x.hotel_id = 'prado' AND x.local_date = '2026-11-29' AND x.room = '8');
INSERT INTO audit (action, entity, entity_id, detail, ts) SELECT 'pago_pendiente', 'reporte', 'Zabaleta-5000', '{"hotel":"prado","monto":5000,"forma":"Tarjeta","nota":"5 noches; L830 a favor"}', 1795983000000
  WHERE NOT EXISTS (SELECT 1 FROM audit WHERE action = 'pago_pendiente' AND entity_id = 'Zabaleta-5000');

INSERT INTO audit (action, entity, entity_id, detail, ts) SELECT 'carga_reporte', 'reporte', '2026-11-29', '{"hotel":"prado"}', 1795982400000
  WHERE NOT EXISTS (SELECT 1 FROM audit WHERE action = 'carga_reporte' AND entity_id = '2026-11-29' AND detail LIKE '%prado%');

-- ===== 2026-11-30 (en la habitación ahora) =====
-- Hab. 12: la empresa paga mañana en efectivo; queda pendiente hasta que paguen.
-- 2026-11-30 · Hab. 3
INSERT INTO stays (hotel_id, room_id, guest, kind, check_in_at, due_out_at, nights, hours, rate, created_by, room_type, company)
  SELECT 'prado', r.id, 'Angel Pérez', 'noche', 1796068800000, 1796144400000, 1, 0, 1850, NULL, 'Triple', NULL
  FROM rooms r WHERE r.hotel_id = 'prado' AND r.number = '3' AND r.status = 'libre' AND r.current_stay_id IS NULL
    AND NOT EXISTS (SELECT 1 FROM stays s WHERE s.room_id = r.id AND s.checkout_mode IS NOT 'cancelada' AND s.check_in_at < 1796144400000 AND COALESCE(s.checked_out_at, s.due_out_at) > 1796068800000);
INSERT INTO sales (hotel_id, local_date, ts, concept, room, stay_id, kind, nights, hours, amount, pay, created_by, room_type, company)
  SELECT 'prado', '2026-11-30', 1796068800000, 'Hab. 3 · Angel Pérez', '3', s.id, 'hospedaje', 1, 0, 1850, 'Efectivo', NULL, 'Triple', NULL
  FROM stays s JOIN rooms r ON r.id = s.room_id WHERE r.hotel_id = 'prado' AND r.number = '3' AND s.guest = 'Angel Pérez' AND s.check_in_at = 1796068800000
    AND NOT EXISTS (SELECT 1 FROM sales x WHERE x.stay_id = s.id);
UPDATE rooms SET status = 'ocupada', updated_at = 1796068800000,
  current_stay_id = (SELECT s.id FROM stays s WHERE s.room_id = rooms.id AND s.guest = 'Angel Pérez' AND s.check_in_at = 1796068800000)
  WHERE hotel_id = 'prado' AND number = '3' AND status = 'libre' AND current_stay_id IS NULL
    AND EXISTS (SELECT 1 FROM stays s WHERE s.room_id = rooms.id AND s.guest = 'Angel Pérez' AND s.check_in_at = 1796068800000 AND s.checked_out_at IS NULL);

-- 2026-11-30 · Hab. 9
INSERT INTO stays (hotel_id, room_id, guest, kind, check_in_at, due_out_at, nights, hours, rate, created_by, room_type, company)
  SELECT 'prado', r.id, 'Josefina Canales', 'noche', 1796068860000, 1796144400000, 1, 0, 1000, NULL, 'Sencilla', NULL
  FROM rooms r WHERE r.hotel_id = 'prado' AND r.number = '9' AND r.status = 'libre' AND r.current_stay_id IS NULL
    AND NOT EXISTS (SELECT 1 FROM stays s WHERE s.room_id = r.id AND s.checkout_mode IS NOT 'cancelada' AND s.check_in_at < 1796144400000 AND COALESCE(s.checked_out_at, s.due_out_at) > 1796068860000);
INSERT INTO sales (hotel_id, local_date, ts, concept, room, stay_id, kind, nights, hours, amount, pay, created_by, room_type, company)
  SELECT 'prado', '2026-11-30', 1796068860000, 'Hab. 9 · Josefina Canales', '9', s.id, 'hospedaje', 1, 0, 1000, 'Efectivo', NULL, 'Sencilla', NULL
  FROM stays s JOIN rooms r ON r.id = s.room_id WHERE r.hotel_id = 'prado' AND r.number = '9' AND s.guest = 'Josefina Canales' AND s.check_in_at = 1796068860000
    AND NOT EXISTS (SELECT 1 FROM sales x WHERE x.stay_id = s.id);
UPDATE rooms SET status = 'ocupada', updated_at = 1796068860000,
  current_stay_id = (SELECT s.id FROM stays s WHERE s.room_id = rooms.id AND s.guest = 'Josefina Canales' AND s.check_in_at = 1796068860000)
  WHERE hotel_id = 'prado' AND number = '9' AND status = 'libre' AND current_stay_id IS NULL
    AND EXISTS (SELECT 1 FROM stays s WHERE s.room_id = rooms.id AND s.guest = 'Josefina Canales' AND s.check_in_at = 1796068860000 AND s.checked_out_at IS NULL);

-- 2026-11-30 · Hab. 11
INSERT INTO stays (hotel_id, room_id, guest, kind, check_in_at, due_out_at, nights, hours, rate, created_by, room_type, company)
  SELECT 'prado', r.id, 'Edwin Rodríguez', 'noche', 1796068920000, 1796144400000, 1, 0, 1400, NULL, 'Sencilla', 'Grupo Comidas'
  FROM rooms r WHERE r.hotel_id = 'prado' AND r.number = '11' AND r.status = 'libre' AND r.current_stay_id IS NULL
    AND NOT EXISTS (SELECT 1 FROM stays s WHERE s.room_id = r.id AND s.checkout_mode IS NOT 'cancelada' AND s.check_in_at < 1796144400000 AND COALESCE(s.checked_out_at, s.due_out_at) > 1796068920000);
INSERT INTO sales (hotel_id, local_date, ts, concept, room, stay_id, kind, nights, hours, amount, pay, created_by, room_type, company)
  SELECT 'prado', '2026-11-30', 1796068920000, 'Hab. 11 · Edwin Rodríguez · Grupo Comidas', '11', s.id, 'hospedaje', 1, 0, 1400, 'Pendiente', NULL, 'Sencilla', 'Grupo Comidas'
  FROM stays s JOIN rooms r ON r.id = s.room_id WHERE r.hotel_id = 'prado' AND r.number = '11' AND s.guest = 'Edwin Rodríguez' AND s.check_in_at = 1796068920000
    AND NOT EXISTS (SELECT 1 FROM sales x WHERE x.stay_id = s.id);
UPDATE rooms SET status = 'ocupada', updated_at = 1796068920000,
  current_stay_id = (SELECT s.id FROM stays s WHERE s.room_id = rooms.id AND s.guest = 'Edwin Rodríguez' AND s.check_in_at = 1796068920000)
  WHERE hotel_id = 'prado' AND number = '11' AND status = 'libre' AND current_stay_id IS NULL
    AND EXISTS (SELECT 1 FROM stays s WHERE s.room_id = rooms.id AND s.guest = 'Edwin Rodríguez' AND s.check_in_at = 1796068920000 AND s.checked_out_at IS NULL);

-- 2026-11-30 · Hab. 12
INSERT INTO stays (hotel_id, room_id, guest, kind, check_in_at, due_out_at, nights, hours, rate, created_by, room_type, company)
  SELECT 'prado', r.id, 'Jimmy Ordóñez', 'noche', 1796068980000, 1796144400000, 1, 0, 1250, NULL, 'Sencilla', NULL
  FROM rooms r WHERE r.hotel_id = 'prado' AND r.number = '12' AND r.status = 'libre' AND r.current_stay_id IS NULL
    AND NOT EXISTS (SELECT 1 FROM stays s WHERE s.room_id = r.id AND s.checkout_mode IS NOT 'cancelada' AND s.check_in_at < 1796144400000 AND COALESCE(s.checked_out_at, s.due_out_at) > 1796068980000);
INSERT INTO sales (hotel_id, local_date, ts, concept, room, stay_id, kind, nights, hours, amount, pay, created_by, room_type, company)
  SELECT 'prado', '2026-11-30', 1796068980000, 'Hab. 12 · Jimmy Ordóñez', '12', s.id, 'hospedaje', 1, 0, 1250, 'Pendiente', NULL, 'Sencilla', NULL
  FROM stays s JOIN rooms r ON r.id = s.room_id WHERE r.hotel_id = 'prado' AND r.number = '12' AND s.guest = 'Jimmy Ordóñez' AND s.check_in_at = 1796068980000
    AND NOT EXISTS (SELECT 1 FROM sales x WHERE x.stay_id = s.id);
UPDATE rooms SET status = 'ocupada', updated_at = 1796068980000,
  current_stay_id = (SELECT s.id FROM stays s WHERE s.room_id = rooms.id AND s.guest = 'Jimmy Ordóñez' AND s.check_in_at = 1796068980000)
  WHERE hotel_id = 'prado' AND number = '12' AND status = 'libre' AND current_stay_id IS NULL
    AND EXISTS (SELECT 1 FROM stays s WHERE s.room_id = rooms.id AND s.guest = 'Jimmy Ordóñez' AND s.check_in_at = 1796068980000 AND s.checked_out_at IS NULL);

INSERT INTO audit (action, entity, entity_id, detail, ts) SELECT 'carga_reporte', 'reporte', '2026-11-30', '{"hotel":"prado","por":"Brenda"}', 1796068800000
  WHERE NOT EXISTS (SELECT 1 FROM audit WHERE action = 'carga_reporte' AND entity_id = '2026-11-30' AND detail LIKE '%prado%');
