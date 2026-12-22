-- Reservas por orden de compra: la empresa pide N habitaciones; recepción solo elige la habitación.
CREATE TABLE IF NOT EXISTS po_reservations (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  hotel_id TEXT NOT NULL,
  company TEXT NOT NULL,
  po TEXT NOT NULL,
  unit TEXT,
  note TEXT,
  arrival_date TEXT,
  created_at INTEGER NOT NULL,
  created_by INTEGER,
  closed_at INTEGER
);
CREATE TABLE IF NOT EXISTS po_reservation_rooms (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  reservation_id INTEGER NOT NULL,
  hotel_id TEXT NOT NULL,
  room_type TEXT,
  nights INTEGER NOT NULL,
  guests TEXT,
  stay_id INTEGER,
  assigned_at INTEGER
);
CREATE INDEX IF NOT EXISTS idx_po_rooms_res ON po_reservation_rooms(reservation_id);
ALTER TABLE stays ADD COLUMN po_slot_id INTEGER;
ALTER TABLE stays ADD COLUMN confirmed_on TEXT;

-- Orden 439744 de Comidas Especializadas (Grupo Comidas): 2 habitaciones dobles x L 3,400 = 2 noches cada una (tarifa doble 1,700).
INSERT INTO po_reservations (hotel_id, company, po, unit, note, arrival_date, created_at)
  SELECT 'prado', 'Grupo Comidas', '439744', 'Operaciones China Wok', 'Reservación de CW, reunión', '2026-12-14', 1797900000000
  WHERE EXISTS (SELECT 1 FROM hotels WHERE id = 'prado') AND NOT EXISTS (SELECT 1 FROM po_reservations WHERE hotel_id = 'prado' AND po = '439744');
INSERT INTO po_reservation_rooms (reservation_id, hotel_id, room_type, nights, guests)
  SELECT id, 'prado', 'Doble', 2, 'Edgardo Arturo y Misael Alfredo' FROM po_reservations
   WHERE hotel_id = 'prado' AND po = '439744' AND NOT EXISTS (SELECT 1 FROM po_reservation_rooms x WHERE x.reservation_id = po_reservations.id);
INSERT INTO po_reservation_rooms (reservation_id, hotel_id, room_type, nights, guests)
  SELECT id, 'prado', 'Doble', 2, 'Mercy Daniela y Evelin Ordóñez' FROM po_reservations
   WHERE hotel_id = 'prado' AND po = '439744' AND (SELECT COUNT(*) FROM po_reservation_rooms x WHERE x.reservation_id = po_reservations.id) = 1;
