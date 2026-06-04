# 【4】NACCS連携

NACCS連携は、NACCSとの連携を管理します。

``` mermaid
erDiagram
    m_companies ||--o{ t_naccs_files : "generates"
    m_naccs_file_configs ||--o{ t_naccs_files : "applies to"
    t_naccs_files ||--o{ t_naccs_transactions : "contains"
    t_cargos ||--o{ t_naccs_transactions : "relates to"
    t_scan_sessions ||--o{ t_naccs_transactions : "generates"

    m_naccs_file_configs {
        int config_id PK "設定ID"
        varchar naccs_code "NACCSコード"
        int transaction_limit "トランザクション制限"
        varchar file_name_format "ファイル名フォーマット"
        text file_format_spec "ファイルフォーマット仕様"
    }
    t_naccs_files {
        int naccs_file_id PK "NACCSファイルID"
        int company_id FK "企業ID"
        int user_id FK "ユーザーID"
        varchar file_name "ファイル名"
        enum file_type "ファイルタイプ"
        varchar status "ステータス"
        timestamp created_at "作成日時"
        int transaction_count "トランザクション数"
        varchar download_url "ダウンロードURL"
        blob file_content "ファイル内容"
        int associated_inventory_scan_session_id FK "関連在庫スキャンセッションID"
    }
    t_naccs_transactions {
        int naccs_transaction_id PK "NACCS取引ID"
        int naccs_file_id FK "NACCSファイルID"
        int cargo_id FK "貨物ID"
        enum transaction_type "取引タイプ(EXPORT/IMPORT)"
        timestamp created_at "作成日時"
        timestamp processed_at "処理日時"
    }
```

## 他のモジュールとの主な関連
- 基本システム管理の `m_companies` テーブルを参照
- 貨物管理の `t_cargos` テーブルを参照
- スキャン作業管理の `t_scan_sessions` テーブルを参照