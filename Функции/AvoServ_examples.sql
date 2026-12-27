-- Процент заказов со скидкой
SELECT public.percent_of_discount();

-- Премия сумма всех бонусов тем, у кого их больше 1500
SELECT * FROM public.more_salary(53);

-- Скидка всем владельцам лады
CALL public.lada_sale();

-- Отпуск если больше 15 лет стажа
CALL public.free_vacation();
