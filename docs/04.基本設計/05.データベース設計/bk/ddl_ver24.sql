-- ============================================================================
-- PostgreSQL DDL Ver.23 (修正版)
-- 保税倉庫管理システム データベース定義
-- 生成日時: 2025-07-22
-- 対応ER図: ER図Ver23.md
-- 修正内容: メインテーブルにsource_master_id、source_house_idを追加
-- ============================================================================

-- ENUMタイプの定義
CREATE TYPE business_model_type_enum AS ENUM ('B2B', 'B2C');
CREATE TYPE house_status_enum AS ENUM ('NOT_STARTED', 'DECLARING', 'PENDING_APPROVAL', 'APPROVED', 'CANCELLED');
CREATE TYPE cargo_status_enum AS ENUM ('PENDING_INBOUND', 'INBOUND', 'HPK_COMPLETED', 'BIA_COMPLETED', 'OUT_COMPLETED', 'OUTBOUND', 'PENDING_SHIPPING', 'SHIPPED');
CREATE TYPE prepare_declaration_status_enum AS ENUM ('', 'APPROVED');
CREATE TYPE temp_status_enum AS ENUM ('TEMPORARY', 'CONFIRMED', 'EXPIRED', 'DELETED');
CREATE TYPE output_status_enum AS ENUM ('SUCCESS', 'FAILURE');

-- ============================================================================
-- 【1】基本システム管理のテーブル
-- ============================================================================

CREATE TABLE m_companies (
    company_id SERIAL PRIMARY KEY,
    code VARCHAR(20) NOT NULL UNIQUE,
    name VARCHAR(100) NOT NULL,
    created_at TIMESTAMP(6) WITHOUT TIME ZONE NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
    updated_at TIMESTAMP(6) WITHOUT TIME ZONE NOT NULL DEFAULT CURRENT_TIMESTAMP(6)
);
COMMENT ON TABLE m_companies IS '企業マスタ';
COMMENT ON COLUMN m_companies.company_id IS '企業ID';
COMMENT ON COLUMN m_companies.code IS '企業識別コード';
COMMENT ON COLUMN m_companies.name IS '企業名';
COMMENT ON COLUMN m_companies.created_at IS '作成日時';
COMMENT ON COLUMN m_companies.updated_at IS '更新日時';

CREATE TABLE m_warehouses (
    warehouse_id SERIAL PRIMARY KEY,
    company_id INTEGER NOT NULL REFERENCES m_companies(company_id),
    code VARCHAR(20) NOT NULL,
    name VARCHAR(100) NOT NULL,
    created_at TIMESTAMP(6) WITHOUT TIME ZONE NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
    updated_at TIMESTAMP(6) WITHOUT TIME ZONE NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
    UNIQUE(company_id, code)
);
COMMENT ON TABLE m_warehouses IS '蔵置場マスタ';
COMMENT ON COLUMN m_warehouses.warehouse_id IS '蔵置場ID';
COMMENT ON COLUMN m_warehouses.company_id IS '企業ID';
COMMENT ON COLUMN m_warehouses.code IS '蔵置場コード';
COMMENT ON COLUMN m_warehouses.name IS '蔵置場名';
COMMENT ON COLUMN m_warehouses.created_at IS '作成日時';
COMMENT ON COLUMN m_warehouses.updated_at IS '更新日時';

CREATE TABLE m_users (
    user_id SERIAL PRIMARY KEY,
    company_id INTEGER NOT NULL REFERENCES m_companies(company_id),
    username VARCHAR(50) NOT NULL,
    password_hash VARCHAR(255) NOT NULL,
    role VARCHAR(20) NOT NULL,
    current_warehouse_id INTEGER REFERENCES m_warehouses(warehouse_id),
    core_api_user_code VARCHAR(50),
    core_api_access_token TEXT,
    core_api_refresh_token TEXT,
    core_api_access_expires_at TIMESTAMP(6) WITHOUT TIME ZONE,
    core_api_refresh_expires_at TIMESTAMP(6) WITHOUT TIME ZONE,
    core_api_last_login_at TIMESTAMP(6) WITHOUT TIME ZONE,
    created_at TIMESTAMP(6) WITHOUT TIME ZONE NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
    updated_at TIMESTAMP(6) WITHOUT TIME ZONE NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
    UNIQUE(company_id, username)
);
COMMENT ON TABLE m_users IS 'ユーザーマスタ';
COMMENT ON COLUMN m_users.user_id IS 'ユーザーID';
COMMENT ON COLUMN m_users.company_id IS '企業ID';
COMMENT ON COLUMN m_users.username IS 'ユーザー名';
COMMENT ON COLUMN m_users.password_hash IS 'パスワードハッシュ';
COMMENT ON COLUMN m_users.role IS '権限';
COMMENT ON COLUMN m_users.current_warehouse_id IS 'ユーザーの現在の蔵置場';
COMMENT ON COLUMN m_users.core_api_user_code IS '基幹システムユーザーコード';
COMMENT ON COLUMN m_users.core_api_access_token IS '基幹システムアクセストークン（暗号化）';
COMMENT ON COLUMN m_users.core_api_refresh_token IS '基幹システムリフレッシュトークン（暗号化）';
COMMENT ON COLUMN m_users.core_api_access_expires_at IS 'アクセストークン有効期限';
COMMENT ON COLUMN m_users.core_api_refresh_expires_at IS 'リフレッシュトークン有効期限';
COMMENT ON COLUMN m_users.core_api_last_login_at IS '基幹システム最終認証日時';
COMMENT ON COLUMN m_users.created_at IS '作成日時';
COMMENT ON COLUMN m_users.updated_at IS '更新日時';

CREATE TABLE t_user_warehouse_access (
    user_id INTEGER NOT NULL REFERENCES m_users(user_id),
    warehouse_id INTEGER NOT NULL REFERENCES m_warehouses(warehouse_id),
    access_level VARCHAR(20) NOT NULL,
    created_at TIMESTAMP(6) WITHOUT TIME ZONE NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
    updated_at TIMESTAMP(6) WITHOUT TIME ZONE NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
    PRIMARY KEY (user_id, warehouse_id)
);
COMMENT ON TABLE t_user_warehouse_access IS '蔵置場アクセス権限';
COMMENT ON COLUMN t_user_warehouse_access.user_id IS 'ユーザーID';
COMMENT ON COLUMN t_user_warehouse_access.warehouse_id IS '蔵置場ID';
COMMENT ON COLUMN t_user_warehouse_access.access_level IS 'アクセスレベル';
COMMENT ON COLUMN t_user_warehouse_access.created_at IS '作成日時';
COMMENT ON COLUMN t_user_warehouse_access.updated_at IS '更新日時';

CREATE TABLE m_customs_brokers (
    customs_broker_id SERIAL PRIMARY KEY,
    company_id INTEGER NOT NULL REFERENCES m_companies(company_id),
    code VARCHAR(20) NOT NULL,
    name VARCHAR(100) NOT NULL,
    created_at TIMESTAMP(6) WITHOUT TIME ZONE NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
    updated_at TIMESTAMP(6) WITHOUT TIME ZONE NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
    UNIQUE(company_id, code)
);
COMMENT ON TABLE m_customs_brokers IS '通関業者マスタ';
COMMENT ON COLUMN m_customs_brokers.customs_broker_id IS '通関業者ID';
COMMENT ON COLUMN m_customs_brokers.company_id IS '企業ID';
COMMENT ON COLUMN m_customs_brokers.code IS '通関業者コード';
COMMENT ON COLUMN m_customs_brokers.name IS '通関業者名';
COMMENT ON COLUMN m_customs_brokers.created_at IS '作成日時';
COMMENT ON COLUMN m_customs_brokers.updated_at IS '更新日時';

CREATE TABLE core_api_config (
    id SERIAL PRIMARY KEY,
    api_key TEXT NOT NULL,
    app_id VARCHAR(30) NOT NULL DEFAULT 'BondedWarehouseSystem',
    api_base_url VARCHAR(255) NOT NULL,
    expires_at TIMESTAMP(6) WITHOUT TIME ZONE NOT NULL,
    is_active BOOLEAN NOT NULL DEFAULT TRUE,
    created_at TIMESTAMP(6) WITHOUT TIME ZONE NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
    updated_at TIMESTAMP(6) WITHOUT TIME ZONE NOT NULL DEFAULT CURRENT_TIMESTAMP(6)
);
COMMENT ON TABLE core_api_config IS '基幹システムAPIキー設定';
COMMENT ON COLUMN core_api_config.id IS '設定ID';
COMMENT ON COLUMN core_api_config.api_key IS 'APIキー';
COMMENT ON COLUMN core_api_config.app_id IS 'アプリケーションID';
COMMENT ON COLUMN core_api_config.api_base_url IS '基幹システムAPIのベースURL';
COMMENT ON COLUMN core_api_config.expires_at IS 'APIキー有効期限';
COMMENT ON COLUMN core_api_config.is_active IS 'アクティブフラグ';
COMMENT ON COLUMN core_api_config.created_at IS '作成日時';
COMMENT ON COLUMN core_api_config.updated_at IS '更新日時';

-- ============================================================================
-- 【10】その他マスターテーブル
-- ============================================================================

CREATE TABLE m_packagings (
    packaging_id SERIAL PRIMARY KEY,
    code VARCHAR(20) NOT NULL UNIQUE,
    name VARCHAR(50) NOT NULL,
    description TEXT,
    created_at TIMESTAMP(6) WITHOUT TIME ZONE NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
    updated_at TIMESTAMP(6) WITHOUT TIME ZONE NOT NULL DEFAULT CURRENT_TIMESTAMP(6)
);
COMMENT ON TABLE m_packagings IS '外装マスタ';
COMMENT ON COLUMN m_packagings.packaging_id IS '外装ID';
COMMENT ON COLUMN m_packagings.code IS '外装コード';
COMMENT ON COLUMN m_packagings.name IS '外装名';
COMMENT ON COLUMN m_packagings.description IS '説明';
COMMENT ON COLUMN m_packagings.created_at IS '作成日時';
COMMENT ON COLUMN m_packagings.updated_at IS '更新日時';

CREATE TABLE m_destinations (
    destination_id SERIAL PRIMARY KEY,
    code VARCHAR(20) NOT NULL UNIQUE,
    name VARCHAR(100) NOT NULL,
    country VARCHAR(50),
    description TEXT,
    created_at TIMESTAMP(6) WITHOUT TIME ZONE NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
    updated_at TIMESTAMP(6) WITHOUT TIME ZONE NOT NULL DEFAULT CURRENT_TIMESTAMP(6)
);
COMMENT ON TABLE m_destinations IS '仕向地マスタ';
COMMENT ON COLUMN m_destinations.destination_id IS '仕向地ID';
COMMENT ON COLUMN m_destinations.code IS '仕向地コード';
COMMENT ON COLUMN m_destinations.name IS '仕向地名';
COMMENT ON COLUMN m_destinations.country IS '国';
COMMENT ON COLUMN m_destinations.description IS '説明';
COMMENT ON COLUMN m_destinations.created_at IS '作成日時';
COMMENT ON COLUMN m_destinations.updated_at IS '更新日時';

CREATE TABLE m_carriers (
    carrier_id SERIAL PRIMARY KEY,
    code VARCHAR(20) NOT NULL UNIQUE,
    name VARCHAR(100) NOT NULL,
    created_at TIMESTAMP(6) WITHOUT TIME ZONE NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
    updated_at TIMESTAMP(6) WITHOUT TIME ZONE NOT NULL DEFAULT CURRENT_TIMESTAMP(6)
);
COMMENT ON TABLE m_carriers IS '運送業者マスタ';
COMMENT ON COLUMN m_carriers.carrier_id IS '運送業者ID';
COMMENT ON COLUMN m_carriers.code IS '運送業者コード';
COMMENT ON COLUMN m_carriers.name IS '運送業者名';
COMMENT ON COLUMN m_carriers.created_at IS '作成日時';
COMMENT ON COLUMN m_carriers.updated_at IS '更新日時';

CREATE TABLE m_drayage_companies (
    drayage_company_id SERIAL PRIMARY KEY,
    code VARCHAR(20) NOT NULL UNIQUE,
    name VARCHAR(100) NOT NULL,
    created_at TIMESTAMP(6) WITHOUT TIME ZONE NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
    updated_at TIMESTAMP(6) WITHOUT TIME ZONE NOT NULL DEFAULT CURRENT_TIMESTAMP(6)
);
COMMENT ON TABLE m_drayage_companies IS 'ドレージ会社マスタ';
COMMENT ON COLUMN m_drayage_companies.drayage_company_id IS 'ドレージ会社ID';
COMMENT ON COLUMN m_drayage_companies.code IS 'ドレージ会社コード';
COMMENT ON COLUMN m_drayage_companies.name IS 'ドレージ会社名';
COMMENT ON COLUMN m_drayage_companies.created_at IS '作成日時';
COMMENT ON COLUMN m_drayage_companies.updated_at IS '更新日時';

-- ============================================================================
-- 【2】航空輸入貨物管理のテーブル
-- ============================================================================

CREATE TABLE t_import_air_masters (
    import_air_master_id SERIAL PRIMARY KEY,
    company_id INTEGER NOT NULL REFERENCES m_companies(company_id),
    warehouse_id INTEGER NOT NULL,
    number VARCHAR(50) NOT NULL,
    business_model_type business_model_type_enum NOT NULL,
    flight_number VARCHAR(10),
    departure_date DATE,
    arrival_date TIMESTAMP(6) WITHOUT TIME ZONE,
    origin VARCHAR(3),
    destination VARCHAR(3),
    drayage_date DATE,
    drayage_delivery VARCHAR(50),
    package_quantity INTEGER NOT NULL DEFAULT 0,
    declaration_reject_count BIGINT NOT NULL DEFAULT 0,
    partner_name VARCHAR,
    modified_flight_number VARCHAR(10),
    modified_departure_date DATE,
    modified_destination VARCHAR(3),
    source_master_id BIGINT NOT NULL,
    prepare_declaration_status VARCHAR(10) NOT NULL DEFAULT '',
    created_at TIMESTAMP(6) WITHOUT TIME ZONE NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
    updated_at TIMESTAMP(6) WITHOUT TIME ZONE NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
    UNIQUE(company_id, number),
    UNIQUE(source_master_id)
);
COMMENT ON TABLE t_import_air_masters IS '航空輸入マスター';
COMMENT ON COLUMN t_import_air_masters.import_air_master_id IS '航空輸入マスターID';
COMMENT ON COLUMN t_import_air_masters.company_id IS '企業ID';
COMMENT ON COLUMN t_import_air_masters.warehouse_id IS '蔵置場ID';
COMMENT ON COLUMN t_import_air_masters.number IS 'マスター番号';
COMMENT ON COLUMN t_import_air_masters.business_model_type IS '取引種別(B2B/B2C)';
COMMENT ON COLUMN t_import_air_masters.flight_number IS 'フライト番号';
COMMENT ON COLUMN t_import_air_masters.departure_date IS '出発日';
COMMENT ON COLUMN t_import_air_masters.arrival_date IS '到着日';
COMMENT ON COLUMN t_import_air_masters.origin IS '出発地';
COMMENT ON COLUMN t_import_air_masters.destination IS '到着地';
COMMENT ON COLUMN t_import_air_masters.drayage_date IS '横持日';
COMMENT ON COLUMN t_import_air_masters.drayage_delivery IS '横持便';
COMMENT ON COLUMN t_import_air_masters.package_quantity IS '外装個数';
COMMENT ON COLUMN t_import_air_masters.declaration_reject_count IS '申告NG件数';
COMMENT ON COLUMN t_import_air_masters.partner_name IS '代理店';
COMMENT ON COLUMN t_import_air_masters.modified_flight_number IS '変更後フライト番号';
COMMENT ON COLUMN t_import_air_masters.modified_departure_date IS '変更後出発日';
COMMENT ON COLUMN t_import_air_masters.modified_destination IS '変更後到着地';
COMMENT ON COLUMN t_import_air_masters.source_master_id IS '基幹システムマスターID';
COMMENT ON COLUMN t_import_air_masters.prepare_declaration_status IS '予備申告状態';
COMMENT ON COLUMN t_import_air_masters.created_at IS '作成日時';
COMMENT ON COLUMN t_import_air_masters.updated_at IS '更新日時';

CREATE TABLE t_import_air_houses (
    import_air_house_id SERIAL PRIMARY KEY,
    import_air_master_id INTEGER NOT NULL REFERENCES t_import_air_masters(import_air_master_id),
    house_number VARCHAR(30) NOT NULL,
    barcode_number VARCHAR NOT NULL,
    house_status house_status_enum NOT NULL DEFAULT 'NOT_STARTED',
    cargo_status cargo_status_enum NOT NULL DEFAULT 'PENDING_INBOUND',
    expected_cargo BIGINT NOT NULL DEFAULT 0,
    actual_cargo INTEGER NOT NULL DEFAULT 0,
    prepare_declaration_class TEXT,
    customs_suspend_reason VARCHAR(200),
    declaration_datetime TIMESTAMP(6) WITHOUT TIME ZONE,
    clearance_permit_date TIMESTAMP(6) WITHOUT TIME ZONE,
    description VARCHAR,
    weight DECIMAL(10,2),
    is_over BOOLEAN NOT NULL DEFAULT FALSE,
    is_short BOOLEAN NOT NULL DEFAULT FALSE,
    last_inventory_check_at TIMESTAMP(6) WITHOUT TIME ZONE,
    original_import_air_house_id INTEGER,
    source_house_id BIGINT NOT NULL,
    created_at TIMESTAMP(6) WITHOUT TIME ZONE NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
    updated_at TIMESTAMP(6) WITHOUT TIME ZONE NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
    UNIQUE(source_house_id)
);
COMMENT ON TABLE t_import_air_houses IS '航空輸入ハウス';
COMMENT ON COLUMN t_import_air_houses.import_air_house_id IS '航空輸入ハウスID';
COMMENT ON COLUMN t_import_air_houses.import_air_master_id IS '航空輸入マスターID';
COMMENT ON COLUMN t_import_air_houses.house_number IS 'ハウス番号';
COMMENT ON COLUMN t_import_air_houses.barcode_number IS 'バーコード番号';
COMMENT ON COLUMN t_import_air_houses.house_status IS 'ハウスステータス';
COMMENT ON COLUMN t_import_air_houses.cargo_status IS '貨物ステータス';
COMMENT ON COLUMN t_import_air_houses.expected_cargo IS '予定個数';
COMMENT ON COLUMN t_import_air_houses.actual_cargo IS '実個数';
COMMENT ON COLUMN t_import_air_houses.prepare_declaration_class IS '予備申告区分(1/2/3)';
COMMENT ON COLUMN t_import_air_houses.customs_suspend_reason IS '通関留め理由';
COMMENT ON COLUMN t_import_air_houses.declaration_datetime IS '申告日時';
COMMENT ON COLUMN t_import_air_houses.clearance_permit_date IS '通関許可日時';
COMMENT ON COLUMN t_import_air_houses.description IS '品名';
COMMENT ON COLUMN t_import_air_houses.weight IS '重量';
COMMENT ON COLUMN t_import_air_houses.is_over IS 'オーバー状態フラグ';
COMMENT ON COLUMN t_import_air_houses.is_short IS 'ショート状態フラグ';
COMMENT ON COLUMN t_import_air_houses.last_inventory_check_at IS '最終在庫確認日時';
COMMENT ON COLUMN t_import_air_houses.original_import_air_house_id IS '元航空輸入ハウスID';
COMMENT ON COLUMN t_import_air_houses.source_house_id IS '基幹システムハウスID';
COMMENT ON COLUMN t_import_air_houses.created_at IS '作成日時';
COMMENT ON COLUMN t_import_air_houses.updated_at IS '更新日時';

CREATE TABLE t_import_air_master_temps (
    import_air_temp_master_id SERIAL PRIMARY KEY,
    company_id INTEGER NOT NULL REFERENCES m_companies(company_id),
    warehouse_id INTEGER NOT NULL,
    user_id INTEGER NOT NULL REFERENCES m_users(user_id),
    number VARCHAR(50) NOT NULL,
    business_model_type business_model_type_enum NOT NULL,
    flight_number VARCHAR(10),
    departure_date DATE,
    arrival_date TIMESTAMP(6) WITHOUT TIME ZONE,
    origin VARCHAR(3),
    destination VARCHAR(3),
    drayage_date DATE,
    drayage_delivery VARCHAR(50),
    package_quantity INTEGER NOT NULL DEFAULT 0,
    declaration_reject_count BIGINT NOT NULL DEFAULT 0,
    partner_name VARCHAR,
    modified_flight_number VARCHAR(10),
    modified_departure_date DATE,
    modified_destination VARCHAR(3),
    source_master_id BIGINT NOT NULL,
    prepare_declaration_status VARCHAR(10) NOT NULL DEFAULT '',
    temp_status temp_status_enum NOT NULL DEFAULT 'TEMPORARY',
    imported_at TIMESTAMP(6) WITHOUT TIME ZONE NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
    expires_at TIMESTAMP(6) WITHOUT TIME ZONE,
    created_at TIMESTAMP(6) WITHOUT TIME ZONE NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
    updated_at TIMESTAMP(6) WITHOUT TIME ZONE NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
    UNIQUE(source_master_id)
);
COMMENT ON TABLE t_import_air_master_temps IS '航空輸入一時マスター';
COMMENT ON COLUMN t_import_air_master_temps.import_air_temp_master_id IS '航空輸入一時マスターID';
COMMENT ON COLUMN t_import_air_master_temps.company_id IS '企業ID';
COMMENT ON COLUMN t_import_air_master_temps.warehouse_id IS '蔵置場ID';
COMMENT ON COLUMN t_import_air_master_temps.user_id IS 'ユーザーID';
COMMENT ON COLUMN t_import_air_master_temps.number IS 'マスター番号';
COMMENT ON COLUMN t_import_air_master_temps.business_model_type IS '取引種別(B2B/B2C)';
COMMENT ON COLUMN t_import_air_master_temps.flight_number IS 'フライト番号';
COMMENT ON COLUMN t_import_air_master_temps.departure_date IS '出発日';
COMMENT ON COLUMN t_import_air_master_temps.arrival_date IS '到着日';
COMMENT ON COLUMN t_import_air_master_temps.origin IS '出発地';
COMMENT ON COLUMN t_import_air_master_temps.destination IS '到着地';
COMMENT ON COLUMN t_import_air_master_temps.drayage_date IS '横持日';
COMMENT ON COLUMN t_import_air_master_temps.drayage_delivery IS '横持便';
COMMENT ON COLUMN t_import_air_master_temps.package_quantity IS '外装個数';
COMMENT ON COLUMN t_import_air_master_temps.declaration_reject_count IS '申告NG件数';
COMMENT ON COLUMN t_import_air_master_temps.partner_name IS '代理店';
COMMENT ON COLUMN t_import_air_master_temps.modified_flight_number IS '変更後フライト番号';
COMMENT ON COLUMN t_import_air_master_temps.modified_departure_date IS '変更後出発日';
COMMENT ON COLUMN t_import_air_master_temps.modified_destination IS '変更後到着地';
COMMENT ON COLUMN t_import_air_master_temps.source_master_id IS '基幹システムマスターID';
COMMENT ON COLUMN t_import_air_master_temps.prepare_declaration_status IS '予備申告状態';
COMMENT ON COLUMN t_import_air_master_temps.temp_status IS '一時状態';
COMMENT ON COLUMN t_import_air_master_temps.imported_at IS 'インポート日時';
COMMENT ON COLUMN t_import_air_master_temps.expires_at IS '有効期限';
COMMENT ON COLUMN t_import_air_master_temps.created_at IS '作成日時';
COMMENT ON COLUMN t_import_air_master_temps.updated_at IS '更新日時';

CREATE TABLE t_import_air_house_temps (
    import_air_temp_house_id SERIAL PRIMARY KEY,
    import_air_temp_master_id INTEGER NOT NULL REFERENCES t_import_air_master_temps(import_air_temp_master_id),
    house_number VARCHAR(30) NOT NULL,
    barcode_number VARCHAR NOT NULL,
    house_status house_status_enum NOT NULL DEFAULT 'NOT_STARTED',
    cargo_status cargo_status_enum NOT NULL DEFAULT 'PENDING_INBOUND',
    expected_cargo BIGINT NOT NULL DEFAULT 0,
    actual_cargo INTEGER NOT NULL DEFAULT 0,
    prepare_declaration_class TEXT,
    customs_suspend_reason VARCHAR(200),
    declaration_datetime TIMESTAMP(6) WITHOUT TIME ZONE,
    clearance_permit_date TIMESTAMP(6) WITHOUT TIME ZONE,
    description VARCHAR,
    weight DECIMAL(10,2),
    is_over BOOLEAN NOT NULL DEFAULT FALSE,
    is_short BOOLEAN NOT NULL DEFAULT FALSE,
    source_house_id BIGINT NOT NULL,
    created_at TIMESTAMP(6) WITHOUT TIME ZONE NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
    updated_at TIMESTAMP(6) WITHOUT TIME ZONE NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
    UNIQUE(source_house_id)
);
COMMENT ON TABLE t_import_air_house_temps IS '航空輸入一時ハウス';
COMMENT ON COLUMN t_import_air_house_temps.import_air_temp_house_id IS '航空輸入一時ハウスID';
COMMENT ON COLUMN t_import_air_house_temps.import_air_temp_master_id IS '航空輸入一時マスターID';
COMMENT ON COLUMN t_import_air_house_temps.house_number IS 'ハウス番号';
COMMENT ON COLUMN t_import_air_house_temps.barcode_number IS 'バーコード番号';
COMMENT ON COLUMN t_import_air_house_temps.house_status IS 'ハウスステータス';
COMMENT ON COLUMN t_import_air_house_temps.cargo_status IS '貨物ステータス';
COMMENT ON COLUMN t_import_air_house_temps.expected_cargo IS '予定個数';
COMMENT ON COLUMN t_import_air_house_temps.actual_cargo IS '実個数';
COMMENT ON COLUMN t_import_air_house_temps.prepare_declaration_class IS '予備申告区分(1/2/3)';
COMMENT ON COLUMN t_import_air_house_temps.customs_suspend_reason IS '通関留め理由';
COMMENT ON COLUMN t_import_air_house_temps.declaration_datetime IS '申告日時';
COMMENT ON COLUMN t_import_air_house_temps.clearance_permit_date IS '通関許可日時';
COMMENT ON COLUMN t_import_air_house_temps.description IS '品名';
COMMENT ON COLUMN t_import_air_house_temps.weight IS '重量';
COMMENT ON COLUMN t_import_air_house_temps.is_over IS 'オーバー状態フラグ';
COMMENT ON COLUMN t_import_air_house_temps.is_short IS 'ショート状態フラグ';
COMMENT ON COLUMN t_import_air_house_temps.source_house_id IS '基幹システムハウスID';
COMMENT ON COLUMN t_import_air_house_temps.created_at IS '作成日時';
COMMENT ON COLUMN t_import_air_house_temps.updated_at IS '更新日時';

-- ============================================================================
-- 【3】海上輸入貨物管理のテーブル
-- ============================================================================

CREATE TABLE t_import_sea_masters (
    import_sea_master_id SERIAL PRIMARY KEY,
    company_id INTEGER NOT NULL REFERENCES m_companies(company_id),
    warehouse_id INTEGER NOT NULL,
    drayage_company_id INTEGER,
    number VARCHAR(50) NOT NULL,
    business_model_type business_model_type_enum NOT NULL,
    vessel_name VARCHAR(100),
    voyage_number VARCHAR(50),
    departure_date DATE,
    arrival_date DATE,
    origin VARCHAR(3),
    destination VARCHAR(3),
    drayage_date DATE,
    package_quantity INTEGER NOT NULL DEFAULT 0,
    declaration_reject_count BIGINT NOT NULL DEFAULT 0,
    partner_name VARCHAR,
    source_master_id BIGINT NOT NULL,
    prepare_declaration_status VARCHAR(10) NOT NULL DEFAULT '',
    created_at TIMESTAMP(6) WITHOUT TIME ZONE NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
    updated_at TIMESTAMP(6) WITHOUT TIME ZONE NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
    UNIQUE(company_id, number),
    UNIQUE(source_master_id)
);
COMMENT ON TABLE t_import_sea_masters IS '海上輸入マスター';
COMMENT ON COLUMN t_import_sea_masters.import_sea_master_id IS '海上輸入マスターID';
COMMENT ON COLUMN t_import_sea_masters.company_id IS '企業ID';
COMMENT ON COLUMN t_import_sea_masters.warehouse_id IS '蔵置場ID';
COMMENT ON COLUMN t_import_sea_masters.drayage_company_id IS 'ドレージ会社ID';
COMMENT ON COLUMN t_import_sea_masters.number IS 'マスター番号';
COMMENT ON COLUMN t_import_sea_masters.business_model_type IS '取引種別(B2B/B2C)';
COMMENT ON COLUMN t_import_sea_masters.vessel_name IS '船舶名';
COMMENT ON COLUMN t_import_sea_masters.voyage_number IS '航海番号';
COMMENT ON COLUMN t_import_sea_masters.departure_date IS '出発日';
COMMENT ON COLUMN t_import_sea_masters.arrival_date IS '到着日';
COMMENT ON COLUMN t_import_sea_masters.origin IS '出発港';
COMMENT ON COLUMN t_import_sea_masters.destination IS '到着港';
COMMENT ON COLUMN t_import_sea_masters.drayage_date IS 'ドレージ日';
COMMENT ON COLUMN t_import_sea_masters.package_quantity IS '外装個数';
COMMENT ON COLUMN t_import_sea_masters.declaration_reject_count IS '申告NG件数';
COMMENT ON COLUMN t_import_sea_masters.partner_name IS '代理店';
COMMENT ON COLUMN t_import_sea_masters.source_master_id IS '基幹システムマスターID';
COMMENT ON COLUMN t_import_sea_masters.prepare_declaration_status IS '予備申告状態';
COMMENT ON COLUMN t_import_sea_masters.created_at IS '作成日時';
COMMENT ON COLUMN t_import_sea_masters.updated_at IS '更新日時';

CREATE TABLE t_import_sea_houses (
    import_sea_house_id SERIAL PRIMARY KEY,
    import_sea_master_id INTEGER NOT NULL REFERENCES t_import_sea_masters(import_sea_master_id),
    house_number VARCHAR(30) NOT NULL,
    barcode_number VARCHAR NOT NULL,
    house_status house_status_enum NOT NULL DEFAULT 'NOT_STARTED',
    cargo_status cargo_status_enum NOT NULL DEFAULT 'PENDING_INBOUND',
    expected_cargo BIGINT NOT NULL DEFAULT 0,
    actual_cargo INTEGER NOT NULL DEFAULT 0,
    prepare_declaration_class TEXT,
    customs_suspend_reason VARCHAR(200),
    declaration_datetime TIMESTAMP(6) WITHOUT TIME ZONE,
    clearance_permit_date TIMESTAMP(6) WITHOUT TIME ZONE,
    description VARCHAR,
    weight DECIMAL(10,2),
    is_over BOOLEAN NOT NULL DEFAULT FALSE,
    is_short BOOLEAN NOT NULL DEFAULT FALSE,
    last_inventory_check_at TIMESTAMP(6) WITHOUT TIME ZONE,
    original_import_sea_house_id INTEGER,
    source_house_id BIGINT NOT NULL,
    created_at TIMESTAMP(6) WITHOUT TIME ZONE NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
    updated_at TIMESTAMP(6) WITHOUT TIME ZONE NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
    UNIQUE(source_house_id)
);
COMMENT ON TABLE t_import_sea_houses IS '海上輸入ハウス';
COMMENT ON COLUMN t_import_sea_houses.import_sea_house_id IS '海上輸入ハウスID';
COMMENT ON COLUMN t_import_sea_houses.import_sea_master_id IS '海上輸入マスターID';
COMMENT ON COLUMN t_import_sea_houses.house_number IS 'ハウス番号';
COMMENT ON COLUMN t_import_sea_houses.barcode_number IS 'バーコード番号';
COMMENT ON COLUMN t_import_sea_houses.house_status IS 'ハウスステータス';
COMMENT ON COLUMN t_import_sea_houses.cargo_status IS '貨物ステータス';
COMMENT ON COLUMN t_import_sea_houses.expected_cargo IS '予定個数';
COMMENT ON COLUMN t_import_sea_houses.actual_cargo IS '実個数';
COMMENT ON COLUMN t_import_sea_houses.prepare_declaration_class IS '予備申告区分(1/2/3)';
COMMENT ON COLUMN t_import_sea_houses.customs_suspend_reason IS '通関留め理由';
COMMENT ON COLUMN t_import_sea_houses.declaration_datetime IS '申告日時';
COMMENT ON COLUMN t_import_sea_houses.clearance_permit_date IS '通関許可日時';
COMMENT ON COLUMN t_import_sea_houses.description IS '品名';
COMMENT ON COLUMN t_import_sea_houses.weight IS '重量';
COMMENT ON COLUMN t_import_sea_houses.is_over IS 'オーバー状態フラグ';
COMMENT ON COLUMN t_import_sea_houses.is_short IS 'ショート状態フラグ';
COMMENT ON COLUMN t_import_sea_houses.last_inventory_check_at IS '最終在庫確認日時';
COMMENT ON COLUMN t_import_sea_houses.original_import_sea_house_id IS '元海上輸入ハウスID';
COMMENT ON COLUMN t_import_sea_houses.source_house_id IS '基幹システムハウスID';
COMMENT ON COLUMN t_import_sea_houses.created_at IS '作成日時';
COMMENT ON COLUMN t_import_sea_houses.updated_at IS '更新日時';

CREATE TABLE t_import_sea_master_temps (
    import_sea_temp_master_id SERIAL PRIMARY KEY,
    company_id INTEGER NOT NULL REFERENCES m_companies(company_id),
    warehouse_id INTEGER NOT NULL,
    user_id INTEGER NOT NULL REFERENCES m_users(user_id),
    drayage_company_id VARCHAR(10),
    number VARCHAR(50) NOT NULL,
    business_model_type business_model_type_enum NOT NULL,
    vessel_name VARCHAR(100),
    voyage_number VARCHAR(50),
    departure_date DATE,
    arrival_date DATE,
    origin VARCHAR(3),
    destination VARCHAR(3),
    drayage_date DATE,
    package_quantity INTEGER NOT NULL DEFAULT 0,
    declaration_reject_count BIGINT NOT NULL DEFAULT 0,
    partner_name VARCHAR,
    source_master_id BIGINT NOT NULL,
    prepare_declaration_status VARCHAR(10) NOT NULL DEFAULT '',
    temp_status temp_status_enum NOT NULL DEFAULT 'TEMPORARY',
    imported_at TIMESTAMP(6) WITHOUT TIME ZONE NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
    expires_at TIMESTAMP(6) WITHOUT TIME ZONE,
    created_at TIMESTAMP(6) WITHOUT TIME ZONE NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
    updated_at TIMESTAMP(6) WITHOUT TIME ZONE NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
    UNIQUE(source_master_id)
);
COMMENT ON TABLE t_import_sea_master_temps IS '海上輸入一時マスター';
COMMENT ON COLUMN t_import_sea_master_temps.import_sea_temp_master_id IS '海上輸入一時マスターID';
COMMENT ON COLUMN t_import_sea_master_temps.company_id IS '企業ID';
COMMENT ON COLUMN t_import_sea_master_temps.warehouse_id IS '蔵置場ID';
COMMENT ON COLUMN t_import_sea_master_temps.user_id IS 'ユーザーID';
COMMENT ON COLUMN t_import_sea_master_temps.drayage_company_id IS 'ドレージ会社ID';
COMMENT ON COLUMN t_import_sea_master_temps.number IS 'マスター番号';
COMMENT ON COLUMN t_import_sea_master_temps.business_model_type IS '取引種別(B2B/B2C)';
COMMENT ON COLUMN t_import_sea_master_temps.vessel_name IS '船舶名';
COMMENT ON COLUMN t_import_sea_master_temps.voyage_number IS '航海番号';
COMMENT ON COLUMN t_import_sea_master_temps.departure_date IS '出発日';
COMMENT ON COLUMN t_import_sea_master_temps.arrival_date IS '到着日';
COMMENT ON COLUMN t_import_sea_master_temps.origin IS '出発港';
COMMENT ON COLUMN t_import_sea_master_temps.destination IS '到着港';
COMMENT ON COLUMN t_import_sea_master_temps.drayage_date IS 'ドレージ日';
COMMENT ON COLUMN t_import_sea_master_temps.package_quantity IS '外装個数';
COMMENT ON COLUMN t_import_sea_master_temps.declaration_reject_count IS '申告NG件数';
COMMENT ON COLUMN t_import_sea_master_temps.partner_name IS '代理店';
COMMENT ON COLUMN t_import_sea_master_temps.source_master_id IS '基幹システムマスターID';
COMMENT ON COLUMN t_import_sea_master_temps.prepare_declaration_status IS '予備申告状態';
COMMENT ON COLUMN t_import_sea_master_temps.temp_status IS '一時状態';
COMMENT ON COLUMN t_import_sea_master_temps.imported_at IS 'インポート日時';
COMMENT ON COLUMN t_import_sea_master_temps.expires_at IS '有効期限';
COMMENT ON COLUMN t_import_sea_master_temps.created_at IS '作成日時';
COMMENT ON COLUMN t_import_sea_master_temps.updated_at IS '更新日時';

CREATE TABLE t_import_sea_house_temps (
    import_sea_temp_house_id SERIAL PRIMARY KEY,
    import_sea_temp_master_id INTEGER NOT NULL REFERENCES t_import_sea_master_temps(import_sea_temp_master_id),
    house_number VARCHAR(30) NOT NULL,
    barcode_number VARCHAR NOT NULL,
    house_status house_status_enum NOT NULL DEFAULT 'NOT_STARTED',
    cargo_status cargo_status_enum NOT NULL DEFAULT 'PENDING_INBOUND',
    expected_cargo BIGINT NOT NULL DEFAULT 0,
    actual_cargo INTEGER NOT NULL DEFAULT 0,
    prepare_declaration_class TEXT,
    customs_suspend_reason VARCHAR(200),
    declaration_datetime TIMESTAMP(6) WITHOUT TIME ZONE,
    clearance_permit_date TIMESTAMP(6) WITHOUT TIME ZONE,
    description VARCHAR,
    weight DECIMAL(10,2),
    is_over BOOLEAN NOT NULL DEFAULT FALSE,
    is_short BOOLEAN NOT NULL DEFAULT FALSE,
    source_house_id BIGINT NOT NULL,
    created_at TIMESTAMP(6) WITHOUT TIME ZONE NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
    updated_at TIMESTAMP(6) WITHOUT TIME ZONE NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
    UNIQUE(source_house_id)
);
COMMENT ON TABLE t_import_sea_house_temps IS '海上輸入一時ハウス';
COMMENT ON COLUMN t_import_sea_house_temps.import_sea_temp_house_id IS '海上輸入一時ハウスID';
COMMENT ON COLUMN t_import_sea_house_temps.import_sea_temp_master_id IS '海上輸入一時マスターID';
COMMENT ON COLUMN t_import_sea_house_temps.house_number IS 'ハウス番号';
COMMENT ON COLUMN t_import_sea_house_temps.barcode_number IS 'バーコード番号';
COMMENT ON COLUMN t_import_sea_house_temps.house_status IS 'ハウスステータス';
COMMENT ON COLUMN t_import_sea_house_temps.cargo_status IS '貨物ステータス';
COMMENT ON COLUMN t_import_sea_house_temps.expected_cargo IS '予定個数';
COMMENT ON COLUMN t_import_sea_house_temps.actual_cargo IS '実個数';
COMMENT ON COLUMN t_import_sea_house_temps.prepare_declaration_class IS '予備申告区分(1/2/3)';
COMMENT ON COLUMN t_import_sea_house_temps.customs_suspend_reason IS '通関留め理由';
COMMENT ON COLUMN t_import_sea_house_temps.declaration_datetime IS '申告日時';
COMMENT ON COLUMN t_import_sea_house_temps.clearance_permit_date IS '通関許可日時';
COMMENT ON COLUMN t_import_sea_house_temps.description IS '品名';
COMMENT ON COLUMN t_import_sea_house_temps.weight IS '重量';
COMMENT ON COLUMN t_import_sea_house_temps.is_over IS 'オーバー状態フラグ';
COMMENT ON COLUMN t_import_sea_house_temps.is_short IS 'ショート状態フラグ';
COMMENT ON COLUMN t_import_sea_house_temps.source_house_id IS '基幹システムハウスID';
COMMENT ON COLUMN t_import_sea_house_temps.created_at IS '作成日時';
COMMENT ON COLUMN t_import_sea_house_temps.updated_at IS '更新日時';

-- ============================================================================
-- 【4】航空スキャン作業管理のテーブル
-- ============================================================================

CREATE TABLE t_import_air_scan_sessions (
    import_air_scan_session_id SERIAL PRIMARY KEY,
    import_air_master_id INTEGER NOT NULL REFERENCES t_import_air_masters(import_air_master_id),
    user_id INTEGER NOT NULL REFERENCES m_users(user_id),
    status VARCHAR(30) NOT NULL,
    scan_type VARCHAR(20) NOT NULL CHECK (scan_type IN ('INBOUND', 'OUTBOUND', 'INVENTORY')),
    total_cargo INTEGER NOT NULL DEFAULT 0,
    scanned_cargo INTEGER NOT NULL DEFAULT 0,
    started_at TIMESTAMP(6) WITHOUT TIME ZONE NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
    completed_at TIMESTAMP(6) WITHOUT TIME ZONE,
    UNIQUE(import_air_master_id)
);
COMMENT ON TABLE t_import_air_scan_sessions IS '航空スキャンセッション管理';
COMMENT ON COLUMN t_import_air_scan_sessions.import_air_scan_session_id IS '航空スキャンセッションID';
COMMENT ON COLUMN t_import_air_scan_sessions.import_air_master_id IS '航空輸入マスターID';
COMMENT ON COLUMN t_import_air_scan_sessions.user_id IS 'ユーザーID';
COMMENT ON COLUMN t_import_air_scan_sessions.status IS 'ステータス';
COMMENT ON COLUMN t_import_air_scan_sessions.scan_type IS 'スキャンタイプ(INBOUND|OUTBOUND|INVENTORY)';
COMMENT ON COLUMN t_import_air_scan_sessions.total_cargo IS '総貨物数';
COMMENT ON COLUMN t_import_air_scan_sessions.scanned_cargo IS 'スキャン済み貨物数';
COMMENT ON COLUMN t_import_air_scan_sessions.started_at IS '開始日時';
COMMENT ON COLUMN t_import_air_scan_sessions.completed_at IS '完了日時';

CREATE TABLE t_import_air_scan_records (
    import_air_scan_record_id SERIAL PRIMARY KEY,
    import_air_scan_session_id INTEGER NOT NULL REFERENCES t_import_air_scan_sessions(import_air_scan_session_id),
    import_air_house_id INTEGER NOT NULL REFERENCES t_import_air_houses(import_air_house_id),
    user_id INTEGER NOT NULL REFERENCES m_users(user_id),
    device_id VARCHAR(50) NOT NULL,
    scanned_at TIMESTAMP(6) WITHOUT TIME ZONE NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
    status VARCHAR(30) NOT NULL,
    quantity INTEGER NOT NULL DEFAULT 1
);
COMMENT ON TABLE t_import_air_scan_records IS '航空スキャン記録';
COMMENT ON COLUMN t_import_air_scan_records.import_air_scan_record_id IS '航空スキャン記録ID';
COMMENT ON COLUMN t_import_air_scan_records.import_air_scan_session_id IS '航空スキャンセッションID';
COMMENT ON COLUMN t_import_air_scan_records.import_air_house_id IS '航空輸入ハウスID';
COMMENT ON COLUMN t_import_air_scan_records.user_id IS 'ユーザーID';
COMMENT ON COLUMN t_import_air_scan_records.device_id IS 'デバイスID';
COMMENT ON COLUMN t_import_air_scan_records.scanned_at IS 'スキャン日時';
COMMENT ON COLUMN t_import_air_scan_records.status IS 'ステータス';
COMMENT ON COLUMN t_import_air_scan_records.quantity IS '個数';

CREATE TABLE t_import_air_inventory_scan_sessions (
    import_air_inventory_scan_session_id SERIAL PRIMARY KEY,
    warehouse_id INTEGER NOT NULL REFERENCES m_warehouses(warehouse_id),
    user_id INTEGER NOT NULL REFERENCES m_users(user_id),
    status VARCHAR(30) NOT NULL,
    total_cargo INTEGER NOT NULL DEFAULT 0,
    scanned_cargo INTEGER NOT NULL DEFAULT 0,
    total_scanned INTEGER NOT NULL DEFAULT 0,
    matched_count INTEGER NOT NULL DEFAULT 0,
    missing_count INTEGER NOT NULL DEFAULT 0,
    unknown_count INTEGER NOT NULL DEFAULT 0,
    started_at TIMESTAMP(6) WITHOUT TIME ZONE NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
    completed_at TIMESTAMP(6) WITHOUT TIME ZONE,
    UNIQUE(warehouse_id)
);
COMMENT ON TABLE t_import_air_inventory_scan_sessions IS '航空在庫スキャンセッション管理';
COMMENT ON COLUMN t_import_air_inventory_scan_sessions.import_air_inventory_scan_session_id IS '航空在庫スキャンセッションID';
COMMENT ON COLUMN t_import_air_inventory_scan_sessions.warehouse_id IS '蔵置場ID';
COMMENT ON COLUMN t_import_air_inventory_scan_sessions.user_id IS 'ユーザーID';
COMMENT ON COLUMN t_import_air_inventory_scan_sessions.status IS 'ステータス';
COMMENT ON COLUMN t_import_air_inventory_scan_sessions.total_cargo IS '総貨物数';
COMMENT ON COLUMN t_import_air_inventory_scan_sessions.scanned_cargo IS 'スキャン済み貨物数';
COMMENT ON COLUMN t_import_air_inventory_scan_sessions.total_scanned IS 'スキャン総数';
COMMENT ON COLUMN t_import_air_inventory_scan_sessions.matched_count IS '一致数';
COMMENT ON COLUMN t_import_air_inventory_scan_sessions.missing_count IS '不足数';
COMMENT ON COLUMN t_import_air_inventory_scan_sessions.unknown_count IS '不明数';
COMMENT ON COLUMN t_import_air_inventory_scan_sessions.started_at IS '開始日時';
COMMENT ON COLUMN t_import_air_inventory_scan_sessions.completed_at IS '完了日時';

CREATE TABLE t_import_air_inventory_scan_records (
    import_air_inventory_scan_record_id SERIAL PRIMARY KEY,
    import_air_inventory_scan_session_id INTEGER NOT NULL REFERENCES t_import_air_inventory_scan_sessions(import_air_inventory_scan_session_id),
    import_air_house_id INTEGER NOT NULL REFERENCES t_import_air_houses(import_air_house_id),
    user_id INTEGER NOT NULL REFERENCES m_users(user_id),
    device_id VARCHAR(50) NOT NULL,
    scanned_at TIMESTAMP(6) WITHOUT TIME ZONE NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
    status VARCHAR(30) NOT NULL,
    quantity INTEGER NOT NULL DEFAULT 1
);
COMMENT ON TABLE t_import_air_inventory_scan_records IS '航空在庫スキャン記録';
COMMENT ON COLUMN t_import_air_inventory_scan_records.import_air_inventory_scan_record_id IS '航空在庫スキャン記録ID';
COMMENT ON COLUMN t_import_air_inventory_scan_records.import_air_inventory_scan_session_id IS '航空在庫スキャンセッションID';
COMMENT ON COLUMN t_import_air_inventory_scan_records.import_air_house_id IS '航空輸入ハウスID';
COMMENT ON COLUMN t_import_air_inventory_scan_records.user_id IS 'ユーザーID';
COMMENT ON COLUMN t_import_air_inventory_scan_records.device_id IS 'デバイスID';
COMMENT ON COLUMN t_import_air_inventory_scan_records.scanned_at IS 'スキャン日時';
COMMENT ON COLUMN t_import_air_inventory_scan_records.status IS 'ステータス';
COMMENT ON COLUMN t_import_air_inventory_scan_records.quantity IS '個数';

-- ============================================================================
-- 【5】海上スキャン作業管理のテーブル
-- ============================================================================

CREATE TABLE t_import_sea_scan_sessions (
    import_sea_scan_session_id SERIAL PRIMARY KEY,
    import_sea_master_id INTEGER NOT NULL REFERENCES t_import_sea_masters(import_sea_master_id),
    user_id INTEGER NOT NULL REFERENCES m_users(user_id),
    status VARCHAR(30) NOT NULL,
    scan_type VARCHAR(20) NOT NULL CHECK (scan_type IN ('INBOUND', 'OUTBOUND', 'INVENTORY')),
    total_cargo INTEGER NOT NULL DEFAULT 0,
    scanned_cargo INTEGER NOT NULL DEFAULT 0,
    started_at TIMESTAMP(6) WITHOUT TIME ZONE NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
    completed_at TIMESTAMP(6) WITHOUT TIME ZONE,
    UNIQUE(import_sea_master_id)
);
COMMENT ON TABLE t_import_sea_scan_sessions IS '海上スキャンセッション管理';
COMMENT ON COLUMN t_import_sea_scan_sessions.import_sea_scan_session_id IS '海上スキャンセッションID';
COMMENT ON COLUMN t_import_sea_scan_sessions.import_sea_master_id IS '海上輸入マスターID';
COMMENT ON COLUMN t_import_sea_scan_sessions.user_id IS 'ユーザーID';
COMMENT ON COLUMN t_import_sea_scan_sessions.status IS 'ステータス';
COMMENT ON COLUMN t_import_sea_scan_sessions.scan_type IS 'スキャンタイプ(INBOUND|OUTBOUND|INVENTORY)';
COMMENT ON COLUMN t_import_sea_scan_sessions.total_cargo IS '総貨物数';
COMMENT ON COLUMN t_import_sea_scan_sessions.scanned_cargo IS 'スキャン済み貨物数';
COMMENT ON COLUMN t_import_sea_scan_sessions.started_at IS '開始日時';
COMMENT ON COLUMN t_import_sea_scan_sessions.completed_at IS '完了日時';

CREATE TABLE t_import_sea_scan_records (
    import_sea_scan_record_id SERIAL PRIMARY KEY,
    import_sea_scan_session_id INTEGER NOT NULL REFERENCES t_import_sea_scan_sessions(import_sea_scan_session_id),
    import_sea_house_id INTEGER NOT NULL REFERENCES t_import_sea_houses(import_sea_house_id),
    user_id INTEGER NOT NULL REFERENCES m_users(user_id),
    device_id VARCHAR(50) NOT NULL,
    scanned_at TIMESTAMP(6) WITHOUT TIME ZONE NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
    status VARCHAR(30) NOT NULL,
    quantity INTEGER NOT NULL DEFAULT 1
);
COMMENT ON TABLE t_import_sea_scan_records IS '海上スキャン記録';
COMMENT ON COLUMN t_import_sea_scan_records.import_sea_scan_record_id IS '海上スキャン記録ID';
COMMENT ON COLUMN t_import_sea_scan_records.import_sea_scan_session_id IS '海上スキャンセッションID';
COMMENT ON COLUMN t_import_sea_scan_records.import_sea_house_id IS '海上輸入ハウスID';
COMMENT ON COLUMN t_import_sea_scan_records.user_id IS 'ユーザーID';
COMMENT ON COLUMN t_import_sea_scan_records.device_id IS 'デバイスID';
COMMENT ON COLUMN t_import_sea_scan_records.scanned_at IS 'スキャン日時';
COMMENT ON COLUMN t_import_sea_scan_records.status IS 'ステータス';
COMMENT ON COLUMN t_import_sea_scan_records.quantity IS '個数';

CREATE TABLE t_import_sea_inventory_scan_sessions (
    import_sea_inventory_scan_session_id SERIAL PRIMARY KEY,
    warehouse_id INTEGER NOT NULL REFERENCES m_warehouses(warehouse_id),
    user_id INTEGER NOT NULL REFERENCES m_users(user_id),
    status VARCHAR(30) NOT NULL,
    total_cargo INTEGER NOT NULL DEFAULT 0,
    scanned_cargo INTEGER NOT NULL DEFAULT 0,
    total_scanned INTEGER NOT NULL DEFAULT 0,
    matched_count INTEGER NOT NULL DEFAULT 0,
    missing_count INTEGER NOT NULL DEFAULT 0,
    unknown_count INTEGER NOT NULL DEFAULT 0,
    started_at TIMESTAMP(6) WITHOUT TIME ZONE NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
    completed_at TIMESTAMP(6) WITHOUT TIME ZONE,
    UNIQUE(warehouse_id)
);
COMMENT ON TABLE t_import_sea_inventory_scan_sessions IS '海上在庫スキャンセッション管理';
COMMENT ON COLUMN t_import_sea_inventory_scan_sessions.import_sea_inventory_scan_session_id IS '海上在庫スキャンセッションID';
COMMENT ON COLUMN t_import_sea_inventory_scan_sessions.warehouse_id IS '蔵置場ID';
COMMENT ON COLUMN t_import_sea_inventory_scan_sessions.user_id IS 'ユーザーID';
COMMENT ON COLUMN t_import_sea_inventory_scan_sessions.status IS 'ステータス';
COMMENT ON COLUMN t_import_sea_inventory_scan_sessions.total_cargo IS '総貨物数';
COMMENT ON COLUMN t_import_sea_inventory_scan_sessions.scanned_cargo IS 'スキャン済み貨物数';
COMMENT ON COLUMN t_import_sea_inventory_scan_sessions.total_scanned IS 'スキャン総数';
COMMENT ON COLUMN t_import_sea_inventory_scan_sessions.matched_count IS '一致数';
COMMENT ON COLUMN t_import_sea_inventory_scan_sessions.missing_count IS '不足数';
COMMENT ON COLUMN t_import_sea_inventory_scan_sessions.unknown_count IS '不明数';
COMMENT ON COLUMN t_import_sea_inventory_scan_sessions.started_at IS '開始日時';
COMMENT ON COLUMN t_import_sea_inventory_scan_sessions.completed_at IS '完了日時';

CREATE TABLE t_import_sea_inventory_scan_records (
    import_sea_inventory_scan_record_id SERIAL PRIMARY KEY,
    import_sea_inventory_scan_session_id INTEGER NOT NULL REFERENCES t_import_sea_inventory_scan_sessions(import_sea_inventory_scan_session_id),
    import_sea_house_id INTEGER NOT NULL REFERENCES t_import_sea_houses(import_sea_house_id),
    user_id INTEGER NOT NULL REFERENCES m_users(user_id),
    device_id VARCHAR(50) NOT NULL,
    scanned_at TIMESTAMP(6) WITHOUT TIME ZONE NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
    status VARCHAR(30) NOT NULL,
    quantity INTEGER NOT NULL DEFAULT 1
);
COMMENT ON TABLE t_import_sea_inventory_scan_records IS '海上在庫スキャン記録';
COMMENT ON COLUMN t_import_sea_inventory_scan_records.import_sea_inventory_scan_record_id IS '海上在庫スキャン記録ID';
COMMENT ON COLUMN t_import_sea_inventory_scan_records.import_sea_inventory_scan_session_id IS '海上在庫スキャンセッションID';
COMMENT ON COLUMN t_import_sea_inventory_scan_records.import_sea_house_id IS '海上輸入ハウスID';
COMMENT ON COLUMN t_import_sea_inventory_scan_records.user_id IS 'ユーザーID';
COMMENT ON COLUMN t_import_sea_inventory_scan_records.device_id IS 'デバイスID';
COMMENT ON COLUMN t_import_sea_inventory_scan_records.scanned_at IS 'スキャン日時';
COMMENT ON COLUMN t_import_sea_inventory_scan_records.status IS 'ステータス';
COMMENT ON COLUMN t_import_sea_inventory_scan_records.quantity IS '個数';

-- ============================================================================
-- 【6】NACCS連携のテーブル
-- ============================================================================

CREATE TABLE m_naccs_file_configs (
    naccs_file_config_id SERIAL PRIMARY KEY,
    naccs_code VARCHAR(10) NOT NULL CHECK (naccs_code IN ('HPK', 'OUT', 'IWI', 'BIA', 'IWS')),
    transaction_limit INTEGER NOT NULL DEFAULT 100,
    file_name_format VARCHAR(100) NOT NULL,
    file_format_spec TEXT
);
COMMENT ON TABLE m_naccs_file_configs IS 'NACCSファイル設定マスタ';
COMMENT ON COLUMN m_naccs_file_configs.naccs_file_config_id IS 'NACCSファイル設定ID';
COMMENT ON COLUMN m_naccs_file_configs.naccs_code IS 'NACCSコード(HPK/OUT/IWI/BIA/IWS)';
COMMENT ON COLUMN m_naccs_file_configs.transaction_limit IS 'トランザクション制限';
COMMENT ON COLUMN m_naccs_file_configs.file_name_format IS 'ファイル名フォーマット';
COMMENT ON COLUMN m_naccs_file_configs.file_format_spec IS 'ファイルフォーマット仕様';

CREATE TABLE t_naccs_files (
    naccs_file_id SERIAL PRIMARY KEY,
    naccs_file_config_id INTEGER NOT NULL REFERENCES m_naccs_file_configs(naccs_file_config_id),
    company_id INTEGER NOT NULL REFERENCES m_companies(company_id),
    user_id INTEGER NOT NULL REFERENCES m_users(user_id),
    file_type VARCHAR(10) NOT NULL CHECK (file_type IN ('HPK', 'OUT', 'IWI', 'BIA', 'IWS')),
    file_name VARCHAR(255) NOT NULL,
    created_at TIMESTAMP(6) WITHOUT TIME ZONE NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
    transaction_count INTEGER NOT NULL DEFAULT 0
);
COMMENT ON TABLE t_naccs_files IS 'NACCSファイル管理';
COMMENT ON COLUMN t_naccs_files.naccs_file_id IS 'NACCSファイルID';
COMMENT ON COLUMN t_naccs_files.naccs_file_config_id IS 'NACCSファイル設定ID';
COMMENT ON COLUMN t_naccs_files.company_id IS '企業ID';
COMMENT ON COLUMN t_naccs_files.user_id IS 'ユーザーID';
COMMENT ON COLUMN t_naccs_files.file_type IS 'ファイルタイプ(HPK/OUT/IWI/BIA/IWS)';
COMMENT ON COLUMN t_naccs_files.file_name IS 'ファイル名';
COMMENT ON COLUMN t_naccs_files.created_at IS '作成日時';
COMMENT ON COLUMN t_naccs_files.transaction_count IS 'トランザクション数';

CREATE TABLE t_import_air_naccs_transactions (
    import_air_naccs_transaction_id SERIAL PRIMARY KEY,
    naccs_file_id INTEGER NOT NULL REFERENCES t_naccs_files(naccs_file_id),
    import_air_house_id INTEGER NOT NULL REFERENCES t_import_air_houses(import_air_house_id)
);
COMMENT ON TABLE t_import_air_naccs_transactions IS '航空NACCSトランザクション';
COMMENT ON COLUMN t_import_air_naccs_transactions.import_air_naccs_transaction_id IS '航空NACCSトランザクションID';
COMMENT ON COLUMN t_import_air_naccs_transactions.naccs_file_id IS 'NACCSファイルID';
COMMENT ON COLUMN t_import_air_naccs_transactions.import_air_house_id IS '航空輸入ハウスID';

CREATE TABLE t_import_sea_naccs_transactions (
    import_sea_naccs_transaction_id SERIAL PRIMARY KEY,
    naccs_file_id INTEGER NOT NULL REFERENCES t_naccs_files(naccs_file_id),
    import_sea_house_id INTEGER NOT NULL REFERENCES t_import_sea_houses(import_sea_house_id)
);
COMMENT ON TABLE t_import_sea_naccs_transactions IS '海上NACCSトランザクション';
COMMENT ON COLUMN t_import_sea_naccs_transactions.import_sea_naccs_transaction_id IS '海上NACCSトランザクションID';
COMMENT ON COLUMN t_import_sea_naccs_transactions.naccs_file_id IS 'NACCSファイルID';
COMMENT ON COLUMN t_import_sea_naccs_transactions.import_sea_house_id IS '海上輸入ハウスID';

-- ============================================================================
-- 【7】貨物転送のテーブル
-- ============================================================================

CREATE TABLE t_import_air_cargo_transfers (
    import_air_cargo_transfer_id SERIAL PRIMARY KEY,
    import_air_master_id INTEGER NOT NULL REFERENCES t_import_air_masters(import_air_master_id),
    import_air_house_id INTEGER NOT NULL REFERENCES t_import_air_houses(import_air_house_id),
    source_master_id INTEGER NOT NULL,
    source_house_id INTEGER NOT NULL,
    carrier_id INTEGER NOT NULL REFERENCES m_carriers(carrier_id),
    transfer_date TIMESTAMP(6) WITHOUT TIME ZONE NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
    transfer_number VARCHAR(50),
    transfer_by VARCHAR(50),
    handling_type VARCHAR(20),
    CONSTRAINT uk_air_cargo_transfers_source UNIQUE (source_master_id, source_house_id)
);
COMMENT ON TABLE t_import_air_cargo_transfers IS '航空貨物転送';
COMMENT ON COLUMN t_import_air_cargo_transfers.import_air_cargo_transfer_id IS '航空貨物転送ID';
COMMENT ON COLUMN t_import_air_cargo_transfers.import_air_master_id IS '航空輸入マスターID';
COMMENT ON COLUMN t_import_air_cargo_transfers.import_air_house_id IS '航空輸入ハウスID';
COMMENT ON COLUMN t_import_air_cargo_transfers.carrier_id IS '運送業者ID';
COMMENT ON COLUMN t_import_air_cargo_transfers.transfer_date IS '出荷日時';
COMMENT ON COLUMN t_import_air_cargo_transfers.transfer_number IS '配送業者番号';
COMMENT ON COLUMN t_import_air_cargo_transfers.transfer_by IS '出荷作業者';
COMMENT ON COLUMN t_import_air_cargo_transfers.source_master_id IS '基幹システムマスターID';
COMMENT ON COLUMN t_import_air_cargo_transfers.source_house_id IS '基幹システムハウスID';
COMMENT ON COLUMN t_import_air_cargo_transfers.handling_type IS '仕分区分';

CREATE TABLE t_import_sea_cargo_transfers (
    import_sea_cargo_transfer_id SERIAL PRIMARY KEY,
    import_sea_master_id INTEGER NOT NULL REFERENCES t_import_sea_masters(import_sea_master_id),
    import_sea_house_id INTEGER NOT NULL REFERENCES t_import_sea_houses(import_sea_house_id),
    source_master_id INTEGER NOT NULL,
    source_house_id INTEGER NOT NULL,
    carrier_id INTEGER NOT NULL REFERENCES m_carriers(carrier_id),
    transfer_date TIMESTAMP(6) WITHOUT TIME ZONE NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
    transfer_number VARCHAR(50),
    transfer_by VARCHAR(50),
    handling_type VARCHAR(20),
    CONSTRAINT uk_sea_cargo_transfers_source UNIQUE (source_master_id, source_house_id)
);
COMMENT ON TABLE t_import_sea_cargo_transfers IS '海上貨物転送';
COMMENT ON COLUMN t_import_sea_cargo_transfers.import_sea_cargo_transfer_id IS '海上貨物転送ID';
COMMENT ON COLUMN t_import_sea_cargo_transfers.import_sea_master_id IS '海上輸入マスターID';
COMMENT ON COLUMN t_import_sea_cargo_transfers.import_sea_house_id IS '海上輸入ハウスID';
COMMENT ON COLUMN t_import_sea_cargo_transfers.carrier_id IS '運送業者ID';
COMMENT ON COLUMN t_import_sea_cargo_transfers.transfer_date IS '出荷日時';
COMMENT ON COLUMN t_import_sea_cargo_transfers.transfer_number IS '配送業者番号';
COMMENT ON COLUMN t_import_sea_cargo_transfers.transfer_by IS '出荷作業者';
COMMENT ON COLUMN t_import_sea_cargo_transfers.source_master_id IS '基幹システムマスターID';
COMMENT ON COLUMN t_import_sea_cargo_transfers.source_house_id IS '基幹システムハウスID';
COMMENT ON COLUMN t_import_sea_cargo_transfers.handling_type IS '仕分区分';

-- ============================================================================
-- 【8】文書・ログ管理のテーブル
-- ============================================================================

CREATE TABLE t_data_sync_logs (
    data_sync_log_id SERIAL PRIMARY KEY,
    company_id INTEGER NOT NULL REFERENCES m_companies(company_id),
    user_id INTEGER NOT NULL REFERENCES m_users(user_id),
    sync_type VARCHAR(50) NOT NULL,
    status VARCHAR(30) NOT NULL,
    records_processed INTEGER NOT NULL DEFAULT 0,
    records_failed INTEGER NOT NULL DEFAULT 0,
    started_at TIMESTAMP(6) WITHOUT TIME ZONE NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
    completed_at TIMESTAMP(6) WITHOUT TIME ZONE,
    related_table VARCHAR(50),
    related_id INTEGER,
    processing_details TEXT
);
COMMENT ON TABLE t_data_sync_logs IS 'データ同期ログ';
COMMENT ON COLUMN t_data_sync_logs.data_sync_log_id IS 'データ同期ログID';
COMMENT ON COLUMN t_data_sync_logs.company_id IS '企業ID';
COMMENT ON COLUMN t_data_sync_logs.user_id IS 'ユーザーID';
COMMENT ON COLUMN t_data_sync_logs.sync_type IS '同期種別';
COMMENT ON COLUMN t_data_sync_logs.status IS 'ステータス';
COMMENT ON COLUMN t_data_sync_logs.records_processed IS '処理済記録数';
COMMENT ON COLUMN t_data_sync_logs.records_failed IS '失敗記録数';
COMMENT ON COLUMN t_data_sync_logs.started_at IS '開始日時';
COMMENT ON COLUMN t_data_sync_logs.completed_at IS '完了日時';
COMMENT ON COLUMN t_data_sync_logs.related_table IS '関連テーブル';
COMMENT ON COLUMN t_data_sync_logs.related_id IS '関連レコードID';
COMMENT ON COLUMN t_data_sync_logs.processing_details IS '処理詳細';

CREATE TABLE t_notifications (
    notification_id SERIAL PRIMARY KEY,
    user_id INTEGER NOT NULL REFERENCES m_users(user_id),
    title VARCHAR(255) NOT NULL,
    message TEXT NOT NULL,
    notification_type VARCHAR(30) NOT NULL,
    related_entity_type VARCHAR(50),
    related_entity_id INTEGER,
    created_at TIMESTAMP(6) WITHOUT TIME ZONE NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
    is_read BOOLEAN NOT NULL DEFAULT FALSE
);
COMMENT ON TABLE t_notifications IS 'システム通知管理';
COMMENT ON COLUMN t_notifications.notification_id IS '通知ID';
COMMENT ON COLUMN t_notifications.user_id IS 'ユーザーID';
COMMENT ON COLUMN t_notifications.title IS 'タイトル';
COMMENT ON COLUMN t_notifications.message IS 'メッセージ';
COMMENT ON COLUMN t_notifications.notification_type IS '通知種別';
COMMENT ON COLUMN t_notifications.related_entity_type IS '関連エンティティタイプ';
COMMENT ON COLUMN t_notifications.related_entity_id IS '関連エンティティID';
COMMENT ON COLUMN t_notifications.created_at IS '作成日時';
COMMENT ON COLUMN t_notifications.is_read IS '既読フラグ';

CREATE TABLE t_external_documents (
    external_document_id SERIAL PRIMARY KEY,
    company_id INTEGER NOT NULL REFERENCES m_companies(company_id),
    document_type VARCHAR(50) NOT NULL,
    related_entity_id INTEGER NOT NULL,
    external_reference VARCHAR(255),
    created_at TIMESTAMP(6) WITHOUT TIME ZONE NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
    last_accessed_at TIMESTAMP(6) WITHOUT TIME ZONE
);
COMMENT ON TABLE t_external_documents IS '外部文書管理';
COMMENT ON COLUMN t_external_documents.external_document_id IS '外部文書ID';
COMMENT ON COLUMN t_external_documents.company_id IS '企業ID';
COMMENT ON COLUMN t_external_documents.document_type IS '文書タイプ';
COMMENT ON COLUMN t_external_documents.related_entity_id IS '関連エンティティID';
COMMENT ON COLUMN t_external_documents.external_reference IS '外部システム参照情報';
COMMENT ON COLUMN t_external_documents.created_at IS '作成日時';
COMMENT ON COLUMN t_external_documents.last_accessed_at IS '最終アクセス日時';

CREATE TABLE t_document_output_logs (
    document_output_log_id SERIAL PRIMARY KEY,
    user_id INTEGER NOT NULL REFERENCES m_users(user_id),
    external_document_id INTEGER NOT NULL REFERENCES t_external_documents(external_document_id),
    output_type VARCHAR(30) NOT NULL CHECK (output_type IN ('VIEW', 'PRINT', 'DOWNLOAD', 'EMAIL')),
    output_status output_status_enum NOT NULL,
    output_date TIMESTAMP(6) WITHOUT TIME ZONE NOT NULL DEFAULT CURRENT_TIMESTAMP(6)
);
COMMENT ON TABLE t_document_output_logs IS '文書出力ログ';
COMMENT ON COLUMN t_document_output_logs.document_output_log_id IS '文書出力ログID';
COMMENT ON COLUMN t_document_output_logs.user_id IS 'ユーザーID';
COMMENT ON COLUMN t_document_output_logs.external_document_id IS '外部文書ID';
COMMENT ON COLUMN t_document_output_logs.output_type IS '出力種類(VIEW/PRINT/DOWNLOAD/EMAIL)';
COMMENT ON COLUMN t_document_output_logs.output_status IS '出力ステータス(SUCCESS/FAILURE)';
COMMENT ON COLUMN t_document_output_logs.output_date IS '出力日時';

-- ============================================================================
-- インデックスの作成
-- ============================================================================

-- 【1】基本システム管理のインデックス
CREATE INDEX idx_m_warehouses_company_id ON m_warehouses(company_id);
CREATE INDEX idx_m_users_company_id ON m_users(company_id);
CREATE INDEX idx_m_users_current_warehouse_id ON m_users(current_warehouse_id);
CREATE INDEX idx_t_user_warehouse_access_user_id ON t_user_warehouse_access(user_id);
CREATE INDEX idx_t_user_warehouse_access_warehouse_id ON t_user_warehouse_access(warehouse_id);
CREATE INDEX idx_m_customs_brokers_company_id ON m_customs_brokers(company_id);

-- 【2】航空輸入貨物管理のインデックス
CREATE INDEX idx_t_import_air_masters_company_id ON t_import_air_masters(company_id);
CREATE INDEX idx_t_import_air_masters_warehouse_id ON t_import_air_masters(warehouse_id);
CREATE INDEX idx_t_import_air_masters_arrival_date ON t_import_air_masters(arrival_date);
CREATE INDEX idx_t_import_air_masters_source_master_id ON t_import_air_masters(source_master_id);
CREATE INDEX idx_t_import_air_houses_import_air_master_id ON t_import_air_houses(import_air_master_id);
CREATE INDEX idx_t_import_air_houses_barcode_number ON t_import_air_houses(barcode_number);
CREATE INDEX idx_t_import_air_houses_house_status ON t_import_air_houses(house_status);
CREATE INDEX idx_t_import_air_houses_cargo_status ON t_import_air_houses(cargo_status);
CREATE INDEX idx_t_import_air_houses_last_inventory_check_at ON t_import_air_houses(last_inventory_check_at);
CREATE INDEX idx_t_import_air_houses_source_house_id ON t_import_air_houses(source_house_id);

-- 【2】航空一時テーブルのインデックス
CREATE INDEX idx_t_import_air_master_temps_company_id ON t_import_air_master_temps(company_id);
CREATE INDEX idx_t_import_air_master_temps_warehouse_id ON t_import_air_master_temps(warehouse_id);
CREATE INDEX idx_t_import_air_master_temps_user_id ON t_import_air_master_temps(user_id);
CREATE INDEX idx_t_import_air_master_temps_temp_status ON t_import_air_master_temps(temp_status);
CREATE INDEX idx_t_import_air_master_temps_expires_at ON t_import_air_master_temps(expires_at);
CREATE INDEX idx_t_import_air_house_temps_import_air_temp_master_id ON t_import_air_house_temps(import_air_temp_master_id);
CREATE INDEX idx_t_import_air_house_temps_barcode_number ON t_import_air_house_temps(barcode_number);

-- 【3】海上輸入貨物管理のインデックス
CREATE INDEX idx_t_import_sea_masters_company_id ON t_import_sea_masters(company_id);
CREATE INDEX idx_t_import_sea_masters_warehouse_id ON t_import_sea_masters(warehouse_id);
CREATE INDEX idx_t_import_sea_masters_drayage_company_id ON t_import_sea_masters(drayage_company_id);
CREATE INDEX idx_t_import_sea_masters_arrival_date ON t_import_sea_masters(arrival_date);
CREATE INDEX idx_t_import_sea_masters_source_master_id ON t_import_sea_masters(source_master_id);
CREATE INDEX idx_t_import_sea_houses_import_sea_master_id ON t_import_sea_houses(import_sea_master_id);
CREATE INDEX idx_t_import_sea_houses_barcode_number ON t_import_sea_houses(barcode_number);
CREATE INDEX idx_t_import_sea_houses_house_status ON t_import_sea_houses(house_status);
CREATE INDEX idx_t_import_sea_houses_cargo_status ON t_import_sea_houses(cargo_status);
CREATE INDEX idx_t_import_sea_houses_last_inventory_check_at ON t_import_sea_houses(last_inventory_check_at);
CREATE INDEX idx_t_import_sea_houses_source_house_id ON t_import_sea_houses(source_house_id);

-- 【3】海上一時テーブルのインデックス
CREATE INDEX idx_t_import_sea_master_temps_company_id ON t_import_sea_master_temps(company_id);
CREATE INDEX idx_t_import_sea_master_temps_warehouse_id ON t_import_sea_master_temps(warehouse_id);
CREATE INDEX idx_t_import_sea_master_temps_user_id ON t_import_sea_master_temps(user_id);
CREATE INDEX idx_t_import_sea_master_temps_drayage_company_id ON t_import_sea_master_temps(drayage_company_id);
CREATE INDEX idx_t_import_sea_master_temps_temp_status ON t_import_sea_master_temps(temp_status);
CREATE INDEX idx_t_import_sea_master_temps_expires_at ON t_import_sea_master_temps(expires_at);
CREATE INDEX idx_t_import_sea_house_temps_import_sea_temp_master_id ON t_import_sea_house_temps(import_sea_temp_master_id);
CREATE INDEX idx_t_import_sea_house_temps_barcode_number ON t_import_sea_house_temps(barcode_number);

-- 【4】航空スキャン作業管理のインデックス
CREATE INDEX idx_t_import_air_scan_sessions_import_air_master_id ON t_import_air_scan_sessions(import_air_master_id);
CREATE INDEX idx_t_import_air_scan_sessions_user_id ON t_import_air_scan_sessions(user_id);
CREATE INDEX idx_t_import_air_scan_sessions_started_at ON t_import_air_scan_sessions(started_at);
CREATE INDEX idx_t_import_air_scan_records_import_air_scan_session_id ON t_import_air_scan_records(import_air_scan_session_id);
CREATE INDEX idx_t_import_air_scan_records_import_air_house_id ON t_import_air_scan_records(import_air_house_id);
CREATE INDEX idx_t_import_air_scan_records_user_id ON t_import_air_scan_records(user_id);
CREATE INDEX idx_t_import_air_scan_records_scanned_at ON t_import_air_scan_records(scanned_at);
CREATE INDEX idx_t_import_air_inventory_scan_sessions_warehouse_id ON t_import_air_inventory_scan_sessions(warehouse_id);
CREATE INDEX idx_t_import_air_inventory_scan_sessions_user_id ON t_import_air_inventory_scan_sessions(user_id);
CREATE INDEX idx_t_import_air_inventory_scan_sessions_started_at ON t_import_air_inventory_scan_sessions(started_at);
CREATE INDEX idx_t_air_inv_scan_records_session_id ON t_import_air_inventory_scan_records(import_air_inventory_scan_session_id);
CREATE INDEX idx_t_import_air_inventory_scan_records_import_air_house_id ON t_import_air_inventory_scan_records(import_air_house_id);

-- 【5】海上スキャン作業管理のインデックス
CREATE INDEX idx_t_import_sea_scan_sessions_import_sea_master_id ON t_import_sea_scan_sessions(import_sea_master_id);
CREATE INDEX idx_t_import_sea_scan_sessions_user_id ON t_import_sea_scan_sessions(user_id);
CREATE INDEX idx_t_import_sea_scan_sessions_started_at ON t_import_sea_scan_sessions(started_at);
CREATE INDEX idx_t_import_sea_scan_records_import_sea_scan_session_id ON t_import_sea_scan_records(import_sea_scan_session_id);
CREATE INDEX idx_t_import_sea_scan_records_import_sea_house_id ON t_import_sea_scan_records(import_sea_house_id);
CREATE INDEX idx_t_import_sea_scan_records_user_id ON t_import_sea_scan_records(user_id);
CREATE INDEX idx_t_import_sea_scan_records_scanned_at ON t_import_sea_scan_records(scanned_at);
CREATE INDEX idx_t_import_sea_inventory_scan_sessions_warehouse_id ON t_import_sea_inventory_scan_sessions(warehouse_id);
CREATE INDEX idx_t_import_sea_inventory_scan_sessions_user_id ON t_import_sea_inventory_scan_sessions(user_id);
CREATE INDEX idx_t_import_sea_inventory_scan_sessions_started_at ON t_import_sea_inventory_scan_sessions(started_at);
CREATE INDEX idx_t_sea_inv_scan_records_session_id ON t_import_sea_inventory_scan_records(import_sea_inventory_scan_session_id);
CREATE INDEX idx_t_import_sea_inventory_scan_records_import_sea_house_id ON t_import_sea_inventory_scan_records(import_sea_house_id);

-- 【6】NACCS連携のインデックス
CREATE INDEX idx_t_naccs_files_naccs_file_config_id ON t_naccs_files(naccs_file_config_id);
CREATE INDEX idx_t_naccs_files_company_id ON t_naccs_files(company_id);
CREATE INDEX idx_t_naccs_files_user_id ON t_naccs_files(user_id);
CREATE INDEX idx_t_naccs_files_created_at ON t_naccs_files(created_at);
CREATE INDEX idx_t_import_air_naccs_transactions_naccs_file_id ON t_import_air_naccs_transactions(naccs_file_id);
CREATE INDEX idx_t_import_air_naccs_transactions_import_air_house_id ON t_import_air_naccs_transactions(import_air_house_id);
CREATE INDEX idx_t_import_sea_naccs_transactions_naccs_file_id ON t_import_sea_naccs_transactions(naccs_file_id);
CREATE INDEX idx_t_import_sea_naccs_transactions_import_sea_house_id ON t_import_sea_naccs_transactions(import_sea_house_id);

-- 【7】貨物転送のインデックス
CREATE INDEX idx_t_import_air_cargo_transfers_import_air_master_id ON t_import_air_cargo_transfers(import_air_master_id);
CREATE INDEX idx_t_import_air_cargo_transfers_import_air_house_id ON t_import_air_cargo_transfers(import_air_house_id);
CREATE INDEX idx_t_import_air_cargo_transfers_carrier_id ON t_import_air_cargo_transfers(carrier_id);
CREATE INDEX idx_t_import_sea_cargo_transfers_import_sea_master_id ON t_import_sea_cargo_transfers(import_sea_master_id);
CREATE INDEX idx_t_import_sea_cargo_transfers_import_sea_house_id ON t_import_sea_cargo_transfers(import_sea_house_id);
CREATE INDEX idx_t_import_sea_cargo_transfers_carrier_id ON t_import_sea_cargo_transfers(carrier_id);

-- 【8】文書・ログ管理のインデックス
CREATE INDEX idx_t_notifications_user_id ON t_notifications(user_id);
CREATE INDEX idx_t_notifications_created_at ON t_notifications(created_at);
CREATE INDEX idx_t_notifications_is_read ON t_notifications(is_read);
CREATE INDEX idx_t_data_sync_logs_company_id ON t_data_sync_logs(company_id);
CREATE INDEX idx_t_data_sync_logs_user_id ON t_data_sync_logs(user_id);
CREATE INDEX idx_t_data_sync_logs_started_at ON t_data_sync_logs(started_at);
CREATE INDEX idx_t_external_documents_company_id ON t_external_documents(company_id);
CREATE INDEX idx_t_document_output_logs_user_id ON t_document_output_logs(user_id);
CREATE INDEX idx_t_document_output_logs_external_document_id ON t_document_output_logs(external_document_id);

-- ============================================================================
-- DDL生成完了
-- ============================================================================