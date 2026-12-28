-- Версионность базовой цены услуги (SCD 4)
-- В services остаётся текущий, а все изменения цены хранятся отдельно
CREATE TABLE service_price_history (
    history_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    service_id INTEGER NOT NULL,
    old_price NUMERIC(10, 2) NOT NULL,
    new_price NUMERIC(10, 2) NOT NULL,
    changed_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE OR REPLACE FUNCTION log_service_price_change()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN
    IF NEW.base_price IS DISTINCT FROM OLD.base_price THEN
        INSERT INTO service_price_history (service_id, old_price, new_price)
        VALUES (OLD.service_id, OLD.base_price, NEW.base_price);
    END IF;

    RETURN NEW;
END;
$$;

CREATE TRIGGER trg_service_price_change
AFTER UPDATE ON services
FOR EACH ROW
EXECUTE FUNCTION log_service_price_change();
