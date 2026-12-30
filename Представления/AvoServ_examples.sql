-- 1. Выводим машины в работе по дате приёма
-- Нужен чтобы администратор видел, какие машины находятся в сервисе и кому звонить
SELECT * FROM active_orders ORDER BY created_at;

-- 2. Смотрим услуги, мастеров и стоимость работ по заказу № 6
-- Нужен чтобы посмотреть, какие работы выполняются по заказу и сколько они стоят
SELECT * FROM order_services WHERE order_id = 6 ORDER BY order_item_id;

-- 3. Проверяем, какие материалы списали по заказу № 6
-- Нужен чтобы контролировать расход материалов при ремонте
SELECT * FROM order_materials WHERE order_id = 6 ORDER BY order_item_id;

-- Обновляем
REFRESH MATERIALIZED VIEW mv_master_workload;
REFRESH MATERIALIZED VIEW mv_payment_stats;

-- 4. Показываем мастеров с наибольшим числом выполненных позиций
-- Нужен чтобы можно было сравнить загруженность мастеров
SELECT * FROM mv_master_workload ORDER BY completed_items DESC;

-- 5. Выводим способы оплаты по сумме от большего
-- Нужен чтобы увидеть каким способом больше платят и в дальнейшем делать приоритет на наибольшем
SELECT * FROM mv_payment_stats ORDER BY total_amount DESC;
