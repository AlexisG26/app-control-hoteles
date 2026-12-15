-- Limpieza con fotos: al terminar, limpieza sube 3 fotos (baño, lavatrastos y cuarto) y marca "Sin novedades" o escribe un comentario.
ALTER TABLE hotels ADD COLUMN clean_photos INTEGER NOT NULL DEFAULT 0;
UPDATE hotels SET clean_photos = 1 WHERE id = 'prokinto';
ALTER TABLE cleanings ADD COLUMN no_issues INTEGER;
ALTER TABLE cleanings ADD COLUMN comment TEXT;
CREATE TABLE IF NOT EXISTS cleaning_photos (
  id          INTEGER PRIMARY KEY AUTOINCREMENT,
  cleaning_id INTEGER NOT NULL REFERENCES cleanings(id),
  hotel_id    TEXT NOT NULL,
  room_id     INTEGER NOT NULL,
  kind        TEXT NOT NULL CHECK (kind IN ('bano', 'lavatrastos', 'cuarto')),
  r2_key      TEXT NOT NULL,
  created_at  INTEGER NOT NULL,
  created_by  INTEGER REFERENCES users(id)
);
CREATE INDEX IF NOT EXISTS cleaning_photos_room ON cleaning_photos (room_id, created_at);
