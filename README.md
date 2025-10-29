
# Cortex Analyst ネイティブアプリ（プロバイダー/コンシューマ デモ）

このプロジェクトは、Snowflake Native App を用いて「プロバイダー（アプリ提供者）」がアプリケーションを公開し、「コンシューマ（アプリ利用者）」が自身のデータにリファレンスを張って利用できる構成を、Cortex Analyst（Text-to-SQL）× Streamlit で体験できる最小サンプルです。ご自身の責任の範囲でご利用いただいて構いません。

![cortex_analyst_nativeapp_overall](img/overall.png)

- プロバイダー側: サンプルデータを準備 → アプリケーションパッケージにアーティファクトを登録 → アプリケーション作成・公開
- コンシューマ側: アプリをインストール → 自身のデータを参照として登録（リファレンス） → アプリから利用

## リポジトリ構成

- preparation/ : データ準備用（サンプルDB・テーブル作成とCSVロード）
- native_app/ : ネイティブアプリ用
  - not_upload/ : プロバイダー/コンシューマ向けワークシート（アプリに同梱しない）
  - upload_file/ : アプリに同梱するファイル（`manifest.yml`、`scripts/setup.sql`、`streamlit/` など）

## 事前準備（前提）

- 本リポジトリは学習用のサンドボックス前提です。付属のワークシートでは簡便さのため `ACCOUNTADMIN` を利用しています。
- Snowflake Native Apps と Streamlit、Cortex（Cortex Analyst）が利用可能なアカウントで実行してください。

## クイックスタート（最短ルート）

1) データ準備 → 2) プロバイダー側セットアップ → 3) コンシューマ側セットアップ → 4) アプリ起動

### 1) データ準備（preparation/）

`preparation/load_data.sql` を上から順に実行します。サンプルDB `SAMPLE_REVENUE_TIMESERIES` と 3 テーブルを作成し、CSV をステージ `@raw_data` から取り込みます。

CSV は `preparation/data/` に同梱されています。`CREATE STAGE raw_data` の後、WebUI から `daily_revenue.csv`、`product.csv`、`region.csv` をアップロードし、 `COPY INTO` が流れることを確認してください。

### 2) プロバイダー側セットアップ（native_app/not_upload/worksheet_provider.sql）

アプリケーションパッケージの作成、同梱ファイルを格納するステージの作成、サンプルデータをクローンした `shared_data` スキーマ作成などを順に実行します。

続いて、`upload_file/` 配下のファイルを上記ステージにアップロードします（WebUI の「ステージ」からドラッグ&ドロップでOK）。

ステージを指定してアプリケーションを作成します。

アプリケーション作成後に、アプリ公開のためのリリースチャネルを有効にし、バージョンを登録します。

### アプリに同梱している主な内容

- 参照（Reference）要求の宣言は `manifest.yml` の `references:` に定義しています。
- `scripts/setup.sql` では、アプリ内で利用する公開ビューと、各リファレンス追加/削除時に実行されるコールバック（ストアドプロシージャ）を作成します。また Streamlit オブジェクトも登録します。
- `streamlit/cortex_analyst_app.py` には、Cortex Analyst を用いた Text-to-SQL UI とセマンティックモデルが含まれます。コンシューマでリファレンスを登録し、 `prod_*_view` を参照する想定です。

### 3) コンシューマ側セットアップ（native_app/not_upload/worksheet_consumer.sql）

インストール済みアプリに対して、Cortex 利用権限の付与と、コンシューマ自身のデータを参照として登録します（このサンプルでは準備したサンプルDBをそのまま参照）。

### 4) アプリの起動

- Snowflake UI の「アプリ」から `CORTEX_ANALYST_APP_SAMPLE` を開き、アプリケーション を起動してください。
- 画面上で自然文クエリ（日本語/英語）を入力すると、セマンティックモデルに基づいて SQL が生成・実行され、結果が表示されます。

## フォルダ詳細

- preparation/
  - data/: 取込み用CSV（`daily_revenue.csv`、`product.csv`、`region.csv` など）
  - load_data.sql: サンプルDB/テーブル作成とCSVロード
- native_app/
  - not_upload/
    - worksheet_provider.sql: アプリパッケージ作成～公開までの手順
    - worksheet_consumer.sql: コンシューマが参照登録・権限付与する手順
  - upload_file/
    - manifest.yml: 参照要求やコールバック定義
    - scripts/setup.sql: ビュー/プロシージャ/Streamlit 登録
    - streamlit/: アプリ実装と `environment.yml`

## 注意事項

- 本サンプルは学習目的です。実運用では最小権限の原則に則り、ロール/権限設計や公開フローを整備してください。
- 参照（Reference）を削除する場合は、各 `register_*` プロシージャの第2引数に `REMOVE` を指定して実行してください。

## 参考

- Snowflake Native Apps / References / Streamlit の詳細は公式ドキュメントをご参照ください。
