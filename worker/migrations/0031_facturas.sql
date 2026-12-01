-- Facturas de crédito archivadas (borradores para pasar al talonario autorizado).
CREATE TABLE IF NOT EXISTS invoices (
  id          INTEGER PRIMARY KEY AUTOINCREMENT,
  hotel_id    TEXT NOT NULL REFERENCES hotels(id),
  number      INTEGER NOT NULL,
  client      TEXT NOT NULL,
  is_company  INTEGER NOT NULL DEFAULT 0,
  period_from TEXT NOT NULL,
  period_to   TEXT NOT NULL,
  lines       TEXT NOT NULL,          -- JSON: [{guest, rooms, from, to, nights, price, total, balance, desc}]
  total       REAL NOT NULL,
  balance     REAL NOT NULL DEFAULT 0,
  created_at  INTEGER NOT NULL,
  created_by  INTEGER REFERENCES users(id),
  UNIQUE (hotel_id, number)
);
CREATE INDEX IF NOT EXISTS idx_invoices_hotel ON invoices(hotel_id, number);
