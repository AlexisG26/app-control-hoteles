-- WhatsApp del día de salida en pausa (todavía en pruebas, sin número): se apaga y ProKinto vuelve
-- a su hora de salida anterior (la última guardada en la app; si nunca se cambió, 11:00).
-- El código quedó guardado en la rama "whatsapp-salida" para activarlo después.
UPDATE hotels SET wa_enabled = 0 WHERE id = 'prokinto';
UPDATE hotels SET checkout_time = COALESCE(
  (SELECT json_extract(detail, '$.checkout_time') FROM audit
    WHERE action = 'hotel_editado' AND entity_id = 'prokinto' AND json_extract(detail, '$.checkout_time') IS NOT NULL
    ORDER BY ts DESC LIMIT 1),
  '11:00') WHERE id = 'prokinto';
