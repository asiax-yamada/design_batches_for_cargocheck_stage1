-- ============================================================================
-- 海上輸入出荷情報View
-- warehouse.t_import_sea_cargo_transfers の基となる出荷情報をcoreスキーマのテーブルから統合取得するview
-- ============================================================================

-- ============================================================================
-- v_import_sea_cargo_transfers - 海上輸入出荷情報
-- ============================================================================
CREATE OR REPLACE VIEW warehouse.v_import_sea_cargo_transfers AS
SELECT 
    -- マスター情報
    ism.ism_id as import_sea_master_id,
    ism.ism_bonded_warehouse_code as warehouse_id,
    ism.ism_mbl_number as master_number,
    -- ハウス情報
    ibb.ibb_id as import_sea_house_id,
    ibb.ibb_bl_number as house_number,
    -- 運送業者ID（マスタのIDを取得）
    dsp.dsp_id as carrier_id,
    -- 運送業者コード
    ibd.ibd_dsp_code as carrier_code,
    -- 運送業者名（DSPコードから取得）
    dsp.dsp_delivery_service_provider_name as carrier_name,
    -- 出荷日時
    ibt.ibt_delivery_provider_request_datetime as transfer_date,
    -- 配送業者番号
    COALESCE(
        ibd.ibd_dsp_inquiry_number5,
        ibd.ibd_dsp_inquiry_number4,
        ibd.ibd_dsp_inquiry_number3,
        ibd.ibd_dsp_inquiry_number2,
        ibd.ibd_dsp_inquiry_number1,
        ibb.ibb_bl_number
    ) as transfer_number,
    -- 出荷作業者コード
    ibt.ibt_delivery_provider_request_by as transfer_by_code,
    -- 出荷作業者（従業員コードから氏名を取得）
    CONCAT(emp.emp_last_name, emp.emp_first_name) as transfer_by,
    -- 仕分区分（0='元払', 1='代引'）
    CASE 
        WHEN ibd.ibd_collect_class = 0 THEN '元払'
        WHEN ibd.ibd_collect_class = 1 THEN '代引'
        ELSE COALESCE(ibd.ibd_collect_class::varchar, '')
    END as handling_type

FROM core.t_import_mbl ism
    -- B/Lベース情報の結合
    LEFT JOIN core.t_import_bl_base ibb ON ism.ism_id = ibb.ibb_mbl_id
    -- 運送情報の結合
    LEFT JOIN core.t_import_bl_delivery ibd ON ibb.ibb_id = ibd.ibd_bl_id
    -- 追跡情報の結合
    LEFT JOIN core.t_import_bl_tracking ibt ON ibb.ibb_id = ibt.ibt_bl_id
    -- 運送業者マスタの結合
    LEFT JOIN core.m_delivery_service_provider dsp 
        ON ibd.ibd_dsp_code = dsp.dsp_delivery_service_provider_code
    -- 従業員マスタの結合（出荷作業者名取得用）
    LEFT JOIN core.m_employee emp 
        ON ibt.ibt_delivery_provider_request_by = emp.emp_employee_code
-- 出荷済を対象とする
WHERE ibt.ibt_delivery_provider_request_datetime IS NOT NULL;

-- ビューにコメントを追加
COMMENT ON VIEW warehouse.v_import_sea_cargo_transfers IS '海上輸入出荷情報';
COMMENT ON COLUMN warehouse.v_import_sea_cargo_transfers.import_sea_master_id IS '海上輸入マスターID';
COMMENT ON COLUMN warehouse.v_import_sea_cargo_transfers.warehouse_id IS '蔵置場ID';
COMMENT ON COLUMN warehouse.v_import_sea_cargo_transfers.master_number IS 'マスター番号';
COMMENT ON COLUMN warehouse.v_import_sea_cargo_transfers.import_sea_house_id IS '海上輸入ハウスID';
COMMENT ON COLUMN warehouse.v_import_sea_cargo_transfers.house_number IS 'ハウス番号';
COMMENT ON COLUMN warehouse.v_import_sea_cargo_transfers.carrier_id IS '運送業者ID';
COMMENT ON COLUMN warehouse.v_import_sea_cargo_transfers.carrier_code IS '運送業者コード';
COMMENT ON COLUMN warehouse.v_import_sea_cargo_transfers.carrier_name IS '運送業者名';
COMMENT ON COLUMN warehouse.v_import_sea_cargo_transfers.transfer_date IS '出荷日時';
COMMENT ON COLUMN warehouse.v_import_sea_cargo_transfers.transfer_number IS '配送業者番号';
COMMENT ON COLUMN warehouse.v_import_sea_cargo_transfers.transfer_by_code IS '出荷作業者コード';
COMMENT ON COLUMN warehouse.v_import_sea_cargo_transfers.transfer_by IS '出荷作業者';
COMMENT ON COLUMN warehouse.v_import_sea_cargo_transfers.handling_type IS '仕分区分(元払/代引)';

-- ============================================================================
-- インデックス作成
-- ============================================================================

-- B/L関連の結合キー
CREATE INDEX IF NOT EXISTS idx_import_bl_base_mbl_id 
    ON core.t_import_bl_base(ibb_mbl_id);

CREATE INDEX IF NOT EXISTS idx_import_bl_delivery_bl_id 
    ON core.t_import_bl_delivery(ibd_bl_id);

CREATE INDEX IF NOT EXISTS idx_import_bl_tracking_bl_id 
    ON core.t_import_bl_tracking(ibt_bl_id);

-- 1. 出荷日時フィルター用インデックス（WHERE条件で使用）
-- WHERE ibt.ibt_delivery_provider_request_datetime IS NOT NULL
CREATE INDEX IF NOT EXISTS idx_bl_tracking_delivery_datetime_not_null 
    ON core.t_import_bl_tracking(ibt_delivery_provider_request_datetime) 
    WHERE ibt_delivery_provider_request_datetime IS NOT NULL;

-- 2. 出荷日時範囲検索用インデックス（日付範囲での絞り込みに使用）
CREATE INDEX IF NOT EXISTS idx_bl_tracking_delivery_datetime_range 
    ON core.t_import_bl_tracking(ibt_delivery_provider_request_datetime DESC) 
    WHERE ibt_delivery_provider_request_datetime IS NOT NULL;

-- 3. 運送業者マスタ結合用インデックス
-- ibd.ibd_dsp_code = dsp.dsp_delivery_service_provider_code
CREATE INDEX IF NOT EXISTS idx_delivery_service_provider_code 
    ON core.m_delivery_service_provider(dsp_delivery_service_provider_code);

-- 4. 従業員マスタ結合用インデックス
-- ibt.ibt_delivery_provider_request_by = emp.emp_employee_code
CREATE INDEX IF NOT EXISTS idx_employee_code 
    ON core.m_employee(emp_employee_code);

-- 5. 運送業者コードでの絞り込み用インデックス
CREATE INDEX IF NOT EXISTS idx_bl_delivery_dsp_code 
    ON core.t_import_bl_delivery(ibd_dsp_code);
