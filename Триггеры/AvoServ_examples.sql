UPDATE clients
SET discount = discount + 1
WHERE client_id = 1;

SELECT * FROM salary_accruals
WHERE type = 'bonus';
--Если каком-либо клиенту делают скидку, то всем сотрудникам уменьшают бонус

UPDATE warehouse
SET quantity = 9.5
WHERE resource_id = 2;

SELECT * FROM warehouse;
--Если каком-либо клиенту делают скидку, то всем сотрудникам уменьшают бонус

INSERT INTO payments
VALUES (527, 3, 1500, 'cash', '2026-12-31 23:59:00');
SELECT * FROM salary_accruals;
-- Надбавка процавку 100 рублей за прием оплаты наличными
