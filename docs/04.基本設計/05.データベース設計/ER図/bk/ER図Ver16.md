``` mermaid
erDiagram
    %% 【1】基本システム管理の関連
    m_companies ||--o{ m_warehouses : "owns"
    m_companies ||--o{ m_users : "employs"
    m_companies ||--o{ m_customs_brokers : "contracts"
    m_users ||--o{ t_user_warehouse_access : "has"
    m_warehouses ||--o{ t_user_warehouse_access : "allows"

    %% 【2】貨物管理の関連
    m_companies ||--o{ t_masters : "manages"
    m_companies ||--o{ t_manifests : "manages"
    m_companies ||--o{ t_manifest_temps : "manages"
    m_users ||--o{ t_manifest_temps : "creates"
    m_warehouses ||--o{ t_manifest_temps : "associates"
    t_manifests ||--|| t_masters : "generates"
    t_manifests ||--o{ t_houses : "generates"
    t_manifests ||--o{ t_cargos : "generates"
    t_manifest_temps ||--o{ t_master_temps : "generates"
    t_master_temps ||--o{ t_house_temps : "contains"
    t_house_temps ||--o{ t_cargo_temps : "contains"
    t_manifest_temps ||--o| t_manifests : "confirms to"
    t_master_temps ||--o| t_masters : "confirms to"
    t_house_temps ||--o| t_houses : "confirms to"
    t_cargo_temps ||--o| t_cargos : "confirms to"
    t_masters ||--o{ t_houses : "contains"
    t_masters ||--|| t_manifests : "has"
    t_masters ||--o{ t_cargo_transfers : "transfers"
    t_houses ||--o{ t_cargos : "contains"
    t_cargos ||--o{ t_cargo_transfers : "is transferred"
    t_cargos ||--o| m_packagings : "uses"
    t_cargos ||--o| m_destinations : "ships to"
    t_warehouses ||--o{ t_cargos : "stores"
    m_carriers ||--o{ t_cargo_transfers : "executes"
    m_drayage_companies ||--o{ t_masters : "handles transport for"

    %% 【3】スキャン作業管理の関連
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

    %% 【4】NACCS連携の関連
    m_companies ||--o{ t_naccs_files : "generates"
    m_naccs_file_configs ||--o{ t_naccs_files : "applies to"
    t_naccs_files ||--o{ t_naccs_transactions : "contains"
    t_cargos ||--o{ t_naccs_transactions : "relates to"
    t_scan_sessions ||--o{ t_naccs_transactions : "generates"

    %% 【5】文書・ログ管理の関連
    m_companies ||--o{ t_external_documents : "manages"
    m_companies ||--o{ t_data_sync_logs : "has"
    m_users ||--o{ t_notifications : "receives"
    m_users ||--o{ t_data_sync_logs : "initiates"
    m_users ||--o{ t_document_output_logs : "outputs"
    t_external_documents ||--o{ t_document_output_logs : "logs"
    t_data_sync_logs ||--o| t_manifests : "logs"
    t_data_sync_logs ||--o| t_manifest_temps : "logs"

    %% 【1】基本システム管理のテーブル
    m_companies {
        int company_id PK "企業ID"
        varchar code "企業識別コード"
        varchar name "企業名"
    }
    m_users {
        int user_id PK "ユーザーID"
        int company_id FK "企業ID"
        varchar username "ユーザー名"
        varchar password_hash "パスワードハッシュ"
        varchar role "権限"
        int current_warehouse_id FK "ユーザーの現在の倉庫"
    }
    t_user_warehouse_access {
        int user_id FK "ユーザーID"
        int warehouse_id FK "倉庫ID"
        varchar access_level "アクセスレベル"
    }
    m_warehouses {
        int warehouse_id PK "倉庫ID"
        int company_id FK "企業ID"
        varchar name "倉庫名"
        varchar code "蔵置場コード"
    }
    m_customs_brokers {
        int customs_broker_id PK "通関業者ID"
        int company_id FK "企業ID"
        varchar code "通関業者コード"
        varchar name "通関業者名"
    }

    %% 【2】貨物管理のテーブル
    t_manifests {
        int manifest_id PK "マニフェストID"
        int company_id FK "企業ID"
        varchar manifest_number "マニフェスト番号"
        enum data_type "データ種別"
        enum prepare_declaration_status "予備申告状態"
        timestamp import_datetime "取込日時"
        enum import_status "取込ステータス"
        jsonb raw_data "取込元データ"
        jsonb processed_data "処理済みデータ"
        jsonb change_history "変更履歴"
        varchar imported_by "取込実行ユーザー"
    }
    t_masters {
        int master_id PK "マスターID"
        int company_id FK "企業ID"
        int drayage_company_id FK "ドレージ会社ID"
        varchar number "マスター番号"
        enum transport_mode "輸送モード(SEA/AIR)"
        enum business_model_type "取引種別(B2B/B2C)"
        varchar flight_vessel_name "便名/船名"
        varchar voyage_number "voyageナンバー"
        date departure_date "出発日"
        date destination_date "到着日"
        varchar origin "出発地"
        varchar destination "到着地"
        date drayage_date "横持日"
        varchar drayage_delivery "横持便"
        int package_quantity "外装個数"
        int declaration_reject_count "申告NG件数"
        varchar partner_name "代理店"
        varchar modified_flight_vessel_number "変更後便名/船名"
        date modified_departure_date "変更後出発日"
        varchar modified_destination "変更後到着地"
        timestamp created_at "作成日時"
        timestamp updated_at "更新日時"
    }
    t_houses {
        int house_id PK "ハウスID"
        int master_id FK "マスターID"
        varchar number "ハウス番号"
        enum status "ステータス"
        int cargo_quantity "貨物個数(外装個数)"
        decimal total_weight "総重量"
        smallint prepare_declaration_class "予備申告区分(1/2/3)"
        varchar customs_suspend_reason "通関留め理由"
        text customs_suspend_description "通関留め情報"
        timestamp declaration_datetime "申告日時"
        timestamp clearance_permit_date "通関許可日時"
        int original_house_id FK "元ハウスID"
        timestamp created_at "作成日時"
        timestamp updated_at "更新日時"
    }
    t_cargos {
        int cargo_id PK "貨物ID"
        int house_id FK "ハウスID"
        int warehouse_id FK "倉庫ID"
        int packaging_id FK "外装ID"
        int destination_id FK "仕向地ID"
        int manifest_id FK "関連マニフェストID"
        enum status "貨物ステータス"
        int actual_cargo "実際の個数"
        varchar barcode_number "バーコード番号"
        varchar description "品名"
        decimal weight "重量"
        boolean is_over "オーバー状態フラグ"
        boolean is_short "ショート状態フラグ"
        boolean is_export "輸出フラグ"
        timestamp last_inventory_check_at "最終在庫確認日時"
    }
    m_packagings {
        int packaging_id PK "外装ID"
        varchar name "外装名"
        varchar code "外装コード"
        text description "説明"
    }
    m_destinations {
        int destination_id PK "仕向地ID"
        varchar name "仕向地名"
        varchar code "仕向地コード"
        varchar country "国"
        text description "説明"
    }
    m_carriers {
        int carrier_id PK "運送業者ID"
        varchar name "運送業者名"
        varchar code "運送業者コード"
    }
    m_drayage_companies {
        int drayage_company_id PK "ドレージ会社ID"
        varchar name "ドレージ会社名" 
        varchar code "ドレージ会社コード"
    }
    t_cargo_transfers {
        int cargo_transfer_id PK "貨物転送ID"
        int master_id FK "マスターID"
        int cargo_id FK "貨物ID"
        int carrier_id FK "運送業者ID"
        timestamp transfer_date "転送日時"
        varchar transfer_number "転送番号"
        varchar transfer_by "出荷作業者"
        varchar handling_type "仕分区分"
    }
    t_manifest_temps {
        int temp_manifest_id PK "一時マニフェストID"
        int company_id FK "企業ID"
        varchar manifest_number "マニフェスト番号"
        enum data_type "データ種別"
        enum prepare_declaration_status "予備申告状態"
        timestamp imported_at "取込日時"
        enum temp_status "一時ステータス(TEMPORARY/CONFIRMED/EXPIRED)"
        jsonb raw_data "取込元データ"
        jsonb processed_data "処理済みデータ"
        timestamp expires_at "有効期限"
        int confirmed_manifest_id FK "確定後マニフェストID"
        timestamp created_at "作成日時"
        timestamp updated_at "更新日時"
    }
    t_master_temps {
        int temp_master_id PK "一時マスターID"
        int temp_manifest_id FK "一時マニフェストID"
        int company_id FK "企業ID"
        int drayage_company_id FK "ドレージ会社ID"
        varchar number "マスター番号"
        enum transport_mode "輸送モード(SEA/AIR)"
        enum business_model_type "取引種別(B2B/B2C)"
        varchar flight_vessel_name "便名/船名"
        varchar voyage_number "voyageナンバー"
        date departure_date "出発日"
        date destination_date "到着日"
        varchar origin "出発地"
        varchar destination "到着地"
        date drayage_date "横持日"
        varchar drayage_delivery "横持便"
        int package_quantity "外装個数"
        int declaration_reject_count "申告NG件数"
        varchar partner_name "代理店"
        int confirmed_master_id FK "確定後マスターID"
        timestamp created_at "作成日時"
        timestamp updated_at "更新日時"
    }
    t_house_temps {
        int temp_house_id PK "一時ハウスID"
        int temp_master_id FK "一時マスターID"
        varchar number "ハウス番号"
        enum status "ステータス"
        int cargo_quantity "貨物個数"
        decimal total_weight "総重量"
        smallint prepare_declaration_class "予備申告区分(1/2/3)"
        varchar customs_suspend_reason "通関留め理由"
        text customs_suspend_description "通関留め情報"
        timestamp declaration_datetime "申告日時"
        timestamp clearance_permit_date "通関許可日時"
        int confirmed_house_id FK "確定後ハウスID"
        timestamp created_at "作成日時"
        timestamp updated_at "更新日時"
    }
    t_cargo_temps {
        int temp_cargo_id PK "一時貨物ID"
        int temp_house_id FK "一時ハウスID"
        int warehouse_id FK "倉庫ID"
        int packaging_id FK "外装ID"
        int destination_id FK "仕向地ID"
        int temp_manifest_id FK "一時マニフェストID"
        enum status "貨物ステータス"
        varchar barcode_number "バーコード番号"
        varchar description "品名"
        decimal weight "重量"
        boolean is_over "オーバー状態フラグ"
        boolean is_short "ショート状態フラグ"
        boolean is_export "輸出フラグ"
        int confirmed_cargo_id FK "確定後貨物ID"
        timestamp created_at "作成日時"
        timestamp updated_at "更新日時"
    }

    %% 【3】スキャン作業管理のテーブル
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

    %% 【4】NACCS連携のテーブル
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

    %% 【5】文書・ログ管理のテーブル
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