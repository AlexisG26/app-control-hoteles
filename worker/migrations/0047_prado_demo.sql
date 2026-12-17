-- Prado Alto DEMO: copia de Prado Alto para practicar sin tocar los datos reales.
-- No sale en Global, Finanzas, Historial ni Clientes; no manda avisos; se puede vaciar con un botón.
ALTER TABLE hotels ADD COLUMN demo_of TEXT;
INSERT INTO hotels (id, name, checkout_time, allow_hourly, allow_po, default_rate, created_at, rates, companies, tax_isv, tax_tourism, company_rates,
                    cleaning, guest_docs, quote_info, billing_clients, wa_enabled, wa_send_time, invoice_next, clean_photos, demo_of)
  SELECT 'prado_demo', 'Prado Alto · DEMO', checkout_time, allow_hourly, allow_po, default_rate, created_at, rates, companies, tax_isv, tax_tourism, company_rates,
         cleaning, guest_docs, json_set(COALESCE(quote_info, '{}'), '$.start_seq', 1), billing_clients, 0, wa_send_time, 1, clean_photos, 'prado'
    FROM hotels WHERE id = 'prado' AND NOT EXISTS (SELECT 1 FROM hotels WHERE id = 'prado_demo');
INSERT INTO rooms (hotel_id, number, sort, status, current_stay_id, updated_at)
  SELECT 'prado_demo', number, sort, 'libre', NULL, updated_at FROM rooms
   WHERE hotel_id = 'prado' AND NOT EXISTS (SELECT 1 FROM rooms WHERE hotel_id = 'prado_demo');
