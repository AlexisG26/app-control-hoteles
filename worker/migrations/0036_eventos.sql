-- Eventos privados con lista de invitados: el personal de la puerta marca quién entró.
CREATE TABLE IF NOT EXISTS events (
  id          INTEGER PRIMARY KEY AUTOINCREMENT,
  name        TEXT NOT NULL,
  event_date  TEXT,
  created_at  INTEGER NOT NULL,
  created_by  INTEGER REFERENCES users(id)
);
CREATE TABLE IF NOT EXISTS event_guests (
  id            INTEGER PRIMARY KEY AUTOINCREMENT,
  event_id      INTEGER NOT NULL REFERENCES events(id),
  name          TEXT NOT NULL,
  name_key      TEXT NOT NULL,
  note          TEXT,
  checked_in_at INTEGER,
  checked_in_by INTEGER REFERENCES users(id),
  created_at    INTEGER NOT NULL
);
CREATE INDEX IF NOT EXISTS event_guests_event ON event_guests (event_id, name_key);
CREATE TABLE IF NOT EXISTS event_staff (
  event_id INTEGER NOT NULL REFERENCES events(id),
  user_id  INTEGER NOT NULL REFERENCES users(id),
  PRIMARY KEY (event_id, user_id)
);
INSERT INTO events (name, created_at) SELECT 'Rave Abelardo', 1796508000000
  WHERE NOT EXISTS (SELECT 1 FROM events WHERE name = 'Rave Abelardo');
