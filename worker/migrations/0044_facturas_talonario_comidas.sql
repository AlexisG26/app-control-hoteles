-- Facturas de Comidas Especializadas: datos fiscales, número que sigue en el talonario y nombres como en sus facturas.
ALTER TABLE hotels ADD COLUMN invoice_next INTEGER;
UPDATE hotels SET invoice_next = 2751 WHERE id = 'prado';
UPDATE hotels SET billing_clients = '[{"name":"Embotelladora de Sula","legal_name":"Embotelladora de Sula, S.A.","aliases":["Emsula","Pepsi","Embotelladora de Sula","Embotelladora Sula"],"rtn":null},{"name":"Comidas Especializadas","legal_name":"Comidas Especializadas, S. de R.L.","aliases":["Grupo Comidas","Comidas Especializadas","Comidas","Grupo Comida","Comida"],"rtn":"05019002058599"}]'
 WHERE id = 'prado';

-- Nombres como aparecen en las facturas de Comidas Especializadas (002737 a 002745). Orlin es Regalado y José es Salas.
UPDATE sales SET concept = replace(concept, '· Orlin Rodríguez ·', '· Orlin Regalado ·') WHERE hotel_id = 'prado' AND stay_id IN (SELECT id FROM stays WHERE hotel_id = 'prado' AND guest = 'Orlin Rodríguez');
UPDATE stays SET guest = 'Orlin Regalado' WHERE hotel_id = 'prado' AND guest = 'Orlin Rodríguez';
UPDATE sales SET concept = replace(concept, '· José Sales ·', '· José Salas ·') WHERE hotel_id = 'prado' AND stay_id IN (SELECT id FROM stays WHERE hotel_id = 'prado' AND guest = 'José Sales');
UPDATE stays SET guest = 'José Salas' WHERE hotel_id = 'prado' AND guest = 'José Sales';
UPDATE sales SET concept = replace(concept, '· Fabiola Guevara ·', '· Fabiola Orellana ·') WHERE hotel_id = 'prado' AND stay_id IN (SELECT id FROM stays WHERE hotel_id = 'prado' AND guest = 'Fabiola Guevara');
UPDATE stays SET guest = 'Fabiola Orellana' WHERE hotel_id = 'prado' AND guest = 'Fabiola Guevara';
UPDATE sales SET concept = replace(concept, '· Greiby Vásquez ·', '· Graidy Castellanos ·') WHERE hotel_id = 'prado' AND stay_id IN (SELECT id FROM stays WHERE hotel_id = 'prado' AND guest = 'Greiby Vásquez');
UPDATE stays SET guest = 'Graidy Castellanos' WHERE hotel_id = 'prado' AND guest = 'Greiby Vásquez';
UPDATE sales SET concept = replace(concept, '· Bessy ·', '· Bessy Hernández ·') WHERE hotel_id = 'prado' AND stay_id IN (SELECT id FROM stays WHERE hotel_id = 'prado' AND guest = 'Bessy');
UPDATE stays SET guest = 'Bessy Hernández' WHERE hotel_id = 'prado' AND guest = 'Bessy';
UPDATE sales SET concept = replace(concept, '· Hammer, Kenner y Yonathan ·', '· Hammer Pérez, Kenner López y Yonathan Martínez ·') WHERE hotel_id = 'prado' AND stay_id IN (SELECT id FROM stays WHERE hotel_id = 'prado' AND guest = 'Hammer, Kenner y Yonathan');
UPDATE stays SET guest = 'Hammer Pérez, Kenner López y Yonathan Martínez' WHERE hotel_id = 'prado' AND guest = 'Hammer, Kenner y Yonathan';
UPDATE sales SET concept = replace(concept, '· Yoni, Joe y Mario ·', '· Yoni Pineda, Joe Laínez y Mario Pineda ·') WHERE hotel_id = 'prado' AND stay_id IN (SELECT id FROM stays WHERE hotel_id = 'prado' AND guest = 'Yoni, Joe y Mario');
UPDATE stays SET guest = 'Yoni Pineda, Joe Laínez y Mario Pineda' WHERE hotel_id = 'prado' AND guest = 'Yoni, Joe y Mario';
UPDATE sales SET concept = replace(concept, '· William y Caleb Rodríguez ·', '· Williams Arqueta y Edwin Rodríguez ·') WHERE hotel_id = 'prado' AND stay_id IN (SELECT id FROM stays WHERE hotel_id = 'prado' AND guest = 'William y Caleb Rodríguez');
UPDATE stays SET guest = 'Williams Arqueta y Edwin Rodríguez' WHERE hotel_id = 'prado' AND guest = 'William y Caleb Rodríguez';
UPDATE sales SET concept = replace(concept, '· José y Yonathan ·', '· José Ayala y Yonathan Iraheta ·') WHERE hotel_id = 'prado' AND stay_id IN (SELECT id FROM stays WHERE hotel_id = 'prado' AND guest = 'José y Yonathan');
UPDATE stays SET guest = 'José Ayala y Yonathan Iraheta' WHERE hotel_id = 'prado' AND guest = 'José y Yonathan';
UPDATE sales SET concept = replace(concept, '· Saida, Gissela, Elisa y Mirian ·', '· Saida Reyes, Gissela Ortiz, Elisa Aguilar y Mirian Solís ·') WHERE hotel_id = 'prado' AND stay_id IN (SELECT id FROM stays WHERE hotel_id = 'prado' AND guest = 'Saida, Gissela, Elisa y Mirian');
UPDATE stays SET guest = 'Saida Reyes, Gissela Ortiz, Elisa Aguilar y Mirian Solís' WHERE hotel_id = 'prado' AND guest = 'Saida, Gissela, Elisa y Mirian';
UPDATE sales SET concept = replace(concept, '· César, Isaís y Brayan ·', '· César Arqueta, Isaías Andino y Bryan Castro ·') WHERE hotel_id = 'prado' AND stay_id IN (SELECT id FROM stays WHERE hotel_id = 'prado' AND guest = 'César, Isaís y Brayan');
UPDATE stays SET guest = 'César Arqueta, Isaías Andino y Bryan Castro' WHERE hotel_id = 'prado' AND guest = 'César, Isaís y Brayan';
