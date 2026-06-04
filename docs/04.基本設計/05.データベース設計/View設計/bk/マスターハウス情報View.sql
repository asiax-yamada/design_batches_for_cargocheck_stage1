    -- ============================================================================
    -- 基幹システム連携用View定義
    -- 航空輸入・海上輸入のマスター・ハウス情報を取得するview
    -- ============================================================================

    -- ============================================================================
    -- 【1】v_import_air_masters - 航空輸入マスター情報
    -- ============================================================================
    CREATE OR REPLACE VIEW warehouse.v_import_air_masters AS
    SELECT 
        ima.ima_id as import_air_master_id,
        ima.ima_bonded_warehouse_code as warehouse_id,
        ima.ima_mawb_number as number,
        ima.ima_transaction_type as business_model_type,
        ima.ima_flight_number as flight_number,
        ima.ima_departure_date as departure_date,
        ima.ima_arrival_datetime as arrival_date,
        ima.ima_departure_airport_code as origin,
        ima.ima_arrival_airport_code as destination,
        -- 横持日（最新レコードのみ取得）
        COALESCE(
            (SELECT imd.imd_bonded_delivery_date 
            FROM core.t_import_mawb_bonded_delivery imd 
            WHERE imd.imd_ima_id = ima.ima_id 
            ORDER BY imd.imd_row_number DESC LIMIT 1),
            NULL
        ) as drayage_date,
        -- 横持便（最新レコードのみ取得）
        COALESCE(
            (SELECT imd.imd_bonded_delivery_number 
            FROM core.t_import_mawb_bonded_delivery imd 
            WHERE imd.imd_ima_id = ima.ima_id 
            ORDER BY imd.imd_row_number DESC LIMIT 1),
            NULL
        ) as drayage_delivery,
        ima.ima_outer_package_count as package_quantity,
        -- 申告NG件数：通関留め理由があり申告日時が空のAWB数をCOUNT
        COALESCE(
            (SELECT COUNT(*) 
            FROM core.t_import_awb_base iab
            LEFT JOIN core.t_import_awb_tracking iat ON iab.iab_id = iat.iat_awb_id
            WHERE iab.iab_mawb_id = ima.ima_id
            AND iab.iab_customs_suspend_reason IS NOT NULL 
            AND iab.iab_customs_suspend_reason != ''
            AND iat.iat_declaration_datetime IS NULL),
            0
        ) as declaration_reject_count,
        -- 代理店名（代理店コードから名称を取得）
        COALESCE(
            (SELECT agn.agn_agency_name 
            FROM core.m_agency agn 
            WHERE agn.agn_agency_code = ima.ima_agency_code),
            ima.ima_agency_code
        ) as partner_name,
        -- 予備申告状態：ima_idに紐づく全てのHAWBの状況を取得して判断
        CASE 
            WHEN EXISTS (
                SELECT 1 FROM core.t_import_awb_base iab
                LEFT JOIN core.t_import_awb_customs iac ON iab.iab_id = iac.iac_awb_id
                WHERE iab.iab_mawb_id = ima.ima_id
                AND iac.iac_is_preliminary_declaration = 1
            ) THEN 'APPROVED'
            ELSE ''
        END as prepare_declaration_status,
        ima.created_datetime as created_at,
        ima.updated_datetime as updated_at
    FROM core.t_import_mawb ima;

    COMMENT ON VIEW warehouse.v_import_air_masters IS '航空輸入マスター';
    COMMENT ON COLUMN warehouse.v_import_air_masters.import_air_master_id IS '航空輸入マスターID';
    COMMENT ON COLUMN warehouse.v_import_air_masters.warehouse_id IS '蔵置場ID';
    COMMENT ON COLUMN warehouse.v_import_air_masters.number IS 'マスター番号';
    COMMENT ON COLUMN warehouse.v_import_air_masters.business_model_type IS '取引種別(B2B/B2C)';
    COMMENT ON COLUMN warehouse.v_import_air_masters.flight_number IS 'フライト番号';
    COMMENT ON COLUMN warehouse.v_import_air_masters.departure_date IS '出発日';
    COMMENT ON COLUMN warehouse.v_import_air_masters.arrival_date IS '到着日';
    COMMENT ON COLUMN warehouse.v_import_air_masters.origin IS '出発地';
    COMMENT ON COLUMN warehouse.v_import_air_masters.destination IS '到着地';
    COMMENT ON COLUMN warehouse.v_import_air_masters.drayage_date IS '横持日';
    COMMENT ON COLUMN warehouse.v_import_air_masters.drayage_delivery IS '横持便';
    COMMENT ON COLUMN warehouse.v_import_air_masters.package_quantity IS '外装個数';
    COMMENT ON COLUMN warehouse.v_import_air_masters.declaration_reject_count IS '申告NG件数';
    COMMENT ON COLUMN warehouse.v_import_air_masters.partner_name IS '代理店';
    COMMENT ON COLUMN warehouse.v_import_air_masters.prepare_declaration_status IS '予備申告状態';
    COMMENT ON COLUMN warehouse.v_import_air_masters.created_at IS '作成日時';
    COMMENT ON COLUMN warehouse.v_import_air_masters.updated_at IS '更新日時';

    -- ============================================================================
    -- 【2】v_import_air_houses - 航空輸入ハウス情報
    -- ============================================================================
    CREATE OR REPLACE VIEW warehouse.v_import_air_houses AS
    SELECT 
        iab.iab_id as import_air_house_id,
        iab.iab_mawb_id as import_air_master_id,
        iab.iab_awb_number as house_number,
        -- バーコード番号（COALESCE: iad_dsp_inquiry_number5 ～ 1）
        COALESCE(
            iad.iad_dsp_inquiry_number5,
            iad.iad_dsp_inquiry_number4,
            iad.iad_dsp_inquiry_number3,
            iad.iad_dsp_inquiry_number2,
            iad.iad_dsp_inquiry_number1,
            iab.iab_awb_number
        ) as barcode_number,
        -- house_status判定ロジック
        CASE 
            -- キャンセル済み
            WHEN iag.iag_canceled = 1 THEN 'CANCELLED'
            -- 許可済み
            WHEN iat.iat_permit_datetime IS NOT NULL THEN 'APPROVED'
            -- 未許可
            WHEN iat.iat_declaration_datetime IS NOT NULL AND iac.iac_declaration_class IN ('2','3') THEN 'PENDING_APPROVAL'
            -- 申告中（申告済みだが許可待ち）
            WHEN iat.iat_declaration_datetime IS NOT NULL AND iac.iac_declaration_class IN ('1') THEN 'DECLARING'
            -- 未着手（その他）
            ELSE 'NOT_STARTED'
        END as house_status,
        -- cargo_status判定ロジック
        CASE 
            -- 出荷済
            WHEN iat.iat_delivery_provider_request_datetime IS NOT NULL THEN 'SHIPPED'
            -- 未出荷 - 許可済み、出荷日時なし
            WHEN iat.iat_permit_datetime IS NOT NULL 
                AND iat.iat_delivery_provider_request_datetime IS NULL THEN 'PENDING_SHIPPING'
            -- OUT済 - OUT作成日時あり、出荷日時なし
            WHEN iac.iac_out_created_datetime IS NOT NULL 
                AND iat.iat_delivery_provider_request_datetime IS NULL THEN 'OUT_COMPLETED'
            -- 搬出済 - 搬出日時あり、OUT未完了
            WHEN iat.iat_customs_warehouse_carry_out_datetime IS NOT NULL 
                AND iac.iac_out_created_datetime IS NULL THEN 'OUTBOUND'
            -- HPK済 - HPK作成日時あり、搬出日時なし
            WHEN iac.iac_hpk_created_datetime IS NOT NULL 
                AND iat.iat_customs_warehouse_carry_out_datetime IS NULL THEN 'HPK_COMPLETED'
            -- 搬入済 - 搬入日時あり、HPK未完了
            WHEN iat.iat_customs_warehouse_carry_in_datetime IS NOT NULL 
                AND iac.iac_hpk_created_datetime IS NULL THEN 'INBOUND'
            -- 搬入待ち
            ELSE 'PENDING_INBOUND'
        END as cargo_status,
        COALESCE(iac.iac_total_quantity, 0) as expected_cargo,
        iac.iac_declaration_class as prepare_declaration_class,
        iab.iab_customs_suspend_reason as customs_suspend_reason,
        iat.iat_declaration_datetime as declaration_datetime,
        iat.iat_permit_datetime as clearance_permit_date,
        iac.iac_representative_goods_name as description,
        COALESCE(iac.iac_total_weight, 0) as weight,
        iab.created_datetime as created_at,
        iab.updated_datetime as updated_at
    FROM core.t_import_awb_base iab
    LEFT JOIN core.t_import_awb_customs iac ON iab.iab_id = iac.iac_awb_id
    LEFT JOIN core.t_import_awb_delivery iad ON iab.iab_id = iad.iad_awb_id
    LEFT JOIN core.t_import_awb_general iag ON iab.iab_id = iag.iag_awb_id
    LEFT JOIN core.t_import_awb_tracking iat ON iab.iab_id = iat.iat_awb_id;

    -- ビュー v_import_air_houses にコメントを追加
    COMMENT ON VIEW warehouse.v_import_air_houses IS '航空輸入ハウス';
    COMMENT ON COLUMN warehouse.v_import_air_houses.import_air_house_id IS '航空輸入ハウスID';
    COMMENT ON COLUMN warehouse.v_import_air_houses.import_air_master_id IS '航空輸入マスターID';
    COMMENT ON COLUMN warehouse.v_import_air_houses.house_number IS 'ハウス番号';
    COMMENT ON COLUMN warehouse.v_import_air_houses.barcode_number IS 'バーコード番号';
    COMMENT ON COLUMN warehouse.v_import_air_houses.house_status IS 'ハウスステータス';
    COMMENT ON COLUMN warehouse.v_import_air_houses.cargo_status IS '貨物ステータス';
    COMMENT ON COLUMN warehouse.v_import_air_houses.expected_cargo IS '予定個数';
    COMMENT ON COLUMN warehouse.v_import_air_houses.prepare_declaration_class IS '予備申告区分(1/2/3)';
    COMMENT ON COLUMN warehouse.v_import_air_houses.customs_suspend_reason IS '通関留め理由';
    COMMENT ON COLUMN warehouse.v_import_air_houses.declaration_datetime IS '申告日時';
    COMMENT ON COLUMN warehouse.v_import_air_houses.clearance_permit_date IS '通関許可日時';
    COMMENT ON COLUMN warehouse.v_import_air_houses.description IS '品名';
    COMMENT ON COLUMN warehouse.v_import_air_houses.weight IS '重量';
    COMMENT ON COLUMN warehouse.v_import_air_houses.created_at IS '作成日時';
    COMMENT ON COLUMN warehouse.v_import_air_houses.updated_at IS '更新日時';

    -- ============================================================================
    -- 【3】v_import_sea_masters - 海上輸入マスター情報
    -- ============================================================================
    CREATE OR REPLACE VIEW warehouse.v_import_sea_masters AS
    SELECT 
        ism.ism_id as import_sea_master_id,
        ism.ism_bonded_warehouse_code as warehouse_id,
        ism.ism_drayage_carrier_code as drayage_company_id,
        ism.ism_mbl_number as number,
        ism.ism_transaction_type as business_model_type,
        ism.ism_main_vessel as vessel_name,
        ism.ism_voyage_number as voyage_number,
        ism.ism_departure_date as departure_date,
        ism.ism_arrival_date as arrival_date,
        ism.ism_departure_port_code as origin,
        ism.ism_arrival_port_code as destination,
        -- 横持日（最新レコードのみ取得）
        COALESCE(
            (SELECT smc.smc_container_pickup_date 
            FROM core.t_import_mbl_container smc 
            WHERE smc.smc_ism_id = ism.ism_id 
            ORDER BY smc.smc_row_number DESC LIMIT 1),
            (SELECT sbc.sbc_container_pickup_date 
            FROM core.t_import_bl_container sbc 
            WHERE sbc.sbc_bl_id = ism.ism_id 
            ORDER BY sbc.sbc_row_number DESC LIMIT 1),
            NULL
        ) as drayage_date,
        ism.ism_outer_package_count as package_quantity,
        -- 申告NG件数：通関留め理由があり申告日時が空のB/L数をCOUNT
        COALESCE(
            (SELECT COUNT(*) 
            FROM core.t_import_bl_base ibb
            LEFT JOIN core.t_import_bl_tracking ibt ON ibb.ibb_id = ibt.ibt_bl_id
            WHERE ibb.ibb_mbl_id = ism.ism_id
            AND ibb.ibb_customs_suspend_reason IS NOT NULL 
            AND ibb.ibb_customs_suspend_reason != ''
            AND ibt.ibt_declaration_datetime IS NULL),
            0
        ) as declaration_reject_count,
        -- 代理店名（代理店コードから名称を取得）
        COALESCE(
            (SELECT agn.agn_agency_name 
            FROM core.m_agency agn 
            WHERE agn.agn_agency_code = ism.ism_agency_code),
            ism.ism_agency_code
        ) as partner_name,
        -- 予備申告状態：ism_idに紐づく全てのB/Lの状況を取得して判断
        CASE 
            WHEN EXISTS (
                SELECT 1 FROM core.t_import_bl_base ibb
                LEFT JOIN core.t_import_bl_customs ibc ON ibb.ibb_id = ibc.ibc_bl_id
                WHERE ibb.ibb_mbl_id = ism.ism_id
                AND ibc.ibc_is_preliminary_declaration = 1
            ) THEN 'APPROVED'
            ELSE ''
        END as prepare_declaration_status,
        ism.created_datetime as created_at,
        ism.updated_datetime as updated_at
    FROM core.t_import_mbl ism;

    -- ビュー v_import_sea_masters にコメントを追加
    COMMENT ON VIEW warehouse.v_import_sea_masters IS '海上輸入マスター';
    COMMENT ON COLUMN warehouse.v_import_sea_masters.import_sea_master_id IS '海上輸入マスターID';
    COMMENT ON COLUMN warehouse.v_import_sea_masters.warehouse_id IS '蔵置場ID';
    COMMENT ON COLUMN warehouse.v_import_sea_masters.drayage_company_id IS 'ドレージ会社ID';
    COMMENT ON COLUMN warehouse.v_import_sea_masters.number IS 'マスター番号';
    COMMENT ON COLUMN warehouse.v_import_sea_masters.business_model_type IS '取引種別(B2B/B2C)';
    COMMENT ON COLUMN warehouse.v_import_sea_masters.vessel_name IS '船舶名';
    COMMENT ON COLUMN warehouse.v_import_sea_masters.voyage_number IS '航海番号';
    COMMENT ON COLUMN warehouse.v_import_sea_masters.departure_date IS '出発日';
    COMMENT ON COLUMN warehouse.v_import_sea_masters.arrival_date IS '到着日';
    COMMENT ON COLUMN warehouse.v_import_sea_masters.origin IS '出発港';
    COMMENT ON COLUMN warehouse.v_import_sea_masters.destination IS '到着港';
    COMMENT ON COLUMN warehouse.v_import_sea_masters.drayage_date IS 'ドレージ日';
    COMMENT ON COLUMN warehouse.v_import_sea_masters.package_quantity IS '外装個数';
    COMMENT ON COLUMN warehouse.v_import_sea_masters.declaration_reject_count IS '申告NG件数';
    COMMENT ON COLUMN warehouse.v_import_sea_masters.partner_name IS '代理店';
    COMMENT ON COLUMN warehouse.v_import_sea_masters.prepare_declaration_status IS '予備申告状態';
    COMMENT ON COLUMN warehouse.v_import_sea_masters.created_at IS '作成日時';
    COMMENT ON COLUMN warehouse.v_import_sea_masters.updated_at IS '更新日時';

    -- ============================================================================
    -- 【4】v_import_sea_houses - 海上輸入ハウス情報
    -- ============================================================================
    CREATE OR REPLACE VIEW warehouse.v_import_sea_houses AS
    SELECT 
        ibb.ibb_id as import_sea_house_id,
        ibb.ibb_mbl_id as import_sea_master_id,
        ibb.ibb_bl_number as house_number,
        -- バーコード番号（COALESCE: ibd_dsp_inquiry_number5 ～ 1）
        COALESCE(
            ibd.ibd_dsp_inquiry_number5,
            ibd.ibd_dsp_inquiry_number4,
            ibd.ibd_dsp_inquiry_number3,
            ibd.ibd_dsp_inquiry_number2,
            ibd.ibd_dsp_inquiry_number1,
            ibb.ibb_bl_number
        ) as barcode_number,
        -- house_status判定ロジック
        CASE 
            -- キャンセル済み
            WHEN ibb.ibb_canceled = 1 THEN 'CANCELLED'
            -- 許可済み
            WHEN ibt.ibt_permit_datetime IS NOT NULL THEN 'APPROVED'
            -- 未許可
            WHEN ibt.ibt_declaration_datetime IS NOT NULL AND ibc.ibc_declaration_class IN ('2','3') THEN 'PENDING_APPROVAL'
            -- 申告中（申告済みだが許可待ち）
            WHEN ibt.ibt_declaration_datetime IS NOT NULL AND ibc.ibc_declaration_class IN ('1') THEN 'DECLARING'
            -- 未着手（その他）
            ELSE 'NOT_STARTED'
        END as house_status,
        -- cargo_status判定ロジック
        CASE 
            -- 出荷済
            WHEN ibt.ibt_delivery_provider_request_datetime IS NOT NULL THEN 'SHIPPED'
            -- 搬出済 - 搬出日時あり、OUT未完了
            WHEN ibt.ibt_customs_warehouse_carry_out_datetime IS NOT NULL 
                AND ibt.ibt_permit_datetime IS NOT NULL THEN 'OUTBOUND'
            -- BIA済 - BIA作成日時あり、搬出日時なし
            WHEN ibc.ibc_bia_created_datetime IS NOT NULL 
                AND ibt.ibt_customs_warehouse_carry_out_datetime IS NULL THEN 'BIA_COMPLETED'
            -- 搬入済 - 搬入日時あり、HPK未完了
            WHEN ibt.ibt_customs_warehouse_carry_in_datetime IS NOT NULL 
                AND ibc.ibc_bia_created_datetime IS NULL THEN 'INBOUND'
            -- 搬入待ち
            ELSE 'PENDING_INBOUND'
        END as cargo_status,
        COALESCE(ibc.ibc_total_quantity, 0) as expected_cargo,
        ibc.ibc_declaration_class as prepare_declaration_class,
        ibb.ibb_customs_suspend_reason as customs_suspend_reason,
        ibt.ibt_declaration_datetime as declaration_datetime,
        ibt.ibt_permit_datetime as clearance_permit_date,
        ibc.ibc_representative_goods_name as description,
        COALESCE(ibc.ibc_total_weight, 0) as weight,
        ibb.created_datetime as created_at,
        ibb.updated_datetime as updated_at
    FROM core.t_import_bl_base ibb
    LEFT JOIN core.t_import_bl_customs ibc ON ibb.ibb_id = ibc.ibc_bl_id
    LEFT JOIN core.t_import_bl_delivery ibd ON ibb.ibb_id = ibd.ibd_bl_id
    LEFT JOIN core.t_import_bl_tracking ibt ON ibb.ibb_id = ibt.ibt_bl_id;

    -- ビュー v_import_sea_houses にコメントを追加
    COMMENT ON VIEW warehouse.v_import_sea_houses IS '海上輸入ハウス';
    COMMENT ON COLUMN warehouse.v_import_sea_houses.import_sea_house_id IS '海上輸入ハウスID';
    COMMENT ON COLUMN warehouse.v_import_sea_houses.import_sea_master_id IS '海上輸入マスターID';
    COMMENT ON COLUMN warehouse.v_import_sea_houses.house_number IS 'ハウス番号';
    COMMENT ON COLUMN warehouse.v_import_sea_houses.barcode_number IS 'バーコード番号';
    COMMENT ON COLUMN warehouse.v_import_sea_houses.house_status IS 'ハウスステータス';
    COMMENT ON COLUMN warehouse.v_import_sea_houses.cargo_status IS '貨物ステータス';
    COMMENT ON COLUMN warehouse.v_import_sea_houses.expected_cargo IS '予定個数';
    COMMENT ON COLUMN warehouse.v_import_sea_houses.prepare_declaration_class IS '予備申告区分(1/2/3)';
    COMMENT ON COLUMN warehouse.v_import_sea_houses.customs_suspend_reason IS '通関留め理由';
    COMMENT ON COLUMN warehouse.v_import_sea_houses.declaration_datetime IS '申告日時';
    COMMENT ON COLUMN warehouse.v_import_sea_houses.clearance_permit_date IS '通関許可日時';
    COMMENT ON COLUMN warehouse.v_import_sea_houses.description IS '品名';
    COMMENT ON COLUMN warehouse.v_import_sea_houses.weight IS '重量';
    COMMENT ON COLUMN warehouse.v_import_sea_houses.created_at IS '作成日時';
    COMMENT ON COLUMN warehouse.v_import_sea_houses.updated_at IS '更新日時';

-- ============================================================================
-- インデックス作成
-- ============================================================================

-- 航空輸入関連
CREATE INDEX IF NOT EXISTS idx_import_awb_base_mawb_id ON core.t_import_awb_base(iab_mawb_id);
CREATE INDEX IF NOT EXISTS idx_import_awb_delivery_awb_id ON core.t_import_awb_delivery(iad_awb_id);
CREATE INDEX IF NOT EXISTS idx_import_awb_customs_awb_id ON core.t_import_awb_customs(iac_awb_id);
CREATE INDEX IF NOT EXISTS idx_import_awb_general_awb_id ON core.t_import_awb_general(iag_awb_id);
CREATE INDEX IF NOT EXISTS idx_import_awb_tracking_awb_id ON core.t_import_awb_tracking(iat_awb_id);

-- 海上輸入関連
CREATE INDEX IF NOT EXISTS idx_import_bl_base_mbl_id ON core.t_import_bl_base(ibb_mbl_id);
CREATE INDEX IF NOT EXISTS idx_import_bl_delivery_bl_id ON core.t_import_bl_delivery(ibd_bl_id);
CREATE INDEX IF NOT EXISTS idx_import_bl_customs_bl_id ON core.t_import_bl_customs(ibc_bl_id);
CREATE INDEX IF NOT EXISTS idx_import_bl_tracking_bl_id ON core.t_import_bl_tracking(ibt_bl_id);
CREATE INDEX IF NOT EXISTS idx_import_mbl_container_ism_id ON core.t_import_mbl_container(smc_ism_id);

-- 航空輸入関連
CREATE INDEX IF NOT EXISTS idx_import_awb_tracking_permit_datetime ON core.t_import_awb_tracking(iat_permit_datetime);
CREATE INDEX IF NOT EXISTS idx_import_awb_tracking_declaration_datetime ON core.t_import_awb_tracking(iat_declaration_datetime);
CREATE INDEX IF NOT EXISTS idx_import_awb_tracking_carry_in_datetime ON core.t_import_awb_tracking(iat_customs_warehouse_carry_in_datetime);
CREATE INDEX IF NOT EXISTS idx_import_awb_tracking_carry_out_datetime ON core.t_import_awb_tracking(iat_customs_warehouse_carry_out_datetime);
CREATE INDEX IF NOT EXISTS idx_import_awb_tracking_delivery_datetime ON core.t_import_awb_tracking(iat_delivery_provider_request_datetime);
CREATE INDEX IF NOT EXISTS idx_import_awb_customs_hpk_datetime ON core.t_import_awb_customs(iac_hpk_created_datetime);

-- 海上輸入関連
CREATE INDEX IF NOT EXISTS idx_import_bl_tracking_permit_datetime ON core.t_import_bl_tracking(ibt_permit_datetime);
CREATE INDEX IF NOT EXISTS idx_import_bl_tracking_declaration_datetime ON core.t_import_bl_tracking(ibt_declaration_datetime);
CREATE INDEX IF NOT EXISTS idx_import_bl_tracking_carry_in_datetime ON core.t_import_bl_tracking(ibt_customs_warehouse_carry_in_datetime);
CREATE INDEX IF NOT EXISTS idx_import_bl_tracking_carry_out_datetime ON core.t_import_bl_tracking(ibt_customs_warehouse_carry_out_datetime);
CREATE INDEX IF NOT EXISTS idx_import_bl_tracking_delivery_datetime ON core.t_import_bl_tracking(ibt_delivery_provider_request_datetime);
CREATE INDEX IF NOT EXISTS idx_import_bl_customs_bia_datetime ON core.t_import_bl_customs(ibc_bia_created_datetime);

-- その他
CREATE INDEX IF NOT EXISTS idx_delivery_service_provider_code ON core.m_delivery_service_provider(dsp_delivery_service_provider_code);
CREATE INDEX IF NOT EXISTS idx_employee_code ON core.m_employee(emp_employee_code);
CREATE INDEX IF NOT EXISTS idx_import_awb_customs_composite ON core.t_import_awb_customs(iac_awb_id, iac_is_preliminary_declaration);
CREATE INDEX IF NOT EXISTS idx_import_bl_customs_composite ON core.t_import_bl_customs(ibc_bl_id, ibc_is_preliminary_declaration);