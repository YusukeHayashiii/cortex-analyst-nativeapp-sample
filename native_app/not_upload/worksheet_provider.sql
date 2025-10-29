/*--
サンドボックス環境を利用しています。ACCOUNTADMINロールは非常に強い権限を持っており、ここではSnowflakeのベストプラクティス通りの使い方をしていません。
参考： https://docs.snowflake.com/ja/user-guide/security-access-control-considerations
--*/

USE ROLE ACCOUNTADMIN;

-- アプリケーションパッケージの作成
CREATE APPLICATION PACKAGE cortex_analyst_package_sample;
-- 確認
SHOW APPLICATION PACKAGES;
-- アプリケーションパッケージの削除（必要に応じて）
-- DROP APPLICATION PACKAGE cortex_analyst_package_sample;

-- コンテキストを指定したアプリケーションパッケージに指定
USE APPLICATION PACKAGE cortex_analyst_package_sample;
-- スキーマを作成
CREATE SCHEMA stage_content;
-- 名前付きステージを作成
CREATE OR REPLACE STAGE cortex_analyst_package_sample.stage_content.cortex_analyst_stage
  FILE_FORMAT = (TYPE = 'csv' FIELD_DELIMITER = '|' SKIP_HEADER = 1);


-- 外部のデータソースと連携するための作業
-- アプリケーションパッケージにREFERENCE_USAGE権限を付与
GRANT REFERENCE_USAGE ON DATABASE sample_revenue_timeseries
  TO SHARE IN APPLICATION PACKAGE cortex_analyst_package_sample;
-- アプリケーションパッケージにスキーマを作成
CREATE SCHEMA IF NOT EXISTS shared_data;
-- 確認
SHOW SCHEMAS LIKE 'SHARED_DATA' IN DATABASE cortex_analyst_package_sample;
-- テーブルを作成
CREATE TABLE IF NOT EXISTS cortex_analyst_package_sample.shared_data.daily_revenue
CLONE sample_revenue_timeseries.revenue_timeseries.daily_revenue;
CREATE TABLE IF NOT EXISTS cortex_analyst_package_sample.shared_data.product_dim
CLONE sample_revenue_timeseries.revenue_timeseries.product_dim;
CREATE TABLE IF NOT EXISTS cortex_analyst_package_sample.shared_data.region_dim
CLONE sample_revenue_timeseries.revenue_timeseries.region_dim;
-- テーブルの削除（必要に応じて）
-- DROP TABLE cortex_analyst_package_sample.shared_data.daily_revenue;
-- DROP TABLE cortex_analyst_package_sample.shared_data.product_dim;
-- DROP TABLE cortex_analyst_package_sample.shared_data.region_dim;
-- スキーマとテーブルの使用権を付与
GRANT USAGE ON SCHEMA cortex_analyst_package_sample.shared_data 
    TO SHARE IN APPLICATION PACKAGE cortex_analyst_package_sample;
GRANT SELECT ON TABLE cortex_analyst_package_sample.shared_data.daily_revenue
  TO SHARE IN APPLICATION PACKAGE cortex_analyst_package_sample;
GRANT SELECT ON TABLE cortex_analyst_package_sample.shared_data.product_dim
  TO SHARE IN APPLICATION PACKAGE cortex_analyst_package_sample;
GRANT SELECT ON TABLE cortex_analyst_package_sample.shared_data.region_dim
  TO SHARE IN APPLICATION PACKAGE cortex_analyst_package_sample;


-- ファイルがアップロードされたことを確認（ローカルからファイルをアップロードした後）
LIST @cortex_analyst_package_sample.stage_content.cortex_analyst_stage;
-- 以下のようなファイル構成になる
-- cortex_analyst_stage/manifest.yml
-- cortex_analyst_stage/readme.md
-- cortex_analyst_stage/scripts/setup.sql
-- cortex_analyst_stage/streamlit/cortex_analyst_app.py
-- cortex_analyst_stage/streamlit/environment.yml

-- アプリケーションを作成（ファイルアップロード後）
CREATE APPLICATION cortex_analyst_app_sample
  FROM APPLICATION PACKAGE cortex_analyst_package_sample
  USING '@cortex_analyst_package_sample.stage_content.cortex_analyst_stage';
-- 作成されたことを確認
SHOW APPLICATIONS;
-- アプリケーションを削除（必要に応じて）
-- DROP APPLICATION cortex_analyst_app_sample;

-- アプリケーションの更新
ALTER APPLICATION cortex_analyst_app_sample UPGRADE
  USING '@cortex_analyst_package_sample.stage_content.cortex_analyst_stage';

-- アプリケーション公開の作業

-- リリースチャネルを有効に
ALTER APPLICATION PACKAGE cortex_analyst_package_sample SET ENABLE_RELEASE_CHANNELS=TRUE;
-- リリースチャネルの確認
SHOW RELEASE CHANNELS IN APPLICATION PACKAGE cortex_analyst_package_sample;

-- バージョンを設定
ALTER APPLICATION PACKAGE cortex_analyst_package_sample
  REGISTER VERSION v1_0
  USING '@cortex_analyst_package_sample.stage_content.cortex_analyst_stage';
-- アプリケーションのバージョンとパッチを表示
SHOW VERSIONS IN APPLICATION PACKAGE cortex_analyst_package_sample;

-- リリースチャネルにバージョンを追加
ALTER APPLICATION PACKAGE cortex_analyst_package_sample MODIFY RELEASE CHANNEL DEFAULT ADD VERSION v1_0;
-- リリースチャネルの確認：バージョンが追加されていることを確認
SHOW RELEASE CHANNELS IN APPLICATION PACKAGE cortex_analyst_package_sample;

-- デフォルトのリリースディレクティブを設定
ALTER APPLICATION PACKAGE cortex_analyst_package_sample
  MODIFY RELEASE CHANNEL DEFAULT
  SET DEFAULT RELEASE DIRECTIVE VERSION=v1_0 PATCH=0;
