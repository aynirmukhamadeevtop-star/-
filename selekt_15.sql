-- 1. Запрос который показывает какие автомобили сейчас находятся в сервисе, их владельцы и контакты
-- Допустим, администратор решил узнать какие авто в работе и с кем можно связаться при необходимости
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
-- Необходим для создания заказ-наряда клиенту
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
-- Тоже необходим для заказ-наряда как расходники 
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

-- 4. Общая выручка и количество выполненных работ по каждому мастеру
-- Для оценки загрузки и эффективности сотрудников за всё время.
SELECT 
    e.employee_id,
    e.last_name,
    e.first_name,
    e.position,
    COUNT(oi.order_item_id) AS tasks_count,
    COALESCE(SUM(oi.quantity * oi.price - oi.discount), 0) AS total_revenue
FROM employees AS e
LEFT JOIN order_items AS oi ON e.employee_id = oi.employee_id AND oi.status = 'done'
GROUP BY e.employee_id, e.last_name, e.first_name, e.position
ORDER BY total_revenue DESC;

-- 5. Клиенты, у которых зарегистрировано больше одного автомобиля
-- Поиск постоянных клиентов для акций и скидок.
SELECT 
    c.client_id,
    c.name,
    c.phone,
    COUNT(v.vehicle_id) AS cars_count
FROM clients AS c
JOIN vehicles AS v ON c.client_id = v.client_id
GROUP BY c.client_id, c.name, c.phone
HAVING COUNT(v.vehicle_id) > 1
ORDER BY cars_count DESC;

-- 6. Услуги, цена которых выше средней цены по всему прайс-листу
-- Выявление дорогих и сложных работ.
SELECT 
    s.service_id,
    sb.name AS block_name,
    s.name AS service_name,
    s.base_price
FROM services AS s
JOIN service_blocks sb ON s.block_id = sb.block_id
WHERE s.base_price > (
    SELECT AVG(base_price) 
    FROM services
    )
ORDER BY s.base_price DESC;

-- 7. Номер машины, имя и телефон клиента, если он является и работником (имеет тот же номер телефона, что и работник)
-- Для борьбы с превышением полномочий
SELECT v.plate_number, c.name, c.phone FROM vehicles AS v
JOIN clients AS c ON c.client_id = v.client_id
JOIN employees AS e ON c.phone = e.phone
WHERE v.brand LIKE '%Toyota%'

-- 8. Транспортные средства, которые бывали в сервисе чаще среднего, и количество ремонтов
-- Для обнаружения брака в автомобилях
WITH often_vehicles AS (
    SELECT vehicle_id,
    COUNT(*) AS order_count
    FROM orders
    GROUP BY vehicle_id
)
SELECT orders.client_id, often_vehicles.vehicle_id, order_count
FROM often_vehicles
JOIN orders on orders.vehicle_id = often_vehicles.vehicle_id
WHERE order_count > (SELECT AVG(order_count)
                     FROM often_vehicles)
ORDER BY order_count DESC;

-- 9. Информация о заказах и клиентах, плативших наличкой, и с суммой заказа выше среднего
-- Для предотвращения отмыва
SELECT o.client_id,
    p.payment_id,
    p.order_id,
    p.amount,
    p.method
FROM payments AS p
JOIN orders AS o on p.order_id = o.order_id
WHERE method = 'cash' and amount > (SELECT AVG(amount) FROM payments 
                                                        WHERE method = 'cash')

-- 10. Работники, получившие надбавку за продажу детали >1000 и не получившие премию
-- Чтобы давать еще и премию продавцам самых дорогих вещей
SELECT DISTINCT employee_id FROM salary_accruals 
WHERE type = 'piecework' AND
amount > 1000 AND
employee_id in (SELECT employee_id FROM salary_accruals
                WHERE type = 'bonus')

-- 11. Незавершенные заказы со скидкой
-- Для того, чтобы обслуживать заказы со скидкой в последнюю очередь
SELECT 
    order_id,
    client_id
FROM orders AS o
WHERE discount > 0
AND status != 'closed' AND status != 'cancelled'

-- 12. Номер телефона и машины клиента с 1-02 в номере телефона и 102 в номере авто
-- Чтобы был повод позвонить ему и прорекламировать наши услуги и предоставить скидку из-за такого совпадения
SELECT
    c.client_id,
    c.phone,
    v.plate_number
FROM clients AS c
JOIN vehicles AS v ON c.client_id = v.client_id
WHERE phone LIKE '%1-02%' AND plate_number LIKE '%102%'

-- 13. Клиенты, которые используют товары, которые быстро тратятся
-- Ведь им понадобится купить их снова в скором времени
SELECT
    o.client_id,
    ru.quantity
FROM resource_usages AS ru
JOIN order_items AS oi ON ru.order_item_id = oi.order_item_id
JOIN orders AS o ON oi.order_id = o.order_id
WHERE ru.quantity > 4

-- 14. Работники со стажем минимум 3 года и коэффициентом зарплаты меньше 1
-- Чтобы в нужное время давать работникам повышение
SELECT 
employee_id,
position,
experience_years,
phone
FROM employees
WHERE salary_coefficient < 1
AND status = 'active'
AND experience_years >= 3
ORDER BY experience_years DESC

-- 15. Клиенты, купившие очень дорогие позиции
-- Им можно продать больше всего, ведь у них скорее всего мнолго денег
SELECT
o.client_id,
s.base_price,
c.phone
FROM services AS s
JOIN order_items AS oi ON s.service_id = oi.service_id
JOIN orders AS o ON oi.order_id = o.order_id
JOIN clients AS c ON o.client_id = c.client_id
WHERE s.base_price > (
    SELECT AVG(base_price)
    FROM services
) + 5000