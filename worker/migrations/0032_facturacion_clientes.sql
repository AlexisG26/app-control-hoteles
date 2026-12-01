-- Datos de facturación de las empresas de crédito. Los alias son los nombres con que aparecen en los reportes
-- (Pepsi y Emsula son la misma empresa: Embotelladora de Sula). El RTN y el nombre comercial se agregan después.
ALTER TABLE hotels ADD COLUMN billing_clients TEXT;
UPDATE hotels SET billing_clients = '[{"name":"Embotelladora de Sula","aliases":["Emsula","Pepsi","Embotelladora de Sula","Embotelladora Sula"],"rtn":null}]'
 WHERE id = 'prado';
ALTER TABLE invoices ADD COLUMN guest TEXT;
ALTER TABLE invoices ADD COLUMN po TEXT;
ALTER TABLE invoices ADD COLUMN client_rtn TEXT;
