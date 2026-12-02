-- Cuenta de comisiones por persona: deudas de meses anteriores a la app y pagos hechos (con fecha, forma y nota),
-- para que cada pago quede documentado. El saldo = comisiones ganadas + deudas anteriores − pagos.
CREATE TABLE IF NOT EXISTS commission_ledger (
  id         INTEGER PRIMARY KEY AUTOINCREMENT,
  hotel_id   TEXT NOT NULL REFERENCES hotels(id),
  user_id    INTEGER NOT NULL REFERENCES users(id),
  kind       TEXT NOT NULL CHECK (kind IN ('deuda', 'pago')),
  amount     REAL NOT NULL,
  local_date TEXT NOT NULL,            -- AAAA-MM-DD: fecha del pago, o del mes de la deuda
  month      TEXT,                     -- AAAA-MM: mes de la deuda, o mes que se pagó (opcional)
  method     TEXT,
  note       TEXT,
  created_at INTEGER NOT NULL,
  created_by INTEGER REFERENCES users(id),
  voided_at  INTEGER,
  voided_by  INTEGER
);
CREATE INDEX IF NOT EXISTS commission_ledger_person ON commission_ledger (hotel_id, user_id, local_date);

-- Pagos que ya se habían marcado en la app pasan a la cuenta
INSERT INTO commission_ledger (hotel_id, user_id, kind, amount, local_date, month, method, note, created_at, created_by)
  SELECT p.hotel_id, p.user_id, 'pago', p.amount, date(p.paid_at / 1000 - 6 * 3600, 'unixepoch'), p.month, NULL,
         'Pago de comisiones de ' || p.month, p.paid_at, p.paid_by
    FROM commission_payouts p
   WHERE NOT EXISTS (SELECT 1 FROM commission_ledger l WHERE l.hotel_id = p.hotel_id AND l.user_id = p.user_id AND l.kind = 'pago' AND l.month = p.month);

-- Kevin Serrano: le debe L 4,000 de comisiones de octubre 2026 (antes de usar la app)
INSERT INTO commission_ledger (hotel_id, user_id, kind, amount, local_date, month, note, created_at)
  SELECT 'prokinto', u.id, 'deuda', 4000, '2026-10-31', '2026-10', 'Comisiones de octubre 2026 (antes de la app)', 1796104800000
    FROM users u
   WHERE u.deleted_at IS NULL AND lower(u.name) LIKE 'kevin%'
     AND EXISTS (SELECT 1 FROM commission_rules c WHERE c.user_id = u.id AND c.hotel_id = 'prokinto')
     AND NOT EXISTS (SELECT 1 FROM commission_ledger l WHERE l.user_id = u.id AND l.kind = 'deuda' AND l.month = '2026-10');
