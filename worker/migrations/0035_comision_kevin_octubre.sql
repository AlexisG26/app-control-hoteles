-- Corrección: la deuda de octubre 2026 de Kevin Serrano es L 3,000 (no L 4,000).
UPDATE commission_ledger SET amount = 3000, note = 'Comisiones de octubre 2026 (antes de la app)'
 WHERE kind = 'deuda' AND month = '2026-10' AND hotel_id = 'prokinto' AND amount = 4000 AND voided_at IS NULL
   AND user_id IN (SELECT id FROM users WHERE lower(name) LIKE 'kevin%');
