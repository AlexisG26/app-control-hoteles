-- Recepción (sin contabilidad) solo ve cobros pendientes de clientes naturales (sin empresa) y registrados después del corte.
-- Prado Alto arranca de cero el 18/12/2026: lo anterior lo maneja el dueño.
ALTER TABLE hotels ADD COLUMN pending_after_id INTEGER;
ALTER TABLE hotels ADD COLUMN pending_remind_hours INTEGER;
ALTER TABLE sales ADD COLUMN pending_remind_at INTEGER;
UPDATE hotels SET pending_after_id = (SELECT COALESCE(MAX(id), 0) FROM sales), pending_remind_hours = 4 WHERE id = 'prado';
