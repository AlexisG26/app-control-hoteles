-- Recordatorio de cobro en Prado Alto: una vez al día, cuando el pendiente ya pasó un día.
UPDATE hotels SET pending_remind_hours = 24 WHERE id = 'prado';
