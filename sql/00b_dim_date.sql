INSERT INTO warehouse.dim_date
    (date_key, full_date, year, quarter, month, month_name, week, day, day_name)
SELECT
    TO_CHAR(d, 'YYYYMMDD')::int,
    d::date,
    EXTRACT(YEAR FROM d)::int,
    EXTRACT(QUARTER FROM d)::int,
    EXTRACT(MONTH FROM d)::int,
    TO_CHAR(d, 'FMMonth'),
    EXTRACT(WEEK FROM d)::int,
    EXTRACT(DAY FROM d)::int,
    TO_CHAR(d, 'FMDay')
FROM generate_series('2019-01-01'::date, '2032-12-31'::date, interval '1 day') AS g(d)
ON CONFLICT (date_key) DO NOTHING;
