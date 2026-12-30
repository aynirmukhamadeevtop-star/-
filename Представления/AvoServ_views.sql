-- 1. Машины в работе и контакты владельцев (обычное, чтобы закрытые заказы сразу исчезали из списка)
CREATE VIEW active_orders AS
SELECT o.order_id, o.created_at, v.brand, v.plate_number,
       c.name AS client_name, c.phone
FROM orders o
JOIN vehicles v ON v.vehicle_id = o.vehicle_id
JOIN clients c ON c.client_id = o.client_id
WHERE o.status = 'in_progress';

-- 2. Услуги и стоимость каждой позиции со скидкой (обычное, чтобы сразу видеть изменения в заказе)
CREATE VIEW order_services AS
SELECT oi.order_id, oi.order_item_id, s.name AS service_name,
       e.last_name AS master_last_name, oi.status,
       oi.quantity, oi.price, oi.discount,
       CASE
           WHEN oi.discount IS NULL THEN oi.quantity * oi.price
           ELSE oi.quantity * oi.price - oi.discount
       END AS item_total
FROM order_items oi
JOIN services s ON s.service_id = oi.service_id
LEFT JOIN employees e ON e.employee_id = oi.employee_id;

-- 3. Списанные материалы и их стоимость по услугам (обычное, чтобы сразу видеть новые списания)
CREATE VIEW order_materials AS
SELECT oi.order_id, oi.order_item_id, s.name AS service_name,
       w.name AS resource_name, ru.quantity, w.unit, ru.price_at_sale,
       ru.quantity * ru.price_at_sale AS material_cost
FROM resource_usages ru
JOIN warehouse w ON w.resource_id = ru.resource_id
JOIN order_items oi ON oi.order_item_id = ru.order_item_id
JOIN services s ON s.service_id = oi.service_id;

-- 4. Количество выполненных позиций по мастерам (материализованное, так как итоги нужны обычно только к отчёту)
CREATE MATERIALIZED VIEW mv_master_workload AS
SELECT e.employee_id, e.last_name, e.first_name,
       COUNT(*) AS completed_items
FROM order_items oi
JOIN employees e ON e.employee_id = oi.employee_id
WHERE oi.status = 'done'
GROUP BY e.employee_id, e.last_name, e.first_name;

-- 5. Количество и сумма платежей по способам оплаты (материализованное, чтобы не пересчитывать суммы при каждом просмотре)
CREATE MATERIALIZED VIEW mv_payment_stats AS
SELECT method, COUNT(*) AS payment_count, SUM(amount) AS total_amount
FROM payments
GROUP BY method;
