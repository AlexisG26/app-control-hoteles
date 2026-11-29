-- Cotizaciones en PDF (Hostal Prado Alto). Numeración consecutiva por hotel y año: PA-2026-0001.
-- Los datos del encabezado salen de la factura de Hostal Prado Alto.
ALTER TABLE hotels ADD COLUMN quote_info TEXT;
UPDATE hotels SET quote_info = '{"prefix":"PA","owner":"Prop. Alexis Josué Gutiérrez Guerrero","address":"Col. Prado Alto, 20 Calle, 10-11 Ave., Casa #02","city":"San Pedro Sula, Cortés, Honduras, C.A.","phone":"9669-0152","email":"alexisjosue2007@hotmail.com","rtn":"05121997011571","valid_days":15,"prices":{"Sencilla":1250,"Doble":1550,"Triple":1850},"capacity":{"Sencilla":1,"Doble":2,"Triple":3},"conditions":"Precios en lempiras por habitación y por noche, con ISV (15%) e impuesto de turismo (4%) incluidos.\nEntrada a partir de las 2:00 p. m. · Salida a las 11:00 a. m.\nCotización válida por 15 días; sujeta a disponibilidad al momento de confirmar.\nLa reserva se confirma con orden de compra o con el pago del 50%.\nCambios o cancelaciones: avisar con 24 horas de anticipación.","payment":"Efectivo · Tarjeta · Transferencia · Orden de compra (empresas)"}'
 WHERE id = 'prado';

CREATE TABLE quotes (
  id           INTEGER PRIMARY KEY AUTOINCREMENT,
  hotel_id     TEXT NOT NULL REFERENCES hotels(id),
  year         INTEGER NOT NULL,
  seq          INTEGER NOT NULL,
  number       TEXT NOT NULL,
  client_name  TEXT NOT NULL,
  client_rtn   TEXT,
  contact      TEXT,
  phone        TEXT,
  email        TEXT,
  check_in     TEXT,              -- AAAA-MM-DD (opcional)
  check_out    TEXT,
  nights       INTEGER NOT NULL DEFAULT 1,
  items        TEXT NOT NULL,     -- JSON [{type, qty, price}]
  total        REAL NOT NULL,
  notes        TEXT,
  conditions   TEXT,
  valid_until  TEXT NOT NULL,
  status       TEXT NOT NULL DEFAULT 'enviada' CHECK (status IN ('enviada', 'aceptada', 'rechazada')),
  created_at   INTEGER NOT NULL,
  created_by   INTEGER REFERENCES users(id),
  UNIQUE (hotel_id, year, seq)
);
CREATE INDEX quotes_hotel ON quotes (hotel_id, created_at);
-- La PA-2026-0001 (Inmobiliaria Prismastar) se hizo a mano: la próxima de la app es la PA-2026-0002.
INSERT INTO quotes (hotel_id, year, seq, number, client_name, items, total, valid_until, status, created_at, notes)
  VALUES ('prado', 2026, 1, 'PA-2026-0001', 'Inmobiliaria Prismastar', '[{"type":"Triple","qty":3,"price":1850},{"type":"Doble","qty":2,"price":1550},{"type":"Sencilla","qty":1,"price":1250}]', 9900, '2026-12-12', 'enviada', 1795812000000, 'Hecha a mano antes de existir el sistema (precio por noche).');
