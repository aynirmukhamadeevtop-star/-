ANALYZE;

-- 1. Запрос который показывает какие автомобили сейчас находятся в сервисе, их владельцы и контакты
EXPLAIN ANALYZE
SELECT 
    o.order_id,
    o.created_at,   
    c.name AS client_name,
    c.phone,
    v.brand,
    v.plate_number
FROM orders AS o
JOIN clients AS c ON o.client_id = c.client_id
JOIN vehicles AS v ON o.vehicle_id = v.vehicle_id
WHERE o.status = 'in_progress'
ORDER BY o.created_at;

-- 2. Выводим все услуги одного заказа на экран
EXPLAIN ANALYZE
SELECT 
    oi.order_id,
    s.name AS service_name,
    oi.quantity,
    oi.price,
    oi.discount,
    (oi.quantity * oi.price - oi.discount) AS total_price,
    e.last_name AS master_last_name
FROM order_items AS oi
JOIN services AS s ON oi.service_id = s.service_id
JOIN employees AS e ON oi.employee_id = e.employee_id
WHERE oi.order_id = 6;

-- 3. Списание запчастей и расходников по заказу
EXPLAIN ANALYZE
SELECT 
    oi.order_id,
    w.name AS resource_name,
    ru.quantity,
    w.unit,
    ru.price_at_sale,
    (ru.quantity * ru.price_at_sale) AS total_resource_cost
FROM resource_usages ru
JOIN warehouse AS w ON ru.resource_id = w.resource_id
JOIN order_items AS oi ON ru.order_item_id = oi.order_item_id
JOIN services s ON oi.service_id = s.service_id
WHERE oi.order_id = 6;

-- 9. Информация о заказах и клиентах, плативших наличкой, и с суммой заказа выше среднего
EXPLAIN ANALYZE
SELECT o.client_id,
    p.payment_id,
    p.order_id,
    p.amount,
    p.method
FROM payments AS p
JOIN orders AS o on p.order_id = o.order_id
WHERE method = 'cash' and amount > (SELECT AVG(amount) FROM payments 
WHERE method = 'cash');

