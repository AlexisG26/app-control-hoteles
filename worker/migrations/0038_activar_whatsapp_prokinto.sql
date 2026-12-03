-- Activar WhatsApp del día de salida en ProKinto: mensaje a las 8:30 y salida automática a las 11:15.
UPDATE hotels SET wa_enabled = 1, wa_send_time = '08:30', checkout_time = '11:15' WHERE id = 'prokinto';
