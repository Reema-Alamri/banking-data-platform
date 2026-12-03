CREATE OR REPLACE FUNCTION staging.safe_ts(v text)
RETURNS timestamp
LANGUAGE plpgsql
IMMUTABLE
AS $$
BEGIN
    RETURN v::timestamp;
EXCEPTION WHEN others THEN
    RETURN NULL;
END;
$$;
