-- Процент заказов со скидкой
CREATE OR REPLACE FUNCTION public.percent_of_discount()
RETURNS FLOAT
AS $$
DECLARE
    total_orders INT;
    discount_orders INT;
BEGIN
    SELECT COUNT(*) INTO total_orders FROM orders;
    SELECT COUNT(*) INTO discount_orders FROM orders
    WHERE discount > 0;

    RETURN discount_orders * 100.0 / total_orders;
END;
$$ LANGUAGE plpgsql;

-- Премия сумма всех бонусов тем, у кого их больше 1500
DROP FUNCTION IF EXISTS public.more_salary(INT);

CREATE OR REPLACE FUNCTION public.more_salary(
    cool_employee_id INT
) RETURNS TABLE (
    accrual_id INT,
    employee_id INT,
    order_item_id INT,
    period_from DATE,
    period_to DATE,
    type VARCHAR,
    amount NUMERIC,
    status VARCHAR
)
AS $$
DECLARE
    sum_of_sales FLOAT;
    max_acc_id INT;
    last_period_from DATE;
    last_period_to DATE;
    new_rows RECORD;
BEGIN
    SELECT s.period_from FROM salary_accruals s
    WHERE s.employee_id = cool_employee_id
    ORDER BY s.accrual_id DESC LIMIT 1 INTO last_period_from;

    SELECT s.period_to FROM salary_accruals s
    WHERE s.employee_id = cool_employee_id
    ORDER BY s.accrual_id DESC LIMIT 1 INTO last_period_to;

    SELECT MAX(s.accrual_id) FROM salary_accruals s INTO max_acc_id;

    SELECT SUM(s.amount) FROM salary_accruals s
    WHERE s.type = 'piecework' AND s.employee_id = cool_employee_id
    INTO sum_of_sales;

    IF sum_of_sales > 1500 THEN
        INSERT INTO salary_accruals VALUES (
            max_acc_id + 1, cool_employee_id, NULL, last_period_from,
            last_period_to, 'more bonus', sum_of_sales, 'calculated'
        );

        RETURN QUERY
            SELECT * FROM salary_accruals s
            WHERE s.accrual_id = max_acc_id + 1;
    END IF;
END;
$$ LANGUAGE plpgsql;

-- Скидка всем владельцам лады
CREATE OR REPLACE PROCEDURE public.lada_sale()
LANGUAGE plpgsql
AS $$
DECLARE
    rec RECORD;
BEGIN
    FOR rec IN SELECT * FROM vehicles v LOOP
        IF rec.brand LIKE '%Lada%' THEN
            UPDATE clients c
            SET discount = c.discount + 3
            WHERE c.client_id = rec.client_id;
        END IF;
    END LOOP;
END;
$$;

-- Отпуск если больше 15 лет стажа
CREATE OR REPLACE PROCEDURE public.free_vacation()
LANGUAGE plpgsql
AS $$
DECLARE
    rec RECORD;
BEGIN
    FOR rec IN SELECT * FROM employees e LOOP
        IF rec.experience_years > 15 AND rec.status = 'active' THEN
            UPDATE employees e
            SET status = 'on_leave'
            WHERE e.employee_id = rec.employee_id;
        END IF;
    END LOOP;
END;
$$;
