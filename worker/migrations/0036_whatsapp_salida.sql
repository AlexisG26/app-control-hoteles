-- WhatsApp el día de salida (ProKinto): a las 8:30 a. m. se le escribe al huésped que sale hoy.
-- Si responde que se queda, la app agrega una noche (cobro Pendiente) y avisa a recepción;
-- si no, se le agradece y se le recuerda la salida (11:00 a. m., a más tardar 11:15).
ALTER TABLE hotels ADD COLUMN wa_enabled INTEGER NOT NULL DEFAULT 0;
ALTER TABLE hotels ADD COLUMN wa_send_time TEXT NOT NULL DEFAULT '08:30';
UPDATE hotels SET wa_enabled = 1, wa_send_time = '08:30', checkout_time = '11:15' WHERE id = 'prokinto';

ALTER TABLE stays ADD COLUMN wa_sent_at INTEGER;     -- cuándo se envió el mensaje del día de salida
ALTER TABLE stays ADD COLUMN wa_reply TEXT;          -- 'se_queda' | 'sale'
ALTER TABLE stays ADD COLUMN wa_reply_at INTEGER;

-- Registro de mensajes enviados y recibidos
CREATE TABLE wa_messages (
  id         INTEGER PRIMARY KEY AUTOINCREMENT,
  wa_id      TEXT UNIQUE,              -- id del mensaje en WhatsApp
  hotel_id   TEXT,
  stay_id    INTEGER,
  direction  TEXT NOT NULL,            -- 'sale' (enviado) | 'entra' (recibido)
  phone      TEXT NOT NULL,
  kind       TEXT,                     -- recordatorio | confirmacion | gracias | texto | boton
  body       TEXT,
  status     TEXT,                     -- enviado | entregado | leido | fallido | recibido
  error      TEXT,
  created_at INTEGER NOT NULL
);
CREATE INDEX wa_messages_stay ON wa_messages (stay_id);
CREATE INDEX wa_messages_phone ON wa_messages (phone, created_at);
