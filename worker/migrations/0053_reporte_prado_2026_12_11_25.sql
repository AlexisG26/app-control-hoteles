-- Reportes en papel de Hostal Prado Alto del 11 al 25/12/2026 (historial). Prueba piloto: si la app ya tiene esa habitación en esas noches, se deja lo de la app y no se duplica.
-- Grupo Comidas a crédito con su tarifa (sencilla 1,400, doble 1,700, triple 2,000). Los cobros de L 750 se cargan por hora, como antes.
-- 19/12: el grupo Infrat (6 triples) pagó L 6,900 por transferencia el 15/12 (L 1,150 por habitación). 19/12 Alexis Martínez y Nava Guillén: 'pago' sin monto, se cargan a L 1,250 por confirmar.
-- 15/12: Pelsa pagó L 2,478.99 (transferencia): se aplica a David Zúniga (03/12) y Marvin Romero (10/12); quedan L 21.01 por aclarar.

-- 2026-12-11 · Hab. 1 · Carlos Agüero
INSERT INTO stays (hotel_id, room_id, guest, kind, check_in_at, due_out_at, nights, hours, rate, created_by, room_type, company, checked_out_at, checkout_mode)
  SELECT 'prado', r.id, 'Carlos Agüero', 'noche', 1797019200000, 1797094800000, 1, 0, 1400, NULL, 'Sencilla', 'Grupo Comidas', 1797094800000, 'historico'
  FROM rooms r WHERE r.hotel_id = 'prado' AND r.number = '1'
    AND NOT EXISTS (SELECT 1 FROM stays s WHERE s.room_id = r.id AND s.checkout_mode IS NOT 'cancelada' AND s.check_in_at < 1797094800000 AND COALESCE(s.checked_out_at, s.due_out_at) > 1797019200000);
INSERT INTO sales (hotel_id, local_date, ts, concept, room, stay_id, kind, nights, hours, amount, pay, created_by, room_type, company, po)
  SELECT 'prado', '2026-12-11', 1797019200000, 'Hab. 1 · Carlos Agüero · Grupo Comidas', '1', s.id, 'hospedaje', 1, 0, 1400, 'Pendiente', NULL, 'Sencilla', 'Grupo Comidas', NULL
  FROM stays s JOIN rooms r ON r.id = s.room_id WHERE r.hotel_id = 'prado' AND r.number = '1' AND s.guest = 'Carlos Agüero' AND s.check_in_at = 1797019200000 AND s.checkout_mode = 'historico'
    AND NOT EXISTS (SELECT 1 FROM sales x WHERE x.stay_id = s.id AND x.ts = 1797019200000);

-- 2026-12-11 · Hab. 2 · Hammer Pérez, Kenner López y Yonathan Martínez
INSERT INTO stays (hotel_id, room_id, guest, kind, check_in_at, due_out_at, nights, hours, rate, created_by, room_type, company, checked_out_at, checkout_mode)
  SELECT 'prado', r.id, 'Hammer Pérez, Kenner López y Yonathan Martínez', 'noche', 1797019260000, 1797094800000, 1, 0, 2000, NULL, 'Triple', 'Grupo Comidas', 1797094800000, 'historico'
  FROM rooms r WHERE r.hotel_id = 'prado' AND r.number = '2'
    AND NOT EXISTS (SELECT 1 FROM stays s WHERE s.room_id = r.id AND s.checkout_mode IS NOT 'cancelada' AND s.check_in_at < 1797094800000 AND COALESCE(s.checked_out_at, s.due_out_at) > 1797019260000);
INSERT INTO sales (hotel_id, local_date, ts, concept, room, stay_id, kind, nights, hours, amount, pay, created_by, room_type, company, po)
  SELECT 'prado', '2026-12-11', 1797019260000, 'Hab. 2 · Hammer Pérez, Kenner López y Yonathan Martínez · Grupo Comidas', '2', s.id, 'hospedaje', 1, 0, 2000, 'Pendiente', NULL, 'Triple', 'Grupo Comidas', NULL
  FROM stays s JOIN rooms r ON r.id = s.room_id WHERE r.hotel_id = 'prado' AND r.number = '2' AND s.guest = 'Hammer Pérez, Kenner López y Yonathan Martínez' AND s.check_in_at = 1797019260000 AND s.checkout_mode = 'historico'
    AND NOT EXISTS (SELECT 1 FROM sales x WHERE x.stay_id = s.id AND x.ts = 1797019260000);

-- 2026-12-11 · Hab. 3 · Yoni Pineda, Joe Laínez y Mario Pineda
INSERT INTO stays (hotel_id, room_id, guest, kind, check_in_at, due_out_at, nights, hours, rate, created_by, room_type, company, checked_out_at, checkout_mode)
  SELECT 'prado', r.id, 'Yoni Pineda, Joe Laínez y Mario Pineda', 'noche', 1797019320000, 1797094800000, 1, 0, 2000, NULL, 'Triple', 'Grupo Comidas', 1797094800000, 'historico'
  FROM rooms r WHERE r.hotel_id = 'prado' AND r.number = '3'
    AND NOT EXISTS (SELECT 1 FROM stays s WHERE s.room_id = r.id AND s.checkout_mode IS NOT 'cancelada' AND s.check_in_at < 1797094800000 AND COALESCE(s.checked_out_at, s.due_out_at) > 1797019320000);
INSERT INTO sales (hotel_id, local_date, ts, concept, room, stay_id, kind, nights, hours, amount, pay, created_by, room_type, company, po)
  SELECT 'prado', '2026-12-11', 1797019320000, 'Hab. 3 · Yoni Pineda, Joe Laínez y Mario Pineda · Grupo Comidas', '3', s.id, 'hospedaje', 1, 0, 2000, 'Pendiente', NULL, 'Triple', 'Grupo Comidas', NULL
  FROM stays s JOIN rooms r ON r.id = s.room_id WHERE r.hotel_id = 'prado' AND r.number = '3' AND s.guest = 'Yoni Pineda, Joe Laínez y Mario Pineda' AND s.check_in_at = 1797019320000 AND s.checkout_mode = 'historico'
    AND NOT EXISTS (SELECT 1 FROM sales x WHERE x.stay_id = s.id AND x.ts = 1797019320000);

-- 2026-12-11 · Hab. 4 · Ady Dubón y Junior Sáenz
INSERT INTO stays (hotel_id, room_id, guest, kind, check_in_at, due_out_at, nights, hours, rate, created_by, room_type, company, checked_out_at, checkout_mode)
  SELECT 'prado', r.id, 'Ady Dubón y Junior Sáenz', 'noche', 1797019380000, 1797094800000, 1, 0, 1700, NULL, 'Doble', 'Grupo Comidas', 1797094800000, 'historico'
  FROM rooms r WHERE r.hotel_id = 'prado' AND r.number = '4'
    AND NOT EXISTS (SELECT 1 FROM stays s WHERE s.room_id = r.id AND s.checkout_mode IS NOT 'cancelada' AND s.check_in_at < 1797094800000 AND COALESCE(s.checked_out_at, s.due_out_at) > 1797019380000);
INSERT INTO sales (hotel_id, local_date, ts, concept, room, stay_id, kind, nights, hours, amount, pay, created_by, room_type, company, po)
  SELECT 'prado', '2026-12-11', 1797019380000, 'Hab. 4 · Ady Dubón y Junior Sáenz · Grupo Comidas', '4', s.id, 'hospedaje', 1, 0, 1700, 'Pendiente', NULL, 'Doble', 'Grupo Comidas', NULL
  FROM stays s JOIN rooms r ON r.id = s.room_id WHERE r.hotel_id = 'prado' AND r.number = '4' AND s.guest = 'Ady Dubón y Junior Sáenz' AND s.check_in_at = 1797019380000 AND s.checkout_mode = 'historico'
    AND NOT EXISTS (SELECT 1 FROM sales x WHERE x.stay_id = s.id AND x.ts = 1797019380000);

-- 2026-12-11 · Hab. 5 · Stiven Lozano
INSERT INTO stays (hotel_id, room_id, guest, kind, check_in_at, due_out_at, nights, hours, rate, created_by, room_type, company, checked_out_at, checkout_mode)
  SELECT 'prado', r.id, 'Stiven Lozano', 'noche', 1797019440000, 1797094800000, 1, 0, 1700, NULL, 'Doble', 'Grupo Comidas', 1797094800000, 'historico'
  FROM rooms r WHERE r.hotel_id = 'prado' AND r.number = '5'
    AND NOT EXISTS (SELECT 1 FROM stays s WHERE s.room_id = r.id AND s.checkout_mode IS NOT 'cancelada' AND s.check_in_at < 1797094800000 AND COALESCE(s.checked_out_at, s.due_out_at) > 1797019440000);
INSERT INTO sales (hotel_id, local_date, ts, concept, room, stay_id, kind, nights, hours, amount, pay, created_by, room_type, company, po)
  SELECT 'prado', '2026-12-11', 1797019440000, 'Hab. 5 · Stiven Lozano · Grupo Comidas', '5', s.id, 'hospedaje', 1, 0, 1700, 'Pendiente', NULL, 'Doble', 'Grupo Comidas', NULL
  FROM stays s JOIN rooms r ON r.id = s.room_id WHERE r.hotel_id = 'prado' AND r.number = '5' AND s.guest = 'Stiven Lozano' AND s.check_in_at = 1797019440000 AND s.checkout_mode = 'historico'
    AND NOT EXISTS (SELECT 1 FROM sales x WHERE x.stay_id = s.id AND x.ts = 1797019440000);

-- 2026-12-11 · Hab. 6 · Fredy y Alejandro
INSERT INTO stays (hotel_id, room_id, guest, kind, check_in_at, due_out_at, nights, hours, rate, created_by, room_type, company, checked_out_at, checkout_mode)
  SELECT 'prado', r.id, 'Fredy y Alejandro', 'noche', 1797019500000, 1797094800000, 1, 0, 1700, NULL, 'Doble', 'Grupo Comidas', 1797094800000, 'historico'
  FROM rooms r WHERE r.hotel_id = 'prado' AND r.number = '6'
    AND NOT EXISTS (SELECT 1 FROM stays s WHERE s.room_id = r.id AND s.checkout_mode IS NOT 'cancelada' AND s.check_in_at < 1797094800000 AND COALESCE(s.checked_out_at, s.due_out_at) > 1797019500000);
INSERT INTO sales (hotel_id, local_date, ts, concept, room, stay_id, kind, nights, hours, amount, pay, created_by, room_type, company, po)
  SELECT 'prado', '2026-12-11', 1797019500000, 'Hab. 6 · Fredy y Alejandro · Grupo Comidas', '6', s.id, 'hospedaje', 1, 0, 1700, 'Pendiente', NULL, 'Doble', 'Grupo Comidas', NULL
  FROM stays s JOIN rooms r ON r.id = s.room_id WHERE r.hotel_id = 'prado' AND r.number = '6' AND s.guest = 'Fredy y Alejandro' AND s.check_in_at = 1797019500000 AND s.checkout_mode = 'historico'
    AND NOT EXISTS (SELECT 1 FROM sales x WHERE x.stay_id = s.id AND x.ts = 1797019500000);

-- 2026-12-11 · Hab. 7 · José y Yeison
INSERT INTO stays (hotel_id, room_id, guest, kind, check_in_at, due_out_at, nights, hours, rate, created_by, room_type, company, checked_out_at, checkout_mode)
  SELECT 'prado', r.id, 'José y Yeison', 'noche', 1797019560000, 1797094800000, 1, 0, 1700, NULL, 'Doble', 'Grupo Comidas', 1797094800000, 'historico'
  FROM rooms r WHERE r.hotel_id = 'prado' AND r.number = '7'
    AND NOT EXISTS (SELECT 1 FROM stays s WHERE s.room_id = r.id AND s.checkout_mode IS NOT 'cancelada' AND s.check_in_at < 1797094800000 AND COALESCE(s.checked_out_at, s.due_out_at) > 1797019560000);
INSERT INTO sales (hotel_id, local_date, ts, concept, room, stay_id, kind, nights, hours, amount, pay, created_by, room_type, company, po)
  SELECT 'prado', '2026-12-11', 1797019560000, 'Hab. 7 · José y Yeison · Grupo Comidas', '7', s.id, 'hospedaje', 1, 0, 1700, 'Pendiente', NULL, 'Doble', 'Grupo Comidas', NULL
  FROM stays s JOIN rooms r ON r.id = s.room_id WHERE r.hotel_id = 'prado' AND r.number = '7' AND s.guest = 'José y Yeison' AND s.check_in_at = 1797019560000 AND s.checkout_mode = 'historico'
    AND NOT EXISTS (SELECT 1 FROM sales x WHERE x.stay_id = s.id AND x.ts = 1797019560000);

-- 2026-12-11 · Hab. 8 · Jorge Canales
INSERT INTO stays (hotel_id, room_id, guest, kind, check_in_at, due_out_at, nights, hours, rate, created_by, room_type, company, checked_out_at, checkout_mode)
  SELECT 'prado', r.id, 'Jorge Canales', 'noche', 1797019620000, 1797094800000, 1, 0, 1400, NULL, 'Sencilla', 'Grupo Comidas', 1797094800000, 'historico'
  FROM rooms r WHERE r.hotel_id = 'prado' AND r.number = '8'
    AND NOT EXISTS (SELECT 1 FROM stays s WHERE s.room_id = r.id AND s.checkout_mode IS NOT 'cancelada' AND s.check_in_at < 1797094800000 AND COALESCE(s.checked_out_at, s.due_out_at) > 1797019620000);
INSERT INTO sales (hotel_id, local_date, ts, concept, room, stay_id, kind, nights, hours, amount, pay, created_by, room_type, company, po)
  SELECT 'prado', '2026-12-11', 1797019620000, 'Hab. 8 · Jorge Canales · Grupo Comidas', '8', s.id, 'hospedaje', 1, 0, 1400, 'Pendiente', NULL, 'Sencilla', 'Grupo Comidas', NULL
  FROM stays s JOIN rooms r ON r.id = s.room_id WHERE r.hotel_id = 'prado' AND r.number = '8' AND s.guest = 'Jorge Canales' AND s.check_in_at = 1797019620000 AND s.checkout_mode = 'historico'
    AND NOT EXISTS (SELECT 1 FROM sales x WHERE x.stay_id = s.id AND x.ts = 1797019620000);

-- 2026-12-11 · Hab. 9 · Orlin Regalado
INSERT INTO stays (hotel_id, room_id, guest, kind, check_in_at, due_out_at, nights, hours, rate, created_by, room_type, company, checked_out_at, checkout_mode)
  SELECT 'prado', r.id, 'Orlin Regalado', 'noche', 1797019680000, 1797094800000, 1, 0, 1400, NULL, 'Sencilla', 'Grupo Comidas', 1797094800000, 'historico'
  FROM rooms r WHERE r.hotel_id = 'prado' AND r.number = '9'
    AND NOT EXISTS (SELECT 1 FROM stays s WHERE s.room_id = r.id AND s.checkout_mode IS NOT 'cancelada' AND s.check_in_at < 1797094800000 AND COALESCE(s.checked_out_at, s.due_out_at) > 1797019680000);
INSERT INTO sales (hotel_id, local_date, ts, concept, room, stay_id, kind, nights, hours, amount, pay, created_by, room_type, company, po)
  SELECT 'prado', '2026-12-11', 1797019680000, 'Hab. 9 · Orlin Regalado · Grupo Comidas', '9', s.id, 'hospedaje', 1, 0, 1400, 'Pendiente', NULL, 'Sencilla', 'Grupo Comidas', NULL
  FROM stays s JOIN rooms r ON r.id = s.room_id WHERE r.hotel_id = 'prado' AND r.number = '9' AND s.guest = 'Orlin Regalado' AND s.check_in_at = 1797019680000 AND s.checkout_mode = 'historico'
    AND NOT EXISTS (SELECT 1 FROM sales x WHERE x.stay_id = s.id AND x.ts = 1797019680000);

-- 2026-12-11 · Hab. 10 · Josefina Canales (2 noches)
INSERT INTO stays (hotel_id, room_id, guest, kind, check_in_at, due_out_at, nights, hours, rate, created_by, room_type, company, checked_out_at, checkout_mode)
  SELECT 'prado', r.id, 'Josefina Canales', 'noche', 1797019740000, 1797181200000, 2, 0, 2000.0, NULL, 'Sencilla', NULL, 1797181200000, 'historico'
  FROM rooms r WHERE r.hotel_id = 'prado' AND r.number = '10'
    AND NOT EXISTS (SELECT 1 FROM stays s WHERE s.room_id = r.id AND s.checkout_mode IS NOT 'cancelada' AND s.check_in_at < 1797181200000 AND COALESCE(s.checked_out_at, s.due_out_at) > 1797019740000);
INSERT INTO sales (hotel_id, local_date, ts, concept, room, stay_id, kind, nights, hours, amount, pay, created_by, room_type, company, po)
  SELECT 'prado', '2026-12-12', 1797106170000, 'Hab. 10 · Josefina Canales (pagó L 4,000 el 12/12)', '10', s.id, 'hospedaje', 2, 0, 4000, 'Efectivo', NULL, 'Sencilla', NULL, NULL
  FROM stays s JOIN rooms r ON r.id = s.room_id WHERE r.hotel_id = 'prado' AND r.number = '10' AND s.guest = 'Josefina Canales' AND s.check_in_at = 1797019740000 AND s.checkout_mode = 'historico'
    AND NOT EXISTS (SELECT 1 FROM sales x WHERE x.stay_id = s.id AND x.ts = 1797106170000);

-- 2026-12-11 · Hab. 11 · Edwin Rodríguez
INSERT INTO stays (hotel_id, room_id, guest, kind, check_in_at, due_out_at, nights, hours, rate, created_by, room_type, company, checked_out_at, checkout_mode)
  SELECT 'prado', r.id, 'Edwin Rodríguez', 'noche', 1797019800000, 1797094800000, 1, 0, 1400, NULL, 'Sencilla', 'Grupo Comidas', 1797094800000, 'historico'
  FROM rooms r WHERE r.hotel_id = 'prado' AND r.number = '11'
    AND NOT EXISTS (SELECT 1 FROM stays s WHERE s.room_id = r.id AND s.checkout_mode IS NOT 'cancelada' AND s.check_in_at < 1797094800000 AND COALESCE(s.checked_out_at, s.due_out_at) > 1797019800000);
INSERT INTO sales (hotel_id, local_date, ts, concept, room, stay_id, kind, nights, hours, amount, pay, created_by, room_type, company, po)
  SELECT 'prado', '2026-12-11', 1797019800000, 'Hab. 11 · Edwin Rodríguez · Grupo Comidas', '11', s.id, 'hospedaje', 1, 0, 1400, 'Pendiente', NULL, 'Sencilla', 'Grupo Comidas', NULL
  FROM stays s JOIN rooms r ON r.id = s.room_id WHERE r.hotel_id = 'prado' AND r.number = '11' AND s.guest = 'Edwin Rodríguez' AND s.check_in_at = 1797019800000 AND s.checkout_mode = 'historico'
    AND NOT EXISTS (SELECT 1 FROM sales x WHERE x.stay_id = s.id AND x.ts = 1797019800000);

-- 2026-12-11 · Hab. 13 · Roberto Cárcamo
INSERT INTO stays (hotel_id, room_id, guest, kind, check_in_at, due_out_at, nights, hours, rate, created_by, room_type, company, checked_out_at, checkout_mode)
  SELECT 'prado', r.id, 'Roberto Cárcamo', 'noche', 1797019860000, 1797094800000, 1, 0, 1400, NULL, 'Sencilla', 'Grupo Comidas', 1797094800000, 'historico'
  FROM rooms r WHERE r.hotel_id = 'prado' AND r.number = '13'
    AND NOT EXISTS (SELECT 1 FROM stays s WHERE s.room_id = r.id AND s.checkout_mode IS NOT 'cancelada' AND s.check_in_at < 1797094800000 AND COALESCE(s.checked_out_at, s.due_out_at) > 1797019860000);
INSERT INTO sales (hotel_id, local_date, ts, concept, room, stay_id, kind, nights, hours, amount, pay, created_by, room_type, company, po)
  SELECT 'prado', '2026-12-11', 1797019860000, 'Hab. 13 · Roberto Cárcamo · Grupo Comidas', '13', s.id, 'hospedaje', 1, 0, 1400, 'Pendiente', NULL, 'Sencilla', 'Grupo Comidas', NULL
  FROM stays s JOIN rooms r ON r.id = s.room_id WHERE r.hotel_id = 'prado' AND r.number = '13' AND s.guest = 'Roberto Cárcamo' AND s.check_in_at = 1797019860000 AND s.checkout_mode = 'historico'
    AND NOT EXISTS (SELECT 1 FROM sales x WHERE x.stay_id = s.id AND x.ts = 1797019860000);

-- 2026-12-11 · Hab. 14 · Yobany Luque
INSERT INTO stays (hotel_id, room_id, guest, kind, check_in_at, due_out_at, nights, hours, rate, created_by, room_type, company, checked_out_at, checkout_mode)
  SELECT 'prado', r.id, 'Yobany Luque', 'noche', 1797019920000, 1797094800000, 1, 0, 1400, NULL, 'Sencilla', 'Grupo Comidas', 1797094800000, 'historico'
  FROM rooms r WHERE r.hotel_id = 'prado' AND r.number = '14'
    AND NOT EXISTS (SELECT 1 FROM stays s WHERE s.room_id = r.id AND s.checkout_mode IS NOT 'cancelada' AND s.check_in_at < 1797094800000 AND COALESCE(s.checked_out_at, s.due_out_at) > 1797019920000);
INSERT INTO sales (hotel_id, local_date, ts, concept, room, stay_id, kind, nights, hours, amount, pay, created_by, room_type, company, po)
  SELECT 'prado', '2026-12-11', 1797019920000, 'Hab. 14 · Yobany Luque · Grupo Comidas', '14', s.id, 'hospedaje', 1, 0, 1400, 'Pendiente', NULL, 'Sencilla', 'Grupo Comidas', NULL
  FROM stays s JOIN rooms r ON r.id = s.room_id WHERE r.hotel_id = 'prado' AND r.number = '14' AND s.guest = 'Yobany Luque' AND s.check_in_at = 1797019920000 AND s.checkout_mode = 'historico'
    AND NOT EXISTS (SELECT 1 FROM sales x WHERE x.stay_id = s.id AND x.ts = 1797019920000);

-- 2026-12-12 · Hab. 2 · Hammer Pérez, Kenner López y Yonathan Martínez
INSERT INTO stays (hotel_id, room_id, guest, kind, check_in_at, due_out_at, nights, hours, rate, created_by, room_type, company, checked_out_at, checkout_mode)
  SELECT 'prado', r.id, 'Hammer Pérez, Kenner López y Yonathan Martínez', 'noche', 1797105600000, 1797181200000, 1, 0, 2000, NULL, 'Triple', 'Grupo Comidas', 1797181200000, 'historico'
  FROM rooms r WHERE r.hotel_id = 'prado' AND r.number = '2'
    AND NOT EXISTS (SELECT 1 FROM stays s WHERE s.room_id = r.id AND s.checkout_mode IS NOT 'cancelada' AND s.check_in_at < 1797181200000 AND COALESCE(s.checked_out_at, s.due_out_at) > 1797105600000);
INSERT INTO sales (hotel_id, local_date, ts, concept, room, stay_id, kind, nights, hours, amount, pay, created_by, room_type, company, po)
  SELECT 'prado', '2026-12-12', 1797105600000, 'Hab. 2 · Hammer Pérez, Kenner López y Yonathan Martínez · Grupo Comidas', '2', s.id, 'hospedaje', 1, 0, 2000, 'Pendiente', NULL, 'Triple', 'Grupo Comidas', NULL
  FROM stays s JOIN rooms r ON r.id = s.room_id WHERE r.hotel_id = 'prado' AND r.number = '2' AND s.guest = 'Hammer Pérez, Kenner López y Yonathan Martínez' AND s.check_in_at = 1797105600000 AND s.checkout_mode = 'historico'
    AND NOT EXISTS (SELECT 1 FROM sales x WHERE x.stay_id = s.id AND x.ts = 1797105600000);

-- 2026-12-12 · Hab. 3 · Yoni Pineda, Joe Laínez y Mario Pineda
INSERT INTO stays (hotel_id, room_id, guest, kind, check_in_at, due_out_at, nights, hours, rate, created_by, room_type, company, checked_out_at, checkout_mode)
  SELECT 'prado', r.id, 'Yoni Pineda, Joe Laínez y Mario Pineda', 'noche', 1797105660000, 1797181200000, 1, 0, 2000, NULL, 'Triple', 'Grupo Comidas', 1797181200000, 'historico'
  FROM rooms r WHERE r.hotel_id = 'prado' AND r.number = '3'
    AND NOT EXISTS (SELECT 1 FROM stays s WHERE s.room_id = r.id AND s.checkout_mode IS NOT 'cancelada' AND s.check_in_at < 1797181200000 AND COALESCE(s.checked_out_at, s.due_out_at) > 1797105660000);
INSERT INTO sales (hotel_id, local_date, ts, concept, room, stay_id, kind, nights, hours, amount, pay, created_by, room_type, company, po)
  SELECT 'prado', '2026-12-12', 1797105660000, 'Hab. 3 · Yoni Pineda, Joe Laínez y Mario Pineda · Grupo Comidas', '3', s.id, 'hospedaje', 1, 0, 2000, 'Pendiente', NULL, 'Triple', 'Grupo Comidas', NULL
  FROM stays s JOIN rooms r ON r.id = s.room_id WHERE r.hotel_id = 'prado' AND r.number = '3' AND s.guest = 'Yoni Pineda, Joe Laínez y Mario Pineda' AND s.check_in_at = 1797105660000 AND s.checkout_mode = 'historico'
    AND NOT EXISTS (SELECT 1 FROM sales x WHERE x.stay_id = s.id AND x.ts = 1797105660000);

-- 2026-12-12 · Hab. 6 · Elda Paz
INSERT INTO stays (hotel_id, room_id, guest, kind, check_in_at, due_out_at, nights, hours, rate, created_by, room_type, company, checked_out_at, checkout_mode)
  SELECT 'prado', r.id, 'Elda Paz', 'noche', 1797105720000, 1797181200000, 1, 0, 1550.0, NULL, 'Doble', NULL, 1797181200000, 'historico'
  FROM rooms r WHERE r.hotel_id = 'prado' AND r.number = '6'
    AND NOT EXISTS (SELECT 1 FROM stays s WHERE s.room_id = r.id AND s.checkout_mode IS NOT 'cancelada' AND s.check_in_at < 1797181200000 AND COALESCE(s.checked_out_at, s.due_out_at) > 1797105720000);
INSERT INTO sales (hotel_id, local_date, ts, concept, room, stay_id, kind, nights, hours, amount, pay, created_by, room_type, company, po)
  SELECT 'prado', '2026-12-12', 1797105720000, 'Hab. 6 · Elda Paz', '6', s.id, 'hospedaje', 1, 0, 1550, 'Efectivo', NULL, 'Doble', NULL, NULL
  FROM stays s JOIN rooms r ON r.id = s.room_id WHERE r.hotel_id = 'prado' AND r.number = '6' AND s.guest = 'Elda Paz' AND s.check_in_at = 1797105720000 AND s.checkout_mode = 'historico'
    AND NOT EXISTS (SELECT 1 FROM sales x WHERE x.stay_id = s.id AND x.ts = 1797105720000);

-- 2026-12-12 · Hab. 8 · Steven Pérez
INSERT INTO stays (hotel_id, room_id, guest, kind, check_in_at, due_out_at, nights, hours, rate, created_by, room_type, company, checked_out_at, checkout_mode)
  SELECT 'prado', r.id, 'Steven Pérez', 'noche', 1797105780000, 1797181200000, 1, 0, 1250.0, NULL, 'Sencilla', NULL, 1797181200000, 'historico'
  FROM rooms r WHERE r.hotel_id = 'prado' AND r.number = '8'
    AND NOT EXISTS (SELECT 1 FROM stays s WHERE s.room_id = r.id AND s.checkout_mode IS NOT 'cancelada' AND s.check_in_at < 1797181200000 AND COALESCE(s.checked_out_at, s.due_out_at) > 1797105780000);
INSERT INTO sales (hotel_id, local_date, ts, concept, room, stay_id, kind, nights, hours, amount, pay, created_by, room_type, company, po)
  SELECT 'prado', '2026-12-12', 1797105780000, 'Hab. 8 · Steven Pérez', '8', s.id, 'hospedaje', 1, 0, 1250, 'Efectivo', NULL, 'Sencilla', NULL, NULL
  FROM stays s JOIN rooms r ON r.id = s.room_id WHERE r.hotel_id = 'prado' AND r.number = '8' AND s.guest = 'Steven Pérez' AND s.check_in_at = 1797105780000 AND s.checkout_mode = 'historico'
    AND NOT EXISTS (SELECT 1 FROM sales x WHERE x.stay_id = s.id AND x.ts = 1797105780000);

-- 2026-12-12 · Hab. 11 · Edwin Rodríguez
INSERT INTO stays (hotel_id, room_id, guest, kind, check_in_at, due_out_at, nights, hours, rate, created_by, room_type, company, checked_out_at, checkout_mode)
  SELECT 'prado', r.id, 'Edwin Rodríguez', 'noche', 1797105840000, 1797181200000, 1, 0, 1400, NULL, 'Sencilla', 'Grupo Comidas', 1797181200000, 'historico'
  FROM rooms r WHERE r.hotel_id = 'prado' AND r.number = '11'
    AND NOT EXISTS (SELECT 1 FROM stays s WHERE s.room_id = r.id AND s.checkout_mode IS NOT 'cancelada' AND s.check_in_at < 1797181200000 AND COALESCE(s.checked_out_at, s.due_out_at) > 1797105840000);
INSERT INTO sales (hotel_id, local_date, ts, concept, room, stay_id, kind, nights, hours, amount, pay, created_by, room_type, company, po)
  SELECT 'prado', '2026-12-12', 1797105840000, 'Hab. 11 · Edwin Rodríguez · Grupo Comidas', '11', s.id, 'hospedaje', 1, 0, 1400, 'Pendiente', NULL, 'Sencilla', 'Grupo Comidas', NULL
  FROM stays s JOIN rooms r ON r.id = s.room_id WHERE r.hotel_id = 'prado' AND r.number = '11' AND s.guest = 'Edwin Rodríguez' AND s.check_in_at = 1797105840000 AND s.checkout_mode = 'historico'
    AND NOT EXISTS (SELECT 1 FROM sales x WHERE x.stay_id = s.id AND x.ts = 1797105840000);

-- 2026-12-13 · Hab. 2 · Hammer Pérez, Kenner López y Yonathan Martínez
INSERT INTO stays (hotel_id, room_id, guest, kind, check_in_at, due_out_at, nights, hours, rate, created_by, room_type, company, checked_out_at, checkout_mode)
  SELECT 'prado', r.id, 'Hammer Pérez, Kenner López y Yonathan Martínez', 'noche', 1797192000000, 1797267600000, 1, 0, 2000, NULL, 'Triple', 'Grupo Comidas', 1797267600000, 'historico'
  FROM rooms r WHERE r.hotel_id = 'prado' AND r.number = '2'
    AND NOT EXISTS (SELECT 1 FROM stays s WHERE s.room_id = r.id AND s.checkout_mode IS NOT 'cancelada' AND s.check_in_at < 1797267600000 AND COALESCE(s.checked_out_at, s.due_out_at) > 1797192000000);
INSERT INTO sales (hotel_id, local_date, ts, concept, room, stay_id, kind, nights, hours, amount, pay, created_by, room_type, company, po)
  SELECT 'prado', '2026-12-13', 1797192000000, 'Hab. 2 · Hammer Pérez, Kenner López y Yonathan Martínez · Grupo Comidas', '2', s.id, 'hospedaje', 1, 0, 2000, 'Pendiente', NULL, 'Triple', 'Grupo Comidas', NULL
  FROM stays s JOIN rooms r ON r.id = s.room_id WHERE r.hotel_id = 'prado' AND r.number = '2' AND s.guest = 'Hammer Pérez, Kenner López y Yonathan Martínez' AND s.check_in_at = 1797192000000 AND s.checkout_mode = 'historico'
    AND NOT EXISTS (SELECT 1 FROM sales x WHERE x.stay_id = s.id AND x.ts = 1797192000000);

-- 2026-12-13 · Hab. 3 · Yoni Pineda, Joe Laínez y Mario Pineda
INSERT INTO stays (hotel_id, room_id, guest, kind, check_in_at, due_out_at, nights, hours, rate, created_by, room_type, company, checked_out_at, checkout_mode)
  SELECT 'prado', r.id, 'Yoni Pineda, Joe Laínez y Mario Pineda', 'noche', 1797192060000, 1797267600000, 1, 0, 2000, NULL, 'Triple', 'Grupo Comidas', 1797267600000, 'historico'
  FROM rooms r WHERE r.hotel_id = 'prado' AND r.number = '3'
    AND NOT EXISTS (SELECT 1 FROM stays s WHERE s.room_id = r.id AND s.checkout_mode IS NOT 'cancelada' AND s.check_in_at < 1797267600000 AND COALESCE(s.checked_out_at, s.due_out_at) > 1797192060000);
INSERT INTO sales (hotel_id, local_date, ts, concept, room, stay_id, kind, nights, hours, amount, pay, created_by, room_type, company, po)
  SELECT 'prado', '2026-12-13', 1797192060000, 'Hab. 3 · Yoni Pineda, Joe Laínez y Mario Pineda · Grupo Comidas', '3', s.id, 'hospedaje', 1, 0, 2000, 'Pendiente', NULL, 'Triple', 'Grupo Comidas', NULL
  FROM stays s JOIN rooms r ON r.id = s.room_id WHERE r.hotel_id = 'prado' AND r.number = '3' AND s.guest = 'Yoni Pineda, Joe Laínez y Mario Pineda' AND s.check_in_at = 1797192060000 AND s.checkout_mode = 'historico'
    AND NOT EXISTS (SELECT 1 FROM sales x WHERE x.stay_id = s.id AND x.ts = 1797192060000);

-- 2026-12-13 · Hab. 5 · Zoila Caballero
INSERT INTO stays (hotel_id, room_id, guest, kind, check_in_at, due_out_at, nights, hours, rate, created_by, room_type, company, checked_out_at, checkout_mode)
  SELECT 'prado', r.id, 'Zoila Caballero', 'noche', 1797192120000, 1797267600000, 1, 0, 1387.0, NULL, 'Triple', NULL, 1797267600000, 'historico'
  FROM rooms r WHERE r.hotel_id = 'prado' AND r.number = '5'
    AND NOT EXISTS (SELECT 1 FROM stays s WHERE s.room_id = r.id AND s.checkout_mode IS NOT 'cancelada' AND s.check_in_at < 1797267600000 AND COALESCE(s.checked_out_at, s.due_out_at) > 1797192120000);
INSERT INTO sales (hotel_id, local_date, ts, concept, room, stay_id, kind, nights, hours, amount, pay, created_by, room_type, company, po)
  SELECT 'prado', '2026-12-13', 1797192120000, 'Hab. 5 · Zoila Caballero', '5', s.id, 'hospedaje', 1, 0, 1387, 'Efectivo', NULL, 'Triple', NULL, NULL
  FROM stays s JOIN rooms r ON r.id = s.room_id WHERE r.hotel_id = 'prado' AND r.number = '5' AND s.guest = 'Zoila Caballero' AND s.check_in_at = 1797192120000 AND s.checkout_mode = 'historico'
    AND NOT EXISTS (SELECT 1 FROM sales x WHERE x.stay_id = s.id AND x.ts = 1797192120000);

-- 2026-12-13 · Hab. 8 · María Orellana
INSERT INTO stays (hotel_id, room_id, guest, kind, check_in_at, due_out_at, nights, hours, rate, created_by, room_type, company, checked_out_at, checkout_mode)
  SELECT 'prado', r.id, 'María Orellana', 'noche', 1797192180000, 1797267600000, 1, 0, 1000.0, NULL, 'Sencilla', NULL, 1797267600000, 'historico'
  FROM rooms r WHERE r.hotel_id = 'prado' AND r.number = '8'
    AND NOT EXISTS (SELECT 1 FROM stays s WHERE s.room_id = r.id AND s.checkout_mode IS NOT 'cancelada' AND s.check_in_at < 1797267600000 AND COALESCE(s.checked_out_at, s.due_out_at) > 1797192180000);
INSERT INTO sales (hotel_id, local_date, ts, concept, room, stay_id, kind, nights, hours, amount, pay, created_by, room_type, company, po)
  SELECT 'prado', '2026-12-13', 1797192180000, 'Hab. 8 · María Orellana', '8', s.id, 'hospedaje', 1, 0, 1000, 'Efectivo', NULL, 'Sencilla', NULL, NULL
  FROM stays s JOIN rooms r ON r.id = s.room_id WHERE r.hotel_id = 'prado' AND r.number = '8' AND s.guest = 'María Orellana' AND s.check_in_at = 1797192180000 AND s.checkout_mode = 'historico'
    AND NOT EXISTS (SELECT 1 FROM sales x WHERE x.stay_id = s.id AND x.ts = 1797192180000);

-- 2026-12-13 · Hab. 11 · Edwin Rodríguez
INSERT INTO stays (hotel_id, room_id, guest, kind, check_in_at, due_out_at, nights, hours, rate, created_by, room_type, company, checked_out_at, checkout_mode)
  SELECT 'prado', r.id, 'Edwin Rodríguez', 'noche', 1797192240000, 1797267600000, 1, 0, 1400, NULL, 'Sencilla', 'Grupo Comidas', 1797267600000, 'historico'
  FROM rooms r WHERE r.hotel_id = 'prado' AND r.number = '11'
    AND NOT EXISTS (SELECT 1 FROM stays s WHERE s.room_id = r.id AND s.checkout_mode IS NOT 'cancelada' AND s.check_in_at < 1797267600000 AND COALESCE(s.checked_out_at, s.due_out_at) > 1797192240000);
INSERT INTO sales (hotel_id, local_date, ts, concept, room, stay_id, kind, nights, hours, amount, pay, created_by, room_type, company, po)
  SELECT 'prado', '2026-12-13', 1797192240000, 'Hab. 11 · Edwin Rodríguez · Grupo Comidas', '11', s.id, 'hospedaje', 1, 0, 1400, 'Pendiente', NULL, 'Sencilla', 'Grupo Comidas', NULL
  FROM stays s JOIN rooms r ON r.id = s.room_id WHERE r.hotel_id = 'prado' AND r.number = '11' AND s.guest = 'Edwin Rodríguez' AND s.check_in_at = 1797192240000 AND s.checkout_mode = 'historico'
    AND NOT EXISTS (SELECT 1 FROM sales x WHERE x.stay_id = s.id AND x.ts = 1797192240000);

-- 2026-12-13 · Hab. 12 · Falcón Cinero
INSERT INTO stays (hotel_id, room_id, guest, kind, check_in_at, due_out_at, nights, hours, rate, created_by, room_type, company, checked_out_at, checkout_mode)
  SELECT 'prado', r.id, 'Falcón Cinero', 'noche', 1797192300000, 1797267600000, 1, 0, 1250.0, NULL, 'Sencilla', NULL, 1797267600000, 'historico'
  FROM rooms r WHERE r.hotel_id = 'prado' AND r.number = '12'
    AND NOT EXISTS (SELECT 1 FROM stays s WHERE s.room_id = r.id AND s.checkout_mode IS NOT 'cancelada' AND s.check_in_at < 1797267600000 AND COALESCE(s.checked_out_at, s.due_out_at) > 1797192300000);
INSERT INTO sales (hotel_id, local_date, ts, concept, room, stay_id, kind, nights, hours, amount, pay, created_by, room_type, company, po)
  SELECT 'prado', '2026-12-13', 1797192300000, 'Hab. 12 · Falcón Cinero', '12', s.id, 'hospedaje', 1, 0, 1250, 'Efectivo', NULL, 'Sencilla', NULL, NULL
  FROM stays s JOIN rooms r ON r.id = s.room_id WHERE r.hotel_id = 'prado' AND r.number = '12' AND s.guest = 'Falcón Cinero' AND s.check_in_at = 1797192300000 AND s.checkout_mode = 'historico'
    AND NOT EXISTS (SELECT 1 FROM sales x WHERE x.stay_id = s.id AND x.ts = 1797192300000);

-- 2026-12-14 · Hab. 2 · Hammer Pérez, Kenner López y Yonathan Martínez
INSERT INTO stays (hotel_id, room_id, guest, kind, check_in_at, due_out_at, nights, hours, rate, created_by, room_type, company, checked_out_at, checkout_mode)
  SELECT 'prado', r.id, 'Hammer Pérez, Kenner López y Yonathan Martínez', 'noche', 1797278400000, 1797354000000, 1, 0, 2000, NULL, 'Triple', 'Grupo Comidas', 1797354000000, 'historico'
  FROM rooms r WHERE r.hotel_id = 'prado' AND r.number = '2'
    AND NOT EXISTS (SELECT 1 FROM stays s WHERE s.room_id = r.id AND s.checkout_mode IS NOT 'cancelada' AND s.check_in_at < 1797354000000 AND COALESCE(s.checked_out_at, s.due_out_at) > 1797278400000);
INSERT INTO sales (hotel_id, local_date, ts, concept, room, stay_id, kind, nights, hours, amount, pay, created_by, room_type, company, po)
  SELECT 'prado', '2026-12-14', 1797278400000, 'Hab. 2 · Hammer Pérez, Kenner López y Yonathan Martínez · Grupo Comidas', '2', s.id, 'hospedaje', 1, 0, 2000, 'Pendiente', NULL, 'Triple', 'Grupo Comidas', NULL
  FROM stays s JOIN rooms r ON r.id = s.room_id WHERE r.hotel_id = 'prado' AND r.number = '2' AND s.guest = 'Hammer Pérez, Kenner López y Yonathan Martínez' AND s.check_in_at = 1797278400000 AND s.checkout_mode = 'historico'
    AND NOT EXISTS (SELECT 1 FROM sales x WHERE x.stay_id = s.id AND x.ts = 1797278400000);

-- 2026-12-14 · Hab. 3 · Yoni Pineda, Joe Laínez y Mario Pineda
INSERT INTO stays (hotel_id, room_id, guest, kind, check_in_at, due_out_at, nights, hours, rate, created_by, room_type, company, checked_out_at, checkout_mode)
  SELECT 'prado', r.id, 'Yoni Pineda, Joe Laínez y Mario Pineda', 'noche', 1797278460000, 1797354000000, 1, 0, 2000, NULL, 'Triple', 'Grupo Comidas', 1797354000000, 'historico'
  FROM rooms r WHERE r.hotel_id = 'prado' AND r.number = '3'
    AND NOT EXISTS (SELECT 1 FROM stays s WHERE s.room_id = r.id AND s.checkout_mode IS NOT 'cancelada' AND s.check_in_at < 1797354000000 AND COALESCE(s.checked_out_at, s.due_out_at) > 1797278460000);
INSERT INTO sales (hotel_id, local_date, ts, concept, room, stay_id, kind, nights, hours, amount, pay, created_by, room_type, company, po)
  SELECT 'prado', '2026-12-14', 1797278460000, 'Hab. 3 · Yoni Pineda, Joe Laínez y Mario Pineda · Grupo Comidas', '3', s.id, 'hospedaje', 1, 0, 2000, 'Pendiente', NULL, 'Triple', 'Grupo Comidas', NULL
  FROM stays s JOIN rooms r ON r.id = s.room_id WHERE r.hotel_id = 'prado' AND r.number = '3' AND s.guest = 'Yoni Pineda, Joe Laínez y Mario Pineda' AND s.check_in_at = 1797278460000 AND s.checkout_mode = 'historico'
    AND NOT EXISTS (SELECT 1 FROM sales x WHERE x.stay_id = s.id AND x.ts = 1797278460000);

-- 2026-12-14 · Hab. 11 · Edwin Rodríguez
INSERT INTO stays (hotel_id, room_id, guest, kind, check_in_at, due_out_at, nights, hours, rate, created_by, room_type, company, checked_out_at, checkout_mode)
  SELECT 'prado', r.id, 'Edwin Rodríguez', 'noche', 1797278520000, 1797354000000, 1, 0, 1400, NULL, 'Sencilla', 'Grupo Comidas', 1797354000000, 'historico'
  FROM rooms r WHERE r.hotel_id = 'prado' AND r.number = '11'
    AND NOT EXISTS (SELECT 1 FROM stays s WHERE s.room_id = r.id AND s.checkout_mode IS NOT 'cancelada' AND s.check_in_at < 1797354000000 AND COALESCE(s.checked_out_at, s.due_out_at) > 1797278520000);
INSERT INTO sales (hotel_id, local_date, ts, concept, room, stay_id, kind, nights, hours, amount, pay, created_by, room_type, company, po)
  SELECT 'prado', '2026-12-14', 1797278520000, 'Hab. 11 · Edwin Rodríguez · Grupo Comidas', '11', s.id, 'hospedaje', 1, 0, 1400, 'Pendiente', NULL, 'Sencilla', 'Grupo Comidas', NULL
  FROM stays s JOIN rooms r ON r.id = s.room_id WHERE r.hotel_id = 'prado' AND r.number = '11' AND s.guest = 'Edwin Rodríguez' AND s.check_in_at = 1797278520000 AND s.checkout_mode = 'historico'
    AND NOT EXISTS (SELECT 1 FROM sales x WHERE x.stay_id = s.id AND x.ts = 1797278520000);

-- 2026-12-14 · Hab. 12 · Anita Castillo
INSERT INTO stays (hotel_id, room_id, guest, kind, check_in_at, due_out_at, nights, hours, rate, created_by, room_type, company, checked_out_at, checkout_mode)
  SELECT 'prado', r.id, 'Anita Castillo', 'noche', 1797278580000, 1797354000000, 1, 0, 1250.0, NULL, 'Sencilla', NULL, 1797354000000, 'historico'
  FROM rooms r WHERE r.hotel_id = 'prado' AND r.number = '12'
    AND NOT EXISTS (SELECT 1 FROM stays s WHERE s.room_id = r.id AND s.checkout_mode IS NOT 'cancelada' AND s.check_in_at < 1797354000000 AND COALESCE(s.checked_out_at, s.due_out_at) > 1797278580000);
INSERT INTO sales (hotel_id, local_date, ts, concept, room, stay_id, kind, nights, hours, amount, pay, created_by, room_type, company, po)
  SELECT 'prado', '2026-12-14', 1797278580000, 'Hab. 12 · Anita Castillo', '12', s.id, 'hospedaje', 1, 0, 1250, 'Efectivo', NULL, 'Sencilla', NULL, NULL
  FROM stays s JOIN rooms r ON r.id = s.room_id WHERE r.hotel_id = 'prado' AND r.number = '12' AND s.guest = 'Anita Castillo' AND s.check_in_at = 1797278580000 AND s.checkout_mode = 'historico'
    AND NOT EXISTS (SELECT 1 FROM sales x WHERE x.stay_id = s.id AND x.ts = 1797278580000);

-- 2026-12-15 · Hab. 2 · Hammer Pérez, Kenner López y Yonathan Martínez
INSERT INTO stays (hotel_id, room_id, guest, kind, check_in_at, due_out_at, nights, hours, rate, created_by, room_type, company, checked_out_at, checkout_mode)
  SELECT 'prado', r.id, 'Hammer Pérez, Kenner López y Yonathan Martínez', 'noche', 1797364800000, 1797440400000, 1, 0, 2000, NULL, 'Triple', 'Grupo Comidas', 1797440400000, 'historico'
  FROM rooms r WHERE r.hotel_id = 'prado' AND r.number = '2'
    AND NOT EXISTS (SELECT 1 FROM stays s WHERE s.room_id = r.id AND s.checkout_mode IS NOT 'cancelada' AND s.check_in_at < 1797440400000 AND COALESCE(s.checked_out_at, s.due_out_at) > 1797364800000);
INSERT INTO sales (hotel_id, local_date, ts, concept, room, stay_id, kind, nights, hours, amount, pay, created_by, room_type, company, po)
  SELECT 'prado', '2026-12-15', 1797364800000, 'Hab. 2 · Hammer Pérez, Kenner López y Yonathan Martínez · Grupo Comidas', '2', s.id, 'hospedaje', 1, 0, 2000, 'Pendiente', NULL, 'Triple', 'Grupo Comidas', NULL
  FROM stays s JOIN rooms r ON r.id = s.room_id WHERE r.hotel_id = 'prado' AND r.number = '2' AND s.guest = 'Hammer Pérez, Kenner López y Yonathan Martínez' AND s.check_in_at = 1797364800000 AND s.checkout_mode = 'historico'
    AND NOT EXISTS (SELECT 1 FROM sales x WHERE x.stay_id = s.id AND x.ts = 1797364800000);

-- 2026-12-15 · Hab. 3 · Yoni Pineda, Joe Laínez y Mario Pineda
INSERT INTO stays (hotel_id, room_id, guest, kind, check_in_at, due_out_at, nights, hours, rate, created_by, room_type, company, checked_out_at, checkout_mode)
  SELECT 'prado', r.id, 'Yoni Pineda, Joe Laínez y Mario Pineda', 'noche', 1797364860000, 1797440400000, 1, 0, 2000, NULL, 'Triple', 'Grupo Comidas', 1797440400000, 'historico'
  FROM rooms r WHERE r.hotel_id = 'prado' AND r.number = '3'
    AND NOT EXISTS (SELECT 1 FROM stays s WHERE s.room_id = r.id AND s.checkout_mode IS NOT 'cancelada' AND s.check_in_at < 1797440400000 AND COALESCE(s.checked_out_at, s.due_out_at) > 1797364860000);
INSERT INTO sales (hotel_id, local_date, ts, concept, room, stay_id, kind, nights, hours, amount, pay, created_by, room_type, company, po)
  SELECT 'prado', '2026-12-15', 1797364860000, 'Hab. 3 · Yoni Pineda, Joe Laínez y Mario Pineda · Grupo Comidas', '3', s.id, 'hospedaje', 1, 0, 2000, 'Pendiente', NULL, 'Triple', 'Grupo Comidas', NULL
  FROM stays s JOIN rooms r ON r.id = s.room_id WHERE r.hotel_id = 'prado' AND r.number = '3' AND s.guest = 'Yoni Pineda, Joe Laínez y Mario Pineda' AND s.check_in_at = 1797364860000 AND s.checkout_mode = 'historico'
    AND NOT EXISTS (SELECT 1 FROM sales x WHERE x.stay_id = s.id AND x.ts = 1797364860000);

-- 2026-12-15 · Hab. 11 · Edwin Rodríguez
INSERT INTO stays (hotel_id, room_id, guest, kind, check_in_at, due_out_at, nights, hours, rate, created_by, room_type, company, checked_out_at, checkout_mode)
  SELECT 'prado', r.id, 'Edwin Rodríguez', 'noche', 1797364920000, 1797440400000, 1, 0, 1400, NULL, 'Sencilla', 'Grupo Comidas', 1797440400000, 'historico'
  FROM rooms r WHERE r.hotel_id = 'prado' AND r.number = '11'
    AND NOT EXISTS (SELECT 1 FROM stays s WHERE s.room_id = r.id AND s.checkout_mode IS NOT 'cancelada' AND s.check_in_at < 1797440400000 AND COALESCE(s.checked_out_at, s.due_out_at) > 1797364920000);
INSERT INTO sales (hotel_id, local_date, ts, concept, room, stay_id, kind, nights, hours, amount, pay, created_by, room_type, company, po)
  SELECT 'prado', '2026-12-15', 1797364920000, 'Hab. 11 · Edwin Rodríguez · Grupo Comidas', '11', s.id, 'hospedaje', 1, 0, 1400, 'Pendiente', NULL, 'Sencilla', 'Grupo Comidas', NULL
  FROM stays s JOIN rooms r ON r.id = s.room_id WHERE r.hotel_id = 'prado' AND r.number = '11' AND s.guest = 'Edwin Rodríguez' AND s.check_in_at = 1797364920000 AND s.checkout_mode = 'historico'
    AND NOT EXISTS (SELECT 1 FROM sales x WHERE x.stay_id = s.id AND x.ts = 1797364920000);

-- 2026-12-15 · Hab. 13 · Walter Peralta
INSERT INTO stays (hotel_id, room_id, guest, kind, check_in_at, due_out_at, nights, hours, rate, created_by, room_type, company, checked_out_at, checkout_mode)
  SELECT 'prado', r.id, 'Walter Peralta', 'noche', 1797364980000, 1797440400000, 1, 0, 1250.0, NULL, 'Sencilla', NULL, 1797440400000, 'historico'
  FROM rooms r WHERE r.hotel_id = 'prado' AND r.number = '13'
    AND NOT EXISTS (SELECT 1 FROM stays s WHERE s.room_id = r.id AND s.checkout_mode IS NOT 'cancelada' AND s.check_in_at < 1797440400000 AND COALESCE(s.checked_out_at, s.due_out_at) > 1797364980000);
INSERT INTO sales (hotel_id, local_date, ts, concept, room, stay_id, kind, nights, hours, amount, pay, created_by, room_type, company, po)
  SELECT 'prado', '2026-12-15', 1797364980000, 'Hab. 13 · Walter Peralta', '13', s.id, 'hospedaje', 1, 0, 1250, 'Efectivo', NULL, 'Sencilla', NULL, NULL
  FROM stays s JOIN rooms r ON r.id = s.room_id WHERE r.hotel_id = 'prado' AND r.number = '13' AND s.guest = 'Walter Peralta' AND s.check_in_at = 1797364980000 AND s.checkout_mode = 'historico'
    AND NOT EXISTS (SELECT 1 FROM sales x WHERE x.stay_id = s.id AND x.ts = 1797364980000);

-- 2026-12-15 · Hab. 14 · Axel Ramírez (2 noches)
INSERT INTO stays (hotel_id, room_id, guest, kind, check_in_at, due_out_at, nights, hours, rate, created_by, room_type, company, checked_out_at, checkout_mode)
  SELECT 'prado', r.id, 'Axel Ramírez', 'noche', 1797365040000, 1797526800000, 2, 0, 2500.0, NULL, 'Sencilla', NULL, 1797526800000, 'historico'
  FROM rooms r WHERE r.hotel_id = 'prado' AND r.number = '14'
    AND NOT EXISTS (SELECT 1 FROM stays s WHERE s.room_id = r.id AND s.checkout_mode IS NOT 'cancelada' AND s.check_in_at < 1797526800000 AND COALESCE(s.checked_out_at, s.due_out_at) > 1797365040000);
INSERT INTO sales (hotel_id, local_date, ts, concept, room, stay_id, kind, nights, hours, amount, pay, created_by, room_type, company, po)
  SELECT 'prado', '2026-12-15', 1797365040000, 'Hab. 14 · Axel Ramírez', '14', s.id, 'hospedaje', 1, 0, 2500, 'Tarjeta', NULL, 'Sencilla', NULL, NULL
  FROM stays s JOIN rooms r ON r.id = s.room_id WHERE r.hotel_id = 'prado' AND r.number = '14' AND s.guest = 'Axel Ramírez' AND s.check_in_at = 1797365040000 AND s.checkout_mode = 'historico'
    AND NOT EXISTS (SELECT 1 FROM sales x WHERE x.stay_id = s.id AND x.ts = 1797365040000);
INSERT INTO sales (hotel_id, local_date, ts, concept, room, stay_id, kind, nights, hours, amount, pay, created_by, room_type, company, po)
  SELECT 'prado', '2026-12-16', 1797451471000, 'Hab. 14 · Axel Ramírez', '14', s.id, 'hospedaje', 1, 0, 2500, 'Efectivo', NULL, 'Sencilla', NULL, NULL
  FROM stays s JOIN rooms r ON r.id = s.room_id WHERE r.hotel_id = 'prado' AND r.number = '14' AND s.guest = 'Axel Ramírez' AND s.check_in_at = 1797365040000 AND s.checkout_mode = 'historico'
    AND NOT EXISTS (SELECT 1 FROM sales x WHERE x.stay_id = s.id AND x.ts = 1797451471000);

-- 2026-12-16 · Hab. 2 · Hammer Pérez, Kenner López y Yonathan Martínez
INSERT INTO stays (hotel_id, room_id, guest, kind, check_in_at, due_out_at, nights, hours, rate, created_by, room_type, company, checked_out_at, checkout_mode)
  SELECT 'prado', r.id, 'Hammer Pérez, Kenner López y Yonathan Martínez', 'noche', 1797451200000, 1797526800000, 1, 0, 2000, NULL, 'Triple', 'Grupo Comidas', 1797526800000, 'historico'
  FROM rooms r WHERE r.hotel_id = 'prado' AND r.number = '2'
    AND NOT EXISTS (SELECT 1 FROM stays s WHERE s.room_id = r.id AND s.checkout_mode IS NOT 'cancelada' AND s.check_in_at < 1797526800000 AND COALESCE(s.checked_out_at, s.due_out_at) > 1797451200000);
INSERT INTO sales (hotel_id, local_date, ts, concept, room, stay_id, kind, nights, hours, amount, pay, created_by, room_type, company, po)
  SELECT 'prado', '2026-12-16', 1797451200000, 'Hab. 2 · Hammer Pérez, Kenner López y Yonathan Martínez · Grupo Comidas', '2', s.id, 'hospedaje', 1, 0, 2000, 'Pendiente', NULL, 'Triple', 'Grupo Comidas', NULL
  FROM stays s JOIN rooms r ON r.id = s.room_id WHERE r.hotel_id = 'prado' AND r.number = '2' AND s.guest = 'Hammer Pérez, Kenner López y Yonathan Martínez' AND s.check_in_at = 1797451200000 AND s.checkout_mode = 'historico'
    AND NOT EXISTS (SELECT 1 FROM sales x WHERE x.stay_id = s.id AND x.ts = 1797451200000);

-- 2026-12-16 · Hab. 3 · Yoni Pineda, Joe Laínez y Mario Pineda
INSERT INTO stays (hotel_id, room_id, guest, kind, check_in_at, due_out_at, nights, hours, rate, created_by, room_type, company, checked_out_at, checkout_mode)
  SELECT 'prado', r.id, 'Yoni Pineda, Joe Laínez y Mario Pineda', 'noche', 1797451260000, 1797526800000, 1, 0, 2000, NULL, 'Triple', 'Grupo Comidas', 1797526800000, 'historico'
  FROM rooms r WHERE r.hotel_id = 'prado' AND r.number = '3'
    AND NOT EXISTS (SELECT 1 FROM stays s WHERE s.room_id = r.id AND s.checkout_mode IS NOT 'cancelada' AND s.check_in_at < 1797526800000 AND COALESCE(s.checked_out_at, s.due_out_at) > 1797451260000);
INSERT INTO sales (hotel_id, local_date, ts, concept, room, stay_id, kind, nights, hours, amount, pay, created_by, room_type, company, po)
  SELECT 'prado', '2026-12-16', 1797451260000, 'Hab. 3 · Yoni Pineda, Joe Laínez y Mario Pineda · Grupo Comidas', '3', s.id, 'hospedaje', 1, 0, 2000, 'Pendiente', NULL, 'Triple', 'Grupo Comidas', NULL
  FROM stays s JOIN rooms r ON r.id = s.room_id WHERE r.hotel_id = 'prado' AND r.number = '3' AND s.guest = 'Yoni Pineda, Joe Laínez y Mario Pineda' AND s.check_in_at = 1797451260000 AND s.checkout_mode = 'historico'
    AND NOT EXISTS (SELECT 1 FROM sales x WHERE x.stay_id = s.id AND x.ts = 1797451260000);

-- 2026-12-16 · Hab. 5 · Nelson Vásquez
INSERT INTO stays (hotel_id, room_id, guest, kind, check_in_at, due_out_at, nights, hours, rate, created_by, room_type, company, checked_out_at, checkout_mode)
  SELECT 'prado', r.id, 'Nelson Vásquez', 'noche', 1797451320000, 1797526800000, 1, 0, 1850.0, NULL, 'Triple', NULL, 1797526800000, 'historico'
  FROM rooms r WHERE r.hotel_id = 'prado' AND r.number = '5'
    AND NOT EXISTS (SELECT 1 FROM stays s WHERE s.room_id = r.id AND s.checkout_mode IS NOT 'cancelada' AND s.check_in_at < 1797526800000 AND COALESCE(s.checked_out_at, s.due_out_at) > 1797451320000);
INSERT INTO sales (hotel_id, local_date, ts, concept, room, stay_id, kind, nights, hours, amount, pay, created_by, room_type, company, po)
  SELECT 'prado', '2026-12-16', 1797451320000, 'Hab. 5 · Nelson Vásquez', '5', s.id, 'hospedaje', 1, 0, 1850, 'Efectivo', NULL, 'Triple', NULL, NULL
  FROM stays s JOIN rooms r ON r.id = s.room_id WHERE r.hotel_id = 'prado' AND r.number = '5' AND s.guest = 'Nelson Vásquez' AND s.check_in_at = 1797451320000 AND s.checkout_mode = 'historico'
    AND NOT EXISTS (SELECT 1 FROM sales x WHERE x.stay_id = s.id AND x.ts = 1797451320000);

-- 2026-12-16 · Hab. 9 · José Maradiaga
INSERT INTO stays (hotel_id, room_id, guest, kind, check_in_at, due_out_at, nights, hours, rate, created_by, room_type, company, checked_out_at, checkout_mode)
  SELECT 'prado', r.id, 'José Maradiaga', 'noche', 1797451380000, 1797526800000, 1, 0, 1250.0, NULL, 'Sencilla', NULL, 1797526800000, 'historico'
  FROM rooms r WHERE r.hotel_id = 'prado' AND r.number = '9'
    AND NOT EXISTS (SELECT 1 FROM stays s WHERE s.room_id = r.id AND s.checkout_mode IS NOT 'cancelada' AND s.check_in_at < 1797526800000 AND COALESCE(s.checked_out_at, s.due_out_at) > 1797451380000);
INSERT INTO sales (hotel_id, local_date, ts, concept, room, stay_id, kind, nights, hours, amount, pay, created_by, room_type, company, po)
  SELECT 'prado', '2026-12-16', 1797451380000, 'Hab. 9 · José Maradiaga', '9', s.id, 'hospedaje', 1, 0, 1250, 'Efectivo', NULL, 'Sencilla', NULL, NULL
  FROM stays s JOIN rooms r ON r.id = s.room_id WHERE r.hotel_id = 'prado' AND r.number = '9' AND s.guest = 'José Maradiaga' AND s.check_in_at = 1797451380000 AND s.checkout_mode = 'historico'
    AND NOT EXISTS (SELECT 1 FROM sales x WHERE x.stay_id = s.id AND x.ts = 1797451380000);

-- 2026-12-16 · Hab. 11 · Edwin Rodríguez
INSERT INTO stays (hotel_id, room_id, guest, kind, check_in_at, due_out_at, nights, hours, rate, created_by, room_type, company, checked_out_at, checkout_mode)
  SELECT 'prado', r.id, 'Edwin Rodríguez', 'noche', 1797451440000, 1797526800000, 1, 0, 1400, NULL, 'Sencilla', 'Grupo Comidas', 1797526800000, 'historico'
  FROM rooms r WHERE r.hotel_id = 'prado' AND r.number = '11'
    AND NOT EXISTS (SELECT 1 FROM stays s WHERE s.room_id = r.id AND s.checkout_mode IS NOT 'cancelada' AND s.check_in_at < 1797526800000 AND COALESCE(s.checked_out_at, s.due_out_at) > 1797451440000);
INSERT INTO sales (hotel_id, local_date, ts, concept, room, stay_id, kind, nights, hours, amount, pay, created_by, room_type, company, po)
  SELECT 'prado', '2026-12-16', 1797451440000, 'Hab. 11 · Edwin Rodríguez · Grupo Comidas', '11', s.id, 'hospedaje', 1, 0, 1400, 'Pendiente', NULL, 'Sencilla', 'Grupo Comidas', NULL
  FROM stays s JOIN rooms r ON r.id = s.room_id WHERE r.hotel_id = 'prado' AND r.number = '11' AND s.guest = 'Edwin Rodríguez' AND s.check_in_at = 1797451440000 AND s.checkout_mode = 'historico'
    AND NOT EXISTS (SELECT 1 FROM sales x WHERE x.stay_id = s.id AND x.ts = 1797451440000);

-- 2026-12-16 · Hab. 12 · Jenis Cárcamo
INSERT INTO stays (hotel_id, room_id, guest, kind, check_in_at, due_out_at, nights, hours, rate, created_by, room_type, company, checked_out_at, checkout_mode)
  SELECT 'prado', r.id, 'Jenis Cárcamo', 'noche', 1797451500000, 1797526800000, 1, 0, 1250.0, NULL, 'Sencilla', NULL, 1797526800000, 'historico'
  FROM rooms r WHERE r.hotel_id = 'prado' AND r.number = '12'
    AND NOT EXISTS (SELECT 1 FROM stays s WHERE s.room_id = r.id AND s.checkout_mode IS NOT 'cancelada' AND s.check_in_at < 1797526800000 AND COALESCE(s.checked_out_at, s.due_out_at) > 1797451500000);
INSERT INTO sales (hotel_id, local_date, ts, concept, room, stay_id, kind, nights, hours, amount, pay, created_by, room_type, company, po)
  SELECT 'prado', '2026-12-16', 1797451500000, 'Hab. 12 · Jenis Cárcamo', '12', s.id, 'hospedaje', 1, 0, 1250, 'Efectivo', NULL, 'Sencilla', NULL, NULL
  FROM stays s JOIN rooms r ON r.id = s.room_id WHERE r.hotel_id = 'prado' AND r.number = '12' AND s.guest = 'Jenis Cárcamo' AND s.check_in_at = 1797451500000 AND s.checkout_mode = 'historico'
    AND NOT EXISTS (SELECT 1 FROM sales x WHERE x.stay_id = s.id AND x.ts = 1797451500000);

-- 2026-12-16 · Hab. 13 · Zúniga
INSERT INTO stays (hotel_id, room_id, guest, kind, check_in_at, due_out_at, nights, hours, rate, created_by, room_type, company, checked_out_at, checkout_mode)
  SELECT 'prado', r.id, 'Zúniga', 'noche', 1797451560000, 1797526800000, 1, 0, 800.0, NULL, 'Sencilla', NULL, 1797526800000, 'historico'
  FROM rooms r WHERE r.hotel_id = 'prado' AND r.number = '13'
    AND NOT EXISTS (SELECT 1 FROM stays s WHERE s.room_id = r.id AND s.checkout_mode IS NOT 'cancelada' AND s.check_in_at < 1797526800000 AND COALESCE(s.checked_out_at, s.due_out_at) > 1797451560000);
INSERT INTO sales (hotel_id, local_date, ts, concept, room, stay_id, kind, nights, hours, amount, pay, created_by, room_type, company, po)
  SELECT 'prado', '2026-12-16', 1797451560000, 'Hab. 13 · Zúniga', '13', s.id, 'hospedaje', 1, 0, 800, 'Pendiente', NULL, 'Sencilla', NULL, NULL
  FROM stays s JOIN rooms r ON r.id = s.room_id WHERE r.hotel_id = 'prado' AND r.number = '13' AND s.guest = 'Zúniga' AND s.check_in_at = 1797451560000 AND s.checkout_mode = 'historico'
    AND NOT EXISTS (SELECT 1 FROM sales x WHERE x.stay_id = s.id AND x.ts = 1797451560000);

-- 2026-12-17 · Hab. 2 · Hammer Pérez, Kenner López y Yonathan Martínez
INSERT INTO stays (hotel_id, room_id, guest, kind, check_in_at, due_out_at, nights, hours, rate, created_by, room_type, company, checked_out_at, checkout_mode)
  SELECT 'prado', r.id, 'Hammer Pérez, Kenner López y Yonathan Martínez', 'noche', 1797537600000, 1797613200000, 1, 0, 2000, NULL, 'Triple', 'Grupo Comidas', 1797613200000, 'historico'
  FROM rooms r WHERE r.hotel_id = 'prado' AND r.number = '2'
    AND NOT EXISTS (SELECT 1 FROM stays s WHERE s.room_id = r.id AND s.checkout_mode IS NOT 'cancelada' AND s.check_in_at < 1797613200000 AND COALESCE(s.checked_out_at, s.due_out_at) > 1797537600000);
INSERT INTO sales (hotel_id, local_date, ts, concept, room, stay_id, kind, nights, hours, amount, pay, created_by, room_type, company, po)
  SELECT 'prado', '2026-12-17', 1797537600000, 'Hab. 2 · Hammer Pérez, Kenner López y Yonathan Martínez · Grupo Comidas', '2', s.id, 'hospedaje', 1, 0, 2000, 'Pendiente', NULL, 'Triple', 'Grupo Comidas', NULL
  FROM stays s JOIN rooms r ON r.id = s.room_id WHERE r.hotel_id = 'prado' AND r.number = '2' AND s.guest = 'Hammer Pérez, Kenner López y Yonathan Martínez' AND s.check_in_at = 1797537600000 AND s.checkout_mode = 'historico'
    AND NOT EXISTS (SELECT 1 FROM sales x WHERE x.stay_id = s.id AND x.ts = 1797537600000);

-- 2026-12-17 · Hab. 3 · Yoni Pineda, Joe Laínez y Mario Pineda
INSERT INTO stays (hotel_id, room_id, guest, kind, check_in_at, due_out_at, nights, hours, rate, created_by, room_type, company, checked_out_at, checkout_mode)
  SELECT 'prado', r.id, 'Yoni Pineda, Joe Laínez y Mario Pineda', 'noche', 1797537660000, 1797613200000, 1, 0, 2000, NULL, 'Triple', 'Grupo Comidas', 1797613200000, 'historico'
  FROM rooms r WHERE r.hotel_id = 'prado' AND r.number = '3'
    AND NOT EXISTS (SELECT 1 FROM stays s WHERE s.room_id = r.id AND s.checkout_mode IS NOT 'cancelada' AND s.check_in_at < 1797613200000 AND COALESCE(s.checked_out_at, s.due_out_at) > 1797537660000);
INSERT INTO sales (hotel_id, local_date, ts, concept, room, stay_id, kind, nights, hours, amount, pay, created_by, room_type, company, po)
  SELECT 'prado', '2026-12-17', 1797537660000, 'Hab. 3 · Yoni Pineda, Joe Laínez y Mario Pineda · Grupo Comidas', '3', s.id, 'hospedaje', 1, 0, 2000, 'Pendiente', NULL, 'Triple', 'Grupo Comidas', NULL
  FROM stays s JOIN rooms r ON r.id = s.room_id WHERE r.hotel_id = 'prado' AND r.number = '3' AND s.guest = 'Yoni Pineda, Joe Laínez y Mario Pineda' AND s.check_in_at = 1797537660000 AND s.checkout_mode = 'historico'
    AND NOT EXISTS (SELECT 1 FROM sales x WHERE x.stay_id = s.id AND x.ts = 1797537660000);

-- 2026-12-17 · Hab. 7 · Ramona R.
INSERT INTO stays (hotel_id, room_id, guest, kind, check_in_at, due_out_at, nights, hours, rate, created_by, room_type, company, checked_out_at, checkout_mode)
  SELECT 'prado', r.id, 'Ramona R.', 'noche', 1797537720000, 1797613200000, 1, 0, 1387.0, NULL, 'Sencilla', NULL, 1797613200000, 'historico'
  FROM rooms r WHERE r.hotel_id = 'prado' AND r.number = '7'
    AND NOT EXISTS (SELECT 1 FROM stays s WHERE s.room_id = r.id AND s.checkout_mode IS NOT 'cancelada' AND s.check_in_at < 1797613200000 AND COALESCE(s.checked_out_at, s.due_out_at) > 1797537720000);
INSERT INTO sales (hotel_id, local_date, ts, concept, room, stay_id, kind, nights, hours, amount, pay, created_by, room_type, company, po)
  SELECT 'prado', '2026-12-17', 1797537720000, 'Hab. 7 · Ramona R.', '7', s.id, 'hospedaje', 1, 0, 1387, 'Efectivo', NULL, 'Sencilla', NULL, NULL
  FROM stays s JOIN rooms r ON r.id = s.room_id WHERE r.hotel_id = 'prado' AND r.number = '7' AND s.guest = 'Ramona R.' AND s.check_in_at = 1797537720000 AND s.checkout_mode = 'historico'
    AND NOT EXISTS (SELECT 1 FROM sales x WHERE x.stay_id = s.id AND x.ts = 1797537720000);

-- 2026-12-17 · Hab. 11 · Edwin Rodríguez
INSERT INTO stays (hotel_id, room_id, guest, kind, check_in_at, due_out_at, nights, hours, rate, created_by, room_type, company, checked_out_at, checkout_mode)
  SELECT 'prado', r.id, 'Edwin Rodríguez', 'noche', 1797537780000, 1797613200000, 1, 0, 1400, NULL, 'Sencilla', 'Grupo Comidas', 1797613200000, 'historico'
  FROM rooms r WHERE r.hotel_id = 'prado' AND r.number = '11'
    AND NOT EXISTS (SELECT 1 FROM stays s WHERE s.room_id = r.id AND s.checkout_mode IS NOT 'cancelada' AND s.check_in_at < 1797613200000 AND COALESCE(s.checked_out_at, s.due_out_at) > 1797537780000);
INSERT INTO sales (hotel_id, local_date, ts, concept, room, stay_id, kind, nights, hours, amount, pay, created_by, room_type, company, po)
  SELECT 'prado', '2026-12-17', 1797537780000, 'Hab. 11 · Edwin Rodríguez · Grupo Comidas', '11', s.id, 'hospedaje', 1, 0, 1400, 'Pendiente', NULL, 'Sencilla', 'Grupo Comidas', NULL
  FROM stays s JOIN rooms r ON r.id = s.room_id WHERE r.hotel_id = 'prado' AND r.number = '11' AND s.guest = 'Edwin Rodríguez' AND s.check_in_at = 1797537780000 AND s.checkout_mode = 'historico'
    AND NOT EXISTS (SELECT 1 FROM sales x WHERE x.stay_id = s.id AND x.ts = 1797537780000);

-- 2026-12-17 · Hab. 14 · Roberto Bolaño
INSERT INTO stays (hotel_id, room_id, guest, kind, check_in_at, due_out_at, nights, hours, rate, created_by, room_type, company, checked_out_at, checkout_mode)
  SELECT 'prado', r.id, 'Roberto Bolaño', 'noche', 1797537840000, 1797613200000, 1, 0, 1250.0, NULL, 'Sencilla', NULL, 1797613200000, 'historico'
  FROM rooms r WHERE r.hotel_id = 'prado' AND r.number = '14'
    AND NOT EXISTS (SELECT 1 FROM stays s WHERE s.room_id = r.id AND s.checkout_mode IS NOT 'cancelada' AND s.check_in_at < 1797613200000 AND COALESCE(s.checked_out_at, s.due_out_at) > 1797537840000);
INSERT INTO sales (hotel_id, local_date, ts, concept, room, stay_id, kind, nights, hours, amount, pay, created_by, room_type, company, po)
  SELECT 'prado', '2026-12-17', 1797537840000, 'Hab. 14 · Roberto Bolaño', '14', s.id, 'hospedaje', 1, 0, 1000, 'Efectivo', NULL, 'Sencilla', NULL, NULL
  FROM stays s JOIN rooms r ON r.id = s.room_id WHERE r.hotel_id = 'prado' AND r.number = '14' AND s.guest = 'Roberto Bolaño' AND s.check_in_at = 1797537840000 AND s.checkout_mode = 'historico'
    AND NOT EXISTS (SELECT 1 FROM sales x WHERE x.stay_id = s.id AND x.ts = 1797537840000);
INSERT INTO sales (hotel_id, local_date, ts, concept, room, stay_id, kind, nights, hours, amount, pay, created_by, room_type, company, po)
  SELECT 'prado', '2026-12-17', 1797537871000, 'Hab. 14 · Roberto Bolaño (resto en transferencia)', '14', s.id, 'hospedaje', 0, 0, 250, 'Transferencia', NULL, 'Sencilla', NULL, NULL
  FROM stays s JOIN rooms r ON r.id = s.room_id WHERE r.hotel_id = 'prado' AND r.number = '14' AND s.guest = 'Roberto Bolaño' AND s.check_in_at = 1797537840000 AND s.checkout_mode = 'historico'
    AND NOT EXISTS (SELECT 1 FROM sales x WHERE x.stay_id = s.id AND x.ts = 1797537871000);

-- 2026-12-18 · Hab. 1 · Nelvin Rodríguez
INSERT INTO stays (hotel_id, room_id, guest, kind, check_in_at, due_out_at, nights, hours, rate, created_by, room_type, company, checked_out_at, checkout_mode)
  SELECT 'prado', r.id, 'Nelvin Rodríguez', 'hora', 1797631200000, 1797642000000, 0, 3, NULL, NULL, 'Sencilla', NULL, 1797642000000, 'historico'
  FROM rooms r WHERE r.hotel_id = 'prado' AND r.number = '1'
    AND NOT EXISTS (SELECT 1 FROM stays s WHERE s.room_id = r.id AND s.checkout_mode IS NOT 'cancelada' AND s.check_in_at < 1797642000000 AND COALESCE(s.checked_out_at, s.due_out_at) > 1797631200000);
INSERT INTO sales (hotel_id, local_date, ts, concept, room, stay_id, kind, nights, hours, amount, pay, created_by, room_type, company, po)
  SELECT 'prado', '2026-12-18', 1797631200000, 'Hab. 1 · Nelvin Rodríguez (por hora)', '1', s.id, 'hora', 0, 0, 750, 'Transferencia', NULL, 'Sencilla', NULL, NULL
  FROM stays s JOIN rooms r ON r.id = s.room_id WHERE r.hotel_id = 'prado' AND r.number = '1' AND s.guest = 'Nelvin Rodríguez' AND s.check_in_at = 1797631200000 AND s.checkout_mode = 'historico'
    AND NOT EXISTS (SELECT 1 FROM sales x WHERE x.stay_id = s.id AND x.ts = 1797631200000);

-- 2026-12-18 · Hab. 2 · Hammer Pérez, Kenner López y Yonathan Martínez
INSERT INTO stays (hotel_id, room_id, guest, kind, check_in_at, due_out_at, nights, hours, rate, created_by, room_type, company, checked_out_at, checkout_mode)
  SELECT 'prado', r.id, 'Hammer Pérez, Kenner López y Yonathan Martínez', 'noche', 1797624060000, 1797699600000, 1, 0, 2000, NULL, 'Triple', 'Grupo Comidas', 1797699600000, 'historico'
  FROM rooms r WHERE r.hotel_id = 'prado' AND r.number = '2'
    AND NOT EXISTS (SELECT 1 FROM stays s WHERE s.room_id = r.id AND s.checkout_mode IS NOT 'cancelada' AND s.check_in_at < 1797699600000 AND COALESCE(s.checked_out_at, s.due_out_at) > 1797624060000);
INSERT INTO sales (hotel_id, local_date, ts, concept, room, stay_id, kind, nights, hours, amount, pay, created_by, room_type, company, po)
  SELECT 'prado', '2026-12-18', 1797624060000, 'Hab. 2 · Hammer Pérez, Kenner López y Yonathan Martínez · Grupo Comidas', '2', s.id, 'hospedaje', 1, 0, 2000, 'Pendiente', NULL, 'Triple', 'Grupo Comidas', NULL
  FROM stays s JOIN rooms r ON r.id = s.room_id WHERE r.hotel_id = 'prado' AND r.number = '2' AND s.guest = 'Hammer Pérez, Kenner López y Yonathan Martínez' AND s.check_in_at = 1797624060000 AND s.checkout_mode = 'historico'
    AND NOT EXISTS (SELECT 1 FROM sales x WHERE x.stay_id = s.id AND x.ts = 1797624060000);

-- 2026-12-18 · Hab. 3 · Yoni Pineda, Joe Laínez y Mario Pineda
INSERT INTO stays (hotel_id, room_id, guest, kind, check_in_at, due_out_at, nights, hours, rate, created_by, room_type, company, checked_out_at, checkout_mode)
  SELECT 'prado', r.id, 'Yoni Pineda, Joe Laínez y Mario Pineda', 'noche', 1797624120000, 1797699600000, 1, 0, 2000, NULL, 'Triple', 'Grupo Comidas', 1797699600000, 'historico'
  FROM rooms r WHERE r.hotel_id = 'prado' AND r.number = '3'
    AND NOT EXISTS (SELECT 1 FROM stays s WHERE s.room_id = r.id AND s.checkout_mode IS NOT 'cancelada' AND s.check_in_at < 1797699600000 AND COALESCE(s.checked_out_at, s.due_out_at) > 1797624120000);
INSERT INTO sales (hotel_id, local_date, ts, concept, room, stay_id, kind, nights, hours, amount, pay, created_by, room_type, company, po)
  SELECT 'prado', '2026-12-18', 1797624120000, 'Hab. 3 · Yoni Pineda, Joe Laínez y Mario Pineda · Grupo Comidas', '3', s.id, 'hospedaje', 1, 0, 2000, 'Pendiente', NULL, 'Triple', 'Grupo Comidas', NULL
  FROM stays s JOIN rooms r ON r.id = s.room_id WHERE r.hotel_id = 'prado' AND r.number = '3' AND s.guest = 'Yoni Pineda, Joe Laínez y Mario Pineda' AND s.check_in_at = 1797624120000 AND s.checkout_mode = 'historico'
    AND NOT EXISTS (SELECT 1 FROM sales x WHERE x.stay_id = s.id AND x.ts = 1797624120000);

-- 2026-12-18 · Hab. 4 · César Ramírez
INSERT INTO stays (hotel_id, room_id, guest, kind, check_in_at, due_out_at, nights, hours, rate, created_by, room_type, company, checked_out_at, checkout_mode)
  SELECT 'prado', r.id, 'César Ramírez', 'noche', 1797624180000, 1797699600000, 1, 0, 1550.0, NULL, 'Doble', NULL, 1797699600000, 'historico'
  FROM rooms r WHERE r.hotel_id = 'prado' AND r.number = '4'
    AND NOT EXISTS (SELECT 1 FROM stays s WHERE s.room_id = r.id AND s.checkout_mode IS NOT 'cancelada' AND s.check_in_at < 1797699600000 AND COALESCE(s.checked_out_at, s.due_out_at) > 1797624180000);
INSERT INTO sales (hotel_id, local_date, ts, concept, room, stay_id, kind, nights, hours, amount, pay, created_by, room_type, company, po)
  SELECT 'prado', '2026-12-18', 1797624180000, 'Hab. 4 · César Ramírez', '4', s.id, 'hospedaje', 1, 0, 1550, 'Transferencia', NULL, 'Doble', NULL, NULL
  FROM stays s JOIN rooms r ON r.id = s.room_id WHERE r.hotel_id = 'prado' AND r.number = '4' AND s.guest = 'César Ramírez' AND s.check_in_at = 1797624180000 AND s.checkout_mode = 'historico'
    AND NOT EXISTS (SELECT 1 FROM sales x WHERE x.stay_id = s.id AND x.ts = 1797624180000);

-- 2026-12-18 · Hab. 8 · Joselin Peña
INSERT INTO stays (hotel_id, room_id, guest, kind, check_in_at, due_out_at, nights, hours, rate, created_by, room_type, company, checked_out_at, checkout_mode)
  SELECT 'prado', r.id, 'Joselin Peña', 'noche', 1797624240000, 1797699600000, 1, 0, 1250.0, NULL, 'Sencilla', NULL, 1797699600000, 'historico'
  FROM rooms r WHERE r.hotel_id = 'prado' AND r.number = '8'
    AND NOT EXISTS (SELECT 1 FROM stays s WHERE s.room_id = r.id AND s.checkout_mode IS NOT 'cancelada' AND s.check_in_at < 1797699600000 AND COALESCE(s.checked_out_at, s.due_out_at) > 1797624240000);
INSERT INTO sales (hotel_id, local_date, ts, concept, room, stay_id, kind, nights, hours, amount, pay, created_by, room_type, company, po)
  SELECT 'prado', '2026-12-18', 1797624240000, 'Hab. 8 · Joselin Peña', '8', s.id, 'hospedaje', 1, 0, 1250, 'Transferencia', NULL, 'Sencilla', NULL, NULL
  FROM stays s JOIN rooms r ON r.id = s.room_id WHERE r.hotel_id = 'prado' AND r.number = '8' AND s.guest = 'Joselin Peña' AND s.check_in_at = 1797624240000 AND s.checkout_mode = 'historico'
    AND NOT EXISTS (SELECT 1 FROM sales x WHERE x.stay_id = s.id AND x.ts = 1797624240000);

-- 2026-12-18 · Hab. 9 · Lidia Sánchez
INSERT INTO stays (hotel_id, room_id, guest, kind, check_in_at, due_out_at, nights, hours, rate, created_by, room_type, company, checked_out_at, checkout_mode)
  SELECT 'prado', r.id, 'Lidia Sánchez', 'noche', 1797624300000, 1797699600000, 1, 0, 937.0, NULL, 'Sencilla', NULL, 1797699600000, 'historico'
  FROM rooms r WHERE r.hotel_id = 'prado' AND r.number = '9'
    AND NOT EXISTS (SELECT 1 FROM stays s WHERE s.room_id = r.id AND s.checkout_mode IS NOT 'cancelada' AND s.check_in_at < 1797699600000 AND COALESCE(s.checked_out_at, s.due_out_at) > 1797624300000);
INSERT INTO sales (hotel_id, local_date, ts, concept, room, stay_id, kind, nights, hours, amount, pay, created_by, room_type, company, po)
  SELECT 'prado', '2026-12-18', 1797624300000, 'Hab. 9 · Lidia Sánchez', '9', s.id, 'hospedaje', 1, 0, 937, 'Transferencia', NULL, 'Sencilla', NULL, NULL
  FROM stays s JOIN rooms r ON r.id = s.room_id WHERE r.hotel_id = 'prado' AND r.number = '9' AND s.guest = 'Lidia Sánchez' AND s.check_in_at = 1797624300000 AND s.checkout_mode = 'historico'
    AND NOT EXISTS (SELECT 1 FROM sales x WHERE x.stay_id = s.id AND x.ts = 1797624300000);

-- 2026-12-18 · Hab. 10 · Sarahy
INSERT INTO stays (hotel_id, room_id, guest, kind, check_in_at, due_out_at, nights, hours, rate, created_by, room_type, company, checked_out_at, checkout_mode)
  SELECT 'prado', r.id, 'Sarahy', 'noche', 1797624360000, 1797699600000, 1, 0, 5000.0, NULL, 'Sencilla', NULL, 1797699600000, 'historico'
  FROM rooms r WHERE r.hotel_id = 'prado' AND r.number = '10'
    AND NOT EXISTS (SELECT 1 FROM stays s WHERE s.room_id = r.id AND s.checkout_mode IS NOT 'cancelada' AND s.check_in_at < 1797699600000 AND COALESCE(s.checked_out_at, s.due_out_at) > 1797624360000);
INSERT INTO sales (hotel_id, local_date, ts, concept, room, stay_id, kind, nights, hours, amount, pay, created_by, room_type, company, po)
  SELECT 'prado', '2026-12-18', 1797624360000, 'Hab. 10 · Sarahy', '10', s.id, 'hospedaje', 1, 0, 5000, 'Efectivo', NULL, 'Sencilla', NULL, NULL
  FROM stays s JOIN rooms r ON r.id = s.room_id WHERE r.hotel_id = 'prado' AND r.number = '10' AND s.guest = 'Sarahy' AND s.check_in_at = 1797624360000 AND s.checkout_mode = 'historico'
    AND NOT EXISTS (SELECT 1 FROM sales x WHERE x.stay_id = s.id AND x.ts = 1797624360000);

-- 2026-12-18 · Hab. 11 · Edwin Rodríguez
INSERT INTO stays (hotel_id, room_id, guest, kind, check_in_at, due_out_at, nights, hours, rate, created_by, room_type, company, checked_out_at, checkout_mode)
  SELECT 'prado', r.id, 'Edwin Rodríguez', 'noche', 1797624420000, 1797699600000, 1, 0, 1400, NULL, 'Sencilla', 'Grupo Comidas', 1797699600000, 'historico'
  FROM rooms r WHERE r.hotel_id = 'prado' AND r.number = '11'
    AND NOT EXISTS (SELECT 1 FROM stays s WHERE s.room_id = r.id AND s.checkout_mode IS NOT 'cancelada' AND s.check_in_at < 1797699600000 AND COALESCE(s.checked_out_at, s.due_out_at) > 1797624420000);
INSERT INTO sales (hotel_id, local_date, ts, concept, room, stay_id, kind, nights, hours, amount, pay, created_by, room_type, company, po)
  SELECT 'prado', '2026-12-18', 1797624420000, 'Hab. 11 · Edwin Rodríguez · Grupo Comidas', '11', s.id, 'hospedaje', 1, 0, 1400, 'Pendiente', NULL, 'Sencilla', 'Grupo Comidas', NULL
  FROM stays s JOIN rooms r ON r.id = s.room_id WHERE r.hotel_id = 'prado' AND r.number = '11' AND s.guest = 'Edwin Rodríguez' AND s.check_in_at = 1797624420000 AND s.checkout_mode = 'historico'
    AND NOT EXISTS (SELECT 1 FROM sales x WHERE x.stay_id = s.id AND x.ts = 1797624420000);

-- 2026-12-18 · Hab. 12 · Mariela Pérez
INSERT INTO stays (hotel_id, room_id, guest, kind, check_in_at, due_out_at, nights, hours, rate, created_by, room_type, company, checked_out_at, checkout_mode)
  SELECT 'prado', r.id, 'Mariela Pérez', 'noche', 1797624480000, 1797699600000, 1, 0, 1250.0, NULL, 'Sencilla', NULL, 1797699600000, 'historico'
  FROM rooms r WHERE r.hotel_id = 'prado' AND r.number = '12'
    AND NOT EXISTS (SELECT 1 FROM stays s WHERE s.room_id = r.id AND s.checkout_mode IS NOT 'cancelada' AND s.check_in_at < 1797699600000 AND COALESCE(s.checked_out_at, s.due_out_at) > 1797624480000);
INSERT INTO sales (hotel_id, local_date, ts, concept, room, stay_id, kind, nights, hours, amount, pay, created_by, room_type, company, po)
  SELECT 'prado', '2026-12-18', 1797624480000, 'Hab. 12 · Mariela Pérez', '12', s.id, 'hospedaje', 1, 0, 1250, 'Transferencia', NULL, 'Sencilla', NULL, NULL
  FROM stays s JOIN rooms r ON r.id = s.room_id WHERE r.hotel_id = 'prado' AND r.number = '12' AND s.guest = 'Mariela Pérez' AND s.check_in_at = 1797624480000 AND s.checkout_mode = 'historico'
    AND NOT EXISTS (SELECT 1 FROM sales x WHERE x.stay_id = s.id AND x.ts = 1797624480000);

-- 2026-12-18 · Hab. 13 · Isabel Miranda
INSERT INTO stays (hotel_id, room_id, guest, kind, check_in_at, due_out_at, nights, hours, rate, created_by, room_type, company, checked_out_at, checkout_mode)
  SELECT 'prado', r.id, 'Isabel Miranda', 'noche', 1797624540000, 1797699600000, 1, 0, 1250.0, NULL, 'Sencilla', NULL, 1797699600000, 'historico'
  FROM rooms r WHERE r.hotel_id = 'prado' AND r.number = '13'
    AND NOT EXISTS (SELECT 1 FROM stays s WHERE s.room_id = r.id AND s.checkout_mode IS NOT 'cancelada' AND s.check_in_at < 1797699600000 AND COALESCE(s.checked_out_at, s.due_out_at) > 1797624540000);
INSERT INTO sales (hotel_id, local_date, ts, concept, room, stay_id, kind, nights, hours, amount, pay, created_by, room_type, company, po)
  SELECT 'prado', '2026-12-18', 1797624540000, 'Hab. 13 · Isabel Miranda', '13', s.id, 'hospedaje', 1, 0, 1250, 'Transferencia', NULL, 'Sencilla', NULL, NULL
  FROM stays s JOIN rooms r ON r.id = s.room_id WHERE r.hotel_id = 'prado' AND r.number = '13' AND s.guest = 'Isabel Miranda' AND s.check_in_at = 1797624540000 AND s.checkout_mode = 'historico'
    AND NOT EXISTS (SELECT 1 FROM sales x WHERE x.stay_id = s.id AND x.ts = 1797624540000);

-- 2026-12-18 · Hab. 14 · Keylin Vásquez
INSERT INTO stays (hotel_id, room_id, guest, kind, check_in_at, due_out_at, nights, hours, rate, created_by, room_type, company, checked_out_at, checkout_mode)
  SELECT 'prado', r.id, 'Keylin Vásquez', 'noche', 1797624600000, 1797699600000, 1, 0, 1250.0, NULL, 'Sencilla', NULL, 1797699600000, 'historico'
  FROM rooms r WHERE r.hotel_id = 'prado' AND r.number = '14'
    AND NOT EXISTS (SELECT 1 FROM stays s WHERE s.room_id = r.id AND s.checkout_mode IS NOT 'cancelada' AND s.check_in_at < 1797699600000 AND COALESCE(s.checked_out_at, s.due_out_at) > 1797624600000);
INSERT INTO sales (hotel_id, local_date, ts, concept, room, stay_id, kind, nights, hours, amount, pay, created_by, room_type, company, po)
  SELECT 'prado', '2026-12-18', 1797624600000, 'Hab. 14 · Keylin Vásquez', '14', s.id, 'hospedaje', 1, 0, 1250, 'Transferencia', NULL, 'Sencilla', NULL, NULL
  FROM stays s JOIN rooms r ON r.id = s.room_id WHERE r.hotel_id = 'prado' AND r.number = '14' AND s.guest = 'Keylin Vásquez' AND s.check_in_at = 1797624600000 AND s.checkout_mode = 'historico'
    AND NOT EXISTS (SELECT 1 FROM sales x WHERE x.stay_id = s.id AND x.ts = 1797624600000);

-- 2026-12-19 · Hab. 2 · Julio, Ariel y José
INSERT INTO stays (hotel_id, room_id, guest, kind, check_in_at, due_out_at, nights, hours, rate, created_by, room_type, company, checked_out_at, checkout_mode)
  SELECT 'prado', r.id, 'Julio, Ariel y José', 'noche', 1797710400000, 1797786000000, 1, 0, 1150.0, NULL, 'Triple', 'Infrat', 1797786000000, 'historico'
  FROM rooms r WHERE r.hotel_id = 'prado' AND r.number = '2'
    AND NOT EXISTS (SELECT 1 FROM stays s WHERE s.room_id = r.id AND s.checkout_mode IS NOT 'cancelada' AND s.check_in_at < 1797786000000 AND COALESCE(s.checked_out_at, s.due_out_at) > 1797710400000);
INSERT INTO sales (hotel_id, local_date, ts, concept, room, stay_id, kind, nights, hours, amount, pay, created_by, room_type, company, po)
  SELECT 'prado', '2026-12-15', 1797364830000, 'Hab. 2 · Julio, Ariel y José · Infrat (pago adelantado del grupo, 15/12)', '2', s.id, 'hospedaje', 1, 0, 1150, 'Transferencia', NULL, 'Triple', 'Infrat', NULL
  FROM stays s JOIN rooms r ON r.id = s.room_id WHERE r.hotel_id = 'prado' AND r.number = '2' AND s.guest = 'Julio, Ariel y José' AND s.check_in_at = 1797710400000 AND s.checkout_mode = 'historico'
    AND NOT EXISTS (SELECT 1 FROM sales x WHERE x.stay_id = s.id AND x.ts = 1797364830000);

-- 2026-12-19 · Hab. 3 · Cristhian y Sigmaris
INSERT INTO stays (hotel_id, room_id, guest, kind, check_in_at, due_out_at, nights, hours, rate, created_by, room_type, company, checked_out_at, checkout_mode)
  SELECT 'prado', r.id, 'Cristhian y Sigmaris', 'noche', 1797710460000, 1797786000000, 1, 0, 1150.0, NULL, 'Triple', 'Infrat', 1797786000000, 'historico'
  FROM rooms r WHERE r.hotel_id = 'prado' AND r.number = '3'
    AND NOT EXISTS (SELECT 1 FROM stays s WHERE s.room_id = r.id AND s.checkout_mode IS NOT 'cancelada' AND s.check_in_at < 1797786000000 AND COALESCE(s.checked_out_at, s.due_out_at) > 1797710460000);
INSERT INTO sales (hotel_id, local_date, ts, concept, room, stay_id, kind, nights, hours, amount, pay, created_by, room_type, company, po)
  SELECT 'prado', '2026-12-15', 1797364890000, 'Hab. 3 · Cristhian y Sigmaris · Infrat (pago adelantado del grupo, 15/12)', '3', s.id, 'hospedaje', 1, 0, 1150, 'Transferencia', NULL, 'Triple', 'Infrat', NULL
  FROM stays s JOIN rooms r ON r.id = s.room_id WHERE r.hotel_id = 'prado' AND r.number = '3' AND s.guest = 'Cristhian y Sigmaris' AND s.check_in_at = 1797710460000 AND s.checkout_mode = 'historico'
    AND NOT EXISTS (SELECT 1 FROM sales x WHERE x.stay_id = s.id AND x.ts = 1797364890000);

-- 2026-12-19 · Hab. 4 · Manuel, Bayron y Omar
INSERT INTO stays (hotel_id, room_id, guest, kind, check_in_at, due_out_at, nights, hours, rate, created_by, room_type, company, checked_out_at, checkout_mode)
  SELECT 'prado', r.id, 'Manuel, Bayron y Omar', 'noche', 1797710520000, 1797786000000, 1, 0, 1150.0, NULL, 'Triple', 'Infrat', 1797786000000, 'historico'
  FROM rooms r WHERE r.hotel_id = 'prado' AND r.number = '4'
    AND NOT EXISTS (SELECT 1 FROM stays s WHERE s.room_id = r.id AND s.checkout_mode IS NOT 'cancelada' AND s.check_in_at < 1797786000000 AND COALESCE(s.checked_out_at, s.due_out_at) > 1797710520000);
INSERT INTO sales (hotel_id, local_date, ts, concept, room, stay_id, kind, nights, hours, amount, pay, created_by, room_type, company, po)
  SELECT 'prado', '2026-12-15', 1797364950000, 'Hab. 4 · Manuel, Bayron y Omar · Infrat (pago adelantado del grupo, 15/12)', '4', s.id, 'hospedaje', 1, 0, 1150, 'Transferencia', NULL, 'Triple', 'Infrat', NULL
  FROM stays s JOIN rooms r ON r.id = s.room_id WHERE r.hotel_id = 'prado' AND r.number = '4' AND s.guest = 'Manuel, Bayron y Omar' AND s.check_in_at = 1797710520000 AND s.checkout_mode = 'historico'
    AND NOT EXISTS (SELECT 1 FROM sales x WHERE x.stay_id = s.id AND x.ts = 1797364950000);

-- 2026-12-19 · Hab. 5 · Juan, Ronald y Olman
INSERT INTO stays (hotel_id, room_id, guest, kind, check_in_at, due_out_at, nights, hours, rate, created_by, room_type, company, checked_out_at, checkout_mode)
  SELECT 'prado', r.id, 'Juan, Ronald y Olman', 'noche', 1797710580000, 1797786000000, 1, 0, 1150.0, NULL, 'Triple', 'Infrat', 1797786000000, 'historico'
  FROM rooms r WHERE r.hotel_id = 'prado' AND r.number = '5'
    AND NOT EXISTS (SELECT 1 FROM stays s WHERE s.room_id = r.id AND s.checkout_mode IS NOT 'cancelada' AND s.check_in_at < 1797786000000 AND COALESCE(s.checked_out_at, s.due_out_at) > 1797710580000);
INSERT INTO sales (hotel_id, local_date, ts, concept, room, stay_id, kind, nights, hours, amount, pay, created_by, room_type, company, po)
  SELECT 'prado', '2026-12-15', 1797365010000, 'Hab. 5 · Juan, Ronald y Olman · Infrat (pago adelantado del grupo, 15/12)', '5', s.id, 'hospedaje', 1, 0, 1150, 'Transferencia', NULL, 'Triple', 'Infrat', NULL
  FROM stays s JOIN rooms r ON r.id = s.room_id WHERE r.hotel_id = 'prado' AND r.number = '5' AND s.guest = 'Juan, Ronald y Olman' AND s.check_in_at = 1797710580000 AND s.checkout_mode = 'historico'
    AND NOT EXISTS (SELECT 1 FROM sales x WHERE x.stay_id = s.id AND x.ts = 1797365010000);

-- 2026-12-19 · Hab. 6 · Olvan y Saúl
INSERT INTO stays (hotel_id, room_id, guest, kind, check_in_at, due_out_at, nights, hours, rate, created_by, room_type, company, checked_out_at, checkout_mode)
  SELECT 'prado', r.id, 'Olvan y Saúl', 'noche', 1797710640000, 1797786000000, 1, 0, 1150.0, NULL, 'Triple', 'Infrat', 1797786000000, 'historico'
  FROM rooms r WHERE r.hotel_id = 'prado' AND r.number = '6'
    AND NOT EXISTS (SELECT 1 FROM stays s WHERE s.room_id = r.id AND s.checkout_mode IS NOT 'cancelada' AND s.check_in_at < 1797786000000 AND COALESCE(s.checked_out_at, s.due_out_at) > 1797710640000);
INSERT INTO sales (hotel_id, local_date, ts, concept, room, stay_id, kind, nights, hours, amount, pay, created_by, room_type, company, po)
  SELECT 'prado', '2026-12-15', 1797365070000, 'Hab. 6 · Olvan y Saúl · Infrat (pago adelantado del grupo, 15/12)', '6', s.id, 'hospedaje', 1, 0, 1150, 'Transferencia', NULL, 'Triple', 'Infrat', NULL
  FROM stays s JOIN rooms r ON r.id = s.room_id WHERE r.hotel_id = 'prado' AND r.number = '6' AND s.guest = 'Olvan y Saúl' AND s.check_in_at = 1797710640000 AND s.checkout_mode = 'historico'
    AND NOT EXISTS (SELECT 1 FROM sales x WHERE x.stay_id = s.id AND x.ts = 1797365070000);

-- 2026-12-19 · Hab. 7 · Ricardo, César y Jorge
INSERT INTO stays (hotel_id, room_id, guest, kind, check_in_at, due_out_at, nights, hours, rate, created_by, room_type, company, checked_out_at, checkout_mode)
  SELECT 'prado', r.id, 'Ricardo, César y Jorge', 'noche', 1797710700000, 1797786000000, 1, 0, 1150.0, NULL, 'Triple', 'Infrat', 1797786000000, 'historico'
  FROM rooms r WHERE r.hotel_id = 'prado' AND r.number = '7'
    AND NOT EXISTS (SELECT 1 FROM stays s WHERE s.room_id = r.id AND s.checkout_mode IS NOT 'cancelada' AND s.check_in_at < 1797786000000 AND COALESCE(s.checked_out_at, s.due_out_at) > 1797710700000);
INSERT INTO sales (hotel_id, local_date, ts, concept, room, stay_id, kind, nights, hours, amount, pay, created_by, room_type, company, po)
  SELECT 'prado', '2026-12-15', 1797365130000, 'Hab. 7 · Ricardo, César y Jorge · Infrat (pago adelantado del grupo, 15/12)', '7', s.id, 'hospedaje', 1, 0, 1150, 'Transferencia', NULL, 'Triple', 'Infrat', NULL
  FROM stays s JOIN rooms r ON r.id = s.room_id WHERE r.hotel_id = 'prado' AND r.number = '7' AND s.guest = 'Ricardo, César y Jorge' AND s.check_in_at = 1797710700000 AND s.checkout_mode = 'historico'
    AND NOT EXISTS (SELECT 1 FROM sales x WHERE x.stay_id = s.id AND x.ts = 1797365130000);

-- 2026-12-19 · Hab. 8 · Yoselin Alvarado
INSERT INTO stays (hotel_id, room_id, guest, kind, check_in_at, due_out_at, nights, hours, rate, created_by, room_type, company, checked_out_at, checkout_mode)
  SELECT 'prado', r.id, 'Yoselin Alvarado', 'noche', 1797710760000, 1797786000000, 1, 0, 1000.0, NULL, 'Sencilla', NULL, 1797786000000, 'historico'
  FROM rooms r WHERE r.hotel_id = 'prado' AND r.number = '8'
    AND NOT EXISTS (SELECT 1 FROM stays s WHERE s.room_id = r.id AND s.checkout_mode IS NOT 'cancelada' AND s.check_in_at < 1797786000000 AND COALESCE(s.checked_out_at, s.due_out_at) > 1797710760000);
INSERT INTO sales (hotel_id, local_date, ts, concept, room, stay_id, kind, nights, hours, amount, pay, created_by, room_type, company, po)
  SELECT 'prado', '2026-12-19', 1797710760000, 'Hab. 8 · Yoselin Alvarado', '8', s.id, 'hospedaje', 1, 0, 1000, 'Efectivo', NULL, 'Sencilla', NULL, NULL
  FROM stays s JOIN rooms r ON r.id = s.room_id WHERE r.hotel_id = 'prado' AND r.number = '8' AND s.guest = 'Yoselin Alvarado' AND s.check_in_at = 1797710760000 AND s.checkout_mode = 'historico'
    AND NOT EXISTS (SELECT 1 FROM sales x WHERE x.stay_id = s.id AND x.ts = 1797710760000);

-- 2026-12-19 · Hab. 9 · Alexis Martínez
INSERT INTO stays (hotel_id, room_id, guest, kind, check_in_at, due_out_at, nights, hours, rate, created_by, room_type, company, checked_out_at, checkout_mode)
  SELECT 'prado', r.id, 'Alexis Martínez', 'noche', 1797710820000, 1797786000000, 1, 0, 1250.0, NULL, 'Sencilla', NULL, 1797786000000, 'historico'
  FROM rooms r WHERE r.hotel_id = 'prado' AND r.number = '9'
    AND NOT EXISTS (SELECT 1 FROM stays s WHERE s.room_id = r.id AND s.checkout_mode IS NOT 'cancelada' AND s.check_in_at < 1797786000000 AND COALESCE(s.checked_out_at, s.due_out_at) > 1797710820000);
INSERT INTO sales (hotel_id, local_date, ts, concept, room, stay_id, kind, nights, hours, amount, pay, created_by, room_type, company, po)
  SELECT 'prado', '2026-12-19', 1797710820000, 'Hab. 9 · Alexis Martínez (monto por confirmar)', '9', s.id, 'hospedaje', 1, 0, 1250, 'Efectivo', NULL, 'Sencilla', NULL, NULL
  FROM stays s JOIN rooms r ON r.id = s.room_id WHERE r.hotel_id = 'prado' AND r.number = '9' AND s.guest = 'Alexis Martínez' AND s.check_in_at = 1797710820000 AND s.checkout_mode = 'historico'
    AND NOT EXISTS (SELECT 1 FROM sales x WHERE x.stay_id = s.id AND x.ts = 1797710820000);

-- 2026-12-19 · Hab. 10 · Sarahy (4 noches)
INSERT INTO stays (hotel_id, room_id, guest, kind, check_in_at, due_out_at, nights, hours, rate, created_by, room_type, company, checked_out_at, checkout_mode)
  SELECT 'prado', r.id, 'Sarahy', 'noche', 1797710880000, 1798045200000, 4, 0, 1000.0, NULL, 'Sencilla', NULL, 1798045200000, 'historico'
  FROM rooms r WHERE r.hotel_id = 'prado' AND r.number = '10'
    AND NOT EXISTS (SELECT 1 FROM stays s WHERE s.room_id = r.id AND s.checkout_mode IS NOT 'cancelada' AND s.check_in_at < 1798045200000 AND COALESCE(s.checked_out_at, s.due_out_at) > 1797710880000);
INSERT INTO sales (hotel_id, local_date, ts, concept, room, stay_id, kind, nights, hours, amount, pay, created_by, room_type, company, po)
  SELECT 'prado', '2026-12-23', 1798056510000, 'Hab. 10 · Sarahy (pagó las 4 noches el 23/12)', '10', s.id, 'hospedaje', 4, 0, 4000, 'Efectivo', NULL, 'Sencilla', NULL, NULL
  FROM stays s JOIN rooms r ON r.id = s.room_id WHERE r.hotel_id = 'prado' AND r.number = '10' AND s.guest = 'Sarahy' AND s.check_in_at = 1797710880000 AND s.checkout_mode = 'historico'
    AND NOT EXISTS (SELECT 1 FROM sales x WHERE x.stay_id = s.id AND x.ts = 1798056510000);

-- 2026-12-19 · Hab. 11 · Orlin Regalado (2 noches)
INSERT INTO stays (hotel_id, room_id, guest, kind, check_in_at, due_out_at, nights, hours, rate, created_by, room_type, company, checked_out_at, checkout_mode)
  SELECT 'prado', r.id, 'Orlin Regalado', 'noche', 1797710940000, 1797872400000, 2, 0, 1400, NULL, 'Sencilla', 'Grupo Comidas', 1797872400000, 'historico'
  FROM rooms r WHERE r.hotel_id = 'prado' AND r.number = '11'
    AND NOT EXISTS (SELECT 1 FROM stays s WHERE s.room_id = r.id AND s.checkout_mode IS NOT 'cancelada' AND s.check_in_at < 1797872400000 AND COALESCE(s.checked_out_at, s.due_out_at) > 1797710940000);
INSERT INTO sales (hotel_id, local_date, ts, concept, room, stay_id, kind, nights, hours, amount, pay, created_by, room_type, company, po)
  SELECT 'prado', '2026-12-19', 1797710940000, 'Hab. 11 · Orlin Regalado · Grupo Comidas', '11', s.id, 'hospedaje', 2, 0, 2800, 'Pendiente', NULL, 'Sencilla', 'Grupo Comidas', '439745'
  FROM stays s JOIN rooms r ON r.id = s.room_id WHERE r.hotel_id = 'prado' AND r.number = '11' AND s.guest = 'Orlin Regalado' AND s.check_in_at = 1797710940000 AND s.checkout_mode = 'historico'
    AND NOT EXISTS (SELECT 1 FROM sales x WHERE x.stay_id = s.id AND x.ts = 1797710940000);

-- 2026-12-19 · Hab. 12 · Nava Guillén
INSERT INTO stays (hotel_id, room_id, guest, kind, check_in_at, due_out_at, nights, hours, rate, created_by, room_type, company, checked_out_at, checkout_mode)
  SELECT 'prado', r.id, 'Nava Guillén', 'noche', 1797711000000, 1797786000000, 1, 0, 1250.0, NULL, 'Sencilla', NULL, 1797786000000, 'historico'
  FROM rooms r WHERE r.hotel_id = 'prado' AND r.number = '12'
    AND NOT EXISTS (SELECT 1 FROM stays s WHERE s.room_id = r.id AND s.checkout_mode IS NOT 'cancelada' AND s.check_in_at < 1797786000000 AND COALESCE(s.checked_out_at, s.due_out_at) > 1797711000000);
INSERT INTO sales (hotel_id, local_date, ts, concept, room, stay_id, kind, nights, hours, amount, pay, created_by, room_type, company, po)
  SELECT 'prado', '2026-12-19', 1797711000000, 'Hab. 12 · Nava Guillén (monto por confirmar)', '12', s.id, 'hospedaje', 1, 0, 1250, 'Transferencia', NULL, 'Sencilla', NULL, NULL
  FROM stays s JOIN rooms r ON r.id = s.room_id WHERE r.hotel_id = 'prado' AND r.number = '12' AND s.guest = 'Nava Guillén' AND s.check_in_at = 1797711000000 AND s.checkout_mode = 'historico'
    AND NOT EXISTS (SELECT 1 FROM sales x WHERE x.stay_id = s.id AND x.ts = 1797711000000);

-- 2026-12-19 · Hab. 13 · Carlos Agüero (2 noches)
INSERT INTO stays (hotel_id, room_id, guest, kind, check_in_at, due_out_at, nights, hours, rate, created_by, room_type, company, checked_out_at, checkout_mode)
  SELECT 'prado', r.id, 'Carlos Agüero', 'noche', 1797711060000, 1797872400000, 2, 0, 1400, NULL, 'Sencilla', 'Grupo Comidas', 1797872400000, 'historico'
  FROM rooms r WHERE r.hotel_id = 'prado' AND r.number = '13'
    AND NOT EXISTS (SELECT 1 FROM stays s WHERE s.room_id = r.id AND s.checkout_mode IS NOT 'cancelada' AND s.check_in_at < 1797872400000 AND COALESCE(s.checked_out_at, s.due_out_at) > 1797711060000);
INSERT INTO sales (hotel_id, local_date, ts, concept, room, stay_id, kind, nights, hours, amount, pay, created_by, room_type, company, po)
  SELECT 'prado', '2026-12-19', 1797711060000, 'Hab. 13 · Carlos Agüero · Grupo Comidas', '13', s.id, 'hospedaje', 2, 0, 2800, 'Pendiente', NULL, 'Sencilla', 'Grupo Comidas', '439745'
  FROM stays s JOIN rooms r ON r.id = s.room_id WHERE r.hotel_id = 'prado' AND r.number = '13' AND s.guest = 'Carlos Agüero' AND s.check_in_at = 1797711060000 AND s.checkout_mode = 'historico'
    AND NOT EXISTS (SELECT 1 FROM sales x WHERE x.stay_id = s.id AND x.ts = 1797711060000);

-- 2026-12-20 · Hab. 4 · Mercy Daniela y Evelin Ordóñez
INSERT INTO stays (hotel_id, room_id, guest, kind, check_in_at, due_out_at, nights, hours, rate, created_by, room_type, company, checked_out_at, checkout_mode)
  SELECT 'prado', r.id, 'Mercy Daniela y Evelin Ordóñez', 'noche', 1797796800000, 1797872400000, 1, 0, 1700, NULL, 'Doble', 'Grupo Comidas', 1797872400000, 'historico'
  FROM rooms r WHERE r.hotel_id = 'prado' AND r.number = '4'
    AND NOT EXISTS (SELECT 1 FROM stays s WHERE s.room_id = r.id AND s.checkout_mode IS NOT 'cancelada' AND s.check_in_at < 1797872400000 AND COALESCE(s.checked_out_at, s.due_out_at) > 1797796800000);
INSERT INTO sales (hotel_id, local_date, ts, concept, room, stay_id, kind, nights, hours, amount, pay, created_by, room_type, company, po)
  SELECT 'prado', '2026-12-20', 1797796800000, 'Hab. 4 · Mercy Daniela y Evelin Ordóñez · Grupo Comidas', '4', s.id, 'hospedaje', 1, 0, 1700, 'Pendiente', NULL, 'Doble', 'Grupo Comidas', '439744'
  FROM stays s JOIN rooms r ON r.id = s.room_id WHERE r.hotel_id = 'prado' AND r.number = '4' AND s.guest = 'Mercy Daniela y Evelin Ordóñez' AND s.check_in_at = 1797796800000 AND s.checkout_mode = 'historico'
    AND NOT EXISTS (SELECT 1 FROM sales x WHERE x.stay_id = s.id AND x.ts = 1797796800000);

-- 2026-12-20 · Hab. 6 · Edgardo Arturo y Misael Alfredo
INSERT INTO stays (hotel_id, room_id, guest, kind, check_in_at, due_out_at, nights, hours, rate, created_by, room_type, company, checked_out_at, checkout_mode)
  SELECT 'prado', r.id, 'Edgardo Arturo y Misael Alfredo', 'noche', 1797796860000, 1797872400000, 1, 0, 1700, NULL, 'Doble', 'Grupo Comidas', 1797872400000, 'historico'
  FROM rooms r WHERE r.hotel_id = 'prado' AND r.number = '6'
    AND NOT EXISTS (SELECT 1 FROM stays s WHERE s.room_id = r.id AND s.checkout_mode IS NOT 'cancelada' AND s.check_in_at < 1797872400000 AND COALESCE(s.checked_out_at, s.due_out_at) > 1797796860000);
INSERT INTO sales (hotel_id, local_date, ts, concept, room, stay_id, kind, nights, hours, amount, pay, created_by, room_type, company, po)
  SELECT 'prado', '2026-12-20', 1797796860000, 'Hab. 6 · Edgardo Arturo y Misael Alfredo · Grupo Comidas', '6', s.id, 'hospedaje', 1, 0, 1700, 'Pendiente', NULL, 'Doble', 'Grupo Comidas', '439744'
  FROM stays s JOIN rooms r ON r.id = s.room_id WHERE r.hotel_id = 'prado' AND r.number = '6' AND s.guest = 'Edgardo Arturo y Misael Alfredo' AND s.check_in_at = 1797796860000 AND s.checkout_mode = 'historico'
    AND NOT EXISTS (SELECT 1 FROM sales x WHERE x.stay_id = s.id AND x.ts = 1797796860000);

-- 2026-12-20 · Hab. 12 · José Interiano
INSERT INTO stays (hotel_id, room_id, guest, kind, check_in_at, due_out_at, nights, hours, rate, created_by, room_type, company, checked_out_at, checkout_mode)
  SELECT 'prado', r.id, 'José Interiano', 'noche', 1797796920000, 1797872400000, 1, 0, 1250.0, NULL, 'Sencilla', NULL, 1797872400000, 'historico'
  FROM rooms r WHERE r.hotel_id = 'prado' AND r.number = '12'
    AND NOT EXISTS (SELECT 1 FROM stays s WHERE s.room_id = r.id AND s.checkout_mode IS NOT 'cancelada' AND s.check_in_at < 1797872400000 AND COALESCE(s.checked_out_at, s.due_out_at) > 1797796920000);
INSERT INTO sales (hotel_id, local_date, ts, concept, room, stay_id, kind, nights, hours, amount, pay, created_by, room_type, company, po)
  SELECT 'prado', '2026-12-20', 1797796920000, 'Hab. 12 · José Interiano', '12', s.id, 'hospedaje', 1, 0, 1250, 'Transferencia', NULL, 'Sencilla', NULL, NULL
  FROM stays s JOIN rooms r ON r.id = s.room_id WHERE r.hotel_id = 'prado' AND r.number = '12' AND s.guest = 'José Interiano' AND s.check_in_at = 1797796920000 AND s.checkout_mode = 'historico'
    AND NOT EXISTS (SELECT 1 FROM sales x WHERE x.stay_id = s.id AND x.ts = 1797796920000);

-- 2026-12-20 · Hab. 14 · Patricia Casiano
INSERT INTO stays (hotel_id, room_id, guest, kind, check_in_at, due_out_at, nights, hours, rate, created_by, room_type, company, checked_out_at, checkout_mode)
  SELECT 'prado', r.id, 'Patricia Casiano', 'noche', 1797796980000, 1797872400000, 1, 0, 1250.0, NULL, 'Sencilla', NULL, 1797872400000, 'historico'
  FROM rooms r WHERE r.hotel_id = 'prado' AND r.number = '14'
    AND NOT EXISTS (SELECT 1 FROM stays s WHERE s.room_id = r.id AND s.checkout_mode IS NOT 'cancelada' AND s.check_in_at < 1797872400000 AND COALESCE(s.checked_out_at, s.due_out_at) > 1797796980000);
INSERT INTO sales (hotel_id, local_date, ts, concept, room, stay_id, kind, nights, hours, amount, pay, created_by, room_type, company, po)
  SELECT 'prado', '2026-12-20', 1797796980000, 'Hab. 14 · Patricia Casiano', '14', s.id, 'hospedaje', 1, 0, 1250, 'Transferencia', NULL, 'Sencilla', NULL, NULL
  FROM stays s JOIN rooms r ON r.id = s.room_id WHERE r.hotel_id = 'prado' AND r.number = '14' AND s.guest = 'Patricia Casiano' AND s.check_in_at = 1797796980000 AND s.checkout_mode = 'historico'
    AND NOT EXISTS (SELECT 1 FROM sales x WHERE x.stay_id = s.id AND x.ts = 1797796980000);

-- 2026-12-21 · Hab. 3 · Juan Carlos Flores
INSERT INTO stays (hotel_id, room_id, guest, kind, check_in_at, due_out_at, nights, hours, rate, created_by, room_type, company, checked_out_at, checkout_mode)
  SELECT 'prado', r.id, 'Juan Carlos Flores', 'noche', 1797883200000, 1797958800000, 1, 0, 1000.0, NULL, 'Doble', NULL, 1797958800000, 'historico'
  FROM rooms r WHERE r.hotel_id = 'prado' AND r.number = '3'
    AND NOT EXISTS (SELECT 1 FROM stays s WHERE s.room_id = r.id AND s.checkout_mode IS NOT 'cancelada' AND s.check_in_at < 1797958800000 AND COALESCE(s.checked_out_at, s.due_out_at) > 1797883200000);
INSERT INTO sales (hotel_id, local_date, ts, concept, room, stay_id, kind, nights, hours, amount, pay, created_by, room_type, company, po)
  SELECT 'prado', '2026-12-21', 1797883200000, 'Hab. 3 · Juan Carlos Flores', '3', s.id, 'hospedaje', 1, 0, 1000, 'Transferencia', NULL, 'Doble', NULL, NULL
  FROM stays s JOIN rooms r ON r.id = s.room_id WHERE r.hotel_id = 'prado' AND r.number = '3' AND s.guest = 'Juan Carlos Flores' AND s.check_in_at = 1797883200000 AND s.checkout_mode = 'historico'
    AND NOT EXISTS (SELECT 1 FROM sales x WHERE x.stay_id = s.id AND x.ts = 1797883200000);

-- 2026-12-21 · Hab. 4 · Elvia Gisel Paz Paz (3 noches)
INSERT INTO stays (hotel_id, room_id, guest, kind, check_in_at, due_out_at, nights, hours, rate, created_by, room_type, company, checked_out_at, checkout_mode)
  SELECT 'prado', r.id, 'Elvia Gisel Paz Paz', 'noche', 1797883260000, 1798131600000, 3, 0, 1456.67, NULL, 'Doble', NULL, 1798131600000, 'historico'
  FROM rooms r WHERE r.hotel_id = 'prado' AND r.number = '4'
    AND NOT EXISTS (SELECT 1 FROM stays s WHERE s.room_id = r.id AND s.checkout_mode IS NOT 'cancelada' AND s.check_in_at < 1798131600000 AND COALESCE(s.checked_out_at, s.due_out_at) > 1797883260000);
INSERT INTO sales (hotel_id, local_date, ts, concept, room, stay_id, kind, nights, hours, amount, pay, created_by, room_type, company, po)
  SELECT 'prado', '2026-12-21', 1797883260000, 'Hab. 4 · Elvia Gisel Paz Paz', '4', s.id, 'hospedaje', 1, 0, 1550, 'Efectivo', NULL, 'Doble', NULL, NULL
  FROM stays s JOIN rooms r ON r.id = s.room_id WHERE r.hotel_id = 'prado' AND r.number = '4' AND s.guest = 'Elvia Gisel Paz Paz' AND s.check_in_at = 1797883260000 AND s.checkout_mode = 'historico'
    AND NOT EXISTS (SELECT 1 FROM sales x WHERE x.stay_id = s.id AND x.ts = 1797883260000);
INSERT INTO sales (hotel_id, local_date, ts, concept, room, stay_id, kind, nights, hours, amount, pay, created_by, room_type, company, po)
  SELECT 'prado', '2026-12-23', 1798056091000, 'Hab. 4 · Elvia Gisel Paz Paz (pagó 2 noches el 23/12)', '4', s.id, 'hospedaje', 2, 0, 2820, 'Efectivo', NULL, 'Doble', NULL, NULL
  FROM stays s JOIN rooms r ON r.id = s.room_id WHERE r.hotel_id = 'prado' AND r.number = '4' AND s.guest = 'Elvia Gisel Paz Paz' AND s.check_in_at = 1797883260000 AND s.checkout_mode = 'historico'
    AND NOT EXISTS (SELECT 1 FROM sales x WHERE x.stay_id = s.id AND x.ts = 1798056091000);

-- 2026-12-21 · Hab. 5 · Cristy Everett
INSERT INTO stays (hotel_id, room_id, guest, kind, check_in_at, due_out_at, nights, hours, rate, created_by, room_type, company, checked_out_at, checkout_mode)
  SELECT 'prado', r.id, 'Cristy Everett', 'noche', 1797883320000, 1797958800000, 1, 0, 1000.0, NULL, 'Doble', NULL, 1797958800000, 'historico'
  FROM rooms r WHERE r.hotel_id = 'prado' AND r.number = '5'
    AND NOT EXISTS (SELECT 1 FROM stays s WHERE s.room_id = r.id AND s.checkout_mode IS NOT 'cancelada' AND s.check_in_at < 1797958800000 AND COALESCE(s.checked_out_at, s.due_out_at) > 1797883320000);
INSERT INTO sales (hotel_id, local_date, ts, concept, room, stay_id, kind, nights, hours, amount, pay, created_by, room_type, company, po)
  SELECT 'prado', '2026-12-21', 1797883320000, 'Hab. 5 · Cristy Everett', '5', s.id, 'hospedaje', 1, 0, 1000, 'Transferencia', NULL, 'Doble', NULL, NULL
  FROM stays s JOIN rooms r ON r.id = s.room_id WHERE r.hotel_id = 'prado' AND r.number = '5' AND s.guest = 'Cristy Everett' AND s.check_in_at = 1797883320000 AND s.checkout_mode = 'historico'
    AND NOT EXISTS (SELECT 1 FROM sales x WHERE x.stay_id = s.id AND x.ts = 1797883320000);

-- 2026-12-21 · Hab. 8 · Luis Reyes
INSERT INTO stays (hotel_id, room_id, guest, kind, check_in_at, due_out_at, nights, hours, rate, created_by, room_type, company, checked_out_at, checkout_mode)
  SELECT 'prado', r.id, 'Luis Reyes', 'hora', 1797890580000, 1797901380000, 0, 3, NULL, NULL, 'Sencilla', NULL, 1797901380000, 'historico'
  FROM rooms r WHERE r.hotel_id = 'prado' AND r.number = '8'
    AND NOT EXISTS (SELECT 1 FROM stays s WHERE s.room_id = r.id AND s.checkout_mode IS NOT 'cancelada' AND s.check_in_at < 1797901380000 AND COALESCE(s.checked_out_at, s.due_out_at) > 1797890580000);
INSERT INTO sales (hotel_id, local_date, ts, concept, room, stay_id, kind, nights, hours, amount, pay, created_by, room_type, company, po)
  SELECT 'prado', '2026-12-21', 1797890580000, 'Hab. 8 · Luis Reyes (por hora)', '8', s.id, 'hora', 0, 0, 750, 'Transferencia', NULL, 'Sencilla', NULL, NULL
  FROM stays s JOIN rooms r ON r.id = s.room_id WHERE r.hotel_id = 'prado' AND r.number = '8' AND s.guest = 'Luis Reyes' AND s.check_in_at = 1797890580000 AND s.checkout_mode = 'historico'
    AND NOT EXISTS (SELECT 1 FROM sales x WHERE x.stay_id = s.id AND x.ts = 1797890580000);

-- 2026-12-21 · Hab. 11 · José Mendoza Maldonado
INSERT INTO stays (hotel_id, room_id, guest, kind, check_in_at, due_out_at, nights, hours, rate, created_by, room_type, company, checked_out_at, checkout_mode)
  SELECT 'prado', r.id, 'José Mendoza Maldonado', 'noche', 1797883440000, 1797958800000, 1, 0, 1250.0, NULL, 'Sencilla', NULL, 1797958800000, 'historico'
  FROM rooms r WHERE r.hotel_id = 'prado' AND r.number = '11'
    AND NOT EXISTS (SELECT 1 FROM stays s WHERE s.room_id = r.id AND s.checkout_mode IS NOT 'cancelada' AND s.check_in_at < 1797958800000 AND COALESCE(s.checked_out_at, s.due_out_at) > 1797883440000);
INSERT INTO sales (hotel_id, local_date, ts, concept, room, stay_id, kind, nights, hours, amount, pay, created_by, room_type, company, po)
  SELECT 'prado', '2026-12-21', 1797883440000, 'Hab. 11 · José Mendoza Maldonado', '11', s.id, 'hospedaje', 1, 0, 1250, 'Efectivo', NULL, 'Sencilla', NULL, NULL
  FROM stays s JOIN rooms r ON r.id = s.room_id WHERE r.hotel_id = 'prado' AND r.number = '11' AND s.guest = 'José Mendoza Maldonado' AND s.check_in_at = 1797883440000 AND s.checkout_mode = 'historico'
    AND NOT EXISTS (SELECT 1 FROM sales x WHERE x.stay_id = s.id AND x.ts = 1797883440000);

-- 2026-12-21 · Hab. 12 · José Amaya
INSERT INTO stays (hotel_id, room_id, guest, kind, check_in_at, due_out_at, nights, hours, rate, created_by, room_type, company, checked_out_at, checkout_mode)
  SELECT 'prado', r.id, 'José Amaya', 'noche', 1797883500000, 1797958800000, 1, 0, 1250.0, NULL, 'Sencilla', NULL, 1797958800000, 'historico'
  FROM rooms r WHERE r.hotel_id = 'prado' AND r.number = '12'
    AND NOT EXISTS (SELECT 1 FROM stays s WHERE s.room_id = r.id AND s.checkout_mode IS NOT 'cancelada' AND s.check_in_at < 1797958800000 AND COALESCE(s.checked_out_at, s.due_out_at) > 1797883500000);
INSERT INTO sales (hotel_id, local_date, ts, concept, room, stay_id, kind, nights, hours, amount, pay, created_by, room_type, company, po)
  SELECT 'prado', '2026-12-21', 1797883500000, 'Hab. 12 · José Amaya', '12', s.id, 'hospedaje', 1, 0, 1250, 'Transferencia', NULL, 'Sencilla', NULL, NULL
  FROM stays s JOIN rooms r ON r.id = s.room_id WHERE r.hotel_id = 'prado' AND r.number = '12' AND s.guest = 'José Amaya' AND s.check_in_at = 1797883500000 AND s.checkout_mode = 'historico'
    AND NOT EXISTS (SELECT 1 FROM sales x WHERE x.stay_id = s.id AND x.ts = 1797883500000);

-- 2026-12-22 · Hab. 9 · Noé Nieto
INSERT INTO stays (hotel_id, room_id, guest, kind, check_in_at, due_out_at, nights, hours, rate, created_by, room_type, company, checked_out_at, checkout_mode)
  SELECT 'prado', r.id, 'Noé Nieto', 'noche', 1797969600000, 1798045200000, 1, 0, 1250.0, NULL, 'Sencilla', NULL, 1798045200000, 'historico'
  FROM rooms r WHERE r.hotel_id = 'prado' AND r.number = '9'
    AND NOT EXISTS (SELECT 1 FROM stays s WHERE s.room_id = r.id AND s.checkout_mode IS NOT 'cancelada' AND s.check_in_at < 1798045200000 AND COALESCE(s.checked_out_at, s.due_out_at) > 1797969600000);
INSERT INTO sales (hotel_id, local_date, ts, concept, room, stay_id, kind, nights, hours, amount, pay, created_by, room_type, company, po)
  SELECT 'prado', '2026-12-22', 1797969600000, 'Hab. 9 · Noé Nieto', '9', s.id, 'hospedaje', 1, 0, 1250, 'Efectivo', NULL, 'Sencilla', NULL, NULL
  FROM stays s JOIN rooms r ON r.id = s.room_id WHERE r.hotel_id = 'prado' AND r.number = '9' AND s.guest = 'Noé Nieto' AND s.check_in_at = 1797969600000 AND s.checkout_mode = 'historico'
    AND NOT EXISTS (SELECT 1 FROM sales x WHERE x.stay_id = s.id AND x.ts = 1797969600000);

-- 2026-12-22 · Hab. 11 · Claudio Alvarenga
INSERT INTO stays (hotel_id, room_id, guest, kind, check_in_at, due_out_at, nights, hours, rate, created_by, room_type, company, checked_out_at, checkout_mode)
  SELECT 'prado', r.id, 'Claudio Alvarenga', 'hora', 1797976860000, 1797987660000, 0, 3, NULL, NULL, 'Sencilla', NULL, 1797987660000, 'historico'
  FROM rooms r WHERE r.hotel_id = 'prado' AND r.number = '11'
    AND NOT EXISTS (SELECT 1 FROM stays s WHERE s.room_id = r.id AND s.checkout_mode IS NOT 'cancelada' AND s.check_in_at < 1797987660000 AND COALESCE(s.checked_out_at, s.due_out_at) > 1797976860000);
INSERT INTO sales (hotel_id, local_date, ts, concept, room, stay_id, kind, nights, hours, amount, pay, created_by, room_type, company, po)
  SELECT 'prado', '2026-12-22', 1797976860000, 'Hab. 11 · Claudio Alvarenga (por hora)', '11', s.id, 'hora', 0, 0, 750, 'Efectivo', NULL, 'Sencilla', NULL, NULL
  FROM stays s JOIN rooms r ON r.id = s.room_id WHERE r.hotel_id = 'prado' AND r.number = '11' AND s.guest = 'Claudio Alvarenga' AND s.check_in_at = 1797976860000 AND s.checkout_mode = 'historico'
    AND NOT EXISTS (SELECT 1 FROM sales x WHERE x.stay_id = s.id AND x.ts = 1797976860000);

-- 2026-12-22 · Hab. 12 · Luis Hernández
INSERT INTO stays (hotel_id, room_id, guest, kind, check_in_at, due_out_at, nights, hours, rate, created_by, room_type, company, checked_out_at, checkout_mode)
  SELECT 'prado', r.id, 'Luis Hernández', 'noche', 1797969720000, 1798045200000, 1, 0, 1250.0, NULL, 'Sencilla', NULL, 1798045200000, 'historico'
  FROM rooms r WHERE r.hotel_id = 'prado' AND r.number = '12'
    AND NOT EXISTS (SELECT 1 FROM stays s WHERE s.room_id = r.id AND s.checkout_mode IS NOT 'cancelada' AND s.check_in_at < 1798045200000 AND COALESCE(s.checked_out_at, s.due_out_at) > 1797969720000);
INSERT INTO sales (hotel_id, local_date, ts, concept, room, stay_id, kind, nights, hours, amount, pay, created_by, room_type, company, po)
  SELECT 'prado', '2026-12-22', 1797969720000, 'Hab. 12 · Luis Hernández', '12', s.id, 'hospedaje', 1, 0, 1250, 'Transferencia', NULL, 'Sencilla', NULL, NULL
  FROM stays s JOIN rooms r ON r.id = s.room_id WHERE r.hotel_id = 'prado' AND r.number = '12' AND s.guest = 'Luis Hernández' AND s.check_in_at = 1797969720000 AND s.checkout_mode = 'historico'
    AND NOT EXISTS (SELECT 1 FROM sales x WHERE x.stay_id = s.id AND x.ts = 1797969720000);

-- 2026-12-22 · Hab. 13 · José Amaya
INSERT INTO stays (hotel_id, room_id, guest, kind, check_in_at, due_out_at, nights, hours, rate, created_by, room_type, company, checked_out_at, checkout_mode)
  SELECT 'prado', r.id, 'José Amaya', 'noche', 1797969780000, 1798045200000, 1, 0, 1250.0, NULL, 'Sencilla', NULL, 1798045200000, 'historico'
  FROM rooms r WHERE r.hotel_id = 'prado' AND r.number = '13'
    AND NOT EXISTS (SELECT 1 FROM stays s WHERE s.room_id = r.id AND s.checkout_mode IS NOT 'cancelada' AND s.check_in_at < 1798045200000 AND COALESCE(s.checked_out_at, s.due_out_at) > 1797969780000);
INSERT INTO sales (hotel_id, local_date, ts, concept, room, stay_id, kind, nights, hours, amount, pay, created_by, room_type, company, po)
  SELECT 'prado', '2026-12-22', 1797969780000, 'Hab. 13 · José Amaya', '13', s.id, 'hospedaje', 1, 0, 1250, 'Efectivo', NULL, 'Sencilla', NULL, NULL
  FROM stays s JOIN rooms r ON r.id = s.room_id WHERE r.hotel_id = 'prado' AND r.number = '13' AND s.guest = 'José Amaya' AND s.check_in_at = 1797969780000 AND s.checkout_mode = 'historico'
    AND NOT EXISTS (SELECT 1 FROM sales x WHERE x.stay_id = s.id AND x.ts = 1797969780000);

-- 2026-12-22 · Hab. 14 · Denis Valeriano
INSERT INTO stays (hotel_id, room_id, guest, kind, check_in_at, due_out_at, nights, hours, rate, created_by, room_type, company, checked_out_at, checkout_mode)
  SELECT 'prado', r.id, 'Denis Valeriano', 'noche', 1797969840000, 1798045200000, 1, 0, 1250.0, NULL, 'Sencilla', NULL, 1798045200000, 'historico'
  FROM rooms r WHERE r.hotel_id = 'prado' AND r.number = '14'
    AND NOT EXISTS (SELECT 1 FROM stays s WHERE s.room_id = r.id AND s.checkout_mode IS NOT 'cancelada' AND s.check_in_at < 1798045200000 AND COALESCE(s.checked_out_at, s.due_out_at) > 1797969840000);
INSERT INTO sales (hotel_id, local_date, ts, concept, room, stay_id, kind, nights, hours, amount, pay, created_by, room_type, company, po)
  SELECT 'prado', '2026-12-22', 1797969840000, 'Hab. 14 · Denis Valeriano (el efectivo se lo llevó Eliot)', '14', s.id, 'hospedaje', 1, 0, 1250, 'Efectivo', NULL, 'Sencilla', NULL, NULL
  FROM stays s JOIN rooms r ON r.id = s.room_id WHERE r.hotel_id = 'prado' AND r.number = '14' AND s.guest = 'Denis Valeriano' AND s.check_in_at = 1797969840000 AND s.checkout_mode = 'historico'
    AND NOT EXISTS (SELECT 1 FROM sales x WHERE x.stay_id = s.id AND x.ts = 1797969840000);

-- 2026-12-23 · Hab. 13 · José Zelaya
INSERT INTO stays (hotel_id, room_id, guest, kind, check_in_at, due_out_at, nights, hours, rate, created_by, room_type, company, checked_out_at, checkout_mode)
  SELECT 'prado', r.id, 'José Zelaya', 'noche', 1798056000000, 1798131600000, 1, 0, 937.0, NULL, 'Sencilla', NULL, 1798131600000, 'historico'
  FROM rooms r WHERE r.hotel_id = 'prado' AND r.number = '13'
    AND NOT EXISTS (SELECT 1 FROM stays s WHERE s.room_id = r.id AND s.checkout_mode IS NOT 'cancelada' AND s.check_in_at < 1798131600000 AND COALESCE(s.checked_out_at, s.due_out_at) > 1798056000000);
INSERT INTO sales (hotel_id, local_date, ts, concept, room, stay_id, kind, nights, hours, amount, pay, created_by, room_type, company, po)
  SELECT 'prado', '2026-12-23', 1798056000000, 'Hab. 13 · José Zelaya', '13', s.id, 'hospedaje', 1, 0, 937, 'Efectivo', NULL, 'Sencilla', NULL, NULL
  FROM stays s JOIN rooms r ON r.id = s.room_id WHERE r.hotel_id = 'prado' AND r.number = '13' AND s.guest = 'José Zelaya' AND s.check_in_at = 1798056000000 AND s.checkout_mode = 'historico'
    AND NOT EXISTS (SELECT 1 FROM sales x WHERE x.stay_id = s.id AND x.ts = 1798056000000);

-- 2026-12-24 · Hab. 11 · Daniel de León
INSERT INTO stays (hotel_id, room_id, guest, kind, check_in_at, due_out_at, nights, hours, rate, created_by, room_type, company, checked_out_at, checkout_mode)
  SELECT 'prado', r.id, 'Daniel de León', 'noche', 1798142400000, 1798218000000, 1, 0, 937.0, NULL, 'Sencilla', NULL, 1798218000000, 'historico'
  FROM rooms r WHERE r.hotel_id = 'prado' AND r.number = '11'
    AND NOT EXISTS (SELECT 1 FROM stays s WHERE s.room_id = r.id AND s.checkout_mode IS NOT 'cancelada' AND s.check_in_at < 1798218000000 AND COALESCE(s.checked_out_at, s.due_out_at) > 1798142400000);
INSERT INTO sales (hotel_id, local_date, ts, concept, room, stay_id, kind, nights, hours, amount, pay, created_by, room_type, company, po)
  SELECT 'prado', '2026-12-24', 1798142400000, 'Hab. 11 · Daniel de León', '11', s.id, 'hospedaje', 1, 0, 937, 'Efectivo', NULL, 'Sencilla', NULL, NULL
  FROM stays s JOIN rooms r ON r.id = s.room_id WHERE r.hotel_id = 'prado' AND r.number = '11' AND s.guest = 'Daniel de León' AND s.check_in_at = 1798142400000 AND s.checkout_mode = 'historico'
    AND NOT EXISTS (SELECT 1 FROM sales x WHERE x.stay_id = s.id AND x.ts = 1798142400000);

-- 2026-12-25 · Hab. 10 · Sarahy
INSERT INTO stays (hotel_id, room_id, guest, kind, check_in_at, due_out_at, nights, hours, rate, created_by, room_type, company, checked_out_at, checkout_mode)
  SELECT 'prado', r.id, 'Sarahy', 'noche', 1798228800000, 1798304400000, 1, 0, 1000.0, NULL, 'Sencilla', NULL, 1798304400000, 'historico'
  FROM rooms r WHERE r.hotel_id = 'prado' AND r.number = '10'
    AND NOT EXISTS (SELECT 1 FROM stays s WHERE s.room_id = r.id AND s.checkout_mode IS NOT 'cancelada' AND s.check_in_at < 1798304400000 AND COALESCE(s.checked_out_at, s.due_out_at) > 1798228800000);
INSERT INTO sales (hotel_id, local_date, ts, concept, room, stay_id, kind, nights, hours, amount, pay, created_by, room_type, company, po)
  SELECT 'prado', '2026-12-25', 1798228800000, 'Hab. 10 · Sarahy', '10', s.id, 'hospedaje', 1, 0, 1000, 'Efectivo', NULL, 'Sencilla', NULL, NULL
  FROM stays s JOIN rooms r ON r.id = s.room_id WHERE r.hotel_id = 'prado' AND r.number = '10' AND s.guest = 'Sarahy' AND s.check_in_at = 1798228800000 AND s.checkout_mode = 'historico'
    AND NOT EXISTS (SELECT 1 FROM sales x WHERE x.stay_id = s.id AND x.ts = 1798228800000);

-- 2026-12-25 · Hab. 12 · Abrahan Espinoza
INSERT INTO stays (hotel_id, room_id, guest, kind, check_in_at, due_out_at, nights, hours, rate, created_by, room_type, company, checked_out_at, checkout_mode)
  SELECT 'prado', r.id, 'Abrahan Espinoza', 'noche', 1798228860000, 1798304400000, 1, 0, 1250.0, NULL, 'Sencilla', NULL, 1798304400000, 'historico'
  FROM rooms r WHERE r.hotel_id = 'prado' AND r.number = '12'
    AND NOT EXISTS (SELECT 1 FROM stays s WHERE s.room_id = r.id AND s.checkout_mode IS NOT 'cancelada' AND s.check_in_at < 1798304400000 AND COALESCE(s.checked_out_at, s.due_out_at) > 1798228860000);
INSERT INTO sales (hotel_id, local_date, ts, concept, room, stay_id, kind, nights, hours, amount, pay, created_by, room_type, company, po)
  SELECT 'prado', '2026-12-25', 1798228860000, 'Hab. 12 · Abrahan Espinoza', '12', s.id, 'hospedaje', 1, 0, 1250, 'Transferencia', NULL, 'Sencilla', NULL, NULL
  FROM stays s JOIN rooms r ON r.id = s.room_id WHERE r.hotel_id = 'prado' AND r.number = '12' AND s.guest = 'Abrahan Espinoza' AND s.check_in_at = 1798228860000 AND s.checkout_mode = 'historico'
    AND NOT EXISTS (SELECT 1 FROM sales x WHERE x.stay_id = s.id AND x.ts = 1798228860000);

-- 2026-12-25 · Hab. 14 · Zabaleta
INSERT INTO stays (hotel_id, room_id, guest, kind, check_in_at, due_out_at, nights, hours, rate, created_by, room_type, company, checked_out_at, checkout_mode)
  SELECT 'prado', r.id, 'Zabaleta', 'noche', 1798228920000, 1798304400000, 1, 0, 1250.0, NULL, 'Sencilla', NULL, 1798304400000, 'historico'
  FROM rooms r WHERE r.hotel_id = 'prado' AND r.number = '14'
    AND NOT EXISTS (SELECT 1 FROM stays s WHERE s.room_id = r.id AND s.checkout_mode IS NOT 'cancelada' AND s.check_in_at < 1798304400000 AND COALESCE(s.checked_out_at, s.due_out_at) > 1798228920000);
INSERT INTO sales (hotel_id, local_date, ts, concept, room, stay_id, kind, nights, hours, amount, pay, created_by, room_type, company, po)
  SELECT 'prado', '2026-12-25', 1798228920000, 'Hab. 14 · Zabaleta', '14', s.id, 'hospedaje', 1, 0, 1250, 'Pendiente', NULL, 'Sencilla', NULL, NULL
  FROM stays s JOIN rooms r ON r.id = s.room_id WHERE r.hotel_id = 'prado' AND r.number = '14' AND s.guest = 'Zabaleta' AND s.check_in_at = 1798228920000 AND s.checkout_mode = 'historico'
    AND NOT EXISTS (SELECT 1 FROM sales x WHERE x.stay_id = s.id AND x.ts = 1798228920000);

-- Pago de Pelsa 15/12 · David Zúniga
INSERT INTO sales (hotel_id, local_date, ts, concept, room, stay_id, kind, nights, hours, amount, pay, created_by, parent_id, paid_nights, company)
  SELECT 'prado', '2026-12-15', 1797368400000, 'Pago de ' || p.concept || ' (transferencia de Pelsa por L 2,478.99)', p.room, p.stay_id, 'abono', 0, 0, 1250, 'Transferencia', NULL, p.id, 1, 'Pelsa'
  FROM sales p WHERE p.hotel_id = 'prado' AND p.company = 'Pelsa' AND p.pay = 'Pendiente' AND p.concept LIKE '%David Zúniga%' AND p.voided_at IS NULL AND p.settled_at IS NULL
    AND NOT EXISTS (SELECT 1 FROM sales x WHERE x.parent_id = p.id AND x.ts = 1797368400000);
UPDATE sales SET paid_amount = MIN(amount, paid_amount + 1250), paid_nights = 1, settled_at = CASE WHEN paid_amount + 1250 >= amount - 0.009 THEN 1797368400000 ELSE NULL END
  WHERE hotel_id = 'prado' AND company = 'Pelsa' AND pay = 'Pendiente' AND concept LIKE '%David Zúniga%' AND voided_at IS NULL AND settled_at IS NULL
    AND EXISTS (SELECT 1 FROM sales x WHERE x.parent_id = sales.id AND x.ts = 1797368400000) AND paid_amount < 1250;

-- Pago de Pelsa 15/12 · Marvin Romero
INSERT INTO sales (hotel_id, local_date, ts, concept, room, stay_id, kind, nights, hours, amount, pay, created_by, parent_id, paid_nights, company)
  SELECT 'prado', '2026-12-15', 1797368460000, 'Pago de ' || p.concept || ' (transferencia de Pelsa por L 2,478.99)', p.room, p.stay_id, 'abono', 0, 0, 1228.99, 'Transferencia', NULL, p.id, 1, 'Pelsa'
  FROM sales p WHERE p.hotel_id = 'prado' AND p.company = 'Pelsa' AND p.pay = 'Pendiente' AND p.concept LIKE '%Marvin Romero%' AND p.voided_at IS NULL AND p.settled_at IS NULL
    AND NOT EXISTS (SELECT 1 FROM sales x WHERE x.parent_id = p.id AND x.ts = 1797368460000);
UPDATE sales SET paid_amount = MIN(amount, paid_amount + 1228.99), paid_nights = 1, settled_at = CASE WHEN paid_amount + 1228.99 >= amount - 0.009 THEN 1797368460000 ELSE NULL END
  WHERE hotel_id = 'prado' AND company = 'Pelsa' AND pay = 'Pendiente' AND concept LIKE '%Marvin Romero%' AND voided_at IS NULL AND settled_at IS NULL
    AND EXISTS (SELECT 1 FROM sales x WHERE x.parent_id = sales.id AND x.ts = 1797368460000) AND paid_amount < 1228.99;

-- Las órdenes 439744 y 439745 ya se hospedaron (19 y 20/12): se quitan de 'por asignar'.
UPDATE po_reservations SET closed_at = 1798300000000 WHERE hotel_id = 'prado' AND po IN ('439744','439745') AND closed_at IS NULL
  AND NOT EXISTS (SELECT 1 FROM po_reservation_rooms p WHERE p.reservation_id = po_reservations.id AND p.stay_id IS NOT NULL);
