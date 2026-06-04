-- ============================================================================
-- 航空輸入出荷情報View
-- warehouse.t_import_air_cargo_transfers の基となる出荷情報をcoreスキーマのテーブルから統合取得するview
-- ============================================================================

-- ============================================================================
-- v_import_air_cargo_transfers - 航空輸入出荷情報
-- ============================================================================
CREATE OR REPLACE VIEW warehouse.v_import_air_cargo_transfers AS
SELECT 
    -- マスター情報
    ima.ima_id as import_air_master_id,
    ima.ima_bonded_warehouse_code as warehouse_id,
    ima.ima_mawb_number as master_number,
    -- ハウス情報
    iab.iab_id as import_air_house_id,
    iab.iab_awb_number as house_number,
    -- 運送業者ID（マスタのIDを取得）
    dsp.dsp_id as carrier_id,
    -- 運送業者コード
    iad.iad_dsp_code as carrier_code,
    -- 運送業者名（DSPコードから取得）
    dsp.dsp_delivery_service_provider_name as carrier_name,
    -- 出荷日時
    iat.iat_delivery_provider_request_datetime as transfer_date,
    -- 配送業者番号
    COALESCE(
        iad.iad_dsp_inquiry_number5,
        iad.iad_dsp_inquiry_number4,
        iad.iad_dsp_inquiry_number3,
        iad.iad_dsp_inquiry_number2,
        iad.iad_dsp_inquiry_number1,
        iab.iab_awb_number
    ) as transfer_number,
    -- 出荷作業者コード
    iat.iat_delivery_provider_request_by as transfer_by_code,
    -- 出荷作業者（従業員コードから氏名を取得）
    CONCAT(emp.emp_last_name, emp.emp_first_name) as transfer_by,
    -- 仕分区分（0='元払', 1='代引'）
    CASE 
        WHEN iad.iad_collect_class = 0 THEN '元払'
        WHEN iad.iad_collect_class = 1 THEN '代引'
        ELSE COALESCE(iad.iad_collect_class::varchar, '')
    END as handling_type

FROM core.t_import_mawb ima
    -- AWBベース情報の結合
    LEFT JOIN core.t_import_awb_base iab ON ima.ima_id = iab.iab_mawb_id
    -- 運送情報の結合
    LEFT JOIN core.t_import_awb_delivery iad ON iab.iab_id = iad.iad_awb_id
    -- 追跡情報の結合
    LEFT JOIN core.t_import_awb_tracking iat ON iab.iab_id = iat.iat_awb_id
    -- 運送業者マスタの結合
    LEFT JOIN core.m_delivery_service_provider dsp 
        ON iad.iad_dsp_code = dsp.dsp_delivery_service_provider_code
    -- 従業員マスタの結合（出荷作業者名取得用）
    LEFT JOIN core.m_employee emp 
        ON iat.iat_delivery_provider_request_by = emp.emp_employee_code
-- 出荷済を対象とする
WHERE iat.iat_delivery_provider_request_datetime IS NOT NULL;

-- ビューにコメントを追加
COMMENT ON VIEW warehouse.v_import_air_cargo_transfers IS '航空輸入出荷情報';
COMMENT ON COLUMN warehouse.v_import_air_cargo_transfers.import_air_master_id IS '航空輸入マスターID';
COMMENT ON COLUMN warehouse.v_import_air_cargo_transfers.warehouse_id IS '蔵置場ID';
COMMENT ON COLUMN warehouse.v_import_air_cargo_transfers.master_number IS 'マスター番号';
COMMENT ON COLUMN warehouse.v_import_air_cargo_transfers.import_air_house_id IS '航空輸入ハウスID';
COMMENT ON COLUMN warehouse.v_import_air_cargo_transfers.house_number IS 'ハウス番号';
COMMENT ON COLUMN warehouse.v_import_air_cargo_transfers.carrier_id IS '運送業者ID';
COMMENT ON COLUMN warehouse.v_import_air_cargo_transfers.carrier_code IS '運送業者コード';
COMMENT ON COLUMN warehouse.v_import_air_cargo_transfers.carrier_name IS '運送業者名';
COMMENT ON COLUMN warehouse.v_import_air_cargo_transfers.transfer_date IS '出荷日時';
COMMENT ON COLUMN warehouse.v_import_air_cargo_transfers.transfer_number IS '配送業者番号';
COMMENT ON COLUMN warehouse.v_import_air_cargo_transfers.transfer_by_code IS '出荷作業者コード';
COMMENT ON COLUMN warehouse.v_import_air_cargo_transfers.transfer_by IS '出荷作業者';
COMMENT ON COLUMN warehouse.v_import_air_cargo_transfers.handling_type IS '仕分区分(元払/代引)';

-- ============================================================================
-- インデックス作成
-- ============================================================================

-- AWB関連の結合キー
CREATE INDEX IF NOT EXISTS idx_import_awb_base_mawb_id 
    ON core.t_import_awb_base(iab_mawb_id);

CREATE INDEX IF NOT EXISTS idx_import_awb_delivery_awb_id 
    ON core.t_import_awb_delivery(iad_awb_id);

CREATE INDEX IF NOT EXISTS idx_import_awb_tracking_awb_id 
    ON core.t_import_awb_tracking(iat_awb_id);

-- 1. 出荷日時フィルター用インデックス（WHERE条件で使用）
-- WHERE iat.iat_delivery_provider_request_datetime IS NOT NULL
CREATE INDEX IF NOT EXISTS idx_awb_tracking_delivery_datetime_not_null 
    ON core.t_import_awb_tracking(iat_delivery_provider_request_datetime) 
    WHERE iat_delivery_provider_request_datetime IS NOT NULL;

-- 2. 出荷日時範囲検索用インデックス（日付範囲での絞り込みに使用）
CREATE INDEX IF NOT EXISTS idx_awb_tracking_delivery_datetime_range 
    ON core.t_import_awb_tracking(iat_delivery_provider_request_datetime DESC) 
    WHERE iat_delivery_provider_request_datetime IS NOT NULL;

-- 3. 運送業者マスタ結合用インデックス
-- iad.iad_dsp_code = dsp.dsp_delivery_service_provider_code
CREATE INDEX IF NOT EXISTS idx_delivery_service_provider_code 
    ON core.m_delivery_service_provider(dsp_delivery_service_provider_code);

-- 4. 従業員マスタ結合用インデックス
-- iat.iat_delivery_provider_request_by = emp.emp_employee_code
CREATE INDEX IF NOT EXISTS idx_employee_code 
    ON core.m_employee(emp_employee_code);

-- 5. 運送業者コードでの絞り込み用インデックス
CREATE INDEX IF NOT EXISTS idx_awb_delivery_dsp_code 
    ON core.t_import_awb_delivery(iad_dsp_code);