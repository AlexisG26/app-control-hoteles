-- Rave Abelardo: invitados de Andrea Inocente (lista enviada por WhatsApp el 05/12).
INSERT INTO event_guests (event_id, name, name_key, note, created_at)
  SELECT e.id, v.column1, v.column2, v.column3, 1796532000000 FROM events e, (VALUES
  ('Sissi Quintero','sissi quintero','Invitado de Andrea Inocente'),
  ('Andrea Galindo','andrea galindo','Invitado de Andrea Inocente'),
  ('Nataly Suazo','nataly suazo','Invitado de Andrea Inocente'),
  ('Kenneth Arteaga','kenneth arteaga','Invitado de Andrea Inocente'),
  ('Camila','camila','Invitado de Andrea Inocente'),
  ('Ponce','ponce','Invitado de Andrea Inocente'),
  ('Fatima Palao','fatima palao','Invitado de Andrea Inocente'),
  ('Gisselle Inocente','gisselle inocente','Invitado de Andrea Inocente')
  ) v
  WHERE e.name = 'Rave Abelardo'
    AND NOT EXISTS (SELECT 1 FROM event_guests g WHERE g.event_id = e.id AND g.name_key = v.column2);
