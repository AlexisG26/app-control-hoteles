-- Numeración de cotizaciones de Prado Alto: la siguiente es la 0348 y no se reinicia cada año.
UPDATE hotels SET quote_info = json_set(quote_info, '$.start_seq', 348) WHERE id = 'prado' AND quote_info IS NOT NULL;
