
-- Проверяем услугу 1
--было
SELECT service_id, name, base_price
FROM services
WHERE service_id = 1;

UPDATE services SET base_price = 1000 WHERE service_id = 1;
UPDATE services SET base_price = 1100 WHERE service_id = 1;
UPDATE services SET base_price = 1100 WHERE service_id = 1;

-- В прайсе последняя
SELECT service_id, name, base_price
FROM services
WHERE service_id = 1;

-- В истории оба
SELECT history_id, service_id, old_price, new_price, changed_at
FROM service_price_history
WHERE service_id = 1
ORDER BY history_id;
