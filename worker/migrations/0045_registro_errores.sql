-- Registro corto de errores del servidor (ruta y mensaje técnico) para diagnosticar fallas.
CREATE TABLE IF NOT EXISTS error_log (id INTEGER PRIMARY KEY AUTOINCREMENT, ts INTEGER NOT NULL, detail TEXT NOT NULL);
