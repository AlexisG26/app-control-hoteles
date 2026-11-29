-- Hostal Prado Alto: nombres completos en lugar de iniciales (reportes del 20 al 28/11/2026), a pedido de gerencia.
-- Se actualizan reservas, conceptos de venta y la base de clientes (uniendo con el cliente que ya tenía el nombre completo).

-- G. (estadía) → Ghawder (estadía)
UPDATE stays SET guest = 'Ghawder (estadía)' WHERE hotel_id = 'prado' AND guest = 'G. (estadía)';
UPDATE sales SET concept = REPLACE(concept, '· G. (estadía)', '· Ghawder (estadía)') WHERE hotel_id = 'prado' AND instr(concept, '· G. (estadía)') > 0;
UPDATE stays SET guest_id = (SELECT g.id FROM guests g WHERE g.name_key = 'ghawder estadia' ORDER BY g.id LIMIT 1) WHERE guest_id IN (SELECT id FROM guests WHERE name = 'G. (estadía)') AND EXISTS (SELECT 1 FROM guests g WHERE g.name_key = 'ghawder estadia');
DELETE FROM guests WHERE name = 'G. (estadía)' AND EXISTS (SELECT 1 FROM guests g WHERE g.name_key = 'ghawder estadia') AND NOT EXISTS (SELECT 1 FROM stays s WHERE s.guest_id = guests.id);
UPDATE guests SET name = 'Ghawder (estadía)', name_key = 'ghawder estadia' WHERE name = 'G. (estadía)';

-- Franklin G. → Franklin Gevawer
UPDATE stays SET guest = 'Franklin Gevawer' WHERE hotel_id = 'prado' AND guest = 'Franklin G.';
UPDATE sales SET concept = REPLACE(concept, '· Franklin G.', '· Franklin Gevawer') WHERE hotel_id = 'prado' AND instr(concept, '· Franklin G.') > 0;
UPDATE stays SET guest_id = (SELECT g.id FROM guests g WHERE g.name_key = 'franklin gevawer' ORDER BY g.id LIMIT 1) WHERE guest_id IN (SELECT id FROM guests WHERE name = 'Franklin G.') AND EXISTS (SELECT 1 FROM guests g WHERE g.name_key = 'franklin gevawer');
DELETE FROM guests WHERE name = 'Franklin G.' AND EXISTS (SELECT 1 FROM guests g WHERE g.name_key = 'franklin gevawer') AND NOT EXISTS (SELECT 1 FROM stays s WHERE s.guest_id = guests.id);
UPDATE guests SET name = 'Franklin Gevawer', name_key = 'franklin gevawer' WHERE name = 'Franklin G.';

-- Claudia G. → Claudia Gómez
UPDATE stays SET guest = 'Claudia Gómez' WHERE hotel_id = 'prado' AND guest = 'Claudia G.';
UPDATE sales SET concept = REPLACE(concept, '· Claudia G.', '· Claudia Gómez') WHERE hotel_id = 'prado' AND instr(concept, '· Claudia G.') > 0;
UPDATE stays SET guest_id = (SELECT g.id FROM guests g WHERE g.name_key = 'claudia gomez' ORDER BY g.id LIMIT 1) WHERE guest_id IN (SELECT id FROM guests WHERE name = 'Claudia G.') AND EXISTS (SELECT 1 FROM guests g WHERE g.name_key = 'claudia gomez');
DELETE FROM guests WHERE name = 'Claudia G.' AND EXISTS (SELECT 1 FROM guests g WHERE g.name_key = 'claudia gomez') AND NOT EXISTS (SELECT 1 FROM stays s WHERE s.guest_id = guests.id);
UPDATE guests SET name = 'Claudia Gómez', name_key = 'claudia gomez' WHERE name = 'Claudia G.';

-- Maynor S. → Maynor Sabillón
UPDATE stays SET guest = 'Maynor Sabillón' WHERE hotel_id = 'prado' AND guest = 'Maynor S.';
UPDATE sales SET concept = REPLACE(concept, '· Maynor S.', '· Maynor Sabillón') WHERE hotel_id = 'prado' AND instr(concept, '· Maynor S.') > 0;
UPDATE stays SET guest_id = (SELECT g.id FROM guests g WHERE g.name_key = 'maynor sabillon' ORDER BY g.id LIMIT 1) WHERE guest_id IN (SELECT id FROM guests WHERE name = 'Maynor S.') AND EXISTS (SELECT 1 FROM guests g WHERE g.name_key = 'maynor sabillon');
DELETE FROM guests WHERE name = 'Maynor S.' AND EXISTS (SELECT 1 FROM guests g WHERE g.name_key = 'maynor sabillon') AND NOT EXISTS (SELECT 1 FROM stays s WHERE s.guest_id = guests.id);
UPDATE guests SET name = 'Maynor Sabillón', name_key = 'maynor sabillon' WHERE name = 'Maynor S.';

-- Mario D. → Mario Domínguez
UPDATE stays SET guest = 'Mario Domínguez' WHERE hotel_id = 'prado' AND guest = 'Mario D.';
UPDATE sales SET concept = REPLACE(concept, '· Mario D.', '· Mario Domínguez') WHERE hotel_id = 'prado' AND instr(concept, '· Mario D.') > 0;
UPDATE stays SET guest_id = (SELECT g.id FROM guests g WHERE g.name_key = 'mario dominguez' ORDER BY g.id LIMIT 1) WHERE guest_id IN (SELECT id FROM guests WHERE name = 'Mario D.') AND EXISTS (SELECT 1 FROM guests g WHERE g.name_key = 'mario dominguez');
DELETE FROM guests WHERE name = 'Mario D.' AND EXISTS (SELECT 1 FROM guests g WHERE g.name_key = 'mario dominguez') AND NOT EXISTS (SELECT 1 FROM stays s WHERE s.guest_id = guests.id);
UPDATE guests SET name = 'Mario Domínguez', name_key = 'mario dominguez' WHERE name = 'Mario D.';

-- Edwin R. → Edwin Rodríguez
UPDATE stays SET guest = 'Edwin Rodríguez' WHERE hotel_id = 'prado' AND guest = 'Edwin R.';
UPDATE sales SET concept = REPLACE(concept, '· Edwin R.', '· Edwin Rodríguez') WHERE hotel_id = 'prado' AND instr(concept, '· Edwin R.') > 0;
UPDATE stays SET guest_id = (SELECT g.id FROM guests g WHERE g.name_key = 'edwin rodriguez' ORDER BY g.id LIMIT 1) WHERE guest_id IN (SELECT id FROM guests WHERE name = 'Edwin R.') AND EXISTS (SELECT 1 FROM guests g WHERE g.name_key = 'edwin rodriguez');
DELETE FROM guests WHERE name = 'Edwin R.' AND EXISTS (SELECT 1 FROM guests g WHERE g.name_key = 'edwin rodriguez') AND NOT EXISTS (SELECT 1 FROM stays s WHERE s.guest_id = guests.id);
UPDATE guests SET name = 'Edwin Rodríguez', name_key = 'edwin rodriguez' WHERE name = 'Edwin R.';

-- Astrid Á. → Astrid Álvarez
UPDATE stays SET guest = 'Astrid Álvarez' WHERE hotel_id = 'prado' AND guest = 'Astrid Á.';
UPDATE sales SET concept = REPLACE(concept, '· Astrid Á.', '· Astrid Álvarez') WHERE hotel_id = 'prado' AND instr(concept, '· Astrid Á.') > 0;
UPDATE stays SET guest_id = (SELECT g.id FROM guests g WHERE g.name_key = 'astrid alvarez' ORDER BY g.id LIMIT 1) WHERE guest_id IN (SELECT id FROM guests WHERE name = 'Astrid Á.') AND EXISTS (SELECT 1 FROM guests g WHERE g.name_key = 'astrid alvarez');
DELETE FROM guests WHERE name = 'Astrid Á.' AND EXISTS (SELECT 1 FROM guests g WHERE g.name_key = 'astrid alvarez') AND NOT EXISTS (SELECT 1 FROM stays s WHERE s.guest_id = guests.id);
UPDATE guests SET name = 'Astrid Álvarez', name_key = 'astrid alvarez' WHERE name = 'Astrid Á.';

-- Orlin R. → Orlin Regalado
UPDATE stays SET guest = 'Orlin Regalado' WHERE hotel_id = 'prado' AND guest = 'Orlin R.';
UPDATE sales SET concept = REPLACE(concept, '· Orlin R.', '· Orlin Regalado') WHERE hotel_id = 'prado' AND instr(concept, '· Orlin R.') > 0;
UPDATE stays SET guest_id = (SELECT g.id FROM guests g WHERE g.name_key = 'orlin regalado' ORDER BY g.id LIMIT 1) WHERE guest_id IN (SELECT id FROM guests WHERE name = 'Orlin R.') AND EXISTS (SELECT 1 FROM guests g WHERE g.name_key = 'orlin regalado');
DELETE FROM guests WHERE name = 'Orlin R.' AND EXISTS (SELECT 1 FROM guests g WHERE g.name_key = 'orlin regalado') AND NOT EXISTS (SELECT 1 FROM stays s WHERE s.guest_id = guests.id);
UPDATE guests SET name = 'Orlin Regalado', name_key = 'orlin regalado' WHERE name = 'Orlin R.';

-- Edgar A. → Edgar Aguilar
UPDATE stays SET guest = 'Edgar Aguilar' WHERE hotel_id = 'prado' AND guest = 'Edgar A.';
UPDATE sales SET concept = REPLACE(concept, '· Edgar A.', '· Edgar Aguilar') WHERE hotel_id = 'prado' AND instr(concept, '· Edgar A.') > 0;
UPDATE stays SET guest_id = (SELECT g.id FROM guests g WHERE g.name_key = 'edgar aguilar' ORDER BY g.id LIMIT 1) WHERE guest_id IN (SELECT id FROM guests WHERE name = 'Edgar A.') AND EXISTS (SELECT 1 FROM guests g WHERE g.name_key = 'edgar aguilar');
DELETE FROM guests WHERE name = 'Edgar A.' AND EXISTS (SELECT 1 FROM guests g WHERE g.name_key = 'edgar aguilar') AND NOT EXISTS (SELECT 1 FROM stays s WHERE s.guest_id = guests.id);
UPDATE guests SET name = 'Edgar Aguilar', name_key = 'edgar aguilar' WHERE name = 'Edgar A.';

-- José N. → José Núñez
UPDATE stays SET guest = 'José Núñez' WHERE hotel_id = 'prado' AND guest = 'José N.';
UPDATE sales SET concept = REPLACE(concept, '· José N.', '· José Núñez') WHERE hotel_id = 'prado' AND instr(concept, '· José N.') > 0;
UPDATE stays SET guest_id = (SELECT g.id FROM guests g WHERE g.name_key = 'jose nunez' ORDER BY g.id LIMIT 1) WHERE guest_id IN (SELECT id FROM guests WHERE name = 'José N.') AND EXISTS (SELECT 1 FROM guests g WHERE g.name_key = 'jose nunez');
DELETE FROM guests WHERE name = 'José N.' AND EXISTS (SELECT 1 FROM guests g WHERE g.name_key = 'jose nunez') AND NOT EXISTS (SELECT 1 FROM stays s WHERE s.guest_id = guests.id);
UPDATE guests SET name = 'José Núñez', name_key = 'jose nunez' WHERE name = 'José N.';

-- André D. → André Duarte
UPDATE stays SET guest = 'André Duarte' WHERE hotel_id = 'prado' AND guest = 'André D.';
UPDATE sales SET concept = REPLACE(concept, '· André D.', '· André Duarte') WHERE hotel_id = 'prado' AND instr(concept, '· André D.') > 0;
UPDATE stays SET guest_id = (SELECT g.id FROM guests g WHERE g.name_key = 'andre duarte' ORDER BY g.id LIMIT 1) WHERE guest_id IN (SELECT id FROM guests WHERE name = 'André D.') AND EXISTS (SELECT 1 FROM guests g WHERE g.name_key = 'andre duarte');
DELETE FROM guests WHERE name = 'André D.' AND EXISTS (SELECT 1 FROM guests g WHERE g.name_key = 'andre duarte') AND NOT EXISTS (SELECT 1 FROM stays s WHERE s.guest_id = guests.id);
UPDATE guests SET name = 'André Duarte', name_key = 'andre duarte' WHERE name = 'André D.';

-- Aníbal S. → Aníbal Sánchez
UPDATE stays SET guest = 'Aníbal Sánchez' WHERE hotel_id = 'prado' AND guest = 'Aníbal S.';
UPDATE sales SET concept = REPLACE(concept, '· Aníbal S.', '· Aníbal Sánchez') WHERE hotel_id = 'prado' AND instr(concept, '· Aníbal S.') > 0;
UPDATE stays SET guest_id = (SELECT g.id FROM guests g WHERE g.name_key = 'anibal sanchez' ORDER BY g.id LIMIT 1) WHERE guest_id IN (SELECT id FROM guests WHERE name = 'Aníbal S.') AND EXISTS (SELECT 1 FROM guests g WHERE g.name_key = 'anibal sanchez');
DELETE FROM guests WHERE name = 'Aníbal S.' AND EXISTS (SELECT 1 FROM guests g WHERE g.name_key = 'anibal sanchez') AND NOT EXISTS (SELECT 1 FROM stays s WHERE s.guest_id = guests.id);
UPDATE guests SET name = 'Aníbal Sánchez', name_key = 'anibal sanchez' WHERE name = 'Aníbal S.';

-- Marlon M. → Marlon Meza
UPDATE stays SET guest = 'Marlon Meza' WHERE hotel_id = 'prado' AND guest = 'Marlon M.';
UPDATE sales SET concept = REPLACE(concept, '· Marlon M.', '· Marlon Meza') WHERE hotel_id = 'prado' AND instr(concept, '· Marlon M.') > 0;
UPDATE stays SET guest_id = (SELECT g.id FROM guests g WHERE g.name_key = 'marlon meza' ORDER BY g.id LIMIT 1) WHERE guest_id IN (SELECT id FROM guests WHERE name = 'Marlon M.') AND EXISTS (SELECT 1 FROM guests g WHERE g.name_key = 'marlon meza');
DELETE FROM guests WHERE name = 'Marlon M.' AND EXISTS (SELECT 1 FROM guests g WHERE g.name_key = 'marlon meza') AND NOT EXISTS (SELECT 1 FROM stays s WHERE s.guest_id = guests.id);
UPDATE guests SET name = 'Marlon Meza', name_key = 'marlon meza' WHERE name = 'Marlon M.';

-- Z. → Zabaleta
UPDATE stays SET guest = 'Zabaleta' WHERE hotel_id = 'prado' AND guest = 'Z.';
UPDATE sales SET concept = REPLACE(concept, '· Z.', '· Zabaleta') WHERE hotel_id = 'prado' AND instr(concept, '· Z.') > 0;
UPDATE stays SET guest_id = (SELECT g.id FROM guests g WHERE g.name_key = 'zabaleta' ORDER BY g.id LIMIT 1) WHERE guest_id IN (SELECT id FROM guests WHERE name = 'Z.') AND EXISTS (SELECT 1 FROM guests g WHERE g.name_key = 'zabaleta');
DELETE FROM guests WHERE name = 'Z.' AND EXISTS (SELECT 1 FROM guests g WHERE g.name_key = 'zabaleta') AND NOT EXISTS (SELECT 1 FROM stays s WHERE s.guest_id = guests.id);
UPDATE guests SET name = 'Zabaleta', name_key = 'zabaleta' WHERE name = 'Z.';

-- Reina C. → Reina Co.
UPDATE stays SET guest = 'Reina Co.' WHERE hotel_id = 'prado' AND guest = 'Reina C.';
UPDATE sales SET concept = REPLACE(concept, '· Reina C.', '· Reina Co.') WHERE hotel_id = 'prado' AND instr(concept, '· Reina C.') > 0;
UPDATE stays SET guest_id = (SELECT g.id FROM guests g WHERE g.name_key = 'reina co' ORDER BY g.id LIMIT 1) WHERE guest_id IN (SELECT id FROM guests WHERE name = 'Reina C.') AND EXISTS (SELECT 1 FROM guests g WHERE g.name_key = 'reina co');
DELETE FROM guests WHERE name = 'Reina C.' AND EXISTS (SELECT 1 FROM guests g WHERE g.name_key = 'reina co') AND NOT EXISTS (SELECT 1 FROM stays s WHERE s.guest_id = guests.id);
UPDATE guests SET name = 'Reina Co.', name_key = 'reina co' WHERE name = 'Reina C.';

-- Rubén R. → Rubén Reyes
UPDATE stays SET guest = 'Rubén Reyes' WHERE hotel_id = 'prado' AND guest = 'Rubén R.';
UPDATE sales SET concept = REPLACE(concept, '· Rubén R.', '· Rubén Reyes') WHERE hotel_id = 'prado' AND instr(concept, '· Rubén R.') > 0;
UPDATE stays SET guest_id = (SELECT g.id FROM guests g WHERE g.name_key = 'ruben reyes' ORDER BY g.id LIMIT 1) WHERE guest_id IN (SELECT id FROM guests WHERE name = 'Rubén R.') AND EXISTS (SELECT 1 FROM guests g WHERE g.name_key = 'ruben reyes');
DELETE FROM guests WHERE name = 'Rubén R.' AND EXISTS (SELECT 1 FROM guests g WHERE g.name_key = 'ruben reyes') AND NOT EXISTS (SELECT 1 FROM stays s WHERE s.guest_id = guests.id);
UPDATE guests SET name = 'Rubén Reyes', name_key = 'ruben reyes' WHERE name = 'Rubén R.';

-- Antonio F. → Antonio Funes
UPDATE stays SET guest = 'Antonio Funes' WHERE hotel_id = 'prado' AND guest = 'Antonio F.';
UPDATE sales SET concept = REPLACE(concept, '· Antonio F.', '· Antonio Funes') WHERE hotel_id = 'prado' AND instr(concept, '· Antonio F.') > 0;
UPDATE stays SET guest_id = (SELECT g.id FROM guests g WHERE g.name_key = 'antonio funes' ORDER BY g.id LIMIT 1) WHERE guest_id IN (SELECT id FROM guests WHERE name = 'Antonio F.') AND EXISTS (SELECT 1 FROM guests g WHERE g.name_key = 'antonio funes');
DELETE FROM guests WHERE name = 'Antonio F.' AND EXISTS (SELECT 1 FROM guests g WHERE g.name_key = 'antonio funes') AND NOT EXISTS (SELECT 1 FROM stays s WHERE s.guest_id = guests.id);
UPDATE guests SET name = 'Antonio Funes', name_key = 'antonio funes' WHERE name = 'Antonio F.';

-- Alejandro C. → Alejandro Carrasco
UPDATE stays SET guest = 'Alejandro Carrasco' WHERE hotel_id = 'prado' AND guest = 'Alejandro C.';
UPDATE sales SET concept = REPLACE(concept, '· Alejandro C.', '· Alejandro Carrasco') WHERE hotel_id = 'prado' AND instr(concept, '· Alejandro C.') > 0;
UPDATE stays SET guest_id = (SELECT g.id FROM guests g WHERE g.name_key = 'alejandro carrasco' ORDER BY g.id LIMIT 1) WHERE guest_id IN (SELECT id FROM guests WHERE name = 'Alejandro C.') AND EXISTS (SELECT 1 FROM guests g WHERE g.name_key = 'alejandro carrasco');
DELETE FROM guests WHERE name = 'Alejandro C.' AND EXISTS (SELECT 1 FROM guests g WHERE g.name_key = 'alejandro carrasco') AND NOT EXISTS (SELECT 1 FROM stays s WHERE s.guest_id = guests.id);
UPDATE guests SET name = 'Alejandro Carrasco', name_key = 'alejandro carrasco' WHERE name = 'Alejandro C.';

-- Alcide P. → Alcide Pineda
UPDATE stays SET guest = 'Alcide Pineda' WHERE hotel_id = 'prado' AND guest = 'Alcide P.';
UPDATE sales SET concept = REPLACE(concept, '· Alcide P.', '· Alcide Pineda') WHERE hotel_id = 'prado' AND instr(concept, '· Alcide P.') > 0;
UPDATE stays SET guest_id = (SELECT g.id FROM guests g WHERE g.name_key = 'alcide pineda' ORDER BY g.id LIMIT 1) WHERE guest_id IN (SELECT id FROM guests WHERE name = 'Alcide P.') AND EXISTS (SELECT 1 FROM guests g WHERE g.name_key = 'alcide pineda');
DELETE FROM guests WHERE name = 'Alcide P.' AND EXISTS (SELECT 1 FROM guests g WHERE g.name_key = 'alcide pineda') AND NOT EXISTS (SELECT 1 FROM stays s WHERE s.guest_id = guests.id);
UPDATE guests SET name = 'Alcide Pineda', name_key = 'alcide pineda' WHERE name = 'Alcide P.';

-- Juan F. → Juan Figueroa
UPDATE stays SET guest = 'Juan Figueroa' WHERE hotel_id = 'prado' AND guest = 'Juan F.';
UPDATE sales SET concept = REPLACE(concept, '· Juan F.', '· Juan Figueroa') WHERE hotel_id = 'prado' AND instr(concept, '· Juan F.') > 0;
UPDATE stays SET guest_id = (SELECT g.id FROM guests g WHERE g.name_key = 'juan figueroa' ORDER BY g.id LIMIT 1) WHERE guest_id IN (SELECT id FROM guests WHERE name = 'Juan F.') AND EXISTS (SELECT 1 FROM guests g WHERE g.name_key = 'juan figueroa');
DELETE FROM guests WHERE name = 'Juan F.' AND EXISTS (SELECT 1 FROM guests g WHERE g.name_key = 'juan figueroa') AND NOT EXISTS (SELECT 1 FROM stays s WHERE s.guest_id = guests.id);
UPDATE guests SET name = 'Juan Figueroa', name_key = 'juan figueroa' WHERE name = 'Juan F.';

-- Sergio V. → Sergio Velásquez
UPDATE stays SET guest = 'Sergio Velásquez' WHERE hotel_id = 'prado' AND guest = 'Sergio V.';
UPDATE sales SET concept = REPLACE(concept, '· Sergio V.', '· Sergio Velásquez') WHERE hotel_id = 'prado' AND instr(concept, '· Sergio V.') > 0;
UPDATE stays SET guest_id = (SELECT g.id FROM guests g WHERE g.name_key = 'sergio velasquez' ORDER BY g.id LIMIT 1) WHERE guest_id IN (SELECT id FROM guests WHERE name = 'Sergio V.') AND EXISTS (SELECT 1 FROM guests g WHERE g.name_key = 'sergio velasquez');
DELETE FROM guests WHERE name = 'Sergio V.' AND EXISTS (SELECT 1 FROM guests g WHERE g.name_key = 'sergio velasquez') AND NOT EXISTS (SELECT 1 FROM stays s WHERE s.guest_id = guests.id);
UPDATE guests SET name = 'Sergio Velásquez', name_key = 'sergio velasquez' WHERE name = 'Sergio V.';

-- Estefany L. → Estefany López
UPDATE stays SET guest = 'Estefany López' WHERE hotel_id = 'prado' AND guest = 'Estefany L.';
UPDATE sales SET concept = REPLACE(concept, '· Estefany L.', '· Estefany López') WHERE hotel_id = 'prado' AND instr(concept, '· Estefany L.') > 0;
UPDATE stays SET guest_id = (SELECT g.id FROM guests g WHERE g.name_key = 'estefany lopez' ORDER BY g.id LIMIT 1) WHERE guest_id IN (SELECT id FROM guests WHERE name = 'Estefany L.') AND EXISTS (SELECT 1 FROM guests g WHERE g.name_key = 'estefany lopez');
DELETE FROM guests WHERE name = 'Estefany L.' AND EXISTS (SELECT 1 FROM guests g WHERE g.name_key = 'estefany lopez') AND NOT EXISTS (SELECT 1 FROM stays s WHERE s.guest_id = guests.id);
UPDATE guests SET name = 'Estefany López', name_key = 'estefany lopez' WHERE name = 'Estefany L.';

-- Nelson L. → Nelson López
UPDATE stays SET guest = 'Nelson López' WHERE hotel_id = 'prado' AND guest = 'Nelson L.';
UPDATE sales SET concept = REPLACE(concept, '· Nelson L.', '· Nelson López') WHERE hotel_id = 'prado' AND instr(concept, '· Nelson L.') > 0;
UPDATE stays SET guest_id = (SELECT g.id FROM guests g WHERE g.name_key = 'nelson lopez' ORDER BY g.id LIMIT 1) WHERE guest_id IN (SELECT id FROM guests WHERE name = 'Nelson L.') AND EXISTS (SELECT 1 FROM guests g WHERE g.name_key = 'nelson lopez');
DELETE FROM guests WHERE name = 'Nelson L.' AND EXISTS (SELECT 1 FROM guests g WHERE g.name_key = 'nelson lopez') AND NOT EXISTS (SELECT 1 FROM stays s WHERE s.guest_id = guests.id);
UPDATE guests SET name = 'Nelson López', name_key = 'nelson lopez' WHERE name = 'Nelson L.';

-- José S. → José Sales
UPDATE stays SET guest = 'José Sales' WHERE hotel_id = 'prado' AND guest = 'José S.';
UPDATE sales SET concept = REPLACE(concept, '· José S.', '· José Sales') WHERE hotel_id = 'prado' AND instr(concept, '· José S.') > 0;
UPDATE stays SET guest_id = (SELECT g.id FROM guests g WHERE g.name_key = 'jose sales' ORDER BY g.id LIMIT 1) WHERE guest_id IN (SELECT id FROM guests WHERE name = 'José S.') AND EXISTS (SELECT 1 FROM guests g WHERE g.name_key = 'jose sales');
DELETE FROM guests WHERE name = 'José S.' AND EXISTS (SELECT 1 FROM guests g WHERE g.name_key = 'jose sales') AND NOT EXISTS (SELECT 1 FROM stays s WHERE s.guest_id = guests.id);
UPDATE guests SET name = 'José Sales', name_key = 'jose sales' WHERE name = 'José S.';

-- Juan C. → Juan Canales
UPDATE stays SET guest = 'Juan Canales' WHERE hotel_id = 'prado' AND guest = 'Juan C.';
UPDATE sales SET concept = REPLACE(concept, '· Juan C.', '· Juan Canales') WHERE hotel_id = 'prado' AND instr(concept, '· Juan C.') > 0;
UPDATE stays SET guest_id = (SELECT g.id FROM guests g WHERE g.name_key = 'juan canales' ORDER BY g.id LIMIT 1) WHERE guest_id IN (SELECT id FROM guests WHERE name = 'Juan C.') AND EXISTS (SELECT 1 FROM guests g WHERE g.name_key = 'juan canales');
DELETE FROM guests WHERE name = 'Juan C.' AND EXISTS (SELECT 1 FROM guests g WHERE g.name_key = 'juan canales') AND NOT EXISTS (SELECT 1 FROM stays s WHERE s.guest_id = guests.id);
UPDATE guests SET name = 'Juan Canales', name_key = 'juan canales' WHERE name = 'Juan C.';

-- Fabiola O. → Fabiola Orellana
UPDATE stays SET guest = 'Fabiola Orellana' WHERE hotel_id = 'prado' AND guest = 'Fabiola O.';
UPDATE sales SET concept = REPLACE(concept, '· Fabiola O.', '· Fabiola Orellana') WHERE hotel_id = 'prado' AND instr(concept, '· Fabiola O.') > 0;
UPDATE stays SET guest_id = (SELECT g.id FROM guests g WHERE g.name_key = 'fabiola orellana' ORDER BY g.id LIMIT 1) WHERE guest_id IN (SELECT id FROM guests WHERE name = 'Fabiola O.') AND EXISTS (SELECT 1 FROM guests g WHERE g.name_key = 'fabiola orellana');
DELETE FROM guests WHERE name = 'Fabiola O.' AND EXISTS (SELECT 1 FROM guests g WHERE g.name_key = 'fabiola orellana') AND NOT EXISTS (SELECT 1 FROM stays s WHERE s.guest_id = guests.id);
UPDATE guests SET name = 'Fabiola Orellana', name_key = 'fabiola orellana' WHERE name = 'Fabiola O.';

-- Nolberto C. → Nolberto Castro
UPDATE stays SET guest = 'Nolberto Castro' WHERE hotel_id = 'prado' AND guest = 'Nolberto C.';
UPDATE sales SET concept = REPLACE(concept, '· Nolberto C.', '· Nolberto Castro') WHERE hotel_id = 'prado' AND instr(concept, '· Nolberto C.') > 0;
UPDATE stays SET guest_id = (SELECT g.id FROM guests g WHERE g.name_key = 'nolberto castro' ORDER BY g.id LIMIT 1) WHERE guest_id IN (SELECT id FROM guests WHERE name = 'Nolberto C.') AND EXISTS (SELECT 1 FROM guests g WHERE g.name_key = 'nolberto castro');
DELETE FROM guests WHERE name = 'Nolberto C.' AND EXISTS (SELECT 1 FROM guests g WHERE g.name_key = 'nolberto castro') AND NOT EXISTS (SELECT 1 FROM stays s WHERE s.guest_id = guests.id);
UPDATE guests SET name = 'Nolberto Castro', name_key = 'nolberto castro' WHERE name = 'Nolberto C.';

-- Henry A. → Henry Adonay
UPDATE stays SET guest = 'Henry Adonay' WHERE hotel_id = 'prado' AND guest = 'Henry A.';
UPDATE sales SET concept = REPLACE(concept, '· Henry A.', '· Henry Adonay') WHERE hotel_id = 'prado' AND instr(concept, '· Henry A.') > 0;
UPDATE stays SET guest_id = (SELECT g.id FROM guests g WHERE g.name_key = 'henry adonay' ORDER BY g.id LIMIT 1) WHERE guest_id IN (SELECT id FROM guests WHERE name = 'Henry A.') AND EXISTS (SELECT 1 FROM guests g WHERE g.name_key = 'henry adonay');
DELETE FROM guests WHERE name = 'Henry A.' AND EXISTS (SELECT 1 FROM guests g WHERE g.name_key = 'henry adonay') AND NOT EXISTS (SELECT 1 FROM stays s WHERE s.guest_id = guests.id);
UPDATE guests SET name = 'Henry Adonay', name_key = 'henry adonay' WHERE name = 'Henry A.';

-- Greydi C. → Greydi Castellano
UPDATE stays SET guest = 'Greydi Castellano' WHERE hotel_id = 'prado' AND guest = 'Greydi C.';
UPDATE sales SET concept = REPLACE(concept, '· Greydi C.', '· Greydi Castellano') WHERE hotel_id = 'prado' AND instr(concept, '· Greydi C.') > 0;
UPDATE stays SET guest_id = (SELECT g.id FROM guests g WHERE g.name_key = 'greydi castellano' ORDER BY g.id LIMIT 1) WHERE guest_id IN (SELECT id FROM guests WHERE name = 'Greydi C.') AND EXISTS (SELECT 1 FROM guests g WHERE g.name_key = 'greydi castellano');
DELETE FROM guests WHERE name = 'Greydi C.' AND EXISTS (SELECT 1 FROM guests g WHERE g.name_key = 'greydi castellano') AND NOT EXISTS (SELECT 1 FROM stays s WHERE s.guest_id = guests.id);
UPDATE guests SET name = 'Greydi Castellano', name_key = 'greydi castellano' WHERE name = 'Greydi C.';

-- Gerson D. → Gerson Dubón
UPDATE stays SET guest = 'Gerson Dubón' WHERE hotel_id = 'prado' AND guest = 'Gerson D.';
UPDATE sales SET concept = REPLACE(concept, '· Gerson D.', '· Gerson Dubón') WHERE hotel_id = 'prado' AND instr(concept, '· Gerson D.') > 0;
UPDATE stays SET guest_id = (SELECT g.id FROM guests g WHERE g.name_key = 'gerson dubon' ORDER BY g.id LIMIT 1) WHERE guest_id IN (SELECT id FROM guests WHERE name = 'Gerson D.') AND EXISTS (SELECT 1 FROM guests g WHERE g.name_key = 'gerson dubon');
DELETE FROM guests WHERE name = 'Gerson D.' AND EXISTS (SELECT 1 FROM guests g WHERE g.name_key = 'gerson dubon') AND NOT EXISTS (SELECT 1 FROM stays s WHERE s.guest_id = guests.id);
UPDATE guests SET name = 'Gerson Dubón', name_key = 'gerson dubon' WHERE name = 'Gerson D.';

-- Cinia B. → Cinia Benítez
UPDATE stays SET guest = 'Cinia Benítez' WHERE hotel_id = 'prado' AND guest = 'Cinia B.';
UPDATE sales SET concept = REPLACE(concept, '· Cinia B.', '· Cinia Benítez') WHERE hotel_id = 'prado' AND instr(concept, '· Cinia B.') > 0;
UPDATE stays SET guest_id = (SELECT g.id FROM guests g WHERE g.name_key = 'cinia benitez' ORDER BY g.id LIMIT 1) WHERE guest_id IN (SELECT id FROM guests WHERE name = 'Cinia B.') AND EXISTS (SELECT 1 FROM guests g WHERE g.name_key = 'cinia benitez');
DELETE FROM guests WHERE name = 'Cinia B.' AND EXISTS (SELECT 1 FROM guests g WHERE g.name_key = 'cinia benitez') AND NOT EXISTS (SELECT 1 FROM stays s WHERE s.guest_id = guests.id);
UPDATE guests SET name = 'Cinia Benítez', name_key = 'cinia benitez' WHERE name = 'Cinia B.';

-- Erick S. → Erick Sánchez
UPDATE stays SET guest = 'Erick Sánchez' WHERE hotel_id = 'prado' AND guest = 'Erick S.';
UPDATE sales SET concept = REPLACE(concept, '· Erick S.', '· Erick Sánchez') WHERE hotel_id = 'prado' AND instr(concept, '· Erick S.') > 0;
UPDATE stays SET guest_id = (SELECT g.id FROM guests g WHERE g.name_key = 'erick sanchez' ORDER BY g.id LIMIT 1) WHERE guest_id IN (SELECT id FROM guests WHERE name = 'Erick S.') AND EXISTS (SELECT 1 FROM guests g WHERE g.name_key = 'erick sanchez');
DELETE FROM guests WHERE name = 'Erick S.' AND EXISTS (SELECT 1 FROM guests g WHERE g.name_key = 'erick sanchez') AND NOT EXISTS (SELECT 1 FROM stays s WHERE s.guest_id = guests.id);
UPDATE guests SET name = 'Erick Sánchez', name_key = 'erick sanchez' WHERE name = 'Erick S.';

-- Drebyn A. → Drebyn Aguilar
UPDATE stays SET guest = 'Drebyn Aguilar' WHERE hotel_id = 'prado' AND guest = 'Drebyn A.';
UPDATE sales SET concept = REPLACE(concept, '· Drebyn A.', '· Drebyn Aguilar') WHERE hotel_id = 'prado' AND instr(concept, '· Drebyn A.') > 0;
UPDATE stays SET guest_id = (SELECT g.id FROM guests g WHERE g.name_key = 'drebyn aguilar' ORDER BY g.id LIMIT 1) WHERE guest_id IN (SELECT id FROM guests WHERE name = 'Drebyn A.') AND EXISTS (SELECT 1 FROM guests g WHERE g.name_key = 'drebyn aguilar');
DELETE FROM guests WHERE name = 'Drebyn A.' AND EXISTS (SELECT 1 FROM guests g WHERE g.name_key = 'drebyn aguilar') AND NOT EXISTS (SELECT 1 FROM stays s WHERE s.guest_id = guests.id);
UPDATE guests SET name = 'Drebyn Aguilar', name_key = 'drebyn aguilar' WHERE name = 'Drebyn A.';
