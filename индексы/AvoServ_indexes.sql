-- № 1. Заказы в работе сортируем по дате приёма
CREATE INDEX idx_orders_in_progress_created_at
    ON orders (created_at)
    WHERE status = 'in_progress';

-- № 2 и 3. По номеру заказа ищем его позиции для вывода услуг и расходников
CREATE INDEX idx_order_items_order_id
    ON order_items (order_id);

-- № 9. Среди наличных платежей ищем суммы выше среднего по ним
CREATE INDEX idx_payments_cash_amount
    ON payments (amount)
    WHERE method = 'cash';
