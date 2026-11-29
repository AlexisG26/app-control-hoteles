-- Soportes de cada reserva: foto de la cédula (frente y reverso) y firma digital del huésped.
-- Las imágenes se guardan en el almacenamiento privado (R2); aquí solo la referencia.
ALTER TABLE hotels ADD COLUMN guest_docs INTEGER NOT NULL DEFAULT 0;
UPDATE hotels SET guest_docs = 1 WHERE id = 'prado';
CREATE TABLE stay_docs (
  id         INTEGER PRIMARY KEY AUTOINCREMENT,
  stay_id    INTEGER NOT NULL REFERENCES stays(id),
  hotel_id   TEXT NOT NULL REFERENCES hotels(id),
  kind       TEXT NOT NULL CHECK (kind IN ('cedula_frente', 'cedula_reverso', 'firma')),
  r2_key     TEXT NOT NULL,
  created_at INTEGER NOT NULL,
  created_by INTEGER REFERENCES users(id)
);
CREATE INDEX stay_docs_stay ON stay_docs (stay_id, kind);
