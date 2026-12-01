-- Grupo Comidas y Comidas Especializadas son la misma empresa (nombre legal y RTN por confirmar).
UPDATE hotels SET billing_clients = json_insert(billing_clients, '$[#]', json('{"name":"Comidas Especializadas","aliases":["Grupo Comidas","Comidas Especializadas","Comidas","Grupo Comida","Comida"],"rtn":null}'))
 WHERE id = 'prado' AND billing_clients IS NOT NULL AND billing_clients NOT LIKE '%Comidas Especializadas%';
