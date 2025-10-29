-- アプリケーションロールの作成とスキーマの作成
CREATE APPLICATION ROLE IF NOT EXISTS app_public;

-- ビューのスキーマ作成
CREATE OR ALTER VERSIONED SCHEMA code_schema;
GRANT USAGE ON SCHEMA code_schema TO APPLICATION ROLE app_public;

-- ビューの作成
CREATE VIEW IF NOT EXISTS code_schema.daily_revenue_view
  AS SELECT *
  FROM shared_data.daily_revenue;
GRANT SELECT ON VIEW code_schema.daily_revenue_view TO APPLICATION ROLE app_public;
CREATE VIEW IF NOT EXISTS code_schema.product_dim_view
  AS SELECT *
  FROM shared_data.product_dim;
GRANT SELECT ON VIEW code_schema.product_dim_view TO APPLICATION ROLE app_public;
CREATE VIEW IF NOT EXISTS code_schema.region_dim_view
  AS SELECT *
  FROM shared_data.region_dim;
GRANT SELECT ON VIEW code_schema.region_dim_view TO APPLICATION ROLE app_public;

-- 各リファレンス用のコールバックストアドプロシージャを作成

-- prod_daily_revenue_view 用
CREATE OR REPLACE PROCEDURE code_schema.register_prod_daily_revenue_view(ref_name STRING, operation STRING, ref_or_alias STRING)
RETURNS STRING
LANGUAGE SQL
AS $$
DECLARE
    result STRING;
BEGIN
    CASE (operation)
        WHEN 'ADD' THEN
        BEGIN
            SELECT SYSTEM$SET_REFERENCE(:ref_name, :ref_or_alias);
            CREATE OR REPLACE VIEW code_schema.prod_daily_revenue_view AS SELECT * FROM REFERENCE('prod_daily_revenue_view');
            GRANT SELECT ON VIEW code_schema.prod_daily_revenue_view TO APPLICATION ROLE app_public;
            result := 'Reference added successfully. View created.';
        EXCEPTION
            WHEN OTHER THEN
                result := 'Error adding reference: ' || SQLERRM;
        END;
        WHEN 'REMOVE' THEN
        BEGIN
            DROP VIEW IF EXISTS code_schema.prod_daily_revenue_view;
            SELECT SYSTEM$REMOVE_REFERENCE(:ref_name);
            result := 'Reference removed successfully. View dropped.';
        EXCEPTION
            WHEN OTHER THEN
                result := 'Error removing reference: ' || SQLERRM;
        END;
        ELSE
            result := 'Unknown operation: ' || operation || '. Use ADD or REMOVE.';
    END CASE;
    RETURN result;
END;
$$;

GRANT USAGE ON PROCEDURE code_schema.register_prod_daily_revenue_view(STRING, STRING, STRING) TO APPLICATION ROLE app_public;

-- prod_product_dim_view 用
CREATE OR REPLACE PROCEDURE code_schema.register_prod_product_dim_view(ref_name STRING, operation STRING, ref_or_alias STRING)
RETURNS STRING
LANGUAGE SQL
AS $$
DECLARE
    result STRING;
BEGIN
    CASE (operation)
        WHEN 'ADD' THEN
        BEGIN
            SELECT SYSTEM$SET_REFERENCE(:ref_name, :ref_or_alias);
            CREATE OR REPLACE VIEW code_schema.prod_product_dim_view AS SELECT * FROM REFERENCE('prod_product_dim_view');
            GRANT SELECT ON VIEW code_schema.prod_product_dim_view TO APPLICATION ROLE app_public;
            result := 'Reference added successfully. View created.';
        EXCEPTION
            WHEN OTHER THEN
                result := 'Error adding reference: ' || SQLERRM;
        END;
        WHEN 'REMOVE' THEN
        BEGIN
            DROP VIEW IF EXISTS code_schema.prod_product_dim_view;
            SELECT SYSTEM$REMOVE_REFERENCE(:ref_name);
            result := 'Reference removed successfully. View dropped.';
        EXCEPTION
            WHEN OTHER THEN
                result := 'Error removing reference: ' || SQLERRM;
        END;
        ELSE
            result := 'Unknown operation: ' || operation || '. Use ADD or REMOVE.';
    END CASE;
    RETURN result;
END;
$$;

GRANT USAGE ON PROCEDURE code_schema.register_prod_product_dim_view(STRING, STRING, STRING) TO APPLICATION ROLE app_public;

-- prod_region_dim_view 用
CREATE OR REPLACE PROCEDURE code_schema.register_prod_region_dim_view(ref_name STRING, operation STRING, ref_or_alias STRING)
RETURNS STRING
LANGUAGE SQL
AS $$
DECLARE
    result STRING;
BEGIN
    CASE (operation)
        WHEN 'ADD' THEN
        BEGIN
            SELECT SYSTEM$SET_REFERENCE(:ref_name, :ref_or_alias);
            CREATE OR REPLACE VIEW code_schema.prod_region_dim_view AS SELECT * FROM REFERENCE('prod_region_dim_view');
            GRANT SELECT ON VIEW code_schema.prod_region_dim_view TO APPLICATION ROLE app_public;
            result := 'Reference added successfully. View created.';
        EXCEPTION
            WHEN OTHER THEN
                result := 'Error adding reference: ' || SQLERRM;
        END;
        WHEN 'REMOVE' THEN
        BEGIN
            DROP VIEW IF EXISTS code_schema.prod_region_dim_view;
            SELECT SYSTEM$REMOVE_REFERENCE(:ref_name);
            result := 'Reference removed successfully. View dropped.';
        EXCEPTION
            WHEN OTHER THEN
                result := 'Error removing reference: ' || SQLERRM;
        END;
        ELSE
            result := 'Unknown operation: ' || operation || '. Use ADD or REMOVE.';
    END CASE;
    RETURN result;
END;
$$;

GRANT USAGE ON PROCEDURE code_schema.register_prod_region_dim_view(STRING, STRING, STRING) TO APPLICATION ROLE app_public;

-- Streamlitオブジェクトの追加
CREATE STREAMLIT IF NOT EXISTS code_schema.cortex_analyst_app
  FROM '/streamlit'
  MAIN_FILE = '/cortex_analyst_app.py'
;
GRANT USAGE ON STREAMLIT code_schema.cortex_analyst_app TO APPLICATION ROLE app_public;