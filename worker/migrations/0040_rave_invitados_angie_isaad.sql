-- Rave Abelardo: Angie Galdamez e Isaad Fernández (05/12).
INSERT INTO event_guests (event_id, name, name_key, note, created_at)
  SELECT e.id, v.column1, v.column2, NULL, 1796541000000 FROM events e, (VALUES
  ('Angie Galdamez','angie galdamez'),
  ('Isaad Fernández','isaad fernandez')
  ) v
  WHERE e.name = 'Rave Abelardo'
    AND NOT EXISTS (SELECT 1 FROM event_guests g WHERE g.event_id = e.id AND g.name_key = v.column2);
