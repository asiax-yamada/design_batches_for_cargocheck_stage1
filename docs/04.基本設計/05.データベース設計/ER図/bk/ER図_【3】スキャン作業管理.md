# 【3】スキャン作業管理

スキャン作業管理は、実際の現場での作業を管理します。

``` mermaid
erDiagram
    m_users ||--o{ t_scan_sessions : "executes"
    m_users ||--o{ t_scan_records : "performs"
    m_users ||--o{ t_inventory_scan_sessions : "executes"
    t_scan_sessions ||--o{ t_scan_records : "contains"
    t_inventory_scan_sessions ||--o{ t_inventory_scan_records : "contains"
    t_masters ||--o{ t_scan_sessions : "relates to"
    t_cargos ||--o{ t_scan_records : "has"
    t_export_preparation ||--o| t_cargos : "relates to"
    t_export_preparation ||--o| t_scan_sessions : "belongs to"
    t_export_preparation ||--o| m_destinations : "ships to"
    t_export_preparation ||--o| m_packagings : "uses"

    t_scan_sessions {
        int scan_session_id PK "スキャンセッションID"
        int master_id FK "マスターID"
        int user_id FK "ユーザーID"
        varchar status "ステータス"
        varchar scan_type "スキャンタイプ(INBOUND/OUTBOUND/INVENTORY)"
        int total_cargo "総貨物数"
        int scanned_cargo "スキャン済み貨物数"
        timestamp started_at "開始日時"
        timestamp completed_at "完了日時"
    }
    t_scan_records {
        int scan_record_id PK "スキャン記録ID"
        int scan_session_id FK "スキャンセッションID"
        int cargo_id FK "貨物ID"
        int user_id FK "ユーザーID"
        varchar device_id "デバイスID"
        timestamp scanned_at "スキャン日時"
        varchar status "ステータス"
        int quantity "個数"
    }
    t_inventory_scan_sessions {
        int inventory_scan_session_id PK "在庫スキャンセッションID"
        int master_id PK "マスターID"
        int user_id FK "ユーザーID"
        varchar status "ステータス"
        int total_cargo "総貨物数"
        int scanned_cargo "スキャン済み貨物数"
        int total_scanned "スキャン総数"
        int matched_count "一致数"
        int missing_count "不足数"
        int unknown_count "不明数"
        text notes "備考"
        timestamp started_at "開始日時"
        timestamp completed_at "完了日時"
    }
    t_inventory_scan_records {
        int inventory_scan_record_id PK "在庫スキャン記録ID"
        int inventory_scan_session_id FK "在庫スキャンセッションID"
        int cargo_id FK "貨物ID"
        int user_id FK "ユーザーID"
        varchar device_id "デバイスID"
        timestamp scanned_at "スキャン日時"
        varchar status "ステータス"
        int quantity "個数"
    }
    t_export_preparation {
        int preparation_id PK "仕立てID"
        int cargo_id FK "貨物ID"
        int scan_session_id FK "スキャンセッションID"
        varchar barcode_number "バーコード番号"
        int destination_id FK "仕向地ID"
        int packaging_id FK "外装ID"
        enum preparation_status "仕立てステータス"
        boolean manifest_matched "マニフェスト一致フラグ"
        timestamp scanned_at "スキャン日時"
        timestamp confirmed_at "確認日時"
        text mismatch_details "不一致詳細"
    }
```

## 他のエンティティグループとの主な関連
- 基本システム管理の `m_users` テーブルを参照
- 貨物管理の `t_cargos`、`m_destinations`、`m_packagings` テーブルを参照
- NACCS連携から `t_scan_sessions` が参照される