# 【5】文書・ログ管理

文書・ログ管理は、監査証跡と文書管理を行います。

``` mermaid
erDiagram
    m_companies ||--o{ t_external_documents : "manages"
    m_companies ||--o{ t_data_sync_logs : "has"
    m_users ||--o{ t_notifications : "receives"
    m_users ||--o{ t_data_sync_logs : "initiates"
    m_users ||--o{ t_document_output_logs : "outputs"
    t_external_documents ||--o{ t_document_output_logs : "logs"
    t_data_sync_logs ||--o| t_manifests : "logs"
    t_data_sync_logs ||--o| t_manifest_temps : "logs"

    t_notifications {
        int notification_id PK "通知ID"
        int user_id FK "ユーザーID"
        varchar type "通知タイプ"
        varchar priority "優先度"
        text message "メッセージ"
        int related_entity_id "関連エンティティID"
        timestamp created_at "作成日時"
        boolean is_read "既読フラグ"
    }
    t_data_sync_logs {
        int data_sync_log_id PK "データ同期ログID"
        int company_id FK "企業ID"
        int user_id FK "ユーザーID"
        varchar sync_type "同期タイプ(MANIFEST_IMPORT/TRANSFER_INFO_IMPORT)"
        enum status "ステータス(COMPLETED/FAILED)"
        int records_processed "処理レコード数"
        int records_failed "失敗レコード数"
        timestamp started_at "開始日時"
        timestamp completed_at "完了日時"
        varchar related_table "連携テーブル"
        varchar related_id "連携ID"
    }
    t_external_documents {
        int external_document_id PK "外部文書ID"
        int company_id FK "企業ID"
        varchar document_type "文書タイプ"
        int related_entity_id "関連エンティティID"
        varchar external_reference "外部システム参照情報"
        timestamp created_at "作成日時"
        timestamp last_accessed_at "最終アクセス日時"
    }
    t_document_output_logs {
        int document_output_log_id PK "文書出力ログID"
        int user_id FK "ユーザーID"
        int external_document_id FK "外部文書ID"
        varchar output_type "出力種類(VIEW/PRINT/DOWNLOAD/EMAIL)"
        enum output_status "出力ステータス(SUCCESS/FAILURE)"
        timestamp output_date "出力日時"
    }
```

## 他のエンティティグループとの主な関連
- 基本システム管理の `m_companies` と `m_users` テーブルを参照
- エンティティグループの操作に関するログを保持
- 外部文書は他のエンティティグループのエンティティと `related_entity_id` を通じて関連付け
