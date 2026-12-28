CREATE OR REPLACE FUNCTION public.penalty_for_discount()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN
    IF NEW.discount > OLD.discount THEN
        UPDATE salary_accruals
        SET amount = amount - 1
        WHERE type = 'bonus' AND amount >= 1;
    END IF;
    RETURN NEW;
END;
$$;

CREATE OR REPLACE TRIGGER trg_penalty_for_discount
AFTER UPDATE ON clients
FOR EACH ROW
EXECUTE FUNCTION public.penalty_for_discount();

CREATE OR REPLACE FUNCTION public.pay_more_if_less()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN
    IF NEW.quantity < 10 AND OLD.quantity >= 10 THEN
        UPDATE warehouse
        SET price = price * 1.25
        WHERE resource_id = NEW.resource_id;
    END IF;

    RETURN NEW;
END;
$$;

CREATE OR REPLACE TRIGGER trg_pay_more_if_less
AFTER UPDATE ON warehouse
FOR EACH ROW
EXECUTE FUNCTION public.pay_more_if_less();

CREATE OR REPLACE FUNCTION public.cash_is_good()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
DECLARE
    lucky_guy_id INT;
    max_accrual_id INT;
BEGIN
    IF NEW.method = 'cash' THEN
        SELECT employee_id FROM order_items WHERE order_id = NEW.order_id AND employee_id IS NOT NULL LIMIT 1 INTO lucky_guy_id;
        SELECT MAX(accrual_id) FROM salary_accruals WHERE employee_id = lucky_guy_id INTO max_accrual_id;
        UPDATE salary_accruals
        SET amount = amount + 100
        WHERE accrual_id = max_accrual_id;
    END IF;

    RETURN NEW;
END;
$$;

CREATE OR REPLACE TRIGGER trg_cash_is_good
AFTER INSERT ON payments
FOR EACH ROW
EXECUTE FUNCTION public.cash_is_good();
