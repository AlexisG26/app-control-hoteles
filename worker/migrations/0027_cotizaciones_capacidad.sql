-- Capacidad máxima por tipo de habitación en las cotizaciones de Prado Alto.
UPDATE hotels SET quote_info = json_set(quote_info, '$.capacity', json('{"Sencilla":2,"Doble":4,"Triple":6}')) WHERE id = 'prado' AND quote_info IS NOT NULL;
