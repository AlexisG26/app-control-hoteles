-- Revisión de habitaciones libres: limpieza toma fotos aunque esté lista; aviso si pasa un día sin alquilarse ni revisarse.
ALTER TABLE rooms ADD COLUMN inspect_notified_at INTEGER;
