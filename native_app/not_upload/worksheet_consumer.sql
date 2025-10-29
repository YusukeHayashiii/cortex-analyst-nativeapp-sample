/*--
サンドボックス環境を利用しています。ACCOUNTADMINロールは非常に強い権限を持っており、ここではSnowflakeのベストプラクティス通りの使い方をしていません。
参考： https://docs.snowflake.com/ja/user-guide/security-access-control-considerations
--*/

-- 基本権限付与
USE ROLE ACCOUNTADMIN;
GRANT DATABASE ROLE SNOWFLAKE.CORTEX_USER TO APPLICATION cortex_analyst_app_sample;

-- リファレンス設定を実行
CALL cortex_analyst_app_sample.code_schema.register_prod_daily_revenue_view(
  'prod_daily_revenue_view', 
  'ADD', 
  SYSTEM$REFERENCE('table', 'sample_revenue_timeseries.revenue_timeseries.daily_revenue', 'PERSISTENT', 'SELECT')
);

CALL cortex_analyst_app_sample.code_schema.register_prod_product_dim_view(
  'prod_product_dim_view', 
  'ADD', 
  SYSTEM$REFERENCE('table', 'sample_revenue_timeseries.revenue_timeseries.product_dim', 'PERSISTENT', 'SELECT')
);


CALL cortex_analyst_app_sample.code_schema.register_prod_region_dim_view(
  'prod_region_dim_view', 
  'ADD', 
  SYSTEM$REFERENCE('table', 'sample_revenue_timeseries.revenue_timeseries.region_dim', 'PERSISTENT', 'SELECT')
);


------------------------------
-- プロバイダー側で設定ファイルを更新した場合
------------------------------
-- アプリケーションの更新
ALTER APPLICATION cortex_analyst_app_sample UPGRADE;

SHOW GRANTS TO APPLICATION ROLE app_public;
