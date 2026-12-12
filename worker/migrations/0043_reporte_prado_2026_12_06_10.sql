-- Reportes en papel de Hostal Prado Alto del 06 al 10/12/2026 (ya terminados: quedan como historial).
-- La hoja de Josefina Canales que dice 09/12 es la del 08/12 (lo confirmó el dueño). Grupo Comidas a crédito con su tarifa de empresa: sencilla 1,400, doble 1,700, triple 2,000.
-- Hab. 2 y 3 (triples de Grupo Comidas): se usa el mismo nombre todos los días para que las noches seguidas salgan juntas en la factura.
-- 06/12 hab. 14 Heibel Espinal L 750 tarjeta: se carga por hora (como los demás cobros de L 750). José Salas (03/12) se corrige a José Sales, como dicen las hojas del 07 y 10/12.

UPDATE stays SET guest = 'José Sales' WHERE hotel_id = 'prado' AND guest = 'José Salas';
UPDATE sales SET concept = replace(concept, 'José Salas', 'José Sales') WHERE hotel_id = 'prado' AND concept LIKE '%José Salas%';

-- ===== 2026-12-06 ===== (efectivo L 1,550 · tarjeta L 750 · total L 2,300)
-- 2026-12-06 · Hab. 2 · Hammer, Kenner y Yonathan
INSERT INTO stays (hotel_id, room_id, guest, kind, check_in_at, due_out_at, nights, hours, rate, created_by, room_type, company, checked_out_at, checkout_mode)
  SELECT 'prado', r.id, 'Hammer, Kenner y Yonathan', 'noche', 1796587200000, 1796662800000, 1, 0, 2000, NULL, 'Triple', 'Grupo Comidas', 1796662800000, 'historico'
  FROM rooms r WHERE r.hotel_id = 'prado' AND r.number = '2'
    AND NOT EXISTS (SELECT 1 FROM stays s WHERE s.room_id = r.id AND s.checkout_mode IS NOT 'cancelada' AND s.check_in_at < 1796662800000 AND COALESCE(s.checked_out_at, s.due_out_at) > 1796587200000);
INSERT INTO sales (hotel_id, local_date, ts, concept, room, stay_id, kind, nights, hours, amount, pay, created_by, room_type, company)
  SELECT 'prado', '2026-12-06', 1796587200000, 'Hab. 2 · Hammer, Kenner y Yonathan · Grupo Comidas', '2', s.id, 'hospedaje', 1, 0, 2000, 'Pendiente', NULL, 'Triple', 'Grupo Comidas'
  FROM stays s JOIN rooms r ON r.id = s.room_id WHERE r.hotel_id = 'prado' AND r.number = '2' AND s.guest = 'Hammer, Kenner y Yonathan' AND s.check_in_at = 1796587200000
    AND NOT EXISTS (SELECT 1 FROM sales x WHERE x.stay_id = s.id);

-- 2026-12-06 · Hab. 3 · Yoni, Joe y Mario
INSERT INTO stays (hotel_id, room_id, guest, kind, check_in_at, due_out_at, nights, hours, rate, created_by, room_type, company, checked_out_at, checkout_mode)
  SELECT 'prado', r.id, 'Yoni, Joe y Mario', 'noche', 1796587260000, 1796662800000, 1, 0, 2000, NULL, 'Triple', 'Grupo Comidas', 1796662800000, 'historico'
  FROM rooms r WHERE r.hotel_id = 'prado' AND r.number = '3'
    AND NOT EXISTS (SELECT 1 FROM stays s WHERE s.room_id = r.id AND s.checkout_mode IS NOT 'cancelada' AND s.check_in_at < 1796662800000 AND COALESCE(s.checked_out_at, s.due_out_at) > 1796587260000);
INSERT INTO sales (hotel_id, local_date, ts, concept, room, stay_id, kind, nights, hours, amount, pay, created_by, room_type, company)
  SELECT 'prado', '2026-12-06', 1796587260000, 'Hab. 3 · Yoni, Joe y Mario · Grupo Comidas', '3', s.id, 'hospedaje', 1, 0, 2000, 'Pendiente', NULL, 'Triple', 'Grupo Comidas'
  FROM stays s JOIN rooms r ON r.id = s.room_id WHERE r.hotel_id = 'prado' AND r.number = '3' AND s.guest = 'Yoni, Joe y Mario' AND s.check_in_at = 1796587260000
    AND NOT EXISTS (SELECT 1 FROM sales x WHERE x.stay_id = s.id);

-- 2026-12-06 · Hab. 4 · Carlos Agüero
INSERT INTO stays (hotel_id, room_id, guest, kind, check_in_at, due_out_at, nights, hours, rate, created_by, room_type, company, checked_out_at, checkout_mode)
  SELECT 'prado', r.id, 'Carlos Agüero', 'noche', 1796587320000, 1796662800000, 1, 0, 1400, NULL, 'Sencilla', 'Grupo Comidas', 1796662800000, 'historico'
  FROM rooms r WHERE r.hotel_id = 'prado' AND r.number = '4'
    AND NOT EXISTS (SELECT 1 FROM stays s WHERE s.room_id = r.id AND s.checkout_mode IS NOT 'cancelada' AND s.check_in_at < 1796662800000 AND COALESCE(s.checked_out_at, s.due_out_at) > 1796587320000);
INSERT INTO sales (hotel_id, local_date, ts, concept, room, stay_id, kind, nights, hours, amount, pay, created_by, room_type, company)
  SELECT 'prado', '2026-12-06', 1796587320000, 'Hab. 4 · Carlos Agüero · Grupo Comidas', '4', s.id, 'hospedaje', 1, 0, 1400, 'Pendiente', NULL, 'Sencilla', 'Grupo Comidas'
  FROM stays s JOIN rooms r ON r.id = s.room_id WHERE r.hotel_id = 'prado' AND r.number = '4' AND s.guest = 'Carlos Agüero' AND s.check_in_at = 1796587320000
    AND NOT EXISTS (SELECT 1 FROM sales x WHERE x.stay_id = s.id);

-- 2026-12-06 · Hab. 6 · María Alvarado
INSERT INTO stays (hotel_id, room_id, guest, kind, check_in_at, due_out_at, nights, hours, rate, created_by, room_type, company, checked_out_at, checkout_mode)
  SELECT 'prado', r.id, 'María Alvarado', 'noche', 1796587380000, 1796662800000, 1, 0, 1550, NULL, 'Doble', NULL, 1796662800000, 'historico'
  FROM rooms r WHERE r.hotel_id = 'prado' AND r.number = '6'
    AND NOT EXISTS (SELECT 1 FROM stays s WHERE s.room_id = r.id AND s.checkout_mode IS NOT 'cancelada' AND s.check_in_at < 1796662800000 AND COALESCE(s.checked_out_at, s.due_out_at) > 1796587380000);
INSERT INTO sales (hotel_id, local_date, ts, concept, room, stay_id, kind, nights, hours, amount, pay, created_by, room_type, company)
  SELECT 'prado', '2026-12-06', 1796587380000, 'Hab. 6 · María Alvarado', '6', s.id, 'hospedaje', 1, 0, 1550, 'Efectivo', NULL, 'Doble', NULL
  FROM stays s JOIN rooms r ON r.id = s.room_id WHERE r.hotel_id = 'prado' AND r.number = '6' AND s.guest = 'María Alvarado' AND s.check_in_at = 1796587380000
    AND NOT EXISTS (SELECT 1 FROM sales x WHERE x.stay_id = s.id);

-- 2026-12-06 · Hab. 8 · Orlin Rodríguez
INSERT INTO stays (hotel_id, room_id, guest, kind, check_in_at, due_out_at, nights, hours, rate, created_by, room_type, company, checked_out_at, checkout_mode)
  SELECT 'prado', r.id, 'Orlin Rodríguez', 'noche', 1796587440000, 1796662800000, 1, 0, 1400, NULL, 'Sencilla', 'Grupo Comidas', 1796662800000, 'historico'
  FROM rooms r WHERE r.hotel_id = 'prado' AND r.number = '8'
    AND NOT EXISTS (SELECT 1 FROM stays s WHERE s.room_id = r.id AND s.checkout_mode IS NOT 'cancelada' AND s.check_in_at < 1796662800000 AND COALESCE(s.checked_out_at, s.due_out_at) > 1796587440000);
INSERT INTO sales (hotel_id, local_date, ts, concept, room, stay_id, kind, nights, hours, amount, pay, created_by, room_type, company)
  SELECT 'prado', '2026-12-06', 1796587440000, 'Hab. 8 · Orlin Rodríguez · Grupo Comidas', '8', s.id, 'hospedaje', 1, 0, 1400, 'Pendiente', NULL, 'Sencilla', 'Grupo Comidas'
  FROM stays s JOIN rooms r ON r.id = s.room_id WHERE r.hotel_id = 'prado' AND r.number = '8' AND s.guest = 'Orlin Rodríguez' AND s.check_in_at = 1796587440000
    AND NOT EXISTS (SELECT 1 FROM sales x WHERE x.stay_id = s.id);

-- 2026-12-06 · Hab. 14 · Heibel Espinal
INSERT INTO stays (hotel_id, room_id, guest, kind, check_in_at, due_out_at, nights, hours, rate, created_by, room_type, company, checked_out_at, checkout_mode)
  SELECT 'prado', r.id, 'Heibel Espinal', 'hora', 1796594400000, 1796605200000, 0, 0, NULL, NULL, 'Sencilla', NULL, 1796605200000, 'historico'
  FROM rooms r WHERE r.hotel_id = 'prado' AND r.number = '14'
    AND NOT EXISTS (SELECT 1 FROM stays s WHERE s.room_id = r.id AND s.checkout_mode IS NOT 'cancelada' AND s.check_in_at < 1796605200000 AND COALESCE(s.checked_out_at, s.due_out_at) > 1796594400000);
INSERT INTO sales (hotel_id, local_date, ts, concept, room, stay_id, kind, nights, hours, amount, pay, created_by, room_type, company)
  SELECT 'prado', '2026-12-06', 1796594400000, 'Hab. 14 · Heibel Espinal (por hora)', '14', s.id, 'hora', 0, 0, 750, 'Tarjeta', NULL, 'Sencilla', NULL
  FROM stays s JOIN rooms r ON r.id = s.room_id WHERE r.hotel_id = 'prado' AND r.number = '14' AND s.guest = 'Heibel Espinal' AND s.check_in_at = 1796594400000
    AND NOT EXISTS (SELECT 1 FROM sales x WHERE x.stay_id = s.id);

INSERT INTO audit (action, entity, entity_id, detail, ts) SELECT 'carga_reporte', 'reporte', '2026-12-06', '{"hotel":"prado","por":"Brenda"}', 1796587200000
  WHERE NOT EXISTS (SELECT 1 FROM audit WHERE action = 'carga_reporte' AND entity_id = '2026-12-06' AND detail LIKE '%prado%');

-- ===== 2026-12-07 ===== (todo Grupo Comidas a crédito)
-- 2026-12-07 · Hab. 1 · Carlos Agüero
INSERT INTO stays (hotel_id, room_id, guest, kind, check_in_at, due_out_at, nights, hours, rate, created_by, room_type, company, checked_out_at, checkout_mode)
  SELECT 'prado', r.id, 'Carlos Agüero', 'noche', 1796673600000, 1796749200000, 1, 0, 1400, NULL, 'Sencilla', 'Grupo Comidas', 1796749200000, 'historico'
  FROM rooms r WHERE r.hotel_id = 'prado' AND r.number = '1'
    AND NOT EXISTS (SELECT 1 FROM stays s WHERE s.room_id = r.id AND s.checkout_mode IS NOT 'cancelada' AND s.check_in_at < 1796749200000 AND COALESCE(s.checked_out_at, s.due_out_at) > 1796673600000);
INSERT INTO sales (hotel_id, local_date, ts, concept, room, stay_id, kind, nights, hours, amount, pay, created_by, room_type, company)
  SELECT 'prado', '2026-12-07', 1796673600000, 'Hab. 1 · Carlos Agüero · Grupo Comidas', '1', s.id, 'hospedaje', 1, 0, 1400, 'Pendiente', NULL, 'Sencilla', 'Grupo Comidas'
  FROM stays s JOIN rooms r ON r.id = s.room_id WHERE r.hotel_id = 'prado' AND r.number = '1' AND s.guest = 'Carlos Agüero' AND s.check_in_at = 1796673600000
    AND NOT EXISTS (SELECT 1 FROM sales x WHERE x.stay_id = s.id);

-- 2026-12-07 · Hab. 2 · Hammer, Kenner y Yonathan
INSERT INTO stays (hotel_id, room_id, guest, kind, check_in_at, due_out_at, nights, hours, rate, created_by, room_type, company, checked_out_at, checkout_mode)
  SELECT 'prado', r.id, 'Hammer, Kenner y Yonathan', 'noche', 1796673660000, 1796749200000, 1, 0, 2000, NULL, 'Triple', 'Grupo Comidas', 1796749200000, 'historico'
  FROM rooms r WHERE r.hotel_id = 'prado' AND r.number = '2'
    AND NOT EXISTS (SELECT 1 FROM stays s WHERE s.room_id = r.id AND s.checkout_mode IS NOT 'cancelada' AND s.check_in_at < 1796749200000 AND COALESCE(s.checked_out_at, s.due_out_at) > 1796673660000);
INSERT INTO sales (hotel_id, local_date, ts, concept, room, stay_id, kind, nights, hours, amount, pay, created_by, room_type, company)
  SELECT 'prado', '2026-12-07', 1796673660000, 'Hab. 2 · Hammer, Kenner y Yonathan · Grupo Comidas', '2', s.id, 'hospedaje', 1, 0, 2000, 'Pendiente', NULL, 'Triple', 'Grupo Comidas'
  FROM stays s JOIN rooms r ON r.id = s.room_id WHERE r.hotel_id = 'prado' AND r.number = '2' AND s.guest = 'Hammer, Kenner y Yonathan' AND s.check_in_at = 1796673660000
    AND NOT EXISTS (SELECT 1 FROM sales x WHERE x.stay_id = s.id);

-- 2026-12-07 · Hab. 3 · Yoni, Joe y Mario
INSERT INTO stays (hotel_id, room_id, guest, kind, check_in_at, due_out_at, nights, hours, rate, created_by, room_type, company, checked_out_at, checkout_mode)
  SELECT 'prado', r.id, 'Yoni, Joe y Mario', 'noche', 1796673720000, 1796749200000, 1, 0, 2000, NULL, 'Triple', 'Grupo Comidas', 1796749200000, 'historico'
  FROM rooms r WHERE r.hotel_id = 'prado' AND r.number = '3'
    AND NOT EXISTS (SELECT 1 FROM stays s WHERE s.room_id = r.id AND s.checkout_mode IS NOT 'cancelada' AND s.check_in_at < 1796749200000 AND COALESCE(s.checked_out_at, s.due_out_at) > 1796673720000);
INSERT INTO sales (hotel_id, local_date, ts, concept, room, stay_id, kind, nights, hours, amount, pay, created_by, room_type, company)
  SELECT 'prado', '2026-12-07', 1796673720000, 'Hab. 3 · Yoni, Joe y Mario · Grupo Comidas', '3', s.id, 'hospedaje', 1, 0, 2000, 'Pendiente', NULL, 'Triple', 'Grupo Comidas'
  FROM stays s JOIN rooms r ON r.id = s.room_id WHERE r.hotel_id = 'prado' AND r.number = '3' AND s.guest = 'Yoni, Joe y Mario' AND s.check_in_at = 1796673720000
    AND NOT EXISTS (SELECT 1 FROM sales x WHERE x.stay_id = s.id);

-- 2026-12-07 · Hab. 4 · William y Caleb Rodríguez
INSERT INTO stays (hotel_id, room_id, guest, kind, check_in_at, due_out_at, nights, hours, rate, created_by, room_type, company, checked_out_at, checkout_mode)
  SELECT 'prado', r.id, 'William y Caleb Rodríguez', 'noche', 1796673780000, 1796749200000, 1, 0, 1700, NULL, 'Doble', 'Grupo Comidas', 1796749200000, 'historico'
  FROM rooms r WHERE r.hotel_id = 'prado' AND r.number = '4'
    AND NOT EXISTS (SELECT 1 FROM stays s WHERE s.room_id = r.id AND s.checkout_mode IS NOT 'cancelada' AND s.check_in_at < 1796749200000 AND COALESCE(s.checked_out_at, s.due_out_at) > 1796673780000);
INSERT INTO sales (hotel_id, local_date, ts, concept, room, stay_id, kind, nights, hours, amount, pay, created_by, room_type, company)
  SELECT 'prado', '2026-12-07', 1796673780000, 'Hab. 4 · William y Caleb Rodríguez · Grupo Comidas', '4', s.id, 'hospedaje', 1, 0, 1700, 'Pendiente', NULL, 'Doble', 'Grupo Comidas'
  FROM stays s JOIN rooms r ON r.id = s.room_id WHERE r.hotel_id = 'prado' AND r.number = '4' AND s.guest = 'William y Caleb Rodríguez' AND s.check_in_at = 1796673780000
    AND NOT EXISTS (SELECT 1 FROM sales x WHERE x.stay_id = s.id);

-- 2026-12-07 · Hab. 5 · Saida, Gissela, Elisa y Mirian
INSERT INTO stays (hotel_id, room_id, guest, kind, check_in_at, due_out_at, nights, hours, rate, created_by, room_type, company, checked_out_at, checkout_mode)
  SELECT 'prado', r.id, 'Saida, Gissela, Elisa y Mirian', 'noche', 1796673840000, 1796749200000, 1, 0, 2000, NULL, 'Triple', 'Grupo Comidas', 1796749200000, 'historico'
  FROM rooms r WHERE r.hotel_id = 'prado' AND r.number = '5'
    AND NOT EXISTS (SELECT 1 FROM stays s WHERE s.room_id = r.id AND s.checkout_mode IS NOT 'cancelada' AND s.check_in_at < 1796749200000 AND COALESCE(s.checked_out_at, s.due_out_at) > 1796673840000);
INSERT INTO sales (hotel_id, local_date, ts, concept, room, stay_id, kind, nights, hours, amount, pay, created_by, room_type, company)
  SELECT 'prado', '2026-12-07', 1796673840000, 'Hab. 5 · Saida, Gissela, Elisa y Mirian · Grupo Comidas', '5', s.id, 'hospedaje', 1, 0, 2000, 'Pendiente', NULL, 'Triple', 'Grupo Comidas'
  FROM stays s JOIN rooms r ON r.id = s.room_id WHERE r.hotel_id = 'prado' AND r.number = '5' AND s.guest = 'Saida, Gissela, Elisa y Mirian' AND s.check_in_at = 1796673840000
    AND NOT EXISTS (SELECT 1 FROM sales x WHERE x.stay_id = s.id);

-- 2026-12-07 · Hab. 6 · José y Yonathan
INSERT INTO stays (hotel_id, room_id, guest, kind, check_in_at, due_out_at, nights, hours, rate, created_by, room_type, company, checked_out_at, checkout_mode)
  SELECT 'prado', r.id, 'José y Yonathan', 'noche', 1796673900000, 1796749200000, 1, 0, 1700, NULL, 'Doble', 'Grupo Comidas', 1796749200000, 'historico'
  FROM rooms r WHERE r.hotel_id = 'prado' AND r.number = '6'
    AND NOT EXISTS (SELECT 1 FROM stays s WHERE s.room_id = r.id AND s.checkout_mode IS NOT 'cancelada' AND s.check_in_at < 1796749200000 AND COALESCE(s.checked_out_at, s.due_out_at) > 1796673900000);
INSERT INTO sales (hotel_id, local_date, ts, concept, room, stay_id, kind, nights, hours, amount, pay, created_by, room_type, company)
  SELECT 'prado', '2026-12-07', 1796673900000, 'Hab. 6 · José y Yonathan · Grupo Comidas', '6', s.id, 'hospedaje', 1, 0, 1700, 'Pendiente', NULL, 'Doble', 'Grupo Comidas'
  FROM stays s JOIN rooms r ON r.id = s.room_id WHERE r.hotel_id = 'prado' AND r.number = '6' AND s.guest = 'José y Yonathan' AND s.check_in_at = 1796673900000
    AND NOT EXISTS (SELECT 1 FROM sales x WHERE x.stay_id = s.id);

-- 2026-12-07 · Hab. 7 · César, Isaís y Brayan
INSERT INTO stays (hotel_id, room_id, guest, kind, check_in_at, due_out_at, nights, hours, rate, created_by, room_type, company, checked_out_at, checkout_mode)
  SELECT 'prado', r.id, 'César, Isaís y Brayan', 'noche', 1796673960000, 1796749200000, 1, 0, 2000, NULL, 'Triple', 'Grupo Comidas', 1796749200000, 'historico'
  FROM rooms r WHERE r.hotel_id = 'prado' AND r.number = '7'
    AND NOT EXISTS (SELECT 1 FROM stays s WHERE s.room_id = r.id AND s.checkout_mode IS NOT 'cancelada' AND s.check_in_at < 1796749200000 AND COALESCE(s.checked_out_at, s.due_out_at) > 1796673960000);
INSERT INTO sales (hotel_id, local_date, ts, concept, room, stay_id, kind, nights, hours, amount, pay, created_by, room_type, company)
  SELECT 'prado', '2026-12-07', 1796673960000, 'Hab. 7 · César, Isaís y Brayan · Grupo Comidas', '7', s.id, 'hospedaje', 1, 0, 2000, 'Pendiente', NULL, 'Triple', 'Grupo Comidas'
  FROM stays s JOIN rooms r ON r.id = s.room_id WHERE r.hotel_id = 'prado' AND r.number = '7' AND s.guest = 'César, Isaís y Brayan' AND s.check_in_at = 1796673960000
    AND NOT EXISTS (SELECT 1 FROM sales x WHERE x.stay_id = s.id);

-- 2026-12-07 · Hab. 8 · Orlin Rodríguez
INSERT INTO stays (hotel_id, room_id, guest, kind, check_in_at, due_out_at, nights, hours, rate, created_by, room_type, company, checked_out_at, checkout_mode)
  SELECT 'prado', r.id, 'Orlin Rodríguez', 'noche', 1796674020000, 1796749200000, 1, 0, 1400, NULL, 'Sencilla', 'Grupo Comidas', 1796749200000, 'historico'
  FROM rooms r WHERE r.hotel_id = 'prado' AND r.number = '8'
    AND NOT EXISTS (SELECT 1 FROM stays s WHERE s.room_id = r.id AND s.checkout_mode IS NOT 'cancelada' AND s.check_in_at < 1796749200000 AND COALESCE(s.checked_out_at, s.due_out_at) > 1796674020000);
INSERT INTO sales (hotel_id, local_date, ts, concept, room, stay_id, kind, nights, hours, amount, pay, created_by, room_type, company)
  SELECT 'prado', '2026-12-07', 1796674020000, 'Hab. 8 · Orlin Rodríguez · Grupo Comidas', '8', s.id, 'hospedaje', 1, 0, 1400, 'Pendiente', NULL, 'Sencilla', 'Grupo Comidas'
  FROM stays s JOIN rooms r ON r.id = s.room_id WHERE r.hotel_id = 'prado' AND r.number = '8' AND s.guest = 'Orlin Rodríguez' AND s.check_in_at = 1796674020000
    AND NOT EXISTS (SELECT 1 FROM sales x WHERE x.stay_id = s.id);

-- 2026-12-07 · Hab. 9 · Luz Portillo
INSERT INTO stays (hotel_id, room_id, guest, kind, check_in_at, due_out_at, nights, hours, rate, created_by, room_type, company, checked_out_at, checkout_mode)
  SELECT 'prado', r.id, 'Luz Portillo', 'noche', 1796674080000, 1796749200000, 1, 0, 1400, NULL, 'Sencilla', 'Grupo Comidas', 1796749200000, 'historico'
  FROM rooms r WHERE r.hotel_id = 'prado' AND r.number = '9'
    AND NOT EXISTS (SELECT 1 FROM stays s WHERE s.room_id = r.id AND s.checkout_mode IS NOT 'cancelada' AND s.check_in_at < 1796749200000 AND COALESCE(s.checked_out_at, s.due_out_at) > 1796674080000);
INSERT INTO sales (hotel_id, local_date, ts, concept, room, stay_id, kind, nights, hours, amount, pay, created_by, room_type, company)
  SELECT 'prado', '2026-12-07', 1796674080000, 'Hab. 9 · Luz Portillo · Grupo Comidas', '9', s.id, 'hospedaje', 1, 0, 1400, 'Pendiente', NULL, 'Sencilla', 'Grupo Comidas'
  FROM stays s JOIN rooms r ON r.id = s.room_id WHERE r.hotel_id = 'prado' AND r.number = '9' AND s.guest = 'Luz Portillo' AND s.check_in_at = 1796674080000
    AND NOT EXISTS (SELECT 1 FROM sales x WHERE x.stay_id = s.id);

-- 2026-12-07 · Hab. 10 · Juan Canales
INSERT INTO stays (hotel_id, room_id, guest, kind, check_in_at, due_out_at, nights, hours, rate, created_by, room_type, company, checked_out_at, checkout_mode)
  SELECT 'prado', r.id, 'Juan Canales', 'noche', 1796674140000, 1796749200000, 1, 0, 1400, NULL, 'Sencilla', 'Grupo Comidas', 1796749200000, 'historico'
  FROM rooms r WHERE r.hotel_id = 'prado' AND r.number = '10'
    AND NOT EXISTS (SELECT 1 FROM stays s WHERE s.room_id = r.id AND s.checkout_mode IS NOT 'cancelada' AND s.check_in_at < 1796749200000 AND COALESCE(s.checked_out_at, s.due_out_at) > 1796674140000);
INSERT INTO sales (hotel_id, local_date, ts, concept, room, stay_id, kind, nights, hours, amount, pay, created_by, room_type, company)
  SELECT 'prado', '2026-12-07', 1796674140000, 'Hab. 10 · Juan Canales · Grupo Comidas', '10', s.id, 'hospedaje', 1, 0, 1400, 'Pendiente', NULL, 'Sencilla', 'Grupo Comidas'
  FROM stays s JOIN rooms r ON r.id = s.room_id WHERE r.hotel_id = 'prado' AND r.number = '10' AND s.guest = 'Juan Canales' AND s.check_in_at = 1796674140000
    AND NOT EXISTS (SELECT 1 FROM sales x WHERE x.stay_id = s.id);

-- 2026-12-07 · Hab. 11 · Fabiola Guevara
INSERT INTO stays (hotel_id, room_id, guest, kind, check_in_at, due_out_at, nights, hours, rate, created_by, room_type, company, checked_out_at, checkout_mode)
  SELECT 'prado', r.id, 'Fabiola Guevara', 'noche', 1796674200000, 1796749200000, 1, 0, 1400, NULL, 'Sencilla', 'Grupo Comidas', 1796749200000, 'historico'
  FROM rooms r WHERE r.hotel_id = 'prado' AND r.number = '11'
    AND NOT EXISTS (SELECT 1 FROM stays s WHERE s.room_id = r.id AND s.checkout_mode IS NOT 'cancelada' AND s.check_in_at < 1796749200000 AND COALESCE(s.checked_out_at, s.due_out_at) > 1796674200000);
INSERT INTO sales (hotel_id, local_date, ts, concept, room, stay_id, kind, nights, hours, amount, pay, created_by, room_type, company)
  SELECT 'prado', '2026-12-07', 1796674200000, 'Hab. 11 · Fabiola Guevara · Grupo Comidas', '11', s.id, 'hospedaje', 1, 0, 1400, 'Pendiente', NULL, 'Sencilla', 'Grupo Comidas'
  FROM stays s JOIN rooms r ON r.id = s.room_id WHERE r.hotel_id = 'prado' AND r.number = '11' AND s.guest = 'Fabiola Guevara' AND s.check_in_at = 1796674200000
    AND NOT EXISTS (SELECT 1 FROM sales x WHERE x.stay_id = s.id);

-- 2026-12-07 · Hab. 12 · Greiby Vásquez
INSERT INTO stays (hotel_id, room_id, guest, kind, check_in_at, due_out_at, nights, hours, rate, created_by, room_type, company, checked_out_at, checkout_mode)
  SELECT 'prado', r.id, 'Greiby Vásquez', 'noche', 1796674260000, 1796749200000, 1, 0, 1400, NULL, 'Sencilla', 'Grupo Comidas', 1796749200000, 'historico'
  FROM rooms r WHERE r.hotel_id = 'prado' AND r.number = '12'
    AND NOT EXISTS (SELECT 1 FROM stays s WHERE s.room_id = r.id AND s.checkout_mode IS NOT 'cancelada' AND s.check_in_at < 1796749200000 AND COALESCE(s.checked_out_at, s.due_out_at) > 1796674260000);
INSERT INTO sales (hotel_id, local_date, ts, concept, room, stay_id, kind, nights, hours, amount, pay, created_by, room_type, company)
  SELECT 'prado', '2026-12-07', 1796674260000, 'Hab. 12 · Greiby Vásquez · Grupo Comidas', '12', s.id, 'hospedaje', 1, 0, 1400, 'Pendiente', NULL, 'Sencilla', 'Grupo Comidas'
  FROM stays s JOIN rooms r ON r.id = s.room_id WHERE r.hotel_id = 'prado' AND r.number = '12' AND s.guest = 'Greiby Vásquez' AND s.check_in_at = 1796674260000
    AND NOT EXISTS (SELECT 1 FROM sales x WHERE x.stay_id = s.id);

-- 2026-12-07 · Hab. 13 · José Sales
INSERT INTO stays (hotel_id, room_id, guest, kind, check_in_at, due_out_at, nights, hours, rate, created_by, room_type, company, checked_out_at, checkout_mode)
  SELECT 'prado', r.id, 'José Sales', 'noche', 1796674320000, 1796749200000, 1, 0, 1400, NULL, 'Sencilla', 'Grupo Comidas', 1796749200000, 'historico'
  FROM rooms r WHERE r.hotel_id = 'prado' AND r.number = '13'
    AND NOT EXISTS (SELECT 1 FROM stays s WHERE s.room_id = r.id AND s.checkout_mode IS NOT 'cancelada' AND s.check_in_at < 1796749200000 AND COALESCE(s.checked_out_at, s.due_out_at) > 1796674320000);
INSERT INTO sales (hotel_id, local_date, ts, concept, room, stay_id, kind, nights, hours, amount, pay, created_by, room_type, company)
  SELECT 'prado', '2026-12-07', 1796674320000, 'Hab. 13 · José Sales · Grupo Comidas', '13', s.id, 'hospedaje', 1, 0, 1400, 'Pendiente', NULL, 'Sencilla', 'Grupo Comidas'
  FROM stays s JOIN rooms r ON r.id = s.room_id WHERE r.hotel_id = 'prado' AND r.number = '13' AND s.guest = 'José Sales' AND s.check_in_at = 1796674320000
    AND NOT EXISTS (SELECT 1 FROM sales x WHERE x.stay_id = s.id);

-- 2026-12-07 · Hab. 14 · Bessy
INSERT INTO stays (hotel_id, room_id, guest, kind, check_in_at, due_out_at, nights, hours, rate, created_by, room_type, company, checked_out_at, checkout_mode)
  SELECT 'prado', r.id, 'Bessy', 'noche', 1796674380000, 1796749200000, 1, 0, 1400, NULL, 'Sencilla', 'Grupo Comidas', 1796749200000, 'historico'
  FROM rooms r WHERE r.hotel_id = 'prado' AND r.number = '14'
    AND NOT EXISTS (SELECT 1 FROM stays s WHERE s.room_id = r.id AND s.checkout_mode IS NOT 'cancelada' AND s.check_in_at < 1796749200000 AND COALESCE(s.checked_out_at, s.due_out_at) > 1796674380000);
INSERT INTO sales (hotel_id, local_date, ts, concept, room, stay_id, kind, nights, hours, amount, pay, created_by, room_type, company)
  SELECT 'prado', '2026-12-07', 1796674380000, 'Hab. 14 · Bessy · Grupo Comidas', '14', s.id, 'hospedaje', 1, 0, 1400, 'Pendiente', NULL, 'Sencilla', 'Grupo Comidas'
  FROM stays s JOIN rooms r ON r.id = s.room_id WHERE r.hotel_id = 'prado' AND r.number = '14' AND s.guest = 'Bessy' AND s.check_in_at = 1796674380000
    AND NOT EXISTS (SELECT 1 FROM sales x WHERE x.stay_id = s.id);

INSERT INTO audit (action, entity, entity_id, detail, ts) SELECT 'carga_reporte', 'reporte', '2026-12-07', '{"hotel":"prado"}', 1796673600000
  WHERE NOT EXISTS (SELECT 1 FROM audit WHERE action = 'carga_reporte' AND entity_id = '2026-12-07' AND detail LIKE '%prado%');

-- ===== 2026-12-08 ===== (efectivo L 1,000)
-- 2026-12-08 · Hab. 2 · Hammer, Kenner y Yonathan
INSERT INTO stays (hotel_id, room_id, guest, kind, check_in_at, due_out_at, nights, hours, rate, created_by, room_type, company, checked_out_at, checkout_mode)
  SELECT 'prado', r.id, 'Hammer, Kenner y Yonathan', 'noche', 1796760000000, 1796835600000, 1, 0, 2000, NULL, 'Triple', 'Grupo Comidas', 1796835600000, 'historico'
  FROM rooms r WHERE r.hotel_id = 'prado' AND r.number = '2'
    AND NOT EXISTS (SELECT 1 FROM stays s WHERE s.room_id = r.id AND s.checkout_mode IS NOT 'cancelada' AND s.check_in_at < 1796835600000 AND COALESCE(s.checked_out_at, s.due_out_at) > 1796760000000);
INSERT INTO sales (hotel_id, local_date, ts, concept, room, stay_id, kind, nights, hours, amount, pay, created_by, room_type, company)
  SELECT 'prado', '2026-12-08', 1796760000000, 'Hab. 2 · Hammer, Kenner y Yonathan · Grupo Comidas', '2', s.id, 'hospedaje', 1, 0, 2000, 'Pendiente', NULL, 'Triple', 'Grupo Comidas'
  FROM stays s JOIN rooms r ON r.id = s.room_id WHERE r.hotel_id = 'prado' AND r.number = '2' AND s.guest = 'Hammer, Kenner y Yonathan' AND s.check_in_at = 1796760000000
    AND NOT EXISTS (SELECT 1 FROM sales x WHERE x.stay_id = s.id);

-- 2026-12-08 · Hab. 3 · Yoni, Joe y Mario
INSERT INTO stays (hotel_id, room_id, guest, kind, check_in_at, due_out_at, nights, hours, rate, created_by, room_type, company, checked_out_at, checkout_mode)
  SELECT 'prado', r.id, 'Yoni, Joe y Mario', 'noche', 1796760060000, 1796835600000, 1, 0, 2000, NULL, 'Triple', 'Grupo Comidas', 1796835600000, 'historico'
  FROM rooms r WHERE r.hotel_id = 'prado' AND r.number = '3'
    AND NOT EXISTS (SELECT 1 FROM stays s WHERE s.room_id = r.id AND s.checkout_mode IS NOT 'cancelada' AND s.check_in_at < 1796835600000 AND COALESCE(s.checked_out_at, s.due_out_at) > 1796760060000);
INSERT INTO sales (hotel_id, local_date, ts, concept, room, stay_id, kind, nights, hours, amount, pay, created_by, room_type, company)
  SELECT 'prado', '2026-12-08', 1796760060000, 'Hab. 3 · Yoni, Joe y Mario · Grupo Comidas', '3', s.id, 'hospedaje', 1, 0, 2000, 'Pendiente', NULL, 'Triple', 'Grupo Comidas'
  FROM stays s JOIN rooms r ON r.id = s.room_id WHERE r.hotel_id = 'prado' AND r.number = '3' AND s.guest = 'Yoni, Joe y Mario' AND s.check_in_at = 1796760060000
    AND NOT EXISTS (SELECT 1 FROM sales x WHERE x.stay_id = s.id);

-- 2026-12-08 · Hab. 10 · Josefina Canales
INSERT INTO stays (hotel_id, room_id, guest, kind, check_in_at, due_out_at, nights, hours, rate, created_by, room_type, company, checked_out_at, checkout_mode)
  SELECT 'prado', r.id, 'Josefina Canales', 'noche', 1796760120000, 1796835600000, 1, 0, 1000, NULL, 'Sencilla', NULL, 1796835600000, 'historico'
  FROM rooms r WHERE r.hotel_id = 'prado' AND r.number = '10'
    AND NOT EXISTS (SELECT 1 FROM stays s WHERE s.room_id = r.id AND s.checkout_mode IS NOT 'cancelada' AND s.check_in_at < 1796835600000 AND COALESCE(s.checked_out_at, s.due_out_at) > 1796760120000);
INSERT INTO sales (hotel_id, local_date, ts, concept, room, stay_id, kind, nights, hours, amount, pay, created_by, room_type, company)
  SELECT 'prado', '2026-12-08', 1796760120000, 'Hab. 10 · Josefina Canales', '10', s.id, 'hospedaje', 1, 0, 1000, 'Efectivo', NULL, 'Sencilla', NULL
  FROM stays s JOIN rooms r ON r.id = s.room_id WHERE r.hotel_id = 'prado' AND r.number = '10' AND s.guest = 'Josefina Canales' AND s.check_in_at = 1796760120000
    AND NOT EXISTS (SELECT 1 FROM sales x WHERE x.stay_id = s.id);

INSERT INTO audit (action, entity, entity_id, detail, ts) SELECT 'carga_reporte', 'reporte', '2026-12-08', '{"hotel":"prado","por":"Brenda"}', 1796760000000
  WHERE NOT EXISTS (SELECT 1 FROM audit WHERE action = 'carga_reporte' AND entity_id = '2026-12-08' AND detail LIKE '%prado%');

-- ===== 2026-12-09 ===== (efectivo L 1,550)
-- 2026-12-09 · Hab. 2 · Hammer, Kenner y Yonathan
INSERT INTO stays (hotel_id, room_id, guest, kind, check_in_at, due_out_at, nights, hours, rate, created_by, room_type, company, checked_out_at, checkout_mode)
  SELECT 'prado', r.id, 'Hammer, Kenner y Yonathan', 'noche', 1796846400000, 1796922000000, 1, 0, 2000, NULL, 'Triple', 'Grupo Comidas', 1796922000000, 'historico'
  FROM rooms r WHERE r.hotel_id = 'prado' AND r.number = '2'
    AND NOT EXISTS (SELECT 1 FROM stays s WHERE s.room_id = r.id AND s.checkout_mode IS NOT 'cancelada' AND s.check_in_at < 1796922000000 AND COALESCE(s.checked_out_at, s.due_out_at) > 1796846400000);
INSERT INTO sales (hotel_id, local_date, ts, concept, room, stay_id, kind, nights, hours, amount, pay, created_by, room_type, company)
  SELECT 'prado', '2026-12-09', 1796846400000, 'Hab. 2 · Hammer, Kenner y Yonathan · Grupo Comidas', '2', s.id, 'hospedaje', 1, 0, 2000, 'Pendiente', NULL, 'Triple', 'Grupo Comidas'
  FROM stays s JOIN rooms r ON r.id = s.room_id WHERE r.hotel_id = 'prado' AND r.number = '2' AND s.guest = 'Hammer, Kenner y Yonathan' AND s.check_in_at = 1796846400000
    AND NOT EXISTS (SELECT 1 FROM sales x WHERE x.stay_id = s.id);

-- 2026-12-09 · Hab. 3 · Yoni, Joe y Mario
INSERT INTO stays (hotel_id, room_id, guest, kind, check_in_at, due_out_at, nights, hours, rate, created_by, room_type, company, checked_out_at, checkout_mode)
  SELECT 'prado', r.id, 'Yoni, Joe y Mario', 'noche', 1796846460000, 1796922000000, 1, 0, 2000, NULL, 'Triple', 'Grupo Comidas', 1796922000000, 'historico'
  FROM rooms r WHERE r.hotel_id = 'prado' AND r.number = '3'
    AND NOT EXISTS (SELECT 1 FROM stays s WHERE s.room_id = r.id AND s.checkout_mode IS NOT 'cancelada' AND s.check_in_at < 1796922000000 AND COALESCE(s.checked_out_at, s.due_out_at) > 1796846460000);
INSERT INTO sales (hotel_id, local_date, ts, concept, room, stay_id, kind, nights, hours, amount, pay, created_by, room_type, company)
  SELECT 'prado', '2026-12-09', 1796846460000, 'Hab. 3 · Yoni, Joe y Mario · Grupo Comidas', '3', s.id, 'hospedaje', 1, 0, 2000, 'Pendiente', NULL, 'Triple', 'Grupo Comidas'
  FROM stays s JOIN rooms r ON r.id = s.room_id WHERE r.hotel_id = 'prado' AND r.number = '3' AND s.guest = 'Yoni, Joe y Mario' AND s.check_in_at = 1796846460000
    AND NOT EXISTS (SELECT 1 FROM sales x WHERE x.stay_id = s.id);

-- 2026-12-09 · Hab. 6 · Denis Gonzales
INSERT INTO stays (hotel_id, room_id, guest, kind, check_in_at, due_out_at, nights, hours, rate, created_by, room_type, company, checked_out_at, checkout_mode)
  SELECT 'prado', r.id, 'Denis Gonzales', 'noche', 1796846520000, 1796922000000, 1, 0, 1550, NULL, 'Doble', NULL, 1796922000000, 'historico'
  FROM rooms r WHERE r.hotel_id = 'prado' AND r.number = '6'
    AND NOT EXISTS (SELECT 1 FROM stays s WHERE s.room_id = r.id AND s.checkout_mode IS NOT 'cancelada' AND s.check_in_at < 1796922000000 AND COALESCE(s.checked_out_at, s.due_out_at) > 1796846520000);
INSERT INTO sales (hotel_id, local_date, ts, concept, room, stay_id, kind, nights, hours, amount, pay, created_by, room_type, company)
  SELECT 'prado', '2026-12-09', 1796846520000, 'Hab. 6 · Denis Gonzales', '6', s.id, 'hospedaje', 1, 0, 1550, 'Efectivo', NULL, 'Doble', NULL
  FROM stays s JOIN rooms r ON r.id = s.room_id WHERE r.hotel_id = 'prado' AND r.number = '6' AND s.guest = 'Denis Gonzales' AND s.check_in_at = 1796846520000
    AND NOT EXISTS (SELECT 1 FROM sales x WHERE x.stay_id = s.id);

INSERT INTO audit (action, entity, entity_id, detail, ts) SELECT 'carga_reporte', 'reporte', '2026-12-09', '{"hotel":"prado"}', 1796846400000
  WHERE NOT EXISTS (SELECT 1 FROM audit WHERE action = 'carga_reporte' AND entity_id = '2026-12-09' AND detail LIKE '%prado%');

-- ===== 2026-12-10 ===== (efectivo L 1,250 · total L 1,250)
-- 2026-12-10 · Hab. 2 · Hammer, Kenner y Yonathan
INSERT INTO stays (hotel_id, room_id, guest, kind, check_in_at, due_out_at, nights, hours, rate, created_by, room_type, company, checked_out_at, checkout_mode)
  SELECT 'prado', r.id, 'Hammer, Kenner y Yonathan', 'noche', 1796932800000, 1797008400000, 1, 0, 2000, NULL, 'Triple', 'Grupo Comidas', 1797008400000, 'historico'
  FROM rooms r WHERE r.hotel_id = 'prado' AND r.number = '2'
    AND NOT EXISTS (SELECT 1 FROM stays s WHERE s.room_id = r.id AND s.checkout_mode IS NOT 'cancelada' AND s.check_in_at < 1797008400000 AND COALESCE(s.checked_out_at, s.due_out_at) > 1796932800000);
INSERT INTO sales (hotel_id, local_date, ts, concept, room, stay_id, kind, nights, hours, amount, pay, created_by, room_type, company)
  SELECT 'prado', '2026-12-10', 1796932800000, 'Hab. 2 · Hammer, Kenner y Yonathan · Grupo Comidas', '2', s.id, 'hospedaje', 1, 0, 2000, 'Pendiente', NULL, 'Triple', 'Grupo Comidas'
  FROM stays s JOIN rooms r ON r.id = s.room_id WHERE r.hotel_id = 'prado' AND r.number = '2' AND s.guest = 'Hammer, Kenner y Yonathan' AND s.check_in_at = 1796932800000
    AND NOT EXISTS (SELECT 1 FROM sales x WHERE x.stay_id = s.id);

-- 2026-12-10 · Hab. 3 · Yoni, Joe y Mario
INSERT INTO stays (hotel_id, room_id, guest, kind, check_in_at, due_out_at, nights, hours, rate, created_by, room_type, company, checked_out_at, checkout_mode)
  SELECT 'prado', r.id, 'Yoni, Joe y Mario', 'noche', 1796932860000, 1797008400000, 1, 0, 2000, NULL, 'Triple', 'Grupo Comidas', 1797008400000, 'historico'
  FROM rooms r WHERE r.hotel_id = 'prado' AND r.number = '3'
    AND NOT EXISTS (SELECT 1 FROM stays s WHERE s.room_id = r.id AND s.checkout_mode IS NOT 'cancelada' AND s.check_in_at < 1797008400000 AND COALESCE(s.checked_out_at, s.due_out_at) > 1796932860000);
INSERT INTO sales (hotel_id, local_date, ts, concept, room, stay_id, kind, nights, hours, amount, pay, created_by, room_type, company)
  SELECT 'prado', '2026-12-10', 1796932860000, 'Hab. 3 · Yoni, Joe y Mario · Grupo Comidas', '3', s.id, 'hospedaje', 1, 0, 2000, 'Pendiente', NULL, 'Triple', 'Grupo Comidas'
  FROM stays s JOIN rooms r ON r.id = s.room_id WHERE r.hotel_id = 'prado' AND r.number = '3' AND s.guest = 'Yoni, Joe y Mario' AND s.check_in_at = 1796932860000
    AND NOT EXISTS (SELECT 1 FROM sales x WHERE x.stay_id = s.id);

-- 2026-12-10 · Hab. 8 · Marvin Romero
INSERT INTO stays (hotel_id, room_id, guest, kind, check_in_at, due_out_at, nights, hours, rate, created_by, room_type, company, checked_out_at, checkout_mode)
  SELECT 'prado', r.id, 'Marvin Romero', 'noche', 1796932920000, 1797008400000, 1, 0, 1250, NULL, 'Sencilla', 'Pelsa', 1797008400000, 'historico'
  FROM rooms r WHERE r.hotel_id = 'prado' AND r.number = '8'
    AND NOT EXISTS (SELECT 1 FROM stays s WHERE s.room_id = r.id AND s.checkout_mode IS NOT 'cancelada' AND s.check_in_at < 1797008400000 AND COALESCE(s.checked_out_at, s.due_out_at) > 1796932920000);
INSERT INTO sales (hotel_id, local_date, ts, concept, room, stay_id, kind, nights, hours, amount, pay, created_by, room_type, company)
  SELECT 'prado', '2026-12-10', 1796932920000, 'Hab. 8 · Marvin Romero · Pelsa', '8', s.id, 'hospedaje', 1, 0, 1250, 'Pendiente', NULL, 'Sencilla', 'Pelsa'
  FROM stays s JOIN rooms r ON r.id = s.room_id WHERE r.hotel_id = 'prado' AND r.number = '8' AND s.guest = 'Marvin Romero' AND s.check_in_at = 1796932920000
    AND NOT EXISTS (SELECT 1 FROM sales x WHERE x.stay_id = s.id);

-- 2026-12-10 · Hab. 11 · Edwin Rodríguez
INSERT INTO stays (hotel_id, room_id, guest, kind, check_in_at, due_out_at, nights, hours, rate, created_by, room_type, company, checked_out_at, checkout_mode)
  SELECT 'prado', r.id, 'Edwin Rodríguez', 'noche', 1796932980000, 1797008400000, 1, 0, 1400, NULL, 'Sencilla', 'Grupo Comidas', 1797008400000, 'historico'
  FROM rooms r WHERE r.hotel_id = 'prado' AND r.number = '11'
    AND NOT EXISTS (SELECT 1 FROM stays s WHERE s.room_id = r.id AND s.checkout_mode IS NOT 'cancelada' AND s.check_in_at < 1797008400000 AND COALESCE(s.checked_out_at, s.due_out_at) > 1796932980000);
INSERT INTO sales (hotel_id, local_date, ts, concept, room, stay_id, kind, nights, hours, amount, pay, created_by, room_type, company)
  SELECT 'prado', '2026-12-10', 1796932980000, 'Hab. 11 · Edwin Rodríguez · Grupo Comidas', '11', s.id, 'hospedaje', 1, 0, 1400, 'Pendiente', NULL, 'Sencilla', 'Grupo Comidas'
  FROM stays s JOIN rooms r ON r.id = s.room_id WHERE r.hotel_id = 'prado' AND r.number = '11' AND s.guest = 'Edwin Rodríguez' AND s.check_in_at = 1796932980000
    AND NOT EXISTS (SELECT 1 FROM sales x WHERE x.stay_id = s.id);

-- 2026-12-10 · Hab. 13 · José Sales
INSERT INTO stays (hotel_id, room_id, guest, kind, check_in_at, due_out_at, nights, hours, rate, created_by, room_type, company, checked_out_at, checkout_mode)
  SELECT 'prado', r.id, 'José Sales', 'noche', 1796933040000, 1797008400000, 1, 0, 1400, NULL, 'Sencilla', 'Grupo Comidas', 1797008400000, 'historico'
  FROM rooms r WHERE r.hotel_id = 'prado' AND r.number = '13'
    AND NOT EXISTS (SELECT 1 FROM stays s WHERE s.room_id = r.id AND s.checkout_mode IS NOT 'cancelada' AND s.check_in_at < 1797008400000 AND COALESCE(s.checked_out_at, s.due_out_at) > 1796933040000);
INSERT INTO sales (hotel_id, local_date, ts, concept, room, stay_id, kind, nights, hours, amount, pay, created_by, room_type, company)
  SELECT 'prado', '2026-12-10', 1796933040000, 'Hab. 13 · José Sales · Grupo Comidas', '13', s.id, 'hospedaje', 1, 0, 1400, 'Pendiente', NULL, 'Sencilla', 'Grupo Comidas'
  FROM stays s JOIN rooms r ON r.id = s.room_id WHERE r.hotel_id = 'prado' AND r.number = '13' AND s.guest = 'José Sales' AND s.check_in_at = 1796933040000
    AND NOT EXISTS (SELECT 1 FROM sales x WHERE x.stay_id = s.id);

-- 2026-12-10 · Hab. 14 · Johnny Aguilera
INSERT INTO stays (hotel_id, room_id, guest, kind, check_in_at, due_out_at, nights, hours, rate, created_by, room_type, company, checked_out_at, checkout_mode)
  SELECT 'prado', r.id, 'Johnny Aguilera', 'noche', 1796933100000, 1797008400000, 1, 0, 1250, NULL, 'Sencilla', NULL, 1797008400000, 'historico'
  FROM rooms r WHERE r.hotel_id = 'prado' AND r.number = '14'
    AND NOT EXISTS (SELECT 1 FROM stays s WHERE s.room_id = r.id AND s.checkout_mode IS NOT 'cancelada' AND s.check_in_at < 1797008400000 AND COALESCE(s.checked_out_at, s.due_out_at) > 1796933100000);
INSERT INTO sales (hotel_id, local_date, ts, concept, room, stay_id, kind, nights, hours, amount, pay, created_by, room_type, company)
  SELECT 'prado', '2026-12-10', 1796933100000, 'Hab. 14 · Johnny Aguilera', '14', s.id, 'hospedaje', 1, 0, 1250, 'Efectivo', NULL, 'Sencilla', NULL
  FROM stays s JOIN rooms r ON r.id = s.room_id WHERE r.hotel_id = 'prado' AND r.number = '14' AND s.guest = 'Johnny Aguilera' AND s.check_in_at = 1796933100000
    AND NOT EXISTS (SELECT 1 FROM sales x WHERE x.stay_id = s.id);

INSERT INTO audit (action, entity, entity_id, detail, ts) SELECT 'carga_reporte', 'reporte', '2026-12-10', '{"hotel":"prado","por":"Brenda"}', 1796932800000
  WHERE NOT EXISTS (SELECT 1 FROM audit WHERE action = 'carga_reporte' AND entity_id = '2026-12-10' AND detail LIKE '%prado%');
