-- Orden 439745 de Comidas Especializadas (Grupo Comidas): 2 sencillas x L 4,200 = 3 noches cada una (tarifa sencilla 1,400).
INSERT INTO po_reservations (hotel_id, company, po, unit, note, arrival_date, created_at)
  SELECT 'prado', 'Grupo Comidas', '439745', 'Operaciones China Wok', 'Reservación', '2026-12-14', 1797900600000
  WHERE EXISTS (SELECT 1 FROM hotels WHERE id = 'prado') AND NOT EXISTS (SELECT 1 FROM po_reservations WHERE hotel_id = 'prado' AND po = '439745');
INSERT INTO po_reservation_rooms (reservation_id, hotel_id, room_type, nights, guests)
  SELECT id, 'prado', 'Sencilla', 3, 'Orlin Regalado' FROM po_reservations
   WHERE hotel_id = 'prado' AND po = '439745' AND NOT EXISTS (SELECT 1 FROM po_reservation_rooms x WHERE x.reservation_id = po_reservations.id);
INSERT INTO po_reservation_rooms (reservation_id, hotel_id, room_type, nights, guests)
  SELECT id, 'prado', 'Sencilla', 3, 'Carlos Agüero' FROM po_reservations
   WHERE hotel_id = 'prado' AND po = '439745' AND (SELECT COUNT(*) FROM po_reservation_rooms x WHERE x.reservation_id = po_reservations.id) = 1;
