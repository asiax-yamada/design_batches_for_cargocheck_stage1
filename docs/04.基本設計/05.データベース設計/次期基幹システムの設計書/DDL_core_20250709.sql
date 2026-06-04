-- Project Name : 次期基幹システム
-- Date/Time    : 2025/07/09 11:35:03
-- Author       : s-sato
-- RDBMS Type   : PostgreSQL
-- Application  : A5:SQL Mk-2

-- 汎用コード変換マスタ
drop table if exists m_code_mappings cascade;

create table m_code_mappings (
  cmp_mapping_group character varying(50) not null
  , cmp_mapping_group_name character varying(100) not null
  , cmp_internal_code character varying(100) not null
  , cmp_external_system character varying(100) not null
  , cmp_external_code character varying(100) not null
  , cmp_description text
  , cmp_id serial not null
  , created_datetime timestamp
  , created_by character varying(15)
  , created_program_id character varying(20)
  , updated_datetime timestamp
  , updated_by character varying(15)
  , updated_program_id character varying(20)
  , constraint m_code_mappings_PKC primary key (cmp_id)
) ;

alter table m_code_mappings add constraint uq_cmp_01
  unique (cmp_mapping_group,cmp_internal_code,cmp_external_system) ;

-- 輸入申告B/Lデータ-コンテナ情報
drop table if exists t_import_bl_container cascade;

create table t_import_bl_container (
  sbc_bl_id bigint not null
  , sbc_bl_number character varying(30) not null
  , sbc_row_number integer not null
  , sbc_container_type character varying(4) not null
  , sbc_container_number character varying(11)
  , sbc_seal_number character varying(15)
  , sbc_quantity numeric(6)
  , sbc_weight numeric(10,1)
  , sbc_volume numeric(7,3)
  , sbc_container_pickup_date date
  , sbc_id bigserial not null
  , created_datetime timestamp
  , created_by character varying(15)
  , created_program_id character varying(20)
  , updated_datetime timestamp
  , updated_by character varying(15)
  , updated_program_id character varying(20)
  , constraint t_import_bl_container_PKC primary key (sbc_id)
) ;

alter table t_import_bl_container add constraint uc_sbc_01
  unique (sbc_bl_id,sbc_row_number) ;

create index idx_sbc_01
  on t_import_bl_container(sbc_bl_number);

-- 輸入申告B/Lデータ-ファイル
drop table if exists t_import_bl_file cascade;

create table t_import_bl_file (
  ibf_bl_id bigint not null
  , ibf_bl_number character varying(30) not null
  , ibf_file_class character varying(30) not null
  , ibf_row_number integer not null
  , ibf_file_name character varying(50) not null
  , ibf_file_extension character varying(20) not null
  , ibf_file_data bytea not null
  , ibf_id bigserial not null
  , created_datetime timestamp
  , created_by character varying(15)
  , created_program_id character varying(20)
  , updated_datetime timestamp
  , updated_by character varying(15)
  , updated_program_id character varying(20)
  , constraint t_import_bl_file_PKC primary key (ibf_id)
) ;

alter table t_import_bl_file add constraint uc_ibf_01
  unique (ibf_bl_id,ibf_file_class,ibf_row_number) ;

create index idx_ibf_01
  on t_import_bl_file(ibf_bl_number);

-- 輸入申告B/Lデータ-追跡
drop table if exists t_import_bl_tracking cascade;

create table t_import_bl_tracking (
  ibt_bl_id bigint not null
  , ibt_bl_number character varying(30) not null
  , ibt_tracking_status_code character varying(4) not null
  , ibt_customs_warehouse_carry_in_datetime timestamp
  , ibt_customs_warehouse_carry_in_by character varying(10)
  , ibt_customs_warehouse_carry_in_pic_name character varying(60)
  , ibt_declaration_datetime timestamp
  , ibt_declaration_by character varying(10)
  , ibt_permit_datetime timestamp
  , ibt_permit_by character varying(10)
  , ibt_customs_warehouse_carry_out_datetime timestamp
  , ibt_customs_warehouse_carry_out_by character varying(10)
  , ibt_customs_warehouse_carry_out_pic_name character varying(60)
  , ibt_delivery_provider_request_datetime timestamp
  , ibt_delivery_provider_request_by character varying(10)
  , ibt_shipment_datetime timestamp
  , ibt_shipment_by character varying(10)
  , ibt_shipment_pic_name character varying(60)
  , ibt_retention_days integer
  , ibt_is_return_required numeric(1) default 0 not null
  , ibt_return_datetime timestamp
  , ibt_is_forward_required numeric(1) default 0 not null
  , ibt_forward_datetime timestamp
  , ibt_inspection_transfer_status character varying(10)
  , ibt_customs_custody_status character varying(10)
  , ibt_id bigserial not null
  , created_datetime timestamp
  , created_by character varying(15)
  , created_program_id character varying(20)
  , updated_datetime timestamp
  , updated_by character varying(15)
  , updated_program_id character varying(20)
  , constraint t_import_bl_tracking_PKC primary key (ibt_id)
) ;

alter table t_import_bl_tracking add constraint uc_ibt_01
  unique (ibt_bl_id) ;

create index idx_ibt_01
  on t_import_bl_tracking(ibt_bl_number);

-- 輸入申告B/Lデータ-インボイス
drop table if exists t_import_bl_invoice cascade;

create table t_import_bl_invoice (
  ibi_bl_id bigint not null
  , ibi_bl_number character varying(30) not null
  , ibi_row_number numeric(5) not null
  , ibi_goods_name character varying(50)
  , ibi_material character varying(50)
  , ibi_price numeric(11,2)
  , ibi_quantity numeric(9,2)
  , ibi_unit character varying(2)
  , ibi_amount numeric(18,2)
  , ibi_currency_code character varying(3)
  , ibi_origin_code character varying(2)
  , ibi_item_code character varying(9)
  , ibi_code_for_naccs character varying(1)
  , ibi_representative_goods_class numeric(1)
  , ibi_remarks character varying(200)
  , ibi_id bigserial not null
  , created_datetime timestamp
  , created_by character varying(15)
  , created_program_id character varying(20)
  , updated_datetime timestamp
  , updated_by character varying(15)
  , updated_program_id character varying(20)
  , constraint t_import_bl_invoice_PKC primary key (ibi_id)
) ;

alter table t_import_bl_invoice add constraint uc_ibi_01
  unique (ibi_bl_id,ibi_row_number) ;

create index idx_ibi_01
  on t_import_bl_invoice(ibi_bl_number);

-- 輸入申告B/Lデータ-配送
drop table if exists t_import_bl_delivery cascade;

create table t_import_bl_delivery (
  ibd_bl_id bigint not null
  , ibd_bl_number character varying(30) not null
  , ibd_importer_name_ja character varying(200)
  , ibd_importer_pic character varying(50)
  , ibd_importer_address_ja character varying(200)
  , ibd_importer_tel_number character varying(20)
  , ibd_cnee_name character varying(200)
  , ibd_cnee_pic character varying(50)
  , ibd_cnee_post_number character varying(20)
  , ibd_cnee_address character varying(200)
  , ibd_cnee_address_building_name character varying(200)
  , ibd_cnee_tel_number character varying(20)
  , ibd_cnee_caution character varying(200)
  , ibd_cnee_remarks character varying(200)
  , ibd_delivery_request_datetime timestamp
  , ibd_cnee_name_modify character varying(200)
  , ibd_cnee_post_number_modify character varying(20)
  , ibd_cnee_address_modify character varying(200)
  , ibd_cnee_address_building_name_modify character varying(200)
  , ibd_cnee_tel_number_modify character varying(20)
  , ibd_delivery_class character varying(10)
  , ibd_delivery_class_name character varying(50)
  , ibd_domestic_horizontal_warehouse_code character varying(10)
  , ibd_domestic_horizontal_warehouse_name character varying(50)
  , ibd_dsp_code character varying(10)
  , ibd_dsp_inquiry_number1 character varying(30)
  , ibd_dsp_inquiry_number2 character varying(30)
  , ibd_dsp_inquiry_number2_remarks character varying(200)
  , ibd_dsp_inquiry_number3 character varying(30)
  , ibd_dsp_inquiry_number3_remarks character varying(200)
  , ibd_dsp_inquiry_number4 character varying(30)
  , ibd_dsp_inquiry_number4_remarks character varying(200)
  , ibd_dsp_inquiry_number5 character varying(30)
  , ibd_dsp_inquiry_number5_remarks character varying(200)
  , ibd_payment_class numeric(1)
  , ibd_collect_class numeric(1)
  , ibd_collect_amount numeric(7)
  , ibd_collect_cancel_reason character varying(200)
  , ibd_delivery_store_code character varying(10)
  , ibd_requester_name character varying(200)
  , ibd_requester_post_number character varying(20)
  , ibd_requester_address character varying(200)
  , ibd_requester_tel_number character varying(20)
  , ibd_receipt_return_required numeric(1) default 0 not null
  , ibd_delivery_arrangement_status_code character varying(10)
  , ibd_delivery_arrangement_status character varying(50)
  , ibd_delivery_datetime timestamp
  , ibd_id bigserial not null
  , created_datetime timestamp
  , created_by character varying(15)
  , created_program_id character varying(20)
  , updated_datetime timestamp
  , updated_by character varying(15)
  , updated_program_id character varying(20)
  , constraint t_import_bl_delivery_PKC primary key (ibd_id)
) ;

alter table t_import_bl_delivery add constraint uc_ibd_01
  unique (ibd_bl_id) ;

create index idx_ibd_01
  on t_import_bl_delivery(ibd_bl_number);

-- 輸入申告B/Lデータ-通関
drop table if exists t_import_bl_customs cascade;

create table t_import_bl_customs (
  ibc_bl_id bigint not null
  , ibc_bl_number character varying(30) not null
  , ibc_shpr_name_en character varying(200)
  , ibc_shpr_address_en character varying(200)
  , ibc_shpr_tel_number character varying(20)
  , ibc_importer_name_en character varying(200)
  , ibc_importer_address_en character varying(200)
  , ibc_importer_tel_number character varying(20)
  , ibc_total_quantity numeric(6)
  , ibc_outer_package_code character varying(2)
  , ibc_total_weight numeric(10,1)
  , ibc_length numeric(6,1)
  , ibc_width numeric(6,1)
  , ibc_height numeric(6,1)
  , ibc_volume numeric(7,3)
  , ibc_volume_weight numeric(10,1)
  , ibc_price_quotation character varying(3)
  , ibc_total_amount numeric(20,2)
  , ibc_currency_code character varying(3)
  , ibc_realtime_account_class numeric(1) default 0 not null
  , ibc_importer_realtime_account_number character varying(14)
  , ibc_representative_goods_name character varying(200)
  , ibc_ic_class character varying(3)
  , ibc_cargo_handling_content_code character varying(10)
  , ibc_cargo_handling_content character varying(50)
  , ibc_hold_code character varying(10)
  , ibc_hold character varying(50)
  , ibc_attachment_request_form numeric(1) default 0 not null
  , ibc_invoice_quantity integer
  , ibc_declaration_condition numeric(1) default 0 not null
  , ibc_declaration_condition_content integer[]
  , ibc_declaration_condition_detail character varying(50)
  , ibc_purchase_price numeric(1) default 0 not null
  , ibc_insurance_code character varying(10) not null
  , ibc_insurance character varying(50)
  , ibc_insurance_detail character varying(50)
  , ibc_other_laws numeric(1) default 0 not null
  , ibc_other_laws_content integer[]
  , ibc_other_laws_content_other character varying(50)
  , ibc_producing_area_code character varying(10) not null
  , ibc_producing_area character varying(50)
  , ibc_producing_area_other character varying(50)
  , ibc_reserve_necessity numeric(1) default 0 not null
  , ibc_permit_necessity numeric(1) default 0 not null
  , ibc_product_description text
  , ibc_other_remarks_or_necessary_work text
  , ibc_designation_hs_code character varying(200)
  , ibc_tax_correspondence_code character varying(10) not null
  , ibc_tax_correspondence character varying(50)
  , ibc_tax_correspondence_detail character varying(100)
  , ibc_mark text
  , ibc_final_or_forecast numeric(1) default 1 not null
  , ibc_customs_status_code character varying(10)
  , ibc_customs_status character varying(50)
  , ibc_customs_pic_code character varying(10)
  , ibc_customs_specialist_code character varying(10)
  , ibc_freight_class_code character varying(1)
  , ibc_freight numeric(9, 2)
  , ibc_freight_currency_code character varying(3)
  , ibc_naccs_code character varying(17)
  , ibc_is_importer_info_duplicated numeric(1) default 0 not null
  , ibc_declaration_expected_date date
  , ibc_declaration_number character varying(11)
  , ibc_is_preliminary_declaration numeric(1) default 0 not null
  , ibc_declaration_class character varying(4)
  , ibc_is_inspection_confirmed numeric(1) default 0 not null
  , ibc_import_customs_duty numeric(10,2)
  , ibc_import_consumption_tax numeric(10,2)
  , ibc_region_consumption_tax numeric(10,2)
  , ibc_account_identification character varying(1)
  , ibc_extension_of_payment_due_date character varying(1)
  , ibc_payment_method_identification character varying(1)
  , ibc_transport_location_identification character varying(1)
  , ibc_transport_location_post_number character varying(7)
  , ibc_transport_location_address_1 character varying(15)
  , ibc_transport_location_address_2 character varying(35)
  , ibc_transport_location_address_3 character varying(35)
  , ibc_transport_location_address_4 character varying(70)
  , ibc_name_identification character varying(1)
  , ibc_transport_location_name character varying(70)
  , ibc_transport_location_tel_number character varying(11)
  , ibc_ec_goods_identification character varying(1)
  , ibc_platform_code character varying(6)
  , ibc_platform_name character varying(70)
  , ibc_pre_declaration_hold_reason_code character varying(10)
  , ibc_pre_declaration_hold_reason character varying(50)
  , ibc_is_post_declaration_hold numeric(1) default 0 not null
  , ibc_post_declaration_hold_reason character varying(100)
  , ibc_is_post_declaration_ip_hold numeric(1) default 0 not null
  , ibc_post_declaration_ip_hold_reason character varying(100)
  , ibc_permit_notice_file_path character varying(512)
  , ibc_inspection_designation_file_path character varying(512)
  , ibc_bia_created_datetime timestamp
  , ibc_bia_created_by character varying(10)
  , ibc_bia_created_pic_name character varying(60)
  , ibc_cts_created_datetime timestamp
  , ibc_cts_created_by character varying(10)
  , ibc_cts_created_pic_name character varying(60)
  , ibc_nvc01_created_datetime timestamp
  , ibc_nvc01_created_by character varying(10)
  , ibc_nvc01_created_pic_name character varying(60)
  , ibc_ida_created_datetime timestamp
  , ibc_ida_created_by character varying(10)
  , ibc_ida_created_pic_name character varying(60)
  , ibc_idc_created_datetime timestamp
  , ibc_idc_created_by character varying(10)
  , ibc_idc_created_pic_name character varying(60)
  , ibc_mic_created_datetime timestamp
  , ibc_mic_created_by character varying(10)
  , ibc_mic_created_pic_name character varying(60)
  , ibc_id bigserial not null
  , created_datetime timestamp
  , created_by character varying(15)
  , created_program_id character varying(20)
  , updated_datetime timestamp
  , updated_by character varying(15)
  , updated_program_id character varying(20)
  , constraint t_import_bl_customs_PKC primary key (ibc_id)
) ;

alter table t_import_bl_customs add constraint uc_ibc_01
  unique (ibc_bl_id) ;

create index idx_ibc_01
  on t_import_bl_customs(ibc_bl_number);

-- 輸入申告B/Lデータ-基本
drop table if exists t_import_bl_base cascade;

create table t_import_bl_base (
  ibb_bl_number character varying(30) not null
  , ibb_mbl_id bigint
  , ibb_mbl_number character varying(30)
  , ibb_case_number character varying(12) not null
  , ibb_case_branch_number character varying(3)
  , ibb_agency_code character varying(20)
  , ibb_customs_broker_code character varying(10)
  , ibb_bonded_warehouse_code character varying(5)
  , ibb_departure_date date
  , ibb_arrival_date date
  , ibb_expected_arrival_date date
  , ibb_departure_port_code character varying(3)
  , ibb_arrival_port_code character varying(3)
  , ibb_main_vessel_code character varying(15)
  , ibb_vessel_name character varying(100)
  , ibb_voyage_number character varying(50)
  , ibb_call_sign character varying(30)
  , ibb_carry_in_confirmation_number character varying(35)
  , ibb_transport_type character varying(3) not null
  , ibb_case_class character varying(3) not null
  , ibb_transaction_type character varying(3) not null
  , ibb_sequential_number numeric(5)
  , ibb_cs_remarks character varying(200)
  , ibb_customs_remarks character varying(200)
  , ibb_customs_suspend_reason character varying(200)
  , ibb_billing_management_remarks character varying(200)
  , ibb_outer_abnormal_state_code character varying(10)
  , ibb_outer_abnormal_state character varying(50)
  , ibb_outer_abnormal_quantity numeric(6)
  , ibb_abnormal_correction_content_code character varying(10)
  , ibb_abnormal_correction_content character varying(50)
  , ibb_outer_abnormal_report_completed numeric(1) default 0 not null
  , ibb_outer_abnormal_remarks character varying(200)
  , ibb_an_issue_date date
  , ibb_an_payment_confirmation_date date
  , ibb_shipping_scheduled_datetime timestamp
  , ibb_cfs_remarks character varying(200)
  , ibb_sales_pic_code character varying(10)
  , ibb_pic_code character varying(10)
  , ibb_sub_pic_code1 character varying(10)
  , ibb_sub_pic_code2 character varying(10)
  , ibb_sub_pic_code3 character varying(10)
  , ibb_sub_pic_code4 character varying(10)
  , ibb_sub_pic_code5 character varying(10)
  , ibb_cargo_kind_code character varying(10)
  , ibb_cargo_kind character varying(50)
  , ibb_declaration_wish_date date
  , ibb_permit_wish_date date
  , ibb_tokai_work_request numeric(1) default 0 not null
  , ibb_container_pickup_yard character varying(5)
  , ibb_drayage_carrier_code character varying(10)
  , ibb_drayage_carrier character varying(50)
  , ibb_rss_order numeric(1) default 0 not null
  , ibb_olc_completed numeric(1) default 0 not null
  , ibb_cy_cfs_carry_in_date date
  , ibb_cy_cfs_caryy_out_date date
  , ibb_devanning_datetime timestamp
  , ibb_devan_post_number character varying(20)
  , ibb_devan_address_1 character varying(200)
  , ibb_devan_address_2 character varying(200)
  , ibb_an_internal_code character varying(10)
  , ibb_an_internal character varying(50)
  , ibb_an_shipping_company_code character varying(10)
  , ibb_an_shipping_company character varying(50)
  , ibb_free_time date
  , ibb_case_completed numeric(1) default 0 not null
  , ibb_jp_foreign_payment_status integer[]
  , ibb_billing_request_code character varying(10) not null
  , ibb_billing_request character varying(50)
  , ibb_accounting_response_code character varying(10) not null
  , ibb_accounting_response character varying(50)
  , ibb_overseas_work_and_freight_return numeric(1) default 0 not null
  , ibb_accounting_contact_remarks character varying(200)
  , ibb_canceled numeric(1) default 0 not null
  , ibb_cancellation_reason character varying(50)
  , ibb_cancel_datetime timestamp
  , ibb_canceled_by character varying(10)
  , ibb_id bigserial not null
  , created_datetime timestamp
  , created_by character varying(15)
  , created_program_id character varying(20)
  , updated_datetime timestamp
  , updated_by character varying(15)
  , updated_program_id character varying(20)
  , constraint t_import_bl_base_PKC primary key (ibb_id)
) ;

create index idx_ibb_01
  on t_import_bl_base(ibb_bl_number);

create index idx_ibb_02
  on t_import_bl_base(ibb_mbl_id);

create index idx_ibb_03
  on t_import_bl_base(ibb_mbl_number);

create index idx_ibb_04
  on t_import_bl_base(ibb_case_number);

-- 輸入申告AWBデータ-ファイル
drop table if exists t_import_awb_file cascade;

create table t_import_awb_file (
  iaf_awb_id bigint not null
  , iaf_awb_number character varying(30) not null
  , iaf_file_class character varying(30) not null
  , iaf_row_number integer not null
  , iaf_file_name character varying(50) not null
  , iaf_file_extension character varying(20) not null
  , iaf_file_data bytea not null
  , iaf_id bigserial not null
  , created_datetime timestamp
  , created_by character varying(15)
  , created_program_id character varying(20)
  , updated_datetime timestamp
  , updated_by character varying(15)
  , updated_program_id character varying(20)
  , constraint t_import_awb_file_PKC primary key (iaf_id)
) ;

alter table t_import_awb_file add constraint uc_iaf_01
  unique (iaf_awb_id,iaf_file_class,iaf_row_number) ;

create index idx_iaf_01
  on t_import_awb_file(iaf_awb_number);

-- 輸入申告AWBデータ-一般
drop table if exists t_import_awb_general cascade;

create table t_import_awb_general (
  iag_awb_id bigint not null
  , iag_awb_number character varying(30) not null
  , iag_pic_code character varying(10)
  , iag_sub_pic_code1 character varying(10)
  , iag_sub_pic_code2 character varying(10)
  , iag_sub_pic_code3 character varying(10)
  , iag_sub_pic_code4 character varying(10)
  , iag_sub_pic_code5 character varying(10)
  , iag_case_kind character varying(10) not null
  , iag_olt_completed numeric(1) default 0 not null
  , iag_bonded_delivery_date date
  , iag_bonded_transport_code character varying(10)
  , iag_bonded_carrier_code character varying(10)
  , iag_bonded_transport_departure_time time
  , iag_bonded_transport_arrival_time time
  , iag_declaration_cut_time time
  , iag_other_company_customs_info character varying(50)
  , iag_delivery_request_to character varying(10) not null
  , iag_delivery_request_content integer[]
  , iag_delivery_request_content_remarks character varying(200)
  , iag_other_company_management_number character varying(30)
  , iag_case_completed numeric(1) default 0 not null
  , iag_hold character varying(10)
  , iag_attachment_request_form numeric(1) default 0 not null
  , iag_declaration_condition numeric(1) default 0 not null
  , iag_declaration_condition_content integer[]
  , iag_declaration_condition_detail character varying(50)
  , iag_purchase_price numeric(1) default 0 not null
  , iag_insurance character varying(10) not null
  , iag_insurance_detail character varying(50)
  , iag_other_laws numeric(1) default 0 not null
  , iag_other_laws_content integer[]
  , iag_other_laws_content_other character varying(50)
  , iag_producing_area character varying(10) not null
  , iag_producing_area_other character varying(50)
  , iag_reserve_necessity numeric(1) default 0 not null
  , iag_prepare_declaration character varying(10) not null
  , iag_permit_necessity numeric(1) default 0 not null
  , iag_declaration_note character varying(200)
  , iag_designation_hs_code character varying(200)
  , iag_tax_correspondence character varying(10) not null
  , iag_tax_correspondence_detail character varying(100)
  , iag_customs_status character varying(10)
  , iag_customs_pic_code character varying(10)
  , iag_customs_specialist_code character varying(10)
  , iag_house_break numeric(1) default 0 not null
  , iag_paid_emergency numeric(1) default 0 not null
  , iag_matching character varying(10)
  , iag_document_pick_completed numeric(1) default 0 not null
  , iag_delivery_arrangement character varying(10) not null
  , iag_delivery_arrangement_status character varying(10)
  , iag_delivery_datetime timestamp
  , iag_pod_completed numeric(1) default 0 not null
  , iag_additional_work character varying(10)
  , iag_billing_request_amended_declaration numeric(1) default 0 not null
  , iag_billing_request character varying(10) not null
  , iag_accounting_response character varying(10) not null
  , iag_overseas_work_and_freight_return numeric(1) default 0 not null
  , iag_accounting_contact_remarks character varying(200)
  , iag_final_or_forecast numeric(1) default 1 not null
  , iag_hold_completed numeric(1) default 0 not null
  , iag_canceled numeric(1) default 0 not null
  , iag_cancellation_reason character varying(50)
  , iag_canceled_datetime timestamp
  , iag_canceled_by character varying(10)
  , iag_arrangement_pic_code character varying(10)
  , iag_id bigserial not null
  , created_datetime timestamp
  , created_by character varying(15)
  , created_program_id character varying(20)
  , updated_datetime timestamp
  , updated_by character varying(15)
  , updated_program_id character varying(20)
  , constraint t_import_awb_general_PKC primary key (iag_id)
) ;

alter table t_import_awb_general add constraint uc_iag_01
  unique (iag_awb_id) ;

create index idx_iag_01
  on t_import_awb_general(iag_awb_number);

-- 輸入申告AWBデータ-追跡
drop table if exists t_import_awb_tracking cascade;

create table t_import_awb_tracking (
  iat_awb_id bigint not null
  , iat_awb_number character varying(30) not null
  , iat_tracking_status_code character varying(4) not null
  , iat_customs_warehouse_carry_in_datetime timestamp
  , iat_customs_warehouse_carry_in_by character varying(10)
  , iat_customs_warehouse_carry_in_pic_name character varying(60)
  , iat_declaration_datetime timestamp
  , iat_declaration_by character varying(10)
  , iat_permit_datetime timestamp
  , iat_permit_by character varying(10)
  , iat_customs_warehouse_carry_out_datetime timestamp
  , iat_customs_warehouse_carry_out_by character varying(10)
  , iat_customs_warehouse_carry_out_pic_name character varying(60)
  , iat_delivery_provider_request_datetime timestamp
  , iat_delivery_provider_request_by character varying(10)
  , iat_shipment_datetime timestamp
  , iat_shipment_by character varying(10)
  , iat_shipment_pic_name character varying(60)
  , iat_retention_days integer
  , iat_is_return_required numeric(1) default 0 not null
  , iat_return_datetime timestamp
  , iat_is_forward_required numeric(1) default 0 not null
  , iat_forward_datetime timestamp
  , iat_inspection_transfer_status character varying(10)
  , iat_customs_custody_status character varying(10)
  , iat_id bigserial not null
  , created_datetime timestamp
  , created_by character varying(15)
  , created_program_id character varying(20)
  , updated_datetime timestamp
  , updated_by character varying(15)
  , updated_program_id character varying(20)
  , constraint t_import_awb_tracking_PKC primary key (iat_id)
) ;

alter table t_import_awb_tracking add constraint uc_iat_01
  unique (iat_awb_id) ;

create index idx_iat_01
  on t_import_awb_tracking(iat_awb_number);

-- 輸入申告AWBデータ-インボイス
drop table if exists t_import_awb_invoice cascade;

create table t_import_awb_invoice (
  iai_awb_id bigint not null
  , iai_awb_number character varying(30) not null
  , iai_row_number numeric(5) not null
  , iai_goods_name character varying(50)
  , iai_material character varying(50)
  , iai_price numeric(11,2)
  , iai_quantity numeric(9,2)
  , iai_unit character varying(2)
  , iai_amount numeric(18,2)
  , iai_currency_code character varying(3)
  , iai_origin_code character varying(2)
  , iai_item_code character varying(9)
  , iai_code_for_naccs character varying(1)
  , iai_representative_goods_class numeric(1)
  , iai_remarks character varying(200)
  , iai_id bigserial not null
  , created_datetime timestamp
  , created_by character varying(15)
  , created_program_id character varying(20)
  , updated_datetime timestamp
  , updated_by character varying(15)
  , updated_program_id character varying(20)
  , constraint t_import_awb_invoice_PKC primary key (iai_id)
) ;

alter table t_import_awb_invoice add constraint uc_iai_01
  unique (iai_awb_id,iai_row_number) ;

create index idx_iai_01
  on t_import_awb_invoice(iai_awb_number);

-- 輸入申告AWBデータ-配送
drop table if exists t_import_awb_delivery cascade;

create table t_import_awb_delivery (
  iad_awb_id bigint not null
  , iad_awb_number character varying(30) not null
  , iad_importer_name_ja character varying(200)
  , iad_importer_pic character varying(50)
  , iad_importer_address_ja character varying(200)
  , iad_importer_tel_number character varying(20)
  , iad_cnee_name character varying(200)
  , iad_cnee_pic character varying(50)
  , iad_cnee_post_number character varying(20)
  , iad_cnee_address character varying(200)
  , iad_cnee_address_building_name character varying(200)
  , iad_cnee_tel_number character varying(20)
  , iad_cnee_caution character varying(200)
  , iad_cnee_remarks character varying(200)
  , iad_delivery_request_datetime timestamp
  , iad_cnee_name_modify character varying(200)
  , iad_cnee_post_number_modify character varying(20)
  , iad_cnee_address_modify character varying(200)
  , iad_cnee_address_building_name_modify character varying(200)
  , iad_cnee_tel_number_modify character varying(20)
  , iad_delivery_class character varying(10)
  , iad_delivery_class_name character varying(50)
  , iad_domestic_horizontal_warehouse_code character varying(10)
  , iad_domestic_horizontal_warehouse_name character varying(50)
  , iad_dsp_code character varying(10)
  , iad_dsp_inquiry_number1 character varying(30)
  , iad_dsp_inquiry_number2 character varying(30)
  , iad_dsp_inquiry_number2_remarks character varying(200)
  , iad_dsp_inquiry_number3 character varying(30)
  , iad_dsp_inquiry_number3_remarks character varying(200)
  , iad_dsp_inquiry_number4 character varying(30)
  , iad_dsp_inquiry_number4_remarks character varying(200)
  , iad_dsp_inquiry_number5 character varying(30)
  , iad_dsp_inquiry_number5_remarks character varying(200)
  , iad_payment_class numeric(1)
  , iad_collect_class numeric(1)
  , iad_collect_amount numeric(7)
  , iad_collect_cancel_reason character varying(200)
  , iad_delivery_store_code character varying(10)
  , iad_requester_name character varying(200)
  , iad_requester_post_number character varying(20)
  , iad_requester_address character varying(200)
  , iad_requester_tel_number character varying(20)
  , iad_package_photo_required numeric(1) default 0 not null
  , iad_receipt_return_required numeric(1) default 0 not null
  , iad_id bigserial not null
  , created_datetime timestamp
  , created_by character varying(15)
  , created_program_id character varying(20)
  , updated_datetime timestamp
  , updated_by character varying(15)
  , updated_program_id character varying(20)
  , constraint t_import_awb_delivery_PKC primary key (iad_id)
) ;

alter table t_import_awb_delivery add constraint uc_iad_01
  unique (iad_awb_id) ;

create index idx_iad_01
  on t_import_awb_delivery(iad_awb_number);

-- 輸入申告AWBデータ-通関
drop table if exists t_import_awb_customs cascade;

create table t_import_awb_customs (
  iac_awb_id bigint not null
  , iac_awb_number character varying(30) not null
  , iac_shpr_name_en character varying(200)
  , iac_shpr_address_en character varying(200)
  , iac_shpr_tel_number character varying(20)
  , iac_importer_name_en character varying(200)
  , iac_importer_address_en character varying(200)
  , iac_importer_tel_number character varying(20)
  , iac_total_quantity numeric(6)
  , iac_outer_package_code character varying(2)
  , iac_total_weight numeric(10,1)
  , iac_length numeric(6,1)
  , iac_width numeric(6,1)
  , iac_height numeric(6,1)
  , iac_volume numeric(7,3)
  , iac_volume_weight numeric(10,1)
  , iac_price_quotation character varying(3)
  , iac_total_amount numeric(20,2)
  , iac_currency_code character varying(3)
  , iac_realtime_account_class numeric(1) default 0 not null
  , iac_importer_realtime_account_number character varying(14)
  , iac_representative_goods_name character varying(200)
  , iac_ic_class character varying(3)
  , iac_freight_class_code character varying(1)
  , iac_freight numeric(9, 2)
  , iac_freight_currency_code character varying(3)
  , iac_naccs_code character varying(17)
  , iac_is_importer_info_duplicated numeric(1) default 0 not null
  , iac_declaration_expected_date date
  , iac_declaration_number character varying(11)
  , iac_is_preliminary_declaration numeric(1) default 0 not null
  , iac_declaration_class character varying(4)
  , iac_is_inspection_confirmed numeric(1) default 0 not null
  , iac_import_customs_duty numeric(10,2)
  , iac_import_consumption_tax numeric(10,2)
  , iac_region_consumption_tax numeric(10,2)
  , iac_account_identification character varying(1)
  , iac_extension_of_payment_due_date character varying(1)
  , iac_payment_method_identification character varying(1)
  , iac_transport_location_identification character varying(1)
  , iac_transport_location_post_number character varying(7)
  , iac_transport_location_address_1 character varying(15)
  , iac_transport_location_address_2 character varying(35)
  , iac_transport_location_address_3 character varying(35)
  , iac_transport_location_address_4 character varying(70)
  , iac_name_identification character varying(1)
  , iac_transport_location_name character varying(70)
  , iac_transport_location_tel_number character varying(11)
  , iac_ec_goods_identification character varying(1)
  , iac_platform_code character varying(6)
  , iac_platform_name character varying(70)
  , iac_pre_declaration_hold_reason_code character varying(10)
  , iac_pre_declaration_hold_reason character varying(50)
  , iac_is_post_declaration_hold numeric(1) default 0 not null
  , iac_post_declaration_hold_reason character varying(100)
  , iac_is_post_declaration_ip_hold numeric(1) default 0 not null
  , iac_post_declaration_ip_hold_reason character varying(100)
  , iac_permit_notice_file_path character varying(512)
  , iac_inspection_designation_file_path character varying(512)
  , iac_hpk_created_datetime timestamp
  , iac_hpk_created_by character varying(10)
  , iac_hpk_created_pic_name character varying(60)
  , iac_out_created_datetime timestamp
  , iac_out_created_by character varying(10)
  , iac_out_created_pic_name character varying(60)
  , iac_hch01_created_datetime timestamp
  , iac_hch01_created_by character varying(10)
  , iac_hch01_created_pic_name character varying(60)
  , iac_hdm01_created_datetime timestamp
  , iac_hdm01_created_by character varying(10)
  , iac_hdm01_created_pic_name character varying(60)
  , iac_ida_created_datetime timestamp
  , iac_ida_created_by character varying(10)
  , iac_ida_created_pic_name character varying(60)
  , iac_idc_created_datetime timestamp
  , iac_idc_created_by character varying(10)
  , iac_idc_created_pic_name character varying(60)
  , iac_mic_created_datetime timestamp
  , iac_mic_created_by character varying(10)
  , iac_mic_created_pic_name character varying(60)
  , iac_chn_created_datetime timestamp
  , iac_chn_created_by character varying(10)
  , iac_chn_created_pic_name character varying(60)
  , iac_rsv_created_datetime timestamp
  , iac_rsv_created_by character varying(10)
  , iac_rsv_created_pic_name character varying(60)
  , iac_id bigserial not null
  , created_datetime timestamp
  , created_by character varying(15)
  , created_program_id character varying(20)
  , updated_datetime timestamp
  , updated_by character varying(15)
  , updated_program_id character varying(20)
  , constraint t_import_awb_customs_PKC primary key (iac_id)
) ;

alter table t_import_awb_customs add constraint uc_iac_01
  unique (iac_awb_id) ;

create index idx_iac_01
  on t_import_awb_customs(iac_awb_number);

-- 輸入申告AWBデータ-基本
drop table if exists t_import_awb_base cascade;

create table t_import_awb_base (
  iab_awb_number character varying(30) not null
  , iab_mawb_id bigint
  , iab_mawb_number character varying(11)
  , iab_case_number character varying(12) not null
  , iab_agency_code character varying(20)
  , iab_customs_broker_code character varying(10)
  , iab_bonded_warehouse_code character varying(5)
  , iab_departure_date date
  , iab_arrival_datetime timestamp
  , iab_expected_arrival_datetime timestamp
  , iab_departure_airport_code character varying(3)
  , iab_arrival_airport_code character varying(3)
  , iab_flight_number character varying(10)
  , iab_airport_bonded_warehouse_code character varying(5)
  , iab_case_class character varying(3) not null
  , iab_transaction_type character varying(3) not null
  , iab_cargo_class numeric(1) not null
  , iab_sequential_number numeric(5)
  , iab_cs_remarks character varying(200)
  , iab_customs_remarks character varying(200)
  , iab_customs_suspend_reason character varying(200)
  , iab_billing_management_remarks character varying(200)
  , iab_outer_abnormal_state_code character varying(10)
  , iab_outer_abnormal_state character varying(50)
  , iab_outer_abnormal_quantity numeric(6)
  , iab_abnormal_correction_content_code character varying(10)
  , iab_abnormal_correction_content character varying(50)
  , iab_outer_abnormal_report_completed numeric(1) default 0 not null
  , iab_outer_abnormal_remarks character varying(200)
  , iab_id bigserial not null
  , created_datetime timestamp
  , created_by character varying(15)
  , created_program_id character varying(20)
  , updated_datetime timestamp
  , updated_by character varying(15)
  , updated_program_id character varying(20)
  , constraint t_import_awb_base_PKC primary key (iab_id)
) ;

create index idx_iab_01
  on t_import_awb_base(iab_awb_number);

create index idx_iab_02
  on t_import_awb_base(iab_mawb_id);

create index idx_iab_03
  on t_import_awb_base(iab_mawb_number);

create index idx_iab_04
  on t_import_awb_base(iab_case_number);

-- 連携ログ-NACCS帳票
drop table if exists t_naccs_form_import_log cascade;

create table t_naccs_form_import_log (
  nfl_title character varying(100)
  , nfl_file_name character varying(100) not null
  , nfl_file_hash character varying(64)
  , nfl_hash_algorithm character varying(10)
  , nfl_file_path character varying(512) not null
  , nfl_key1 character varying(100)
  , nfl_key2 character varying(100)
  , nfl_key3 character varying(100)
  , nfl_key4 character varying(100)
  , nfl_key5 character varying(100)
  , nfl_trade_type character varying(2)
  , nfl_house_id bigint
  , nfl_processing_result_code numeric(2) not null
  , nfl_processing_result character varying(100)
  , nfl_id bigserial not null
  , created_datetime timestamp
  , created_by character varying(15)
  , created_program_id character varying(20)
  , updated_datetime timestamp
  , updated_by character varying(15)
  , updated_program_id character varying(20)
  , constraint t_naccs_form_import_log_PKC primary key (nfl_id)
) ;

create index idx_nfl_01
  on t_naccs_form_import_log(created_datetime);

-- 作業依頼・指示データ-ファイル
drop table if exists t_work_order_file cascade;

create table t_work_order_file (
  wkf_wko_id bigint not null
  , wkf_file_class character varying(30) not null
  , wkf_row_number integer not null
  , wkf_file_name character varying(50) not null
  , wkf_file_extension character varying(20) not null
  , wkf_file_data bytea not null
  , wkf_id bigserial not null
  , created_datetime timestamp
  , created_by character varying(15)
  , created_program_id character varying(20)
  , updated_datetime timestamp
  , updated_by character varying(15)
  , updated_program_id character varying(20)
  , constraint t_work_order_file_PKC primary key (wkf_id)
) ;

alter table t_work_order_file add constraint uc_wkf_01
  unique (wkf_wko_id,wkf_file_class,wkf_row_number) ;

-- 作業依頼・指示データ
drop table if exists t_work_order cascade;

create table t_work_order (
  wko_master_number character varying(30)
  , wko_master_id bigint
  , wko_house_number character varying(30) not null
  , wko_house_id bigint not null
  , wko_case_number character varying(12)
  , wko_request_date date not null
  , wko_request_class character varying(2) not null
  , wko_request_type character varying(10) not null
  , wko_request_type_name character varying(50) not null
  , wko_details_code character varying(10) not null
  , wko_details character varying(50) not null
  , wko_request_by character varying(100) not null
  , wko_request_destination character varying(100) not null
  , wko_description character varying(200)
  , wko_status numeric(1) not null
  , wko_receipt_datetime timestamp
  , wko_receipt_by character varying(100)
  , wko_receipt_cancel_datetime timestamp
  , wko_receipt_cancel_by character varying(100)
  , wko_complete_datetime timestamp
  , wko_complete_by character varying(100)
  , wko_id bigserial not null
  , created_datetime timestamp
  , created_by character varying(15)
  , created_program_id character varying(20)
  , updated_datetime timestamp
  , updated_by character varying(15)
  , updated_program_id character varying(20)
  , constraint t_work_order_PKC primary key (wko_id)
) ;

create index idx_wko_01
  on t_work_order(wko_request_date);

create index idx_wko_02
  on t_work_order(wko_request_by);

create index idx_wko_03
  on t_work_order(wko_request_destination);

-- APIキー
drop table if exists m_api_keys cascade;

create table m_api_keys (
  aky_key_name character varying(30) not null
  , aky_hashed_api_key text not null
  , aky_description text
  , aky_created_datetime timestamp not null
  , aky_expires_date date not null
  , aky_is_disabled numeric(1) default 0 not null
  , aky_id bigserial not null
  , created_datetime timestamp
  , created_by character varying(15)
  , created_program_id character varying(20)
  , updated_datetime timestamp
  , updated_by character varying(15)
  , updated_program_id character varying(20)
  , constraint m_api_keys_PKC primary key (aky_id)
) ;

alter table m_api_keys add constraint uc_aky_01
  unique (aky_hashed_api_key) ;

-- 拠点マスタ
drop table if exists m_base cascade;

create table m_base (
  bse_base_code character varying(10) not null
  , bse_base_name character varying(50) not null
  , bse_base_name_kana character varying(50)
  , bse_postal_code character varying(8)
  , bse_address_1 character varying(200)
  , bse_address_2 character varying(200)
  , bse_tel character varying(20)
  , bse_fax character varying(20)
  , bse_mail_address character varying(100)
  , bse_id serial not null
  , created_datetime timestamp
  , created_by character varying(15)
  , created_program_id character varying(20)
  , updated_datetime timestamp
  , updated_by character varying(15)
  , updated_program_id character varying(20)
  , constraint m_base_PKC primary key (bse_id)
) ;

alter table m_base add constraint uc_bse_01
  unique (bse_base_code) ;

-- 為替レートマスタ
drop table if exists m_exchange_rate cascade;

create table m_exchange_rate (
  exr_exchange_currency_from character varying(3) not null
  , exr_exchange_currency_to character varying(3) not null
  , exr_start_date date not null
  , exr_end_date date not null
  , exr_applicable_class character varying(2) not null
  , exr_rate numeric(7,4) not null
  , exr_id serial not null
  , created_datetime timestamp
  , created_by character varying(15)
  , created_program_id character varying(20)
  , updated_datetime timestamp
  , updated_by character varying(15)
  , updated_program_id character varying(20)
  , constraint m_exchange_rate_PKC primary key (exr_id)
) ;

alter table m_exchange_rate add constraint uc_exr_01
  unique (exr_exchange_currency_from,exr_exchange_currency_to,exr_start_date,exr_applicable_class) ;

-- 通貨マスタ
drop table if exists m_currency cascade;

create table m_currency (
  crr_currency_code character varying(3) not null
  , crr_currency_name character varying(50) not null
  , crr_significant_digits numeric(1) not null
  , crr_is_unusabled numeric(1) default 0 not null
  , crr_id serial not null
  , created_datetime timestamp
  , created_by character varying(15)
  , created_program_id character varying(20)
  , updated_datetime timestamp
  , updated_by character varying(15)
  , updated_program_id character varying(20)
  , constraint m_currency_PKC primary key (crr_id)
) ;

alter table m_currency add constraint uc_crr_01
  unique (crr_currency_code) ;

-- 銀行支店マスタ
drop table if exists m_bank_branch cascade;

create table m_bank_branch (
  bnb_bank_code character varying(4) not null
  , bnb_bank_branch_code character varying(3) not null
  , bnb_bank_branch_name character varying(50) not null
  , bnb_bank_branch_kana character varying(50) not null
  , bnb_id serial not null
  , created_datetime timestamp
  , created_by character varying(15)
  , created_program_id character varying(20)
  , updated_datetime timestamp
  , updated_by character varying(15)
  , updated_program_id character varying(20)
  , constraint m_bank_branch_PKC primary key (bnb_id)
) ;

alter table m_bank_branch add constraint uc_bnb_01
  unique (bnb_bank_code,bnb_bank_branch_code) ;

-- 銀行マスタ
drop table if exists m_bank cascade;

create table m_bank (
  bnk_bank_code character varying(4) not null
  , bnk_bank_name character varying(50) not null
  , bnk_bank_kana character varying(50) not null
  , bnk_swift_code character varying(8)
  , bnk_id serial not null
  , created_datetime timestamp
  , created_by character varying(15)
  , created_program_id character varying(20)
  , updated_datetime timestamp
  , updated_by character varying(15)
  , updated_program_id character varying(20)
  , constraint m_bank_PKC primary key (bnk_id)
) ;

alter table m_bank add constraint uc_bnk_01
  unique (bnk_bank_code) ;

-- 税区分マスタ
drop table if exists m_tax_class cascade;

create table m_tax_class (
  txc_tax_class character varying(4) not null
  , txc_tax_class_name character varying(50) not null
  , txc_sales_purchase_class numeric(1) not null
  , txc_description character varying(200)
  , txc_tax_rate numeric(5, 3) not null
  , txc_is_calculation numeric(1) not null
  , txc_start_date date not null
  , txc_end_date date not null
  , txc_is_unusabled numeric(1) default 0 not null
  , txc_id serial not null
  , created_datetime timestamp
  , created_by character varying(15)
  , created_program_id character varying(20)
  , updated_datetime timestamp
  , updated_by character varying(15)
  , updated_program_id character varying(20)
  , constraint m_tax_class_PKC primary key (txc_id)
) ;

alter table m_tax_class add constraint uc_txc_01
  unique (txc_tax_class) ;

-- 保税蔵置場マスタ
drop table if exists m_bonded_warehouse cascade;

create table m_bonded_warehouse (
  bwh_bonded_warehouse_code character varying(5) not null
  , bwh_bonded_warehouse_name character varying(20) not null
  , bwh_bonded_warehouse_long_name character varying(50) not null
  , bwn_postal_code character varying(8)
  , bwn_address_1 character varying(200)
  , bwn_address_2 character varying(200)
  , bwn_tel character varying(20)
  , bwn_fax character varying(20)
  , bwh_is_airport_warehouse numeric(1) default 0 not null
  , bwh_is_special_bonded_warehouse numeric(1) default 0 not null
  , bwh_is_used_for_air numeric(1) default 1 not null
  , bwh_is_used_for_sea numeric(1) default 1 not null
  , bwh_customs_office_code character varying(2) not null
  , bwh_is_hidden numeric(1) default 0 not null
  , bwh_id serial not null
  , created_datetime timestamp
  , created_by character varying(15)
  , created_program_id character varying(20)
  , updated_datetime timestamp
  , updated_by character varying(15)
  , updated_program_id character varying(20)
  , constraint m_bonded_warehouse_PKC primary key (bwh_id)
) ;

alter table m_bonded_warehouse add constraint uc_bwh_01
  unique (bwh_bonded_warehouse_code) ;

-- 税関官署マスタ
drop table if exists m_customs_office cascade;

create table m_customs_office (
  cof_customs_office_code character varying(2) not null
  , cof_customs_office_name character varying(50) not null
  , cof_id serial not null
  , created_datetime timestamp
  , created_by character varying(15)
  , created_program_id character varying(20)
  , updated_datetime timestamp
  , updated_by character varying(15)
  , updated_program_id character varying(20)
  , constraint m_customs_office_PKC primary key (cof_id)
) ;

alter table m_customs_office add constraint uc_cof_01
  unique (cof_customs_office_code) ;

-- 申告先部門マスタ
drop table if exists m_declaration_department cascade;

create table m_declaration_department (
  dde_customs_office_code character varying(2) not null
  , dde_declaration_department_code character varying(2) not null
  , dde_declaration_department_name character varying(50) not null
  , dde_id serial not null
  , created_datetime timestamp
  , created_by character varying(15)
  , created_program_id character varying(20)
  , updated_datetime timestamp
  , updated_by character varying(15)
  , updated_program_id character varying(20)
  , constraint m_declaration_department_PKC primary key (dde_id)
) ;

alter table m_declaration_department add constraint uc_dde_01
  unique (dde_customs_office_code,dde_declaration_department_code) ;

-- 都市マスタ
drop table if exists m_city cascade;

create table m_city (
  cty_city_code character varying(3) not null
  , cty_country_code_2 character varying(2) not null
  , cty_city_name_en character varying(100) not null
  , cty_city_name_ja character varying(100)
  , cty_id serial not null
  , created_datetime timestamp
  , created_by character varying(15)
  , created_program_id character varying(20)
  , updated_datetime timestamp
  , updated_by character varying(15)
  , updated_program_id character varying(20)
  , constraint m_city_PKC primary key (cty_id)
) ;

alter table m_city add constraint uc_cty_01
  unique (cty_city_code) ;

-- 航空運賃卸値マスタ
drop table if exists m_air_fare_wholesale cascade;

create table m_air_fare_wholesale (
  afw_departure_city_code character varying(3) not null
  , afw_arrival_city_code character varying(3) not null
  , afw_airline_code character varying(2) not null
  , afw_rate_class character varying(1) not null
  , afw_weight numeric(7, 1)
  , afw_rate numeric(8, 2) not null
  , afw_start_date date not null
  , afw_end_date date not null
  , afw_id bigserial not null
  , created_datetime timestamp
  , created_by character varying(15)
  , created_program_id character varying(20)
  , updated_datetime timestamp
  , updated_by character varying(15)
  , updated_program_id character varying(20)
  , constraint m_air_fare_wholesale_PKC primary key (afw_id)
) ;

alter table m_air_fare_wholesale add constraint uc_afw_01
  unique (afw_departure_city_code,afw_arrival_city_code,afw_airline_code,afw_rate_class,afw_weight,afw_start_date) ;

-- FSCマスタ
drop table if exists m_fsc cascade;

create table m_fsc (
  fsc_airline_code character varying(2) not null
  , fsc_prefix character varying(3) not null
  , fsc_airline_name_en character varying(100)
  , fsc_region character varying(50)
  , fsc_country character varying(50)
  , fsc_city character varying(50)
  , fsc_start_date date not null
  , fsc_end_date date not null
  , fsc_rate numeric(8, 2) not null
  , fsc_applied_to character varying(50)
  , fsc_id bigserial not null
  , created_datetime timestamp
  , created_by character varying(15)
  , created_program_id character varying(20)
  , updated_datetime timestamp
  , updated_by character varying(15)
  , updated_program_id character varying(20)
  , constraint m_fsc_PKC primary key (fsc_id)
) ;

alter table m_fsc add constraint uc_fsc_01
  unique (fsc_airline_code,fsc_prefix,fsc_region,fsc_country,fsc_city,fsc_start_date) ;

-- TACT航空運賃マスタ
drop table if exists m_tact_air_fare cascade;

create table m_tact_air_fare (
  taf_departure_city_code character varying(3) not null
  , taf_arrival_city_code character varying(3) not null
  , taf_airline_code character varying(2) not null
  , taf_rate_class character varying(1) not null
  , taf_weight numeric(7, 1)
  , taf_rate numeric(8, 2) not null
  , taf_start_date date not null
  , taf_end_date date not null
  , taf_id bigserial not null
  , created_datetime timestamp
  , created_by character varying(15)
  , created_program_id character varying(20)
  , updated_datetime timestamp
  , updated_by character varying(15)
  , updated_program_id character varying(20)
  , constraint m_tact_air_fare_PKC primary key (taf_id)
) ;

alter table m_tact_air_fare add constraint uc_taf_01
  unique (taf_departure_city_code,taf_arrival_city_code,taf_airline_code,taf_rate_class,taf_weight,taf_start_date) ;

-- 航空会社マスタ
drop table if exists m_airline cascade;

create table m_airline (
  arl_airline_code character varying(2) not null
  , arl_prefix character varying(3) not null
  , arl_airline_name_en character varying(100) not null
  , arl_airline_name_ja character varying(100)
  , arl_country_code_2 character varying(2) not null
  , arl_eawb_enabled numeric(1) default 0 not null
  , arl_is_hidden numeric(1) default 0 not null
  , arl_id serial not null
  , created_datetime timestamp
  , created_by character varying(15)
  , created_program_id character varying(20)
  , updated_datetime timestamp
  , updated_by character varying(15)
  , updated_program_id character varying(20)
  , constraint m_airline_PKC primary key (arl_id)
) ;

alter table m_airline add constraint uc_arl_01
  unique (arl_airline_code) ;

-- 港マスタ
drop table if exists m_port cascade;

create table m_port (
  prt_port_code character varying(3) not null
  , prt_country_code_2 character varying(2) not null
  , prt_city_code character varying(3) not null
  , prt_port_name_en character varying(100) not null
  , prt_port_name_ja character varying(100)
  , prt_is_hidden numeric(1) default 0 not null
  , prt_id serial not null
  , created_datetime timestamp
  , created_by character varying(15)
  , created_program_id character varying(20)
  , updated_datetime timestamp
  , updated_by character varying(15)
  , updated_program_id character varying(20)
  , constraint m_port_PKC primary key (prt_id)
) ;

alter table m_port add constraint uc_prt_01
  unique (prt_port_code) ;

-- 空港マスタ
drop table if exists m_airport cascade;

create table m_airport (
  arp_airport_code character varying(3) not null
  , arp_country_code_2 character varying(2) not null
  , arp_city_code character varying(3) not null
  , arp_airport_name_en character varying(100) not null
  , arp_airport_name_ja character varying(100)
  , arp_is_hidden numeric(1) default 0 not null
  , arp_id serial not null
  , created_datetime timestamp
  , created_by character varying(15)
  , created_program_id character varying(20)
  , updated_datetime timestamp
  , updated_by character varying(15)
  , updated_program_id character varying(20)
  , constraint m_airport_PKC primary key (arp_id)
) ;

alter table m_airport add constraint uc_arp_01
  unique (arp_airport_code) ;

-- 国マスタ
drop table if exists m_country cascade;

create table m_country (
  cnt_country_code_2 character varying(2) not null
  , cnt_country_code_3 character varying(3) not null
  , cnt_country_number numeric(3) not null
  , cnt_iata_area_division character varying(3) not null
  , cnt_iata_sub_area character varying(50) not null
  , cnt_country_name_en character varying(100) not null
  , cnt_country_name_ja character varying(100)
  , cnt_id serial not null
  , created_datetime timestamp
  , created_by character varying(15)
  , created_program_id character varying(20)
  , updated_datetime timestamp
  , updated_by character varying(15)
  , updated_program_id character varying(20)
  , constraint m_country_PKC primary key (cnt_id)
) ;

alter table m_country add constraint uc_cnt_01
  unique (cnt_country_code_2) ;

alter table m_country add constraint uc_cnt_02
  unique (cnt_country_code_3) ;

-- 船舶マスタ
drop table if exists m_vessel cascade;

create table m_vessel (
  ves_vessel_code character varying(10) not null
  , ves_vessel_name character varying(100) not null
  , ves_shipline_code character varying(4) not null
  , ves_call_sign character varying(30)
  , ves_id serial not null
  , created_datetime timestamp
  , created_by character varying(15)
  , created_program_id character varying(20)
  , updated_datetime timestamp
  , updated_by character varying(15)
  , updated_program_id character varying(20)
  , constraint m_vessel_PKC primary key (ves_id)
) ;

alter table m_vessel add constraint uc_ves_01
  unique (ves_vessel_code) ;

-- 船会社マスタ
drop table if exists m_shipline cascade;

create table m_shipline (
  sli_shipline_code character varying(4) not null
  , sli_shipline_name_en character varying(100) not null
  , sli_shipline_name_ja character varying(100)
  , sli_scac_code character varying(4)
  , sli_is_hidden numeric(1) default 0 not null
  , sli_id serial not null
  , created_datetime timestamp
  , created_by character varying(15)
  , created_program_id character varying(20)
  , updated_datetime timestamp
  , updated_by character varying(15)
  , updated_program_id character varying(20)
  , constraint m_shipline_PKC primary key (sli_id)
) ;

alter table m_shipline add constraint uc_sli_01
  unique (sli_shipline_code) ;

-- パラメータマスタ
drop table if exists m_parameter cascade;

create table m_parameter (
  par_parameter_name character varying(100) not null
  , par_parameter_value text
  , par_parameter_note text
  , par_id serial not null
  , created_datetime timestamp
  , created_by character varying(15)
  , created_program_id character varying(20)
  , updated_datetime timestamp
  , updated_by character varying(15)
  , updated_program_id character varying(20)
  , constraint m_parameter_PKC primary key (par_id)
) ;

alter table m_parameter add constraint uc_par_01
  unique (par_parameter_name) ;

-- 連携ログ-NACCS電文
drop table if exists t_naccs_text_import_log cascade;

create table t_naccs_text_import_log (
  ntl_output_info_code character varying(7)
  , ntl_received_datetime timestamp
  , ntl_master_number character varying(30)
  , ntl_house_number character varying(30)
  , ntl_declaration_number character varying(11)
  , ntl_declaration_class character varying(4)
  , ntl_declaration_date date
  , ntl_permission_date date
  , ntl_file_name character varying(100)
  , ntl_file_text text
  , ntl_processing_result_code numeric(2) not null
  , ntl_processing_result character varying(100)
  , ntl_id bigserial not null
  , created_datetime timestamp
  , created_by character varying(15)
  , created_program_id character varying(20)
  , updated_datetime timestamp
  , updated_by character varying(15)
  , updated_program_id character varying(20)
  , constraint t_naccs_text_import_log_PKC primary key (ntl_id)
) ;

create index idx_ntl_01
  on t_naccs_text_import_log(ntl_received_datetime);

create index idx_ntl_02
  on t_naccs_text_import_log(ntl_master_number,ntl_house_number);

create index idx_ntl_03
  on t_naccs_text_import_log(ntl_house_number);

create index idx_ntl_04
  on t_naccs_text_import_log(ntl_declaration_number);

-- 進捗情報-輸入申告B/L
drop table if exists t_import_bl_progress cascade;

create table t_import_bl_progress (
  ibp_bl_id bigint not null
  , ibp_bl_number character varying(30) not null
  , ibp_status_class character varying(2) not null
  , ibp_progress character varying(50) not null
  , ibp_datetime timestamp not null
  , ibp_pic_code character varying(10)
  , ibp_pic_name character varying(50) not null
  , ibp_id bigserial not null
  , created_datetime timestamp
  , created_by character varying(15)
  , created_program_id character varying(20)
  , updated_datetime timestamp
  , updated_by character varying(15)
  , updated_program_id character varying(20)
  , constraint t_import_bl_progress_PKC primary key (ibp_id)
) ;

create index idx_ibp_01
  on t_import_bl_progress(ibp_bl_id);

create index idx_ibp_02
  on t_import_bl_progress(ibp_bl_number);

-- 進捗情報-輸入M.B/L
drop table if exists t_import_mbl_progress cascade;

create table t_import_mbl_progress (
  smp_mbl_number character varying(30) not null
  , smp_mbl_id bigint not null
  , smp_case_number character varying(12)
  , smp_status_class character varying(2) not null
  , smp_progress character varying(50) not null
  , smp_datetime timestamp not null
  , smp_pic_code character varying(10)
  , smp_pic_name character varying(50) not null
  , smp_id bigserial not null
  , created_datetime timestamp
  , created_by character varying(15)
  , created_program_id character varying(20)
  , updated_datetime timestamp
  , updated_by character varying(15)
  , updated_program_id character varying(20)
  , constraint t_import_mbl_progress_PKC primary key (smp_id)
) ;

create index idx_smp_01
  on t_import_mbl_progress(smp_mbl_number);

create index idx_smp_02
  on t_import_mbl_progress(smp_mbl_id);

create index idx_smp_03
  on t_import_mbl_progress(smp_case_number);

-- 進捗情報-輸入申告AWB
drop table if exists t_import_awb_progress cascade;

create table t_import_awb_progress (
  iap_awb_id bigint not null
  , iap_awb_number character varying(30) not null
  , iap_status_class character varying(2) not null
  , iap_progress character varying(50) not null
  , iap_datetime timestamp not null
  , iap_pic_code character varying(10)
  , iap_pic_name character varying(50) not null
  , iap_id bigserial not null
  , created_datetime timestamp
  , created_by character varying(15)
  , created_program_id character varying(20)
  , updated_datetime timestamp
  , updated_by character varying(15)
  , updated_program_id character varying(20)
  , constraint t_import_awb_progress_PKC primary key (iap_id)
) ;

create index idx_iap_01
  on t_import_awb_progress(iap_awb_id);

create index idx_iap_02
  on t_import_awb_progress(iap_awb_number);

-- 進捗情報-輸入MAWB
drop table if exists t_import_mawb_progress cascade;

create table t_import_mawb_progress (
  imp_mawb_number character varying(11) not null
  , imp_ima_id bigint not null
  , imp_case_number character varying(12)
  , imp_status_class character varying(2) not null
  , imp_progress character varying(50) not null
  , imp_datetime timestamp not null
  , imp_pic_code character varying(10)
  , imp_pic_name character varying(50) not null
  , imp_id bigserial not null
  , created_datetime timestamp
  , created_by character varying(15)
  , created_program_id character varying(20)
  , updated_datetime timestamp
  , updated_by character varying(15)
  , updated_program_id character varying(20)
  , constraint t_import_mawb_progress_PKC primary key (imp_id)
) ;

create index idx_imp_01
  on t_import_mawb_progress(imp_mawb_number);

create index idx_imp_02
  on t_import_mawb_progress(imp_ima_id);

create index idx_imp_03
  on t_import_mawb_progress(imp_case_number);

-- 案件番号採番マスタ
drop table if exists m_case_numbering cascade;

create table m_case_numbering (
  cnm_numbering_class character varying(3) not null
  , cnm_current_number numeric(9) default 0 not null
  , cnm_use character varying(50)
  , cnm_id serial not null
  , created_datetime timestamp
  , created_by character varying(15)
  , created_program_id character varying(20)
  , updated_datetime timestamp
  , updated_by character varying(15)
  , updated_program_id character varying(20)
  , constraint m_case_numbering_PKC primary key (cnm_id)
) ;

alter table m_case_numbering add constraint uc_cnm_01
  unique (cnm_numbering_class) ;

-- 汎用選択肢マスタ
drop table if exists m_options cascade;

create table m_options (
  opt_options_class character varying(50) not null
  , opt_options_class_name character varying(50) not null
  , opt_options_code character varying(10) not null
  , opt_options character varying(50) not null
  , opt_display_order numeric(3) not null
  , opt_id serial not null
  , created_datetime timestamp
  , created_by character varying(15)
  , created_program_id character varying(20)
  , updated_datetime timestamp
  , updated_by character varying(15)
  , updated_program_id character varying(20)
  , constraint m_options_PKC primary key (opt_id)
) ;

alter table m_options add constraint uc_opt_01
  unique (opt_options_class,opt_options_code) ;

-- NACCS用品目コードマスタ
drop table if exists m_naccs_item_code cascade;

create table m_naccs_item_code (
  nic_item_code character varying(9) not null
  , nic_code_for_naccs character varying(1) not null
  , nic_statistical_code character varying(9) not null
  , nic_description character varying(50)
  , nic_unit_1 character varying(4)
  , nic_unit_2 character varying(4)
  , nic_remarks text
  , nic_id serial not null
  , created_datetime timestamp
  , created_by character varying(15)
  , created_program_id character varying(20)
  , updated_datetime timestamp
  , updated_by character varying(15)
  , updated_program_id character varying(20)
  , constraint m_naccs_item_code_PKC primary key (nic_id)
) ;

create index idx_nic_01
  on m_naccs_item_code(nic_item_code);

create index idx_nic_02
  on m_naccs_item_code(nic_statistical_code);

create index idx_nic_03
  on m_naccs_item_code(nic_description);

-- 住所マスタ
drop table if exists m_address cascade;

create table m_address (
  add_post_number character varying(7)
  , add_prefectures character varying(100)
  , add_municipalities character varying(100)
  , add_town_area character varying(100)
  , add_prefectures_roma character varying(100)
  , add_municipalities_roma character varying(100)
  , add_town_area_roma character varying(100)
  , add_id serial not null
  , created_datetime timestamp
  , created_by character varying(15)
  , created_program_id character varying(20)
  , updated_datetime timestamp
  , updated_by character varying(15)
  , updated_program_id character varying(20)
  , constraint m_address_PKC primary key (add_id)
) ;

create index idx_add_01
  on m_address(add_post_number);

create index idx_add_02
  on m_address(add_prefectures,add_municipalities,add_town_area);

create index idx_add_03
  on m_address(add_prefectures_roma,add_municipalities_roma,add_town_area_roma);

-- コンテナ形式マスタ
drop table if exists m_container_type cascade;

create table m_container_type (
  ctp_container_type_code character varying(4) not null
  , ctp_container_type_name character varying(100)
  , ctp_description character varying(100)
  , ctp_teu numeric(4)
  , ctp_is_hidden numeric(1) default 0 not null
  , ctp_id serial not null
  , created_datetime timestamp
  , created_by character varying(15)
  , created_program_id character varying(20)
  , updated_datetime timestamp
  , updated_by character varying(15)
  , updated_program_id character varying(20)
  , constraint m_container_type_PKC primary key (ctp_id)
) ;

alter table m_container_type add constraint uc_ctp_01
  unique (ctp_container_type_code) ;

-- インボイス価格条件マスタ
drop table if exists m_invoice_price_condition cascade;

create table m_invoice_price_condition (
  ipc_invoice_price_condition_code character varying(3) not null
  , ipc_condition_code_description character varying(100)
  , ipc_trade_terms character varying(100)
  , ipc_id serial not null
  , created_datetime timestamp
  , created_by character varying(15)
  , created_program_id character varying(20)
  , updated_datetime timestamp
  , updated_by character varying(15)
  , updated_program_id character varying(20)
  , constraint m_invoice_price_condition_PKC primary key (ipc_id)
) ;

alter table m_invoice_price_condition add constraint uc_ipc_01
  unique (ipc_invoice_price_condition_code) ;

-- 包装種類マスタ
drop table if exists m_packaging_type cascade;

create table m_packaging_type (
  pkg_naccs_packaging_code character varying(2) not null
  , pkg_original_language character varying(100)
  , pkg_translation_language character varying(100)
  , pkg_examples_of_use character varying(100)
  , pkg_remarks character varying(100)
  , pkg_id serial not null
  , created_datetime timestamp
  , created_by character varying(15)
  , created_program_id character varying(20)
  , updated_datetime timestamp
  , updated_by character varying(15)
  , updated_program_id character varying(20)
  , constraint m_packaging_type_PKC primary key (pkg_id)
) ;

alter table m_packaging_type add constraint uc_pkg_01
  unique (pkg_naccs_packaging_code) ;

-- APIログ-外部システム向け
drop table if exists t_api_log_external cascade;

create table t_api_log_external (
  ale_request_path character varying(255) not null
  , ale_request_method character varying(10) not null
  , ale_request_body text
  , ale_request_datetime timestamp(6) with time zone not null
  , ale_response_body text
  , ale_response_datetime timestamp(6) with time zone not null
  , ale_elapsed_milliseconds integer not null
  , ale_status_code integer not null
  , ale_is_successful boolean not null
  , ale_client_ip character varying(45)
  , ale_user_agent text
  , ale_user_code character varying(30)
  , ale_exception text
  , ale_created_datetime timestamp(6) with time zone not null
  , ale_id bigserial not null
  , created_datetime timestamp
  , created_by character varying(15)
  , created_program_id character varying(20)
  , updated_datetime timestamp
  , updated_by character varying(15)
  , updated_program_id character varying(20)
  , constraint t_api_log_external_PKC primary key (ale_id)
) ;

create index idx_ale_01
  on t_api_log_external(ale_request_datetime);

create index idx_ale_02
  on t_api_log_external(ale_user_code);

create index idx_ale_03
  on t_api_log_external(ale_status_code);

create index idx_ale_04
  on t_api_log_external(ale_is_successful);

-- APIログ-内部システム向け
drop table if exists t_api_log_internal cascade;

create table t_api_log_internal (
  ali_request_path character varying(255) not null
  , ali_request_method character varying(10) not null
  , ali_request_body text
  , ali_request_datetime timestamp(6) with time zone not null
  , ali_response_body text
  , ali_response_datetime timestamp(6) with time zone not null
  , ali_elapsed_milliseconds integer not null
  , ali_status_code integer not null
  , ali_is_successful boolean not null
  , ali_client_ip character varying(45)
  , ali_user_agent text
  , ali_user_code character varying(10)
  , ali_exception text
  , ali_created_datetime timestamp(6) with time zone not null
  , ali_id bigserial not null
  , created_datetime timestamp
  , created_by character varying(15)
  , created_program_id character varying(20)
  , updated_datetime timestamp
  , updated_by character varying(15)
  , updated_program_id character varying(20)
  , constraint t_api_log_internal_PKC primary key (ali_id)
) ;

create index idx_ali_01
  on t_api_log_internal(ali_request_datetime);

create index idx_ali_02
  on t_api_log_internal(ali_user_code);

create index idx_ali_03
  on t_api_log_internal(ali_status_code);

create index idx_ali_04
  on t_api_log_internal(ali_is_successful);

-- 自社マスタ-口座
drop table if exists m_own_company_account cascade;

create table m_own_company_account (
  oca_ocp_id integer not null
  , oca_row_number integer not null
  , oca_bank_code character varying(4) not null
  , oca_bank_branch_code character varying(3) not null
  , oca_deposit_type character varying(2) not null
  , oca_account_number character varying(7) not null
  , oca_account_name character varying(50) not null
  , oca_invoice_display_order numeric(2)
  , oca_is_unusabled numeric(1) default 0 not null
  , oca_id serial not null
  , created_datetime timestamp
  , created_by character varying(15)
  , created_program_id character varying(20)
  , updated_datetime timestamp
  , updated_by character varying(15)
  , updated_program_id character varying(20)
  , constraint m_own_company_account_PKC primary key (oca_id)
) ;

alter table m_own_company_account add constraint uc_oca_01
  unique (oca_ocp_id,oca_row_number) ;

-- 自社マスタ
drop table if exists m_own_company cascade;

create table m_own_company (
  ocp_company_name_ja character varying(100)
  , ocp_company_kana character varying(100)
  , ocp_company_name_en character varying(100)
  , ocp_postal_code character varying(8)
  , ocp_prefectures character varying(20)
  , ocp_municipalities character varying(50)
  , ocp_town_area character varying(50)
  , ocp_building_name character varying(80)
  , ocp_address_1_en character varying(50)
  , ocp_address_2_en character varying(50)
  , ocp_address_3_en character varying(50)
  , ocp_address_4_en character varying(50)
  , ocp_tel_1 character varying(20)
  , ocp_tel_2 character varying(20)
  , ocp_fax character varying(20)
  , ocp_mail_address_1 character varying(100)
  , ocp_mail_address_2 character varying(100)
  , ocp_corporate_number character varying(13)
  , ocp_homepage_url character varying(200)
  , ocp_wca_id character varying(10)
  , ocp_id serial not null
  , created_datetime timestamp
  , created_by character varying(15)
  , created_program_id character varying(20)
  , updated_datetime timestamp
  , updated_by character varying(15)
  , updated_program_id character varying(20)
  , constraint m_own_company_PKC primary key (ocp_id)
) ;

-- 代理店マスタ
drop table if exists m_agency cascade;

create table m_agency (
  agn_agency_code character varying(20) not null
  , agn_agency_name character varying(100) not null
  , agn_postal_code character varying(8)
  , agn_address_1 character varying(200)
  , agn_address_2 character varying(200)
  , agn_tel character varying(20)
  , agn_fax character varying(20)
  , agn_is_used_for_air numeric(1) default 1 not null
  , agn_is_used_for_sea numeric(1) default 1 not null
  , agn_is_hidden numeric(1) default 0 not null
  , agn_id serial not null
  , created_datetime timestamp
  , created_by character varying(15)
  , created_program_id character varying(20)
  , updated_datetime timestamp
  , updated_by character varying(15)
  , updated_program_id character varying(20)
  , constraint m_agency_PKC primary key (agn_id)
) ;

alter table m_agency add constraint uc_agn_01
  unique (agn_agency_code) ;

-- ドライバーマスタ
drop table if exists m_driver cascade;

create table m_driver (
  drv_driver_code character varying(10) not null
  , drv_driver_name character varying(50) not null
  , drv_driver_name_kana character varying(50)
  , drv_delivery_service_provider_code character varying(10)
  , drv_tel_1 character varying(20)
  , drv_tel_2 character varying(20)
  , drv_mail_address_1 character varying(100)
  , drv_mail_address_2 character varying(100)
  , drv_remarks character varying(100)
  , drv_is_hidden numeric(1) default 0 not null
  , drv_id serial not null
  , created_datetime timestamp
  , created_by character varying(15)
  , created_program_id character varying(20)
  , updated_datetime timestamp
  , updated_by character varying(15)
  , updated_program_id character varying(20)
  , constraint m_driver_PKC primary key (drv_id)
) ;

alter table m_driver add constraint uc_drv_01
  unique (drv_driver_code) ;

-- 通関業者マスタ-NACCS口座
drop table if exists m_customs_broker_naccs_account cascade;

create table m_customs_broker_naccs_account (
  cba_customs_broker_code character varying(10) not null
  , cba_row_number integer not null
  , cba_name character varying(20) not null
  , cba_bank_code character varying(4) not null
  , cba_bank_branch_code character varying(3) not null
  , cba_deposit_type character varying(2) not null
  , cba_account_number character varying(7) not null
  , cba_is_unusabled numeric(1) default 0 not null
  , cba_id serial not null
  , created_datetime timestamp
  , created_by character varying(15)
  , created_program_id character varying(20)
  , updated_datetime timestamp
  , updated_by character varying(15)
  , updated_program_id character varying(20)
  , constraint m_customs_broker_naccs_account_PKC primary key (cba_id)
) ;

alter table m_customs_broker_naccs_account add constraint uc_cba_01
  unique (cba_customs_broker_code,cba_row_number) ;

-- 顧客マスタ-ファイル
drop table if exists m_customer_file cascade;

create table m_customer_file (
  cfl_customer_code character varying(15) not null
  , cfl_file_class character varying(30) not null
  , cfl_row_number integer not null
  , cfl_file_name character varying(50) not null
  , cfl_file_extension character varying(20) not null
  , cfl_file_data bytea not null
  , cfl_id bigserial not null
  , created_datetime timestamp
  , created_by character varying(15)
  , created_program_id character varying(20)
  , updated_datetime timestamp
  , updated_by character varying(15)
  , updated_program_id character varying(20)
  , constraint m_customer_file_PKC primary key (cfl_id)
) ;

alter table m_customer_file add constraint uc_cfl_01
  unique (cfl_customer_code,cfl_file_class,cfl_row_number) ;

-- 顧客マスタ-自社担当者
drop table if exists m_customer_pic cascade;

create table m_customer_pic (
  cpi_customer_code character varying(15) not null
  , cpi_row_number integer not null
  , cpi_employee_code character varying(10) not null
  , cpi_remarks character varying(100)
  , cpi_id serial not null
  , created_datetime timestamp
  , created_by character varying(15)
  , created_program_id character varying(20)
  , updated_datetime timestamp
  , updated_by character varying(15)
  , updated_program_id character varying(20)
  , constraint m_customer_pic_PKC primary key (cpi_id)
) ;

alter table m_customer_pic add constraint uc_cpi_01
  unique (cpi_customer_code,cpi_row_number) ;

alter table m_customer_pic add constraint uc_cpi_02
  unique (cpi_customer_code,cpi_employee_code) ;

-- 顧客マスタ-価格表
drop table if exists m_customer_tariff cascade;

create table m_customer_tariff (
  ctf_customer_code character varying(15) not null
  , ctf_service_type character varying(10) not null
  , ctf_tariff_combined_code character varying(30) not null
  , ctf_start_date date not null
  , ctf_end_date date not null
  , ctf_id serial not null
  , created_datetime timestamp
  , created_by character varying(15)
  , created_program_id character varying(20)
  , updated_datetime timestamp
  , updated_by character varying(15)
  , updated_program_id character varying(20)
  , constraint m_customer_tariff_PKC primary key (ctf_id)
) ;

alter table m_customer_tariff add constraint uc_ctf_01
  unique (ctf_customer_code,ctf_service_type,ctf_start_date) ;

-- 送り状番号在庫マスタ
drop table if exists m_dsp_inquiry_number_stock cascade;

create table m_dsp_inquiry_number_stock (
  din_dsp_inquiry_number character varying(30) not null
  , din_delivery_service_provider_code character varying(10) not null
  , din_agency_code character varying(20) not null
  , din_acquisition_date date not null
  , din_expires_date date not null
  , din_is_used numeric(1) default 0 not null
  , din_used_date date
  , din_id bigserial not null
  , created_datetime timestamp
  , created_by character varying(15)
  , created_program_id character varying(20)
  , updated_datetime timestamp
  , updated_by character varying(15)
  , updated_program_id character varying(20)
  , constraint m_dsp_inquiry_number_stock_PKC primary key (din_id)
) ;

alter table m_dsp_inquiry_number_stock add constraint uc_din_01
  unique (din_dsp_inquiry_number,din_delivery_service_provider_code,din_expires_date) ;

create index idx_din_01
  on m_dsp_inquiry_number_stock(din_delivery_service_provider_code);

create index idx_din_02
  on m_dsp_inquiry_number_stock(din_agency_code);

create index idx_din_03
  on m_dsp_inquiry_number_stock(din_expires_date);

create index idx_din_04
  on m_dsp_inquiry_number_stock(din_used_date);

-- 社員マスタ
drop table if exists m_employee cascade;

create table m_employee (
  emp_employee_code character varying(10) not null
  , emp_last_name character varying(50) not null
  , emp_first_name character varying(50) not null
  , emp_last_name_kana character varying(50) not null
  , emp_first_name_kana character varying(50) not null
  , emp_tel character varying(20)
  , emp_mail_address character varying(100)
  , emp_department_code character varying(10) not null
  , emp_role character varying(2) not null
  , emp_id serial not null
  , created_datetime timestamp
  , created_by character varying(15)
  , created_program_id character varying(20)
  , updated_datetime timestamp
  , updated_by character varying(15)
  , updated_program_id character varying(20)
  , constraint m_employee_PKC primary key (emp_id)
) ;

alter table m_employee add constraint uc_emp_01
  unique (emp_employee_code) ;

-- 部署マスタ
drop table if exists m_department cascade;

create table m_department (
  dpt_department_code character varying(10) not null
  , dpt_department_name character varying(50) not null
  , dpt_base_code character varying(10)
  , dpt_id serial not null
  , created_datetime timestamp
  , created_by character varying(15)
  , created_program_id character varying(20)
  , updated_datetime timestamp
  , updated_by character varying(15)
  , updated_program_id character varying(20)
  , constraint m_department_PKC primary key (dpt_id)
) ;

alter table m_department add constraint uc_dpt_01
  unique (dpt_department_code) ;

-- リフレッシュトークン
drop table if exists t_refresh_tokens cascade;

create table t_refresh_tokens (
  rft_user_code character varying(30) not null
  , rft_hashed_refresh_token text not null
  , rft_created_datetime timestamp not null
  , rft_expires_datetime timestamp not null
  , rft_is_disabled numeric(1) default 0 not null
  , rft_ip_address character varying(30)
  , rft_id bigserial not null
  , constraint t_refresh_tokens_PKC primary key (rft_id)
) ;

create index idx_rft_01
  on t_refresh_tokens(rft_user_code);

create index idx_rft_02
  on t_refresh_tokens(rft_expires_datetime);

-- 輸入MAWBデータ-横持
drop table if exists t_import_mawb_bonded_delivery cascade;

create table t_import_mawb_bonded_delivery (
  imd_mawb_number character varying(11) not null
  , imd_ima_id bigint not null
  , imd_case_number character varying(12)
  , imd_row_number integer not null
  , imd_bonded_carrier_code character varying(10)
  , imd_bonded_delivery_number_code character varying(10)
  , imd_bonded_delivery_number character varying(50)
  , imd_bonded_delivery_date date
  , imd_bonded_delivery_departure_time time
  , imd_bonded_delivery_arrival_time time
  , imd_remarks character varying(200)
  , imd_id bigserial not null
  , created_datetime timestamp
  , created_by character varying(15)
  , created_program_id character varying(20)
  , updated_datetime timestamp
  , updated_by character varying(15)
  , updated_program_id character varying(20)
  , constraint t_import_mawb_bonded_delivery_PKC primary key (imd_id)
) ;

alter table t_import_mawb_bonded_delivery add constraint uc_imd_01
  unique (imd_ima_id,imd_row_number) ;

create index idx_imd_01
  on t_import_mawb_bonded_delivery(imd_mawb_number);

create index idx_imd_02
  on t_import_mawb_bonded_delivery(imd_case_number);

-- 航空価格表マスタ-詳細
drop table if exists m_air_tariff_details cascade;

create table m_air_tariff_details (
  atd_air_tariff_code character varying(30) not null
  , atd_item_class character varying(3) not null
  , atd_weight numeric(7, 1) not null
  , atd_freight_class numeric(1) not null
  , atd_freight numeric(9, 2)
  , atd_unit_price_per_kg numeric(8, 2)
  , atd_id serial not null
  , created_datetime timestamp
  , created_by character varying(15)
  , created_program_id character varying(20)
  , updated_datetime timestamp
  , updated_by character varying(15)
  , updated_program_id character varying(20)
  , constraint m_air_tariff_details_PKC primary key (atd_id)
) ;

alter table m_air_tariff_details add constraint uc_atd_01
  unique (atd_air_tariff_code,atd_item_class,atd_weight) ;

-- 航空価格表マスタ
drop table if exists m_air_tariff cascade;

create table m_air_tariff (
  atr_tariff_combined_code character varying(30) not null
  , atr_air_tariff_code character varying(30) not null
  , atr_tariff_type numeric(1) default 1 not null
  , atr_departure_country_code character varying(2) not null
  , atr_departure_airport_code character varying(3) not null
  , atr_departure_province_class character varying(1)
  , atr_arrival_country_code character varying(2) not null
  , atr_arrival_airport_code character varying(3) not null
  , atr_arrival_province_class character varying(1)
  , atr_description character varying(100)
  , atr_is_unusabled numeric(1) default 0 not null
  , atr_id serial not null
  , created_datetime timestamp
  , created_by character varying(15)
  , created_program_id character varying(20)
  , updated_datetime timestamp
  , updated_by character varying(15)
  , updated_program_id character varying(20)
  , constraint m_air_tariff_PKC primary key (atr_id)
) ;

alter table m_air_tariff add constraint uc_atr_01
  unique (atr_tariff_combined_code,atr_departure_country_code,atr_departure_airport_code,atr_arrival_country_code,atr_arrival_airport_code) ;

alter table m_air_tariff add constraint uc_atr_02
  unique (atr_air_tariff_code) ;

-- サービス種別マスタ
drop table if exists m_service_type cascade;

create table m_service_type (
  sty_service_type character varying(10) not null
  , sty_service_type_name character varying(50)
  , sty_applicable_class character varying(2) not null
  , sty_fp_calculation_class numeric(1) default 0 not null
  , sty_id serial not null
  , created_datetime timestamp
  , created_by character varying(15)
  , created_program_id character varying(20)
  , updated_datetime timestamp
  , updated_by character varying(15)
  , updated_program_id character varying(20)
  , constraint m_service_type_PKC primary key (sty_id)
) ;

alter table m_service_type add constraint uc_sty_01
  unique (sty_service_type) ;

-- 統合価格表マスタ
drop table if exists m_tariff_combined cascade;

create table m_tariff_combined (
  trc_tariff_combined_code character varying(30) not null
  , trc_service_type character varying(10) not null
  , trc_description character varying(100)
  , trc_is_unusabled numeric(1) default 0 not null
  , trc_id serial not null
  , created_datetime timestamp
  , created_by character varying(15)
  , created_program_id character varying(20)
  , updated_datetime timestamp
  , updated_by character varying(15)
  , updated_program_id character varying(20)
  , constraint m_tariff_combined_PKC primary key (trc_id)
) ;

alter table m_tariff_combined add constraint uc_trc_01
  unique (trc_tariff_combined_code) ;

-- 配送業者マスタ-配送区分制御
drop table if exists m_dsp_delivery_class_control cascade;

create table m_dsp_delivery_class_control (
  dcc_delivery_service_provider_code character varying(10) not null
  , dcc_delivery_class character varying(10) not null
  , dcc_is_enabled numeric(1) default 0 not null
  , dcc_id serial not null
  , created_datetime timestamp
  , created_by character varying(15)
  , created_program_id character varying(20)
  , updated_datetime timestamp
  , updated_by character varying(15)
  , updated_program_id character varying(20)
  , constraint m_dsp_delivery_class_control_PKC primary key (dcc_id)
) ;

alter table m_dsp_delivery_class_control add constraint uc_dcc_01
  unique (dcc_delivery_service_provider_code,dcc_delivery_class) ;

-- NACCS輸出入者符号データ
drop table if exists t_naccs_code cascade;

create table t_naccs_code (
  ncd_naccs_code character varying(17)
  , ncd_name character varying(70)
  , ncd_postal_code character varying(7)
  , ncd_address_1 character varying(15)
  , ncd_address_2 character varying(35)
  , ncd_address_3 character varying(35)
  , ncd_address_4 character varying(70)
  , ncd_tel character varying(11)
  , ncd_realtime_account_number character varying(14)
  , ncd_id bigserial not null
  , created_datetime timestamp
  , created_by character varying(15)
  , created_program_id character varying(20)
  , updated_datetime timestamp
  , updated_by character varying(15)
  , updated_program_id character varying(20)
  , constraint t_naccs_code_PKC primary key (ncd_id)
) ;

create index idx_ncd_01
  on t_naccs_code(ncd_naccs_code);

create index idx_ncd_02
  on t_naccs_code(ncd_name);

create index idx_ncd_03
  on t_naccs_code(ncd_tel);

-- 輸入申告B/Lデータ-オリジナル
drop table if exists t_import_bl_origin cascade;

create table t_import_bl_origin (
  ibo_mbl_number character varying(30) not null
  , ibo_mbl_id bigint not null
  , ibo_case_number character varying(12) not null
  , ibo_agency_code character varying(20)
  , ibo_bl_number character varying(30) not null
  , ibo_sequential_number numeric(5)
  , ibo_cfs_case_class numeric(1) default 0 not null
  , ibo_shpr_name_en character varying(200)
  , ibo_shpr_tel_number character varying(20)
  , ibo_shpr_address_en character varying(200)
  , ibo_cnee_tel_number character varying(20)
  , ibo_cnee_name_ja character varying(200)
  , ibo_cnee_name_en character varying(200)
  , ibo_cnee_post_number character varying(20)
  , ibo_cnee_address_ja character varying(200)
  , ibo_gross_weight numeric(10,1)
  , ibo_length numeric(6,1)
  , ibo_width numeric(6,1)
  , ibo_height numeric(6,1)
  , ibo_quantity numeric(6)
  , ibo_outer_package_code character varying(2)
  , ibo_price_quotation character varying(3)
  , ibo_currency_code character varying(3)
  , ibo_is_realtime_account_used numeric(1)
  , ibo_requester_tel_number character varying(20)
  , ibo_requester_name character varying(200)
  , ibo_requester_post_number character varying(20)
  , ibo_requester_address character varying(200)
  , ibo_payment_class numeric(1)
  , ibo_collect_class numeric(1)
  , ibo_collect_amount numeric(7)
  , ibo_cnee_caution character varying(200)
  , ibo_cnee_remarks character varying(200)
  , ibo_transport_location_identification character varying(1)
  , ibo_transport_location_post_number character varying(8)
  , ibo_transport_location_address_1 character varying(15)
  , ibo_transport_location_address_2 character varying(35)
  , ibo_transport_location_address_3 character varying(35)
  , ibo_transport_location_address_4 character varying(70)
  , ibo_name_identification character varying(1)
  , ibo_transport_location_name character varying(70)
  , ibo_transport_location_tel_number character varying(15)
  , ibo_ec_goods_identification character varying(1)
  , ibo_platform_code character varying(6)
  , ibo_platform_name character varying(70)
  , ibo_origin_code1 character varying(2)
  , ibo_goods_name1 character varying(50)
  , ibo_material1 character varying(50)
  , ibo_quantity1 numeric(9, 2)
  , ibo_price1 numeric(11, 2)
  , ibo_origin_code2 character varying(2)
  , ibo_goods_name2 character varying(50)
  , ibo_material2 character varying(50)
  , ibo_quantity2 numeric(9, 2)
  , ibo_price2 numeric(11, 2)
  , ibo_origin_code3 character varying(2)
  , ibo_goods_name3 character varying(50)
  , ibo_material3 character varying(50)
  , ibo_quantity3 numeric(9, 2)
  , ibo_price3 numeric(11, 2)
  , ibo_origin_code4 character varying(2)
  , ibo_goods_name4 character varying(50)
  , ibo_material4 character varying(50)
  , ibo_quantity4 numeric(9, 2)
  , ibo_price4 numeric(11, 2)
  , ibo_origin_code5 character varying(2)
  , ibo_goods_name5 character varying(50)
  , ibo_material5 character varying(50)
  , ibo_quantity5 numeric(9, 2)
  , ibo_price5 numeric(11, 2)
  , ibo_origin_code6 character varying(2)
  , ibo_goods_name6 character varying(50)
  , ibo_material6 character varying(50)
  , ibo_quantity6 numeric(9, 2)
  , ibo_price6 numeric(11, 2)
  , ibo_origin_code7 character varying(2)
  , ibo_goods_name7 character varying(50)
  , ibo_material7 character varying(50)
  , ibo_quantity7 numeric(9, 2)
  , ibo_price7 numeric(11, 2)
  , ibo_origin_code8 character varying(2)
  , ibo_goods_name8 character varying(50)
  , ibo_material8 character varying(50)
  , ibo_quantity8 numeric(9, 2)
  , ibo_price8 numeric(11, 2)
  , ibo_origin_code9 character varying(2)
  , ibo_goods_name9 character varying(50)
  , ibo_material9 character varying(50)
  , ibo_quantity9 numeric(9, 2)
  , ibo_price9 numeric(11, 2)
  , ibo_origin_code10 character varying(2)
  , ibo_goods_name10 character varying(50)
  , ibo_material10 character varying(50)
  , ibo_quantity10 numeric(9, 2)
  , ibo_price10 numeric(11, 2)
  , ibo_origin_code11 character varying(2)
  , ibo_goods_name11 character varying(50)
  , ibo_material11 character varying(50)
  , ibo_quantity11 numeric(9, 2)
  , ibo_price11 numeric(11, 2)
  , ibo_origin_code12 character varying(2)
  , ibo_goods_name12 character varying(50)
  , ibo_material12 character varying(50)
  , ibo_quantity12 numeric(9, 2)
  , ibo_price12 numeric(11, 2)
  , ibo_origin_code13 character varying(2)
  , ibo_goods_name13 character varying(50)
  , ibo_material13 character varying(50)
  , ibo_quantity13 numeric(9, 2)
  , ibo_price13 numeric(11, 2)
  , ibo_origin_code14 character varying(2)
  , ibo_goods_name14 character varying(50)
  , ibo_material14 character varying(50)
  , ibo_quantity14 numeric(9, 2)
  , ibo_price14 numeric(11, 2)
  , ibo_origin_code15 character varying(2)
  , ibo_goods_name15 character varying(50)
  , ibo_material15 character varying(50)
  , ibo_quantity15 numeric(9, 2)
  , ibo_price15 numeric(11, 2)
  , ibo_origin_code16 character varying(2)
  , ibo_goods_name16 character varying(50)
  , ibo_material16 character varying(50)
  , ibo_quantity16 numeric(9, 2)
  , ibo_price16 numeric(11, 2)
  , ibo_origin_code17 character varying(2)
  , ibo_goods_name17 character varying(50)
  , ibo_material17 character varying(50)
  , ibo_quantity17 numeric(9, 2)
  , ibo_price17 numeric(11, 2)
  , ibo_origin_code18 character varying(2)
  , ibo_goods_name18 character varying(50)
  , ibo_material18 character varying(50)
  , ibo_quantity18 numeric(9, 2)
  , ibo_price18 numeric(11, 2)
  , ibo_origin_code19 character varying(2)
  , ibo_goods_name19 character varying(50)
  , ibo_material19 character varying(50)
  , ibo_quantity19 numeric(9, 2)
  , ibo_price19 numeric(11, 2)
  , ibo_origin_code20 character varying(2)
  , ibo_goods_name20 character varying(50)
  , ibo_material20 character varying(50)
  , ibo_quantity20 numeric(9, 2)
  , ibo_price20 numeric(11, 2)
  , ibo_id bigserial not null
  , created_datetime timestamp
  , created_by character varying(15)
  , created_program_id character varying(20)
  , updated_datetime timestamp
  , updated_by character varying(15)
  , updated_program_id character varying(20)
  , constraint t_import_bl_origin_PKC primary key (ibo_id)
) ;

alter table t_import_bl_origin add constraint uc_ibo_01
  unique (ibo_mbl_id,ibo_bl_number) ;

create index idx_ibo_01
  on t_import_bl_origin(ibo_mbl_number);

create index idx_ibo_02
  on t_import_bl_origin(ibo_case_number);

-- 輸入M.B/Lデータ-コンテナ情報
drop table if exists t_import_mbl_container cascade;

create table t_import_mbl_container (
  smc_mbl_number character varying(30) not null
  , smc_ism_id bigint not null
  , smc_case_number character varying(12)
  , smc_row_number integer not null
  , smc_container_type character varying(4) not null
  , smc_container_number character varying(11)
  , smc_seal_number character varying(15)
  , smc_quantity numeric(6)
  , smc_weight numeric(10,1)
  , smc_volume numeric(7,3)
  , smc_container_pickup_date date
  , smc_id bigserial not null
  , created_datetime timestamp
  , created_by character varying(15)
  , created_program_id character varying(20)
  , updated_datetime timestamp
  , updated_by character varying(15)
  , updated_program_id character varying(20)
  , constraint t_import_mbl_container_PKC primary key (smc_id)
) ;

alter table t_import_mbl_container add constraint uc_smc_01
  unique (smc_ism_id,smc_row_number) ;

create index idx_smc_01
  on t_import_mbl_container(smc_mbl_number);

create index idx_smc_02
  on t_import_mbl_container(smc_case_number);

-- 輸入M.B/Lデータ-ファイル
drop table if exists t_import_mbl_file cascade;

create table t_import_mbl_file (
  isf_mbl_number character varying(30) not null
  , isf_ism_id bigint not null
  , isf_case_number character varying(12)
  , isf_file_class character varying(30) not null
  , isf_row_number integer not null
  , isf_file_name character varying(50) not null
  , isf_file_extension character varying(20) not null
  , isf_file_data bytea not null
  , isf_id bigserial not null
  , created_datetime timestamp
  , created_by character varying(15)
  , created_program_id character varying(20)
  , updated_datetime timestamp
  , updated_by character varying(15)
  , updated_program_id character varying(20)
  , constraint t_import_mbl_file_PKC primary key (isf_id)
) ;

alter table t_import_mbl_file add constraint uc_isf_01
  unique (isf_ism_id,isf_file_class,isf_row_number) ;

create index idx_isf_01
  on t_import_mbl_file(isf_mbl_number);

create index idx_isf_02
  on t_import_mbl_file(isf_case_number);

-- 輸入申告AWBデータ-オリジナル
drop table if exists t_import_awb_origin cascade;

create table t_import_awb_origin (
  iao_mawb_number character varying(11) not null
  , iao_mawb_id bigint not null
  , iao_case_number character varying(12) not null
  , iao_agency_code character varying(20)
  , iao_awb_number character varying(30) not null
  , iao_sequential_number numeric(5)
  , iao_shpr_name_en character varying(200)
  , iao_shpr_tel_number character varying(20)
  , iao_shpr_address_en character varying(200)
  , iao_cnee_tel_number character varying(20)
  , iao_cnee_name_ja character varying(200)
  , iao_cnee_name_en character varying(200)
  , iao_cnee_post_number character varying(20)
  , iao_cnee_address_ja character varying(200)
  , iao_gross_weight numeric(10,1)
  , iao_length numeric(6,1)
  , iao_width numeric(6,1)
  , iao_height numeric(6,1)
  , iao_quantity numeric(6)
  , iao_outer_package_code character varying(2)
  , iao_price_quotation character varying(3)
  , iao_currency_code character varying(3)
  , iao_is_realtime_account_used numeric(1)
  , iao_requester_tel_number character varying(20)
  , iao_requester_name character varying(200)
  , iao_requester_post_number character varying(20)
  , iao_requester_address character varying(200)
  , iao_payment_class numeric(1)
  , iao_collect_class numeric(1)
  , iao_collect_amount numeric(7)
  , iao_cnee_caution character varying(200)
  , iao_cnee_remarks character varying(200)
  , iao_transport_location_identification character varying(1)
  , iao_transport_location_post_number character varying(8)
  , iao_transport_location_address_1 character varying(15)
  , iao_transport_location_address_2 character varying(35)
  , iao_transport_location_address_3 character varying(35)
  , iao_transport_location_address_4 character varying(70)
  , iao_name_identification character varying(1)
  , iao_transport_location_name character varying(70)
  , iao_transport_location_tel_number character varying(15)
  , iao_ec_goods_identification character varying(1)
  , iao_platform_code character varying(6)
  , iao_platform_name character varying(70)
  , iao_origin_code1 character varying(2)
  , iao_goods_name1 character varying(50)
  , iao_material1 character varying(50)
  , iao_quantity1 numeric(9, 2)
  , iao_price1 numeric(11, 2)
  , iao_origin_code2 character varying(2)
  , iao_goods_name2 character varying(50)
  , iao_material2 character varying(50)
  , iao_quantity2 numeric(9, 2)
  , iao_price2 numeric(11, 2)
  , iao_origin_code3 character varying(2)
  , iao_goods_name3 character varying(50)
  , iao_material3 character varying(50)
  , iao_quantity3 numeric(9, 2)
  , iao_price3 numeric(11, 2)
  , iao_origin_code4 character varying(2)
  , iao_goods_name4 character varying(50)
  , iao_material4 character varying(50)
  , iao_quantity4 numeric(9, 2)
  , iao_price4 numeric(11, 2)
  , iao_origin_code5 character varying(2)
  , iao_goods_name5 character varying(50)
  , iao_material5 character varying(50)
  , iao_quantity5 numeric(9, 2)
  , iao_price5 numeric(11, 2)
  , iao_origin_code6 character varying(2)
  , iao_goods_name6 character varying(50)
  , iao_material6 character varying(50)
  , iao_quantity6 numeric(9, 2)
  , iao_price6 numeric(11, 2)
  , iao_origin_code7 character varying(2)
  , iao_goods_name7 character varying(50)
  , iao_material7 character varying(50)
  , iao_quantity7 numeric(9, 2)
  , iao_price7 numeric(11, 2)
  , iao_origin_code8 character varying(2)
  , iao_goods_name8 character varying(50)
  , iao_material8 character varying(50)
  , iao_quantity8 numeric(9, 2)
  , iao_price8 numeric(11, 2)
  , iao_origin_code9 character varying(2)
  , iao_goods_name9 character varying(50)
  , iao_material9 character varying(50)
  , iao_quantity9 numeric(9, 2)
  , iao_price9 numeric(11, 2)
  , iao_origin_code10 character varying(2)
  , iao_goods_name10 character varying(50)
  , iao_material10 character varying(50)
  , iao_quantity10 numeric(9, 2)
  , iao_price10 numeric(11, 2)
  , iao_origin_code11 character varying(2)
  , iao_goods_name11 character varying(50)
  , iao_material11 character varying(50)
  , iao_quantity11 numeric(9, 2)
  , iao_price11 numeric(11, 2)
  , iao_origin_code12 character varying(2)
  , iao_goods_name12 character varying(50)
  , iao_material12 character varying(50)
  , iao_quantity12 numeric(9, 2)
  , iao_price12 numeric(11, 2)
  , iao_origin_code13 character varying(2)
  , iao_goods_name13 character varying(50)
  , iao_material13 character varying(50)
  , iao_quantity13 numeric(9, 2)
  , iao_price13 numeric(11, 2)
  , iao_origin_code14 character varying(2)
  , iao_goods_name14 character varying(50)
  , iao_material14 character varying(50)
  , iao_quantity14 numeric(9, 2)
  , iao_price14 numeric(11, 2)
  , iao_origin_code15 character varying(2)
  , iao_goods_name15 character varying(50)
  , iao_material15 character varying(50)
  , iao_quantity15 numeric(9, 2)
  , iao_price15 numeric(11, 2)
  , iao_origin_code16 character varying(2)
  , iao_goods_name16 character varying(50)
  , iao_material16 character varying(50)
  , iao_quantity16 numeric(9, 2)
  , iao_price16 numeric(11, 2)
  , iao_origin_code17 character varying(2)
  , iao_goods_name17 character varying(50)
  , iao_material17 character varying(50)
  , iao_quantity17 numeric(9, 2)
  , iao_price17 numeric(11, 2)
  , iao_origin_code18 character varying(2)
  , iao_goods_name18 character varying(50)
  , iao_material18 character varying(50)
  , iao_quantity18 numeric(9, 2)
  , iao_price18 numeric(11, 2)
  , iao_origin_code19 character varying(2)
  , iao_goods_name19 character varying(50)
  , iao_material19 character varying(50)
  , iao_quantity19 numeric(9, 2)
  , iao_price19 numeric(11, 2)
  , iao_origin_code20 character varying(2)
  , iao_goods_name20 character varying(50)
  , iao_material20 character varying(50)
  , iao_quantity20 numeric(9, 2)
  , iao_price20 numeric(11, 2)
  , iao_id bigserial not null
  , created_datetime timestamp
  , created_by character varying(15)
  , created_program_id character varying(20)
  , updated_datetime timestamp
  , updated_by character varying(15)
  , updated_program_id character varying(20)
  , constraint t_import_awb_origin_PKC primary key (iao_id)
) ;

alter table t_import_awb_origin add constraint uc_iao_01
  unique (iao_mawb_id,iao_awb_number) ;

create index idx_iao_01
  on t_import_awb_origin(iao_mawb_number);

create index idx_iao_02
  on t_import_awb_origin(iao_case_number);

-- 輸入M.B/Lデータ
drop table if exists t_import_mbl cascade;

create table t_import_mbl (
  ism_mbl_number character varying(30) not null
  , ism_case_number character varying(12)
  , ism_agency_code character varying(20) not null
  , ism_customs_broker_code character varying(10) not null
  , ism_bonded_warehouse_code character varying(5) not null
  , ism_departure_date date
  , ism_arrival_date date not null
  , ism_expected_arrival_date date not null
  , ism_departure_port_code character varying(3) not null
  , ism_arrival_port_code character varying(3) not null
  , ism_main_vessel_code character varying(15)
  , ism_main_vessel character varying(100) not null
  , ism_voyage_number character varying(50) not null
  , ism_call_sign character varying(30)
  , ism_transport_type character varying(3) not null
  , ism_case_class character varying(3) not null
  , ism_transaction_type character varying(3) not null
  , ism_total_weight_of_naccs numeric(10, 1)
  , ism_outer_package_count numeric(6)
  , ism_outer_package_code character varying(2)
  , ism_outer_package_remarks text
  , ism_edi_status_code character varying(10)
  , ism_edi_status character varying(50)
  , ism_declaration_expected_date date
  , ism_permit_wish_date date
  , ism_tokai_work_request_class numeric(1) default 0 not null
  , ism_container_pickup_yard character varying(5)
  , ism_drayage_carrier_code character varying(10)
  , ism_drayage_carrier character varying(50)
  , ism_pki_completed numeric(1) default 0 not null
  , ism_rss_completed numeric(1) default 0 not null
  , ism_blanket_number character varying(11)
  , ism_individual_blanket_number character varying(11)
  , ism_olc_completed numeric(1) default 0 not null
  , ism_is_bond_matching_pending numeric(1) default 0 not null
  , ism_is_surrendered numeric(1) default 0 not null
  , ism_devanning_datetime timestamp
  , ism_bia_remarks_code character varying(10)
  , ism_bia_remarks character varying(50)
  , ism_an_shipline_status_code character varying(10)
  , ism_an_shipline_status character varying(50)
  , ism_customs_documents_printed numeric(1) default 0 not null
  , ism_ic_creation_status_code character varying(10)
  , ism_ic_creation_status character varying(50)
  , ism_ic_completed numeric(1) default 0 not null
  , ism_mic_creation_status_code character varying(10)
  , ism_mic_creation_status character varying(50)
  , ism_mic_completed numeric(1) default 0 not null
  , ism_customs_office_staff_code character varying(10)
  , ism_customs_office_staff_name character varying(100)
  , ism_customs_specialist_code character varying(10)
  , ism_customs_specialist_name character varying(100)
  , ism_customs_completion_time time
  , ism_case_completed numeric(1) default 0 not null
  , ism_arrival_notice_freight numeric(9, 2)
  , ism_freight_allocation_executed_datetime timestamp
  , ism_freight_allocation_executed_by character varying(10)
  , ism_note text
  , ism_canceled numeric(1) default 0 not null
  , ism_cancellation_reason character varying(50)
  , ism_canceled_datetime timestamp
  , ism_canceled_by character varying(10)
  , ism_hold_reason_code character varying(10)
  , ism_hold_reason character varying(50)
  , ism_overseas_work_and_freight_return numeric(1) default 0 not null
  , ism_is_outside_create_data numeric(1) default 0 not null
  , ism_id bigserial not null
  , created_datetime timestamp
  , created_by character varying(15)
  , created_program_id character varying(20)
  , updated_datetime timestamp
  , updated_by character varying(15)
  , updated_program_id character varying(20)
  , constraint t_import_mbl_PKC primary key (ism_id)
) ;

alter table t_import_mbl add constraint uc_ism_01
  unique (ism_case_number) ;

create index idx_ism_01
  on t_import_mbl(ism_mbl_number);

create index idx_ism_02
  on t_import_mbl(ism_arrival_date);

-- 通関業者マスタ
drop table if exists m_customs_broker cascade;

create table m_customs_broker (
  cbr_customs_broker_code character varying(10) not null
  , cbr_customs_broker_name character varying(100) not null
  , cbr_naccs_user_code character varying(5)
  , cbr_own_company_class numeric(1) not null
  , cbr_is_hidden numeric(1) default 0 not null
  , cbr_id serial not null
  , created_datetime timestamp
  , created_by character varying(15)
  , created_program_id character varying(20)
  , updated_datetime timestamp
  , updated_by character varying(15)
  , updated_program_id character varying(20)
  , constraint m_customs_broker_PKC primary key (cbr_id)
) ;

alter table m_customs_broker add constraint uc_cbr_01
  unique (cbr_customs_broker_code) ;

alter table m_customs_broker add constraint uc_cbr_02
  unique (cbr_naccs_user_code) ;

-- 輸入MAWBデータ-ファイル
drop table if exists t_import_mawb_file cascade;

create table t_import_mawb_file (
  imf_mawb_number character varying(11) not null
  , imf_ima_id bigint not null
  , imf_case_number character varying(12)
  , imf_file_class character varying(30) not null
  , imf_row_number integer not null
  , imf_file_name character varying(50) not null
  , imf_file_extension character varying(20) not null
  , imf_file_data bytea not null
  , imf_id bigserial not null
  , created_datetime timestamp
  , created_by character varying(15)
  , created_program_id character varying(20)
  , updated_datetime timestamp
  , updated_by character varying(15)
  , updated_program_id character varying(20)
  , constraint t_import_mawb_file_PKC primary key (imf_id)
) ;

alter table t_import_mawb_file add constraint uc_imf_01
  unique (imf_ima_id,imf_file_class,imf_row_number) ;

create index idx_imf_01
  on t_import_mawb_file(imf_mawb_number);

create index idx_imf_02
  on t_import_mawb_file(imf_case_number);

-- 配送業者マスタ
drop table if exists m_delivery_service_provider cascade;

create table m_delivery_service_provider (
  dsp_delivery_service_provider_code character varying(10) not null
  , dsp_delivery_service_provider_name character varying(100) not null
  , dsp_postal_code character varying(8)
  , dsp_address_1 character varying(200)
  , dsp_address_2 character varying(200)
  , dsp_tel character varying(20)
  , dsp_fax character varying(20)
  , dsp_is_hidden numeric(1) default 0 not null
  , dsp_id serial not null
  , created_datetime timestamp
  , created_by character varying(15)
  , created_program_id character varying(20)
  , updated_datetime timestamp
  , updated_by character varying(15)
  , updated_program_id character varying(20)
  , constraint m_delivery_service_provider_PKC primary key (dsp_id)
) ;

alter table m_delivery_service_provider add constraint uc_dsp_01
  unique (dsp_delivery_service_provider_code) ;

-- ユーザーマスタ
drop table if exists m_user cascade;

create table m_user (
  usr_user_code character varying(10) not null
  , usr_last_name character varying(30) not null
  , usr_first_name character varying(30) not null
  , usr_password character varying(256) not null
  , usr_menu_group_code character varying(20) not null
  , usr_employee_code character varying(10)
  , usr_id serial not null
  , created_datetime timestamp
  , created_by character varying(15)
  , created_program_id character varying(20)
  , updated_datetime timestamp
  , updated_by character varying(15)
  , updated_program_id character varying(20)
  , constraint m_user_PKC primary key (usr_id)
) ;

alter table m_user add constraint uc_usr_01
  unique (usr_user_code) ;

-- メニューグループ詳細マスタ
drop table if exists m_menu_group_detail cascade;

create table m_menu_group_detail (
  mgd_menu_group_code character varying(20) not null
  , mgd_menu_code character varying(20) not null
  , mgd_id serial not null
  , created_datetime timestamp
  , created_by character varying(15)
  , created_program_id character varying(20)
  , updated_datetime timestamp
  , updated_by character varying(15)
  , updated_program_id character varying(20)
  , constraint m_menu_group_detail_PKC primary key (mgd_id)
) ;

alter table m_menu_group_detail add constraint uc_mgd_01
  unique (mgd_menu_group_code,mgd_menu_code) ;

-- メニューグループマスタ
drop table if exists m_menu_group cascade;

create table m_menu_group (
  mgr_menu_group_code character varying(20) not null
  , mgr_menu_group_name character varying(30) not null
  , mgr_id serial not null
  , created_datetime timestamp
  , created_by character varying(15)
  , created_program_id character varying(20)
  , updated_datetime timestamp
  , updated_by character varying(15)
  , updated_program_id character varying(20)
  , constraint m_menu_group_PKC primary key (mgr_id)
) ;

alter table m_menu_group add constraint uc_mgr_01
  unique (mgr_menu_group_code) ;

-- システムメニューマスタ
drop table if exists m_system_menu cascade;

create table m_system_menu (
  sym_menu_code character varying(20) not null
  , sym_menu_pointer_code character varying(30) not null
  , sym_side_menu_visibility numeric(1) default 1 not null
  , sym_menu_name character varying(30) not null
  , sym_screen_code character varying(30)
  , sym_id serial not null
  , created_datetime timestamp
  , created_by character varying(15)
  , created_program_id character varying(20)
  , updated_datetime timestamp
  , updated_by character varying(15)
  , updated_program_id character varying(20)
  , constraint m_system_menu_PKC primary key (sym_id)
) ;

alter table m_system_menu add constraint uc_sym_01
  unique (sym_menu_code) ;

alter table m_system_menu add constraint uc_sym_02
  unique (sym_menu_pointer_code) ;

-- 輸入MAWBデータ
drop table if exists t_import_mawb cascade;

create table t_import_mawb (
  ima_mawb_number character varying(11) not null
  , ima_case_number character varying(12)
  , ima_agency_code character varying(20) not null
  , ima_customs_broker_code character varying(10) not null
  , ima_bonded_warehouse_code character varying(5) not null
  , ima_departure_date date
  , ima_arrival_datetime timestamp not null
  , ima_expected_arrival_datetime timestamp not null
  , ima_departure_airport_code character varying(3) not null
  , ima_arrival_airport_code character varying(3) not null
  , ima_flight_number character varying(10) not null
  , ima_airport_bonded_warehouse_code character varying(5)
  , ima_pkg_time time
  , ima_total_weight_of_naccs numeric(10,1)
  , ima_outer_package_count numeric(6)
  , ima_case_class character varying(3) not null
  , ima_transaction_type character varying(3) not null
  , ima_blanket_number character varying(11)
  , ima_individual_blanket_number character varying(11)
  , ima_olt_completed numeric(1) default 0 not null
  , ima_is_domestic_goods numeric(1) default 0 not null
  , ima_hpk_remarks_code character varying(10)
  , ima_hpk_remarks character varying(50)
  , ima_outer_package_code character varying(2)
  , ima_outer_package_remarks text
  , ima_paid_emergency numeric(1) default 0 not null
  , ima_is_bond_matching_pending numeric(1) default 0 not null
  , ima_hdm_completed numeric(1) default 0 not null
  , ima_hch_completed numeric(1) default 0 not null
  , ima_customs_documents_printed numeric(1) default 0 not null
  , ima_ic_creation_status_code character varying(10)
  , ima_ic_creation_status character varying(50)
  , ima_ic_completed numeric(1) default 0 not null
  , ima_mic_creation_status_code character varying(10)
  , ima_mic_creation_status character varying(50)
  , ima_mic_completed numeric(1) default 0 not null
  , ima_customs_office_staff_code character varying(10)
  , ima_customs_office_staff_name character varying(100)
  , ima_customs_specialist_code character varying(10)
  , ima_customs_specialist_name character varying(100)
  , ima_customs_completion_time time
  , ima_case_completed numeric(1) default 0 not null
  , ima_over_hawb_numbers text
  , ima_over_local_support_requested numeric(1) default 0 not null
  , ima_documents_received numeric(1) default 0 not null
  , ima_additional_data_registered numeric(1) default 0 not null
  , ima_customs_declaration_completed numeric(1) default 0 not null
  , ima_over_hpk_completed numeric(1) default 0 not null
  , ima_short_hawb_numbers text
  , ima_short_local_support_requested numeric(1) default 0 not null
  , ima_local_instruction_received numeric(1) default 0 not null
  , ima_declaration_withdrawal_requested numeric(1) default 0 not null
  , ima_customs_declaration_withdrawn numeric(1) default 0 not null
  , ima_cha_completed numeric(1) default 0 not null
  , ima_short_hpk_completed numeric(1) default 0 not null
  , ima_over_short_remarks text
  , ima_note text
  , ima_canceled numeric(1) default 0 not null
  , ima_cancellation_reason character varying(50)
  , ima_canceled_datetime timestamp
  , ima_canceled_by character varying(10)
  , ima_hold_reason_code character varying(10)
  , ima_hold_reason character varying(50)
  , ima_cardboard_box_count numeric(4)
  , ima_wrap_and_jute_bag_count numeric(4)
  , ima_other_count numeric(4)
  , ima_other_details text
  , ima_is_outside_create_data numeric(1) default 0 not null
  , ima_id bigserial not null
  , created_datetime timestamp
  , created_by character varying(15)
  , created_program_id character varying(20)
  , updated_datetime timestamp
  , updated_by character varying(15)
  , updated_program_id character varying(20)
  , constraint t_import_mawb_PKC primary key (ima_id)
) ;

alter table t_import_mawb add constraint uc_ima_01
  unique (ima_case_number) ;

create index idx_ima_01
  on t_import_mawb(ima_mawb_number);

create index idx_ima_02
  on t_import_mawb(ima_arrival_datetime);

-- 顧客マスタ
drop table if exists m_customer cascade;

create table m_customer (
  ctm_customer_code character varying(15) not null
  , ctm_customer_name_1_en character varying(100) not null
  , ctm_customer_name_2_en character varying(100)
  , ctm_customer_name_1_ja character varying(100)
  , ctm_customer_name_2_ja character varying(100)
  , ctm_customer_kana character varying(100)
  , ctm_customer_short_name character varying(20)
  , ctm_title character varying(5)
  , ctm_country_code_2 character varying(2)
  , ctm_postal_code character varying(8)
  , ctm_address_1_en character varying(50)
  , ctm_address_2_en character varying(50)
  , ctm_address_3_en character varying(50)
  , ctm_address_4_en character varying(50)
  , ctm_prefectures character varying(20)
  , ctm_municipalities character varying(50)
  , ctm_town_area character varying(50)
  , ctm_building_name character varying(80)
  , ctm_tel_1 character varying(20)
  , ctm_tel_2 character varying(20)
  , ctm_fax character varying(20)
  , ctm_mail_address_1 character varying(100)
  , ctm_mail_address_2 character varying(100)
  , ctm_person_name character varying(50)
  , ctm_person_kana character varying(50)
  , ctm_person_department_name character varying(50)
  , ctm_person_tel character varying(20)
  , ctm_person_mail_address character varying(100)
  , ctm_date_of_establishment date
  , ctm_representative character varying(50)
  , ctm_capital numeric(15)
  , ctm_number_of_employees numeric(10)
  , ctm_category_of_business character varying(100)
  , ctm_main_client character varying(100)
  , ctm_main_supplier character varying(100)
  , ctm_main_bank character varying(100)
  , ctm_emergency_tel character varying(20)
  , ctm_homepage_url character varying(200)
  , ctm_corporate_number character varying(13)
  , ctm_naccs_code character varying(17)
  , ctm_remarks character varying(500)
  , ctm_transaction_class numeric(1) not null
  , ctm_closing_date numeric(2)
  , ctm_is_suspended_transaction numeric(1) default 0 not null
  , ctm_usci_code character varying(18)
  , ctm_id serial not null
  , created_datetime timestamp
  , created_by character varying(15)
  , created_program_id character varying(20)
  , updated_datetime timestamp
  , updated_by character varying(15)
  , updated_program_id character varying(20)
  , constraint m_customer_PKC primary key (ctm_id)
) ;

alter table m_customer add constraint uc_ctm_01
  unique (ctm_customer_code) ;

comment on table m_code_mappings is '汎用コード変換マスタ:外部システムとのコード差異を吸収する';
comment on column m_code_mappings.cmp_mapping_group is '変換種別';
comment on column m_code_mappings.cmp_mapping_group_name is '変換種別名';
comment on column m_code_mappings.cmp_internal_code is '基幹システム側コード';
comment on column m_code_mappings.cmp_external_system is '外部システム名';
comment on column m_code_mappings.cmp_external_code is '外部システム側コード';
comment on column m_code_mappings.cmp_description is '備考';
comment on column m_code_mappings.cmp_id is 'ID';
comment on column m_code_mappings.created_datetime is '作成日時';
comment on column m_code_mappings.created_by is '作成者';
comment on column m_code_mappings.created_program_id is '作成プログラムID';
comment on column m_code_mappings.updated_datetime is '更新日時';
comment on column m_code_mappings.updated_by is '更新者';
comment on column m_code_mappings.updated_program_id is '更新プログラムID';

comment on table t_import_bl_container is '輸入申告B/Lデータ-コンテナ情報';
comment on column t_import_bl_container.sbc_bl_id is 'B/L ID';
comment on column t_import_bl_container.sbc_bl_number is '申告B/L番号';
comment on column t_import_bl_container.sbc_row_number is '行番号';
comment on column t_import_bl_container.sbc_container_type is 'コンテナ種別:コンテナ形式マスタ.コンテナ形式コード';
comment on column t_import_bl_container.sbc_container_number is 'コンテナ番号';
comment on column t_import_bl_container.sbc_seal_number is 'シール番号';
comment on column t_import_bl_container.sbc_quantity is '個数';
comment on column t_import_bl_container.sbc_weight is '重量:単位: kg';
comment on column t_import_bl_container.sbc_volume is '容積:単位: m3';
comment on column t_import_bl_container.sbc_container_pickup_date is 'コンテナ引取日';
comment on column t_import_bl_container.sbc_id is 'ID';
comment on column t_import_bl_container.created_datetime is '作成日時';
comment on column t_import_bl_container.created_by is '作成者';
comment on column t_import_bl_container.created_program_id is '作成プログラムID';
comment on column t_import_bl_container.updated_datetime is '更新日時';
comment on column t_import_bl_container.updated_by is '更新者';
comment on column t_import_bl_container.updated_program_id is '更新プログラムID';

comment on table t_import_bl_file is '輸入申告B/Lデータ-ファイル';
comment on column t_import_bl_file.ibf_bl_id is 'B/L ID';
comment on column t_import_bl_file.ibf_bl_number is '申告B/L番号';
comment on column t_import_bl_file.ibf_file_class is 'ファイル種別';
comment on column t_import_bl_file.ibf_row_number is '行番号:B/L ID, ファイル種別単位の連番';
comment on column t_import_bl_file.ibf_file_name is 'ファイル名:拡張子を除く';
comment on column t_import_bl_file.ibf_file_extension is 'ファイル拡張子';
comment on column t_import_bl_file.ibf_file_data is 'ファイルデータ';
comment on column t_import_bl_file.ibf_id is 'ID';
comment on column t_import_bl_file.created_datetime is '作成日時';
comment on column t_import_bl_file.created_by is '作成者';
comment on column t_import_bl_file.created_program_id is '作成プログラムID';
comment on column t_import_bl_file.updated_datetime is '更新日時';
comment on column t_import_bl_file.updated_by is '更新者';
comment on column t_import_bl_file.updated_program_id is '更新プログラムID';

comment on table t_import_bl_tracking is '輸入申告B/Lデータ-追跡';
comment on column t_import_bl_tracking.ibt_bl_id is 'B/L ID';
comment on column t_import_bl_tracking.ibt_bl_number is '申告B/L番号';
comment on column t_import_bl_tracking.ibt_tracking_status_code is '追跡ステータス:追跡状態マスタ.追跡ステータスコード';
comment on column t_import_bl_tracking.ibt_customs_warehouse_carry_in_datetime is '保税蔵置場搬入日時:保税倉庫システムより連携想定';
comment on column t_import_bl_tracking.ibt_customs_warehouse_carry_in_by is '保税蔵置場搬入者コード';
comment on column t_import_bl_tracking.ibt_customs_warehouse_carry_in_pic_name is '保税蔵置場搬入者名:保税倉庫システムより連携想定';
comment on column t_import_bl_tracking.ibt_declaration_datetime is '通関申告日時';
comment on column t_import_bl_tracking.ibt_declaration_by is '通関申告者コード';
comment on column t_import_bl_tracking.ibt_permit_datetime is '通関許可日時';
comment on column t_import_bl_tracking.ibt_permit_by is '通関許可者コード';
comment on column t_import_bl_tracking.ibt_customs_warehouse_carry_out_datetime is '保税蔵置場搬出日時:保税倉庫システムより連携想定';
comment on column t_import_bl_tracking.ibt_customs_warehouse_carry_out_by is '保税蔵置場搬出者コード';
comment on column t_import_bl_tracking.ibt_customs_warehouse_carry_out_pic_name is '保税蔵置場搬出者名:保税倉庫システムより連携想定';
comment on column t_import_bl_tracking.ibt_delivery_provider_request_datetime is '国内配送業者依頼日時';
comment on column t_import_bl_tracking.ibt_delivery_provider_request_by is '国内配送業者依頼者コード';
comment on column t_import_bl_tracking.ibt_shipment_datetime is '出荷日時:保税倉庫システムより連携想定';
comment on column t_import_bl_tracking.ibt_shipment_by is '出荷者コード';
comment on column t_import_bl_tracking.ibt_shipment_pic_name is '出荷者名:保税倉庫システムより連携想定';
comment on column t_import_bl_tracking.ibt_retention_days is '蔵置日数:出荷日時 - 保税蔵置場搬入日時の日数';
comment on column t_import_bl_tracking.ibt_is_return_required is '返送フラグ:0: 不要, 1: 要';
comment on column t_import_bl_tracking.ibt_return_datetime is '返送日時';
comment on column t_import_bl_tracking.ibt_is_forward_required is '転送フラグ:0: 不要, 1: 要';
comment on column t_import_bl_tracking.ibt_forward_datetime is '転送日時';
comment on column t_import_bl_tracking.ibt_inspection_transfer_status is '検査持出しステータス:保税倉庫システムより連携想定';
comment on column t_import_bl_tracking.ibt_customs_custody_status is '税関預かりステータス:保税倉庫システムより連携想定';
comment on column t_import_bl_tracking.ibt_id is 'ID';
comment on column t_import_bl_tracking.created_datetime is '作成日時';
comment on column t_import_bl_tracking.created_by is '作成者';
comment on column t_import_bl_tracking.created_program_id is '作成プログラムID';
comment on column t_import_bl_tracking.updated_datetime is '更新日時';
comment on column t_import_bl_tracking.updated_by is '更新者';
comment on column t_import_bl_tracking.updated_program_id is '更新プログラムID';

comment on table t_import_bl_invoice is '輸入申告B/Lデータ-インボイス';
comment on column t_import_bl_invoice.ibi_bl_id is 'B/L ID';
comment on column t_import_bl_invoice.ibi_bl_number is '申告B/L番号';
comment on column t_import_bl_invoice.ibi_row_number is '行番号';
comment on column t_import_bl_invoice.ibi_goods_name is '品名';
comment on column t_import_bl_invoice.ibi_material is '材質';
comment on column t_import_bl_invoice.ibi_price is '単価';
comment on column t_import_bl_invoice.ibi_quantity is '数量';
comment on column t_import_bl_invoice.ibi_unit is '単位:包装種類マスタ.包装種類コード';
comment on column t_import_bl_invoice.ibi_amount is '金額';
comment on column t_import_bl_invoice.ibi_currency_code is '通貨コード';
comment on column t_import_bl_invoice.ibi_origin_code is '原産地コード';
comment on column t_import_bl_invoice.ibi_item_code is '品目コード:実行関税率表 統計番号および統計細分, もしくはNACCS用品目コード';
comment on column t_import_bl_invoice.ibi_code_for_naccs is 'NACCS用コード:実行関税率表 NACCS用コード';
comment on column t_import_bl_invoice.ibi_representative_goods_class is '代表品目区分:0: 非代表, 1: 代表';
comment on column t_import_bl_invoice.ibi_remarks is '備考';
comment on column t_import_bl_invoice.ibi_id is 'ID';
comment on column t_import_bl_invoice.created_datetime is '作成日時';
comment on column t_import_bl_invoice.created_by is '作成者';
comment on column t_import_bl_invoice.created_program_id is '作成プログラムID';
comment on column t_import_bl_invoice.updated_datetime is '更新日時';
comment on column t_import_bl_invoice.updated_by is '更新者';
comment on column t_import_bl_invoice.updated_program_id is '更新プログラムID';

comment on table t_import_bl_delivery is '輸入申告B/Lデータ-配送';
comment on column t_import_bl_delivery.ibd_bl_id is 'B/L ID';
comment on column t_import_bl_delivery.ibd_bl_number is '申告B/L番号';
comment on column t_import_bl_delivery.ibd_importer_name_ja is '輸入者名（日本語）';
comment on column t_import_bl_delivery.ibd_importer_pic is '輸入者担当者';
comment on column t_import_bl_delivery.ibd_importer_address_ja is '輸入者住所（日本語）';
comment on column t_import_bl_delivery.ibd_importer_tel_number is '輸入者電話番号';
comment on column t_import_bl_delivery.ibd_cnee_name is '配送先名';
comment on column t_import_bl_delivery.ibd_cnee_pic is '配送先担当者';
comment on column t_import_bl_delivery.ibd_cnee_post_number is '配送先郵便番号';
comment on column t_import_bl_delivery.ibd_cnee_address is '配送先住所';
comment on column t_import_bl_delivery.ibd_cnee_address_building_name is '配送先住所-建物名ほか';
comment on column t_import_bl_delivery.ibd_cnee_tel_number is '配送先電話番号';
comment on column t_import_bl_delivery.ibd_cnee_caution is '配送注意事項';
comment on column t_import_bl_delivery.ibd_cnee_remarks is '配送備考';
comment on column t_import_bl_delivery.ibd_delivery_request_datetime is '配送希望日時';
comment on column t_import_bl_delivery.ibd_cnee_name_modify is '配送先名（変更）';
comment on column t_import_bl_delivery.ibd_cnee_post_number_modify is '配送先郵便番号（変更）';
comment on column t_import_bl_delivery.ibd_cnee_address_modify is '配送先住所（変更）';
comment on column t_import_bl_delivery.ibd_cnee_address_building_name_modify is '配送先住所-建物名ほか（変更）';
comment on column t_import_bl_delivery.ibd_cnee_tel_number_modify is '配送先電話番号（変更）';
comment on column t_import_bl_delivery.ibd_delivery_class is '配送区分';
comment on column t_import_bl_delivery.ibd_delivery_class_name is '配送区分名';
comment on column t_import_bl_delivery.ibd_domestic_horizontal_warehouse_code is '国内横持倉庫コード';
comment on column t_import_bl_delivery.ibd_domestic_horizontal_warehouse_name is '国内横持倉庫名';
comment on column t_import_bl_delivery.ibd_dsp_code is '国内配送業者コード';
comment on column t_import_bl_delivery.ibd_dsp_inquiry_number1 is '国内配送業者送り状番号1';
comment on column t_import_bl_delivery.ibd_dsp_inquiry_number2 is '国内配送業者送り状番号2';
comment on column t_import_bl_delivery.ibd_dsp_inquiry_number2_remarks is '国内配送業者送り状番号2備考';
comment on column t_import_bl_delivery.ibd_dsp_inquiry_number3 is '国内配送業者送り状番号3';
comment on column t_import_bl_delivery.ibd_dsp_inquiry_number3_remarks is '国内配送業者送り状番号3備考';
comment on column t_import_bl_delivery.ibd_dsp_inquiry_number4 is '国内配送業者送り状番号4';
comment on column t_import_bl_delivery.ibd_dsp_inquiry_number4_remarks is '国内配送業者送り状番号4備考';
comment on column t_import_bl_delivery.ibd_dsp_inquiry_number5 is '国内配送業者送り状番号5';
comment on column t_import_bl_delivery.ibd_dsp_inquiry_number5_remarks is '国内配送業者送り状番号5備考';
comment on column t_import_bl_delivery.ibd_payment_class is '支払区分:0: 対象外（代理店払）, 1: 荷受人, 2: 輸入者';
comment on column t_import_bl_delivery.ibd_collect_class is '代引有無:0: 元払, 1: 代引';
comment on column t_import_bl_delivery.ibd_collect_amount is '代引金額';
comment on column t_import_bl_delivery.ibd_collect_cancel_reason is '代引取消理由';
comment on column t_import_bl_delivery.ibd_delivery_store_code is '着店コード:佐川・ヤマト等の店コード';
comment on column t_import_bl_delivery.ibd_requester_name is '依頼人名:ヤマト用';
comment on column t_import_bl_delivery.ibd_requester_post_number is '依頼人郵便番号:ヤマト用';
comment on column t_import_bl_delivery.ibd_requester_address is '依頼人住所:ヤマト用';
comment on column t_import_bl_delivery.ibd_requester_tel_number is '依頼人電話番号:ヤマト用';
comment on column t_import_bl_delivery.ibd_receipt_return_required is '受領書返却要否:0: 不要, 1: 要';
comment on column t_import_bl_delivery.ibd_delivery_arrangement_status_code is '配送手配ステータスコード';
comment on column t_import_bl_delivery.ibd_delivery_arrangement_status is '配送手配ステータス';
comment on column t_import_bl_delivery.ibd_delivery_datetime is '配送日時';
comment on column t_import_bl_delivery.ibd_id is 'ID';
comment on column t_import_bl_delivery.created_datetime is '作成日時';
comment on column t_import_bl_delivery.created_by is '作成者';
comment on column t_import_bl_delivery.created_program_id is '作成プログラムID';
comment on column t_import_bl_delivery.updated_datetime is '更新日時';
comment on column t_import_bl_delivery.updated_by is '更新者';
comment on column t_import_bl_delivery.updated_program_id is '更新プログラムID';

comment on table t_import_bl_customs is '輸入申告B/Lデータ-通関';
comment on column t_import_bl_customs.ibc_bl_id is 'B/L ID';
comment on column t_import_bl_customs.ibc_bl_number is '申告B/L番号';
comment on column t_import_bl_customs.ibc_shpr_name_en is '荷送人名（英語）';
comment on column t_import_bl_customs.ibc_shpr_address_en is '荷送人住所（英語）';
comment on column t_import_bl_customs.ibc_shpr_tel_number is '荷送人電話番号';
comment on column t_import_bl_customs.ibc_importer_name_en is '輸入者名（英語）';
comment on column t_import_bl_customs.ibc_importer_address_en is '輸入者住所（英語）';
comment on column t_import_bl_customs.ibc_importer_tel_number is '輸入者電話番号';
comment on column t_import_bl_customs.ibc_total_quantity is '総個数';
comment on column t_import_bl_customs.ibc_outer_package_code is '外装コード:包装種類マスタ.包装種類コード';
comment on column t_import_bl_customs.ibc_total_weight is '総重量:単位: kg';
comment on column t_import_bl_customs.ibc_length is '長さ:単位: cm';
comment on column t_import_bl_customs.ibc_width is '幅:単位: cm';
comment on column t_import_bl_customs.ibc_height is '高さ:単位: cm';
comment on column t_import_bl_customs.ibc_volume is '容積:単位: m3';
comment on column t_import_bl_customs.ibc_volume_weight is '容積重量:単位: kg';
comment on column t_import_bl_customs.ibc_price_quotation is '建値:インボイス価格条件マスタ.インボイス価格条件コード';
comment on column t_import_bl_customs.ibc_total_amount is '総金額';
comment on column t_import_bl_customs.ibc_currency_code is '申告通貨コード';
comment on column t_import_bl_customs.ibc_realtime_account_class is 'リアルタイム口座区分:0: 使用しない, 1: 輸入者, 2: 立替';
comment on column t_import_bl_customs.ibc_importer_realtime_account_number is '輸入者リアルタイム口座番号:{銀行コード}{銀行支店コード}{口座番号}';
comment on column t_import_bl_customs.ibc_representative_goods_name is '代表品名';
comment on column t_import_bl_customs.ibc_ic_class is '通関申告区分:IC, MIC';
comment on column t_import_bl_customs.ibc_cargo_handling_content_code is '荷捌内容コード';
comment on column t_import_bl_customs.ibc_cargo_handling_content is '荷捌内容';
comment on column t_import_bl_customs.ibc_hold_code is 'HOLDコード';
comment on column t_import_bl_customs.ibc_hold is 'HOLD';
comment on column t_import_bl_customs.ibc_attachment_request_form is '別添依頼書有無:0: 無, 1: アップロード参照';
comment on column t_import_bl_customs.ibc_invoice_quantity is 'インボイス枚数';
comment on column t_import_bl_customs.ibc_declaration_condition is '申告条件有無:0: 無, 1: 有';
comment on column t_import_bl_customs.ibc_declaration_condition_content is '申告条件内容:1: 評価, 2: BP, 3: 特恵, 4: 再輸入, 5: カルネ, 6: 機用品, 7: 船用品, 99: その他';
comment on column t_import_bl_customs.ibc_declaration_condition_detail is '申告条件詳細';
comment on column t_import_bl_customs.ibc_purchase_price is '仕入書価格:0: 無償, 1: 有償, 2: 混在';
comment on column t_import_bl_customs.ibc_insurance_code is '保険コード';
comment on column t_import_bl_customs.ibc_insurance is '保険';
comment on column t_import_bl_customs.ibc_insurance_detail is '保険個別・包括詳細';
comment on column t_import_bl_customs.ibc_other_laws is '他法令有無:0: 無, 1: 有';
comment on column t_import_bl_customs.ibc_other_laws_content is '他法令内容:1: 食品, 2: 植物, 3: 動物, 4: サイテス, 5: 医薬品, 6: 化学品, 99: その他';
comment on column t_import_bl_customs.ibc_other_laws_content_other is '他法令(その他)';
comment on column t_import_bl_customs.ibc_producing_area_code is '産地コード';
comment on column t_import_bl_customs.ibc_producing_area is '産地';
comment on column t_import_bl_customs.ibc_producing_area_other is '産地(その他)';
comment on column t_import_bl_customs.ibc_reserve_necessity is '控え要否:0: 否, 1: 要';
comment on column t_import_bl_customs.ibc_permit_necessity is '許可書要否:0: 否, 1: 要';
comment on column t_import_bl_customs.ibc_product_description is '商品説明';
comment on column t_import_bl_customs.ibc_other_remarks_or_necessary_work is 'その他備考、必要作業等';
comment on column t_import_bl_customs.ibc_designation_hs_code is '指定HSコード';
comment on column t_import_bl_customs.ibc_tax_correspondence_code is '税金対応コード';
comment on column t_import_bl_customs.ibc_tax_correspondence is '税金対応';
comment on column t_import_bl_customs.ibc_tax_correspondence_detail is '税金対応詳細';
comment on column t_import_bl_customs.ibc_mark is 'MARK';
comment on column t_import_bl_customs.ibc_final_or_forecast is 'FINAL/FORECAST:1: FINAL, 2: FORECAST';
comment on column t_import_bl_customs.ibc_customs_status_code is '通関ステータスコード';
comment on column t_import_bl_customs.ibc_customs_status is '通関ステータス';
comment on column t_import_bl_customs.ibc_customs_pic_code is '通関事務担当';
comment on column t_import_bl_customs.ibc_customs_specialist_code is '通関士';
comment on column t_import_bl_customs.ibc_freight_class_code is '運賃区分コード';
comment on column t_import_bl_customs.ibc_freight is '運賃';
comment on column t_import_bl_customs.ibc_freight_currency_code is '運賃通貨コード';
comment on column t_import_bl_customs.ibc_naccs_code is '輸入者符号:NACCS輸出入者コード';
comment on column t_import_bl_customs.ibc_is_importer_info_duplicated is '輸入者符号データ重複フラグ:0: (NACCS輸出入者符号データに)該当1件以下 または画面・取込から輸入者符号をセットした, 1: 該当2件以上';
comment on column t_import_bl_customs.ibc_declaration_expected_date is '申告予定日';
comment on column t_import_bl_customs.ibc_declaration_number is '申告番号';
comment on column t_import_bl_customs.ibc_is_preliminary_declaration is '予備申告フラグ:0: 非予備申告, 1: 予備申告';
comment on column t_import_bl_customs.ibc_declaration_class is '審査検査区分識別';
comment on column t_import_bl_customs.ibc_is_inspection_confirmed is '検査確定フラグ:0: 検査なしあるいは未確定, 1: 確定';
comment on column t_import_bl_customs.ibc_import_customs_duty is '輸入関税';
comment on column t_import_bl_customs.ibc_import_consumption_tax is '輸入消費税';
comment on column t_import_bl_customs.ibc_region_consumption_tax is '地方消費税';
comment on column t_import_bl_customs.ibc_account_identification is '口座識別';
comment on column t_import_bl_customs.ibc_extension_of_payment_due_date is '納期限延長';
comment on column t_import_bl_customs.ibc_payment_method_identification is '納付方法識別';
comment on column t_import_bl_customs.ibc_transport_location_identification is '運送場所識別:７次NACCS追加項目';
comment on column t_import_bl_customs.ibc_transport_location_post_number is '運送場所郵便番号:７次NACCS追加項目';
comment on column t_import_bl_customs.ibc_transport_location_address_1 is '運送場所住所１（都道府県）:７次NACCS追加項目';
comment on column t_import_bl_customs.ibc_transport_location_address_2 is '運送場所住所２（市区町村）:７次NACCS追加項目';
comment on column t_import_bl_customs.ibc_transport_location_address_3 is '運送場所住所３（町域・番地）:７次NACCS追加項目';
comment on column t_import_bl_customs.ibc_transport_location_address_4 is '運送場所住所４（建物名ほか）:７次NACCS追加項目';
comment on column t_import_bl_customs.ibc_name_identification is '名称等識別:７次NACCS追加項目';
comment on column t_import_bl_customs.ibc_transport_location_name is '運送場所名:７次NACCS追加項目';
comment on column t_import_bl_customs.ibc_transport_location_tel_number is '運送場所電話番号:７次NACCS追加項目';
comment on column t_import_bl_customs.ibc_ec_goods_identification is '通販貨物等識別:７次NACCS追加項目';
comment on column t_import_bl_customs.ibc_platform_code is 'プラットフォーム等コード:７次NACCS追加項目';
comment on column t_import_bl_customs.ibc_platform_name is 'プラットフォーム名等:７次NACCS追加項目';
comment on column t_import_bl_customs.ibc_pre_declaration_hold_reason_code is '申告前保留理由コード';
comment on column t_import_bl_customs.ibc_pre_declaration_hold_reason is '申告前保留理由';
comment on column t_import_bl_customs.ibc_is_post_declaration_hold is '申告後保留フラグ:0: 非保留, 1: 保留';
comment on column t_import_bl_customs.ibc_post_declaration_hold_reason is '申告後保留理由';
comment on column t_import_bl_customs.ibc_is_post_declaration_ip_hold is '申告後知財保留フラグ:0: 非保留, 1: 保留';
comment on column t_import_bl_customs.ibc_post_declaration_ip_hold_reason is '申告後知財保留理由';
comment on column t_import_bl_customs.ibc_permit_notice_file_path is '輸入許可通知書ファイルパス:相対パス';
comment on column t_import_bl_customs.ibc_inspection_designation_file_path is '検査指定票ファイルパス:相対パス';
comment on column t_import_bl_customs.ibc_bia_created_datetime is 'BIA作成日時:保税倉庫システムより連携想定';
comment on column t_import_bl_customs.ibc_bia_created_by is 'BIA作成者コード';
comment on column t_import_bl_customs.ibc_bia_created_pic_name is 'BIA作成者名:保税倉庫システムより連携想定';
comment on column t_import_bl_customs.ibc_cts_created_datetime is 'CTS作成日時:保税倉庫システムより連携想定';
comment on column t_import_bl_customs.ibc_cts_created_by is 'CTS作成者コード';
comment on column t_import_bl_customs.ibc_cts_created_pic_name is 'CTS作成者名:保税倉庫システムより連携想定';
comment on column t_import_bl_customs.ibc_nvc01_created_datetime is 'NVC01作成日時';
comment on column t_import_bl_customs.ibc_nvc01_created_by is 'NVC01作成者コード';
comment on column t_import_bl_customs.ibc_nvc01_created_pic_name is 'NVC01作成者名';
comment on column t_import_bl_customs.ibc_ida_created_datetime is 'IDA作成日時';
comment on column t_import_bl_customs.ibc_ida_created_by is 'IDA作成者コード';
comment on column t_import_bl_customs.ibc_ida_created_pic_name is 'IDA作成者名';
comment on column t_import_bl_customs.ibc_idc_created_datetime is 'IDC作成日時';
comment on column t_import_bl_customs.ibc_idc_created_by is 'IDC作成者コード';
comment on column t_import_bl_customs.ibc_idc_created_pic_name is 'IDC作成者名';
comment on column t_import_bl_customs.ibc_mic_created_datetime is 'MIC作成日時';
comment on column t_import_bl_customs.ibc_mic_created_by is 'MIC作成者コード';
comment on column t_import_bl_customs.ibc_mic_created_pic_name is 'MIC作成者名';
comment on column t_import_bl_customs.ibc_id is 'ID';
comment on column t_import_bl_customs.created_datetime is '作成日時';
comment on column t_import_bl_customs.created_by is '作成者';
comment on column t_import_bl_customs.created_program_id is '作成プログラムID';
comment on column t_import_bl_customs.updated_datetime is '更新日時';
comment on column t_import_bl_customs.updated_by is '更新者';
comment on column t_import_bl_customs.updated_program_id is '更新プログラムID';

comment on table t_import_bl_base is '輸入申告B/Lデータ-基本';
comment on column t_import_bl_base.ibb_bl_number is '申告B/L番号';
comment on column t_import_bl_base.ibb_mbl_id is 'M.B/L ID';
comment on column t_import_bl_base.ibb_mbl_number is 'M.B/L番号';
comment on column t_import_bl_base.ibb_case_number is '案件番号:ダイレクト: 採番テーブルより採番, 非ダイレクト: M.B/Lデータの案件番号';
comment on column t_import_bl_base.ibb_case_branch_number is '案件番号-枝番:[案件区分: CFSのみ発番]ゼロパディング3桁';
comment on column t_import_bl_base.ibb_agency_code is '代理店コード';
comment on column t_import_bl_base.ibb_customs_broker_code is '通関業者コード';
comment on column t_import_bl_base.ibb_bonded_warehouse_code is '蔵置場コード:保税地域コード';
comment on column t_import_bl_base.ibb_departure_date is '出港日';
comment on column t_import_bl_base.ibb_arrival_date is '入港日';
comment on column t_import_bl_base.ibb_expected_arrival_date is '入港予定日';
comment on column t_import_bl_base.ibb_departure_port_code is '出発港コード';
comment on column t_import_bl_base.ibb_arrival_port_code is '到着港コード';
comment on column t_import_bl_base.ibb_main_vessel_code is '本船コード';
comment on column t_import_bl_base.ibb_vessel_name is '本船名';
comment on column t_import_bl_base.ibb_voyage_number is '航海番号';
comment on column t_import_bl_base.ibb_call_sign is 'CALL SIGN';
comment on column t_import_bl_base.ibb_carry_in_confirmation_number is '搬入確認番号';
comment on column t_import_bl_base.ibb_transport_type is '輸送形態:LCL, FCL';
comment on column t_import_bl_base.ibb_case_class is '案件区分:SP, GE, CFS';
comment on column t_import_bl_base.ibb_transaction_type is '取引形態:B2B, B2C';
comment on column t_import_bl_base.ibb_sequential_number is '項番:M.B/L単位の連番';
comment on column t_import_bl_base.ibb_cs_remarks is 'CS備考';
comment on column t_import_bl_base.ibb_customs_remarks is '通関備考';
comment on column t_import_bl_base.ibb_customs_suspend_reason is '通関が留まる理由';
comment on column t_import_bl_base.ibb_billing_management_remarks is '請求管理用備考';
comment on column t_import_bl_base.ibb_outer_abnormal_state_code is '外装異常状態コード';
comment on column t_import_bl_base.ibb_outer_abnormal_state is '外装異常状態';
comment on column t_import_bl_base.ibb_outer_abnormal_quantity is '外装異常数量';
comment on column t_import_bl_base.ibb_abnormal_correction_content_code is '外装異常修正内容コード';
comment on column t_import_bl_base.ibb_abnormal_correction_content is '外装異常修正内容';
comment on column t_import_bl_base.ibb_outer_abnormal_report_completed is '外装異常現地報告済フラグ:0: 未, 1: 済';
comment on column t_import_bl_base.ibb_outer_abnormal_remarks is '外装異常備考';
comment on column t_import_bl_base.ibb_an_issue_date is 'A/N発行日';
comment on column t_import_bl_base.ibb_an_payment_confirmation_date is 'A/N入金確認日';
comment on column t_import_bl_base.ibb_shipping_scheduled_datetime is '出庫予定日時';
comment on column t_import_bl_base.ibb_cfs_remarks is 'CFS備考';
comment on column t_import_bl_base.ibb_sales_pic_code is '営業担当者';
comment on column t_import_bl_base.ibb_pic_code is '担当者';
comment on column t_import_bl_base.ibb_sub_pic_code1 is 'サブ担当者１';
comment on column t_import_bl_base.ibb_sub_pic_code2 is 'サブ担当者２';
comment on column t_import_bl_base.ibb_sub_pic_code3 is 'サブ担当者３';
comment on column t_import_bl_base.ibb_sub_pic_code4 is 'サブ担当者４';
comment on column t_import_bl_base.ibb_sub_pic_code5 is 'サブ担当者５';
comment on column t_import_bl_base.ibb_cargo_kind_code is '貨物種別コード';
comment on column t_import_bl_base.ibb_cargo_kind is '貨物種別';
comment on column t_import_bl_base.ibb_declaration_wish_date is '申告希望日';
comment on column t_import_bl_base.ibb_permit_wish_date is '許可希望日';
comment on column t_import_bl_base.ibb_tokai_work_request is '東海作業依頼有無:0: 無, 1: 有';
comment on column t_import_bl_base.ibb_container_pickup_yard is 'コンテナ引取先ヤード';
comment on column t_import_bl_base.ibb_drayage_carrier_code is 'ドレージ業者コード';
comment on column t_import_bl_base.ibb_drayage_carrier is 'ドレージ業者';
comment on column t_import_bl_base.ibb_rss_order is 'RSS/搬出オーダー:0: 未, 1: 済, 2: 不要';
comment on column t_import_bl_base.ibb_olc_completed is 'OLC済フラグ:0: 未, 1: 済, 2: 不要';
comment on column t_import_bl_base.ibb_cy_cfs_carry_in_date is 'CY/CFS搬入日';
comment on column t_import_bl_base.ibb_cy_cfs_caryy_out_date is 'CY/CFS搬出日';
comment on column t_import_bl_base.ibb_devanning_datetime is 'デバン日時';
comment on column t_import_bl_base.ibb_devan_post_number is 'デバン先郵便番号';
comment on column t_import_bl_base.ibb_devan_address_1 is 'デバン先住所１';
comment on column t_import_bl_base.ibb_devan_address_2 is 'デバン先住所２';
comment on column t_import_bl_base.ibb_an_internal_code is 'A/N（自社）コード';
comment on column t_import_bl_base.ibb_an_internal is 'A/N（自社）';
comment on column t_import_bl_base.ibb_an_shipping_company_code is 'A/N（船社）コード';
comment on column t_import_bl_base.ibb_an_shipping_company is 'A/N（船社）';
comment on column t_import_bl_base.ibb_free_time is 'F/T';
comment on column t_import_bl_base.ibb_case_completed is 'END済フラグ:0: 未END, 1: END';
comment on column t_import_bl_base.ibb_jp_foreign_payment_status is '日本/国外 請求下払有無:1: 日本請求有, 2: 日本下払有, 3: 国外請求有, 4: 国外下払有';
comment on column t_import_bl_base.ibb_billing_request_code is '請求書作成依頼コード';
comment on column t_import_bl_base.ibb_billing_request is '請求書作成依頼';
comment on column t_import_bl_base.ibb_accounting_response_code is '経理応答コード';
comment on column t_import_bl_base.ibb_accounting_response is '経理応答';
comment on column t_import_bl_base.ibb_overseas_work_and_freight_return is '海外作業・運賃返却有無:0: 無, 1: 有';
comment on column t_import_bl_base.ibb_accounting_contact_remarks is '経理連絡備考';
comment on column t_import_bl_base.ibb_canceled is 'キャンセル済フラグ:0: 非キャンセル, 1: キャンセル済';
comment on column t_import_bl_base.ibb_cancellation_reason is 'キャンセル理由';
comment on column t_import_bl_base.ibb_cancel_datetime is 'キャンセル日時';
comment on column t_import_bl_base.ibb_canceled_by is 'キャンセル実行者';
comment on column t_import_bl_base.ibb_id is 'ID';
comment on column t_import_bl_base.created_datetime is '作成日時';
comment on column t_import_bl_base.created_by is '作成者';
comment on column t_import_bl_base.created_program_id is '作成プログラムID';
comment on column t_import_bl_base.updated_datetime is '更新日時';
comment on column t_import_bl_base.updated_by is '更新者';
comment on column t_import_bl_base.updated_program_id is '更新プログラムID';

comment on table t_import_awb_file is '輸入申告AWBデータ-ファイル';
comment on column t_import_awb_file.iaf_awb_id is 'AWB ID';
comment on column t_import_awb_file.iaf_awb_number is '申告AWB番号';
comment on column t_import_awb_file.iaf_file_class is 'ファイル種別';
comment on column t_import_awb_file.iaf_row_number is '行番号:AWB ID, ファイル種別単位の連番';
comment on column t_import_awb_file.iaf_file_name is 'ファイル名:拡張子を除く';
comment on column t_import_awb_file.iaf_file_extension is 'ファイル拡張子';
comment on column t_import_awb_file.iaf_file_data is 'ファイルデータ';
comment on column t_import_awb_file.iaf_id is 'ID';
comment on column t_import_awb_file.created_datetime is '作成日時';
comment on column t_import_awb_file.created_by is '作成者';
comment on column t_import_awb_file.created_program_id is '作成プログラムID';
comment on column t_import_awb_file.updated_datetime is '更新日時';
comment on column t_import_awb_file.updated_by is '更新者';
comment on column t_import_awb_file.updated_program_id is '更新プログラムID';

comment on table t_import_awb_general is '輸入申告AWBデータ-一般';
comment on column t_import_awb_general.iag_awb_id is 'AWB ID';
comment on column t_import_awb_general.iag_awb_number is '申告AWB番号';
comment on column t_import_awb_general.iag_pic_code is '担当者';
comment on column t_import_awb_general.iag_sub_pic_code1 is 'サブ担当者1';
comment on column t_import_awb_general.iag_sub_pic_code2 is 'サブ担当者2';
comment on column t_import_awb_general.iag_sub_pic_code3 is 'サブ担当者3';
comment on column t_import_awb_general.iag_sub_pic_code4 is 'サブ担当者4';
comment on column t_import_awb_general.iag_sub_pic_code5 is 'サブ担当者5';
comment on column t_import_awb_general.iag_case_kind is '案件種別';
comment on column t_import_awb_general.iag_olt_completed is 'OLT済フラグ:0: 未, 1: 済';
comment on column t_import_awb_general.iag_bonded_delivery_date is '横持日';
comment on column t_import_awb_general.iag_bonded_transport_code is '横持便コード';
comment on column t_import_awb_general.iag_bonded_carrier_code is '横持業者コード';
comment on column t_import_awb_general.iag_bonded_transport_departure_time is '横持出発時刻';
comment on column t_import_awb_general.iag_bonded_transport_arrival_time is '横持到着時刻';
comment on column t_import_awb_general.iag_declaration_cut_time is '申告CUT時刻';
comment on column t_import_awb_general.iag_other_company_customs_info is '他社通関情報';
comment on column t_import_awb_general.iag_delivery_request_to is '配送等依頼先';
comment on column t_import_awb_general.iag_delivery_request_content is '配送等依頼内容:1: 有料緊急, 2:BB, 3:D/O対応, 4:配送, 5:外貨横持ち, 6:内貨横持ち, 99:その他・備考参照';
comment on column t_import_awb_general.iag_delivery_request_content_remarks is '配送等依頼内容備考';
comment on column t_import_awb_general.iag_other_company_management_number is '他社管理番号:JOB番号';
comment on column t_import_awb_general.iag_case_completed is 'END済フラグ:0: 未END, 1: END';
comment on column t_import_awb_general.iag_hold is 'HOLD';
comment on column t_import_awb_general.iag_attachment_request_form is '別添依頼書有無:0: 無, 1: アップロード参照';
comment on column t_import_awb_general.iag_declaration_condition is '申告条件有無:0: 無, 1: 有';
comment on column t_import_awb_general.iag_declaration_condition_content is '申告条件内容:1: 評価, 2: BP, 3: 特恵, 4: 再輸入, 5: カルネ, 6: 機用品, 7: 船用品, 99: その他';
comment on column t_import_awb_general.iag_declaration_condition_detail is '申告条件詳細';
comment on column t_import_awb_general.iag_purchase_price is '仕入書価格:0: 無償, 1: 有償, 2: 混在';
comment on column t_import_awb_general.iag_insurance is '保険';
comment on column t_import_awb_general.iag_insurance_detail is '保険個別・包括詳細';
comment on column t_import_awb_general.iag_other_laws is '他法令有無:0: 無, 1: 有';
comment on column t_import_awb_general.iag_other_laws_content is '他法令内容:1: 食品, 2: 植物, 3: 動物, 4: サイテス, 5: 医薬品, 6: 化学品, 99: その他';
comment on column t_import_awb_general.iag_other_laws_content_other is '他法令(その他)';
comment on column t_import_awb_general.iag_producing_area is '産地';
comment on column t_import_awb_general.iag_producing_area_other is '産地(その他)';
comment on column t_import_awb_general.iag_reserve_necessity is '控え要否:0: 否, 1: 要';
comment on column t_import_awb_general.iag_prepare_declaration is '予備申告';
comment on column t_import_awb_general.iag_permit_necessity is '許可書要否:0: 否, 1: 要';
comment on column t_import_awb_general.iag_declaration_note is '備考・品名・用途・材質';
comment on column t_import_awb_general.iag_designation_hs_code is '指定HSコード';
comment on column t_import_awb_general.iag_tax_correspondence is '税金対応';
comment on column t_import_awb_general.iag_tax_correspondence_detail is '税金対応詳細';
comment on column t_import_awb_general.iag_customs_status is '通関ステータス';
comment on column t_import_awb_general.iag_customs_pic_code is '通関事務担当';
comment on column t_import_awb_general.iag_customs_specialist_code is '通関士';
comment on column t_import_awb_general.iag_house_break is 'ハウスブレイク:0: 未, 1: 手配済, 2: 不要';
comment on column t_import_awb_general.iag_paid_emergency is '有料緊急:0: 未, 1: 手配済, 2: 不要';
comment on column t_import_awb_general.iag_matching is '突合';
comment on column t_import_awb_general.iag_document_pick_completed is '書類PICK済フラグ:0: 未, 1: 済';
comment on column t_import_awb_general.iag_delivery_arrangement is '配送手配';
comment on column t_import_awb_general.iag_delivery_arrangement_status is '配送手配ステータス';
comment on column t_import_awb_general.iag_delivery_datetime is '配送日時';
comment on column t_import_awb_general.iag_pod_completed is 'POD済フラグ:0: 未, 1: 済';
comment on column t_import_awb_general.iag_additional_work is '追加作業';
comment on column t_import_awb_general.iag_billing_request_amended_declaration is '請求書作成依頼(修正申告):0: 未, 1: 済';
comment on column t_import_awb_general.iag_billing_request is '請求書作成依頼';
comment on column t_import_awb_general.iag_accounting_response is '経理応答';
comment on column t_import_awb_general.iag_overseas_work_and_freight_return is '海外作業・運賃返却有無:0: 無, 1: 有';
comment on column t_import_awb_general.iag_accounting_contact_remarks is '経理連絡備考';
comment on column t_import_awb_general.iag_final_or_forecast is 'FINAL/FORECAST:1: FINAL, 2: FORECAST';
comment on column t_import_awb_general.iag_hold_completed is 'HOLD済フラグ:0: 非HOLD, 1: HOLD済';
comment on column t_import_awb_general.iag_canceled is 'キャンセル済フラグ:0: 非キャンセル, 1: キャンセル済';
comment on column t_import_awb_general.iag_cancellation_reason is 'キャンセル理由';
comment on column t_import_awb_general.iag_canceled_datetime is 'キャンセル日時';
comment on column t_import_awb_general.iag_canceled_by is 'キャンセル実行者';
comment on column t_import_awb_general.iag_arrangement_pic_code is '手配担当';
comment on column t_import_awb_general.iag_id is 'ID';
comment on column t_import_awb_general.created_datetime is '作成日時';
comment on column t_import_awb_general.created_by is '作成者';
comment on column t_import_awb_general.created_program_id is '作成プログラムID';
comment on column t_import_awb_general.updated_datetime is '更新日時';
comment on column t_import_awb_general.updated_by is '更新者';
comment on column t_import_awb_general.updated_program_id is '更新プログラムID';

comment on table t_import_awb_tracking is '輸入申告AWBデータ-追跡';
comment on column t_import_awb_tracking.iat_awb_id is 'AWB ID';
comment on column t_import_awb_tracking.iat_awb_number is '申告AWB番号';
comment on column t_import_awb_tracking.iat_tracking_status_code is '追跡ステータス:追跡状態マスタ.追跡ステータスコード';
comment on column t_import_awb_tracking.iat_customs_warehouse_carry_in_datetime is '保税蔵置場搬入日時:保税倉庫システムより連携想定';
comment on column t_import_awb_tracking.iat_customs_warehouse_carry_in_by is '保税蔵置場搬入者コード';
comment on column t_import_awb_tracking.iat_customs_warehouse_carry_in_pic_name is '保税蔵置場搬入者名:保税倉庫システムより連携想定';
comment on column t_import_awb_tracking.iat_declaration_datetime is '通関申告日時';
comment on column t_import_awb_tracking.iat_declaration_by is '通関申告者コード';
comment on column t_import_awb_tracking.iat_permit_datetime is '通関許可日時';
comment on column t_import_awb_tracking.iat_permit_by is '通関許可者コード';
comment on column t_import_awb_tracking.iat_customs_warehouse_carry_out_datetime is '保税蔵置場搬出日時:保税倉庫システムより連携想定';
comment on column t_import_awb_tracking.iat_customs_warehouse_carry_out_by is '保税蔵置場搬出者コード';
comment on column t_import_awb_tracking.iat_customs_warehouse_carry_out_pic_name is '保税蔵置場搬出者名:保税倉庫システムより連携想定';
comment on column t_import_awb_tracking.iat_delivery_provider_request_datetime is '国内配送業者依頼日時';
comment on column t_import_awb_tracking.iat_delivery_provider_request_by is '国内配送業者依頼者コード';
comment on column t_import_awb_tracking.iat_shipment_datetime is '出荷日時:保税倉庫システムより連携想定';
comment on column t_import_awb_tracking.iat_shipment_by is '出荷者コード';
comment on column t_import_awb_tracking.iat_shipment_pic_name is '出荷者名:保税倉庫システムより連携想定';
comment on column t_import_awb_tracking.iat_retention_days is '蔵置日数:出荷日時 - 保税蔵置場搬入日時の日数';
comment on column t_import_awb_tracking.iat_is_return_required is '返送フラグ:0: 不要, 1: 要';
comment on column t_import_awb_tracking.iat_return_datetime is '返送日時';
comment on column t_import_awb_tracking.iat_is_forward_required is '転送フラグ:0: 不要, 1: 要';
comment on column t_import_awb_tracking.iat_forward_datetime is '転送日時';
comment on column t_import_awb_tracking.iat_inspection_transfer_status is '検査持出しステータス:保税倉庫システムより連携想定';
comment on column t_import_awb_tracking.iat_customs_custody_status is '税関預かりステータス:保税倉庫システムより連携想定';
comment on column t_import_awb_tracking.iat_id is 'ID';
comment on column t_import_awb_tracking.created_datetime is '作成日時';
comment on column t_import_awb_tracking.created_by is '作成者';
comment on column t_import_awb_tracking.created_program_id is '作成プログラムID';
comment on column t_import_awb_tracking.updated_datetime is '更新日時';
comment on column t_import_awb_tracking.updated_by is '更新者';
comment on column t_import_awb_tracking.updated_program_id is '更新プログラムID';

comment on table t_import_awb_invoice is '輸入申告AWBデータ-インボイス';
comment on column t_import_awb_invoice.iai_awb_id is 'AWB ID';
comment on column t_import_awb_invoice.iai_awb_number is '申告AWB番号';
comment on column t_import_awb_invoice.iai_row_number is '行番号';
comment on column t_import_awb_invoice.iai_goods_name is '品名';
comment on column t_import_awb_invoice.iai_material is '材質';
comment on column t_import_awb_invoice.iai_price is '単価';
comment on column t_import_awb_invoice.iai_quantity is '数量';
comment on column t_import_awb_invoice.iai_unit is '単位:包装種類マスタ.包装種類コード';
comment on column t_import_awb_invoice.iai_amount is '金額';
comment on column t_import_awb_invoice.iai_currency_code is '通貨コード';
comment on column t_import_awb_invoice.iai_origin_code is '原産地コード';
comment on column t_import_awb_invoice.iai_item_code is '品目コード:実行関税率表 統計番号および統計細分, もしくはNACCS用品目コード';
comment on column t_import_awb_invoice.iai_code_for_naccs is 'NACCS用コード:実行関税率表 NACCS用コード';
comment on column t_import_awb_invoice.iai_representative_goods_class is '代表品目区分:0: 非代表, 1: 代表';
comment on column t_import_awb_invoice.iai_remarks is '備考';
comment on column t_import_awb_invoice.iai_id is 'ID';
comment on column t_import_awb_invoice.created_datetime is '作成日時';
comment on column t_import_awb_invoice.created_by is '作成者';
comment on column t_import_awb_invoice.created_program_id is '作成プログラムID';
comment on column t_import_awb_invoice.updated_datetime is '更新日時';
comment on column t_import_awb_invoice.updated_by is '更新者';
comment on column t_import_awb_invoice.updated_program_id is '更新プログラムID';

comment on table t_import_awb_delivery is '輸入申告AWBデータ-配送';
comment on column t_import_awb_delivery.iad_awb_id is 'AWB ID';
comment on column t_import_awb_delivery.iad_awb_number is '申告AWB番号';
comment on column t_import_awb_delivery.iad_importer_name_ja is '輸入者名（日本語）';
comment on column t_import_awb_delivery.iad_importer_pic is '輸入者担当者';
comment on column t_import_awb_delivery.iad_importer_address_ja is '輸入者住所（日本語）';
comment on column t_import_awb_delivery.iad_importer_tel_number is '輸入者電話番号';
comment on column t_import_awb_delivery.iad_cnee_name is '配送先名';
comment on column t_import_awb_delivery.iad_cnee_pic is '配送先担当者';
comment on column t_import_awb_delivery.iad_cnee_post_number is '配送先郵便番号';
comment on column t_import_awb_delivery.iad_cnee_address is '配送先住所';
comment on column t_import_awb_delivery.iad_cnee_address_building_name is '配送先住所-建物名ほか';
comment on column t_import_awb_delivery.iad_cnee_tel_number is '配送先電話番号';
comment on column t_import_awb_delivery.iad_cnee_caution is '配送注意事項';
comment on column t_import_awb_delivery.iad_cnee_remarks is '配送備考';
comment on column t_import_awb_delivery.iad_delivery_request_datetime is '配送希望日時';
comment on column t_import_awb_delivery.iad_cnee_name_modify is '配送先名（変更）';
comment on column t_import_awb_delivery.iad_cnee_post_number_modify is '配送先郵便番号（変更）';
comment on column t_import_awb_delivery.iad_cnee_address_modify is '配送先住所（変更）';
comment on column t_import_awb_delivery.iad_cnee_address_building_name_modify is '配送先住所-建物名ほか（変更）';
comment on column t_import_awb_delivery.iad_cnee_tel_number_modify is '配送先電話番号（変更）';
comment on column t_import_awb_delivery.iad_delivery_class is '配送区分';
comment on column t_import_awb_delivery.iad_delivery_class_name is '配送区分名';
comment on column t_import_awb_delivery.iad_domestic_horizontal_warehouse_code is '国内横持倉庫コード';
comment on column t_import_awb_delivery.iad_domestic_horizontal_warehouse_name is '国内横持倉庫名';
comment on column t_import_awb_delivery.iad_dsp_code is '国内配送業者コード';
comment on column t_import_awb_delivery.iad_dsp_inquiry_number1 is '国内配送業者送り状番号1';
comment on column t_import_awb_delivery.iad_dsp_inquiry_number2 is '国内配送業者送り状番号2';
comment on column t_import_awb_delivery.iad_dsp_inquiry_number2_remarks is '国内配送業者送り状番号2備考';
comment on column t_import_awb_delivery.iad_dsp_inquiry_number3 is '国内配送業者送り状番号3';
comment on column t_import_awb_delivery.iad_dsp_inquiry_number3_remarks is '国内配送業者送り状番号3備考';
comment on column t_import_awb_delivery.iad_dsp_inquiry_number4 is '国内配送業者送り状番号4';
comment on column t_import_awb_delivery.iad_dsp_inquiry_number4_remarks is '国内配送業者送り状番号4備考';
comment on column t_import_awb_delivery.iad_dsp_inquiry_number5 is '国内配送業者送り状番号5';
comment on column t_import_awb_delivery.iad_dsp_inquiry_number5_remarks is '国内配送業者送り状番号5備考';
comment on column t_import_awb_delivery.iad_payment_class is '支払区分:0: 対象外（代理店払）, 1: 荷受人, 2: 輸入者';
comment on column t_import_awb_delivery.iad_collect_class is '代引有無:0: 元払, 1: 代引';
comment on column t_import_awb_delivery.iad_collect_amount is '代引金額';
comment on column t_import_awb_delivery.iad_collect_cancel_reason is '代引取消理由';
comment on column t_import_awb_delivery.iad_delivery_store_code is '着店コード:佐川・ヤマト等の店コード';
comment on column t_import_awb_delivery.iad_requester_name is '依頼人名:ヤマト用';
comment on column t_import_awb_delivery.iad_requester_post_number is '依頼人郵便番号:ヤマト用';
comment on column t_import_awb_delivery.iad_requester_address is '依頼人住所:ヤマト用';
comment on column t_import_awb_delivery.iad_requester_tel_number is '依頼人電話番号:ヤマト用';
comment on column t_import_awb_delivery.iad_package_photo_required is '外装写真撮影要否:0: 不要, 1: 要';
comment on column t_import_awb_delivery.iad_receipt_return_required is '受領書返却要否:0: 不要, 1: 要';
comment on column t_import_awb_delivery.iad_id is 'ID';
comment on column t_import_awb_delivery.created_datetime is '作成日時';
comment on column t_import_awb_delivery.created_by is '作成者';
comment on column t_import_awb_delivery.created_program_id is '作成プログラムID';
comment on column t_import_awb_delivery.updated_datetime is '更新日時';
comment on column t_import_awb_delivery.updated_by is '更新者';
comment on column t_import_awb_delivery.updated_program_id is '更新プログラムID';

comment on table t_import_awb_customs is '輸入申告AWBデータ-通関';
comment on column t_import_awb_customs.iac_awb_id is 'AWB ID';
comment on column t_import_awb_customs.iac_awb_number is '申告AWB番号';
comment on column t_import_awb_customs.iac_shpr_name_en is '荷送人名（英語）';
comment on column t_import_awb_customs.iac_shpr_address_en is '荷送人住所（英語）';
comment on column t_import_awb_customs.iac_shpr_tel_number is '荷送人電話番号';
comment on column t_import_awb_customs.iac_importer_name_en is '輸入者名（英語）';
comment on column t_import_awb_customs.iac_importer_address_en is '輸入者住所（英語）';
comment on column t_import_awb_customs.iac_importer_tel_number is '輸入者電話番号';
comment on column t_import_awb_customs.iac_total_quantity is '総個数';
comment on column t_import_awb_customs.iac_outer_package_code is '外装コード:包装種類マスタ.包装種類コード';
comment on column t_import_awb_customs.iac_total_weight is '総重量:単位: kg';
comment on column t_import_awb_customs.iac_length is '長さ:単位: cm';
comment on column t_import_awb_customs.iac_width is '幅:単位: cm';
comment on column t_import_awb_customs.iac_height is '高さ:単位: cm';
comment on column t_import_awb_customs.iac_volume is '容積:単位: m3';
comment on column t_import_awb_customs.iac_volume_weight is '容積重量:単位: kg';
comment on column t_import_awb_customs.iac_price_quotation is '建値:インボイス価格条件マスタ.インボイス価格条件コード';
comment on column t_import_awb_customs.iac_total_amount is '総金額';
comment on column t_import_awb_customs.iac_currency_code is '申告通貨コード';
comment on column t_import_awb_customs.iac_realtime_account_class is 'リアルタイム口座区分:0: 使用しない, 1: 輸入者, 2: 立替';
comment on column t_import_awb_customs.iac_importer_realtime_account_number is '輸入者リアルタイム口座番号:{銀行コード}{銀行支店コード}{口座番号}';
comment on column t_import_awb_customs.iac_representative_goods_name is '代表品名';
comment on column t_import_awb_customs.iac_ic_class is '通関申告区分:IC, MIC';
comment on column t_import_awb_customs.iac_freight_class_code is '運賃区分コード';
comment on column t_import_awb_customs.iac_freight is '運賃';
comment on column t_import_awb_customs.iac_freight_currency_code is '運賃通貨コード';
comment on column t_import_awb_customs.iac_naccs_code is '輸入者符号:NACCS輸出入者コード';
comment on column t_import_awb_customs.iac_is_importer_info_duplicated is '輸入者符号データ重複フラグ:0: (NACCS輸出入者符号データに)該当1件以下 または画面・取込から輸入者符号をセットした, 1: 該当2件以上';
comment on column t_import_awb_customs.iac_declaration_expected_date is '申告予定日';
comment on column t_import_awb_customs.iac_declaration_number is '申告番号';
comment on column t_import_awb_customs.iac_is_preliminary_declaration is '予備申告フラグ:0: 非予備申告, 1: 予備申告';
comment on column t_import_awb_customs.iac_declaration_class is '審査検査区分識別';
comment on column t_import_awb_customs.iac_is_inspection_confirmed is '検査確定フラグ:0: 検査なしあるいは未確定, 1: 確定';
comment on column t_import_awb_customs.iac_import_customs_duty is '輸入関税';
comment on column t_import_awb_customs.iac_import_consumption_tax is '輸入消費税';
comment on column t_import_awb_customs.iac_region_consumption_tax is '地方消費税';
comment on column t_import_awb_customs.iac_account_identification is '口座識別';
comment on column t_import_awb_customs.iac_extension_of_payment_due_date is '納期限延長';
comment on column t_import_awb_customs.iac_payment_method_identification is '納付方法識別';
comment on column t_import_awb_customs.iac_transport_location_identification is '運送場所識別:７次NACCS追加項目';
comment on column t_import_awb_customs.iac_transport_location_post_number is '運送場所郵便番号:７次NACCS追加項目';
comment on column t_import_awb_customs.iac_transport_location_address_1 is '運送場所住所１（都道府県）:７次NACCS追加項目';
comment on column t_import_awb_customs.iac_transport_location_address_2 is '運送場所住所２（市区町村）:７次NACCS追加項目';
comment on column t_import_awb_customs.iac_transport_location_address_3 is '運送場所住所３（町域・番地）:７次NACCS追加項目';
comment on column t_import_awb_customs.iac_transport_location_address_4 is '運送場所住所４（建物名ほか）:７次NACCS追加項目';
comment on column t_import_awb_customs.iac_name_identification is '名称等識別:７次NACCS追加項目';
comment on column t_import_awb_customs.iac_transport_location_name is '運送場所名:７次NACCS追加項目';
comment on column t_import_awb_customs.iac_transport_location_tel_number is '運送場所電話番号:７次NACCS追加項目';
comment on column t_import_awb_customs.iac_ec_goods_identification is '通販貨物等識別:７次NACCS追加項目';
comment on column t_import_awb_customs.iac_platform_code is 'プラットフォーム等コード:７次NACCS追加項目';
comment on column t_import_awb_customs.iac_platform_name is 'プラットフォーム名等:７次NACCS追加項目';
comment on column t_import_awb_customs.iac_pre_declaration_hold_reason_code is '申告前保留理由コード';
comment on column t_import_awb_customs.iac_pre_declaration_hold_reason is '申告前保留理由';
comment on column t_import_awb_customs.iac_is_post_declaration_hold is '申告後保留フラグ:0: 非保留, 1: 保留';
comment on column t_import_awb_customs.iac_post_declaration_hold_reason is '申告後保留理由';
comment on column t_import_awb_customs.iac_is_post_declaration_ip_hold is '申告後知財保留フラグ:0: 非保留, 1: 保留';
comment on column t_import_awb_customs.iac_post_declaration_ip_hold_reason is '申告後知財保留理由';
comment on column t_import_awb_customs.iac_permit_notice_file_path is '輸入許可通知書ファイルパス:相対パス';
comment on column t_import_awb_customs.iac_inspection_designation_file_path is '検査指定票ファイルパス:相対パス';
comment on column t_import_awb_customs.iac_hpk_created_datetime is 'HPK作成日時:保税倉庫システムより連携想定';
comment on column t_import_awb_customs.iac_hpk_created_by is 'HPK作成者コード';
comment on column t_import_awb_customs.iac_hpk_created_pic_name is 'HPK作成者名:保税倉庫システムより連携想定';
comment on column t_import_awb_customs.iac_out_created_datetime is 'OUT作成日時:保税倉庫システムより連携想定';
comment on column t_import_awb_customs.iac_out_created_by is 'OUT作成者コード';
comment on column t_import_awb_customs.iac_out_created_pic_name is 'OUT作成者名:保税倉庫システムより連携想定';
comment on column t_import_awb_customs.iac_hch01_created_datetime is 'HCH01作成日時';
comment on column t_import_awb_customs.iac_hch01_created_by is 'HCH01作成者コード';
comment on column t_import_awb_customs.iac_hch01_created_pic_name is 'HCH01作成者名';
comment on column t_import_awb_customs.iac_hdm01_created_datetime is 'HDM01作成日時';
comment on column t_import_awb_customs.iac_hdm01_created_by is 'HDM01作成者コード';
comment on column t_import_awb_customs.iac_hdm01_created_pic_name is 'HDM01作成者名';
comment on column t_import_awb_customs.iac_ida_created_datetime is 'IDA作成日時';
comment on column t_import_awb_customs.iac_ida_created_by is 'IDA作成者コード';
comment on column t_import_awb_customs.iac_ida_created_pic_name is 'IDA作成者名';
comment on column t_import_awb_customs.iac_idc_created_datetime is 'IDC作成日時';
comment on column t_import_awb_customs.iac_idc_created_by is 'IDC作成者コード';
comment on column t_import_awb_customs.iac_idc_created_pic_name is 'IDC作成者名';
comment on column t_import_awb_customs.iac_mic_created_datetime is 'MIC作成日時';
comment on column t_import_awb_customs.iac_mic_created_by is 'MIC作成者コード';
comment on column t_import_awb_customs.iac_mic_created_pic_name is 'MIC作成者名';
comment on column t_import_awb_customs.iac_chn_created_datetime is 'CHN作成日時';
comment on column t_import_awb_customs.iac_chn_created_by is 'CHN作成者コード';
comment on column t_import_awb_customs.iac_chn_created_pic_name is 'CHN作成者名';
comment on column t_import_awb_customs.iac_rsv_created_datetime is 'RSV作成日時';
comment on column t_import_awb_customs.iac_rsv_created_by is 'RSV作成者コード';
comment on column t_import_awb_customs.iac_rsv_created_pic_name is 'RSV作成者名';
comment on column t_import_awb_customs.iac_id is 'ID';
comment on column t_import_awb_customs.created_datetime is '作成日時';
comment on column t_import_awb_customs.created_by is '作成者';
comment on column t_import_awb_customs.created_program_id is '作成プログラムID';
comment on column t_import_awb_customs.updated_datetime is '更新日時';
comment on column t_import_awb_customs.updated_by is '更新者';
comment on column t_import_awb_customs.updated_program_id is '更新プログラムID';

comment on table t_import_awb_base is '輸入申告AWBデータ-基本';
comment on column t_import_awb_base.iab_awb_number is '申告AWB番号';
comment on column t_import_awb_base.iab_mawb_id is 'MAWB ID';
comment on column t_import_awb_base.iab_mawb_number is 'MAWB番号';
comment on column t_import_awb_base.iab_case_number is '案件番号:ダイレクト: 採番テーブルより採番, 非ダイレクト: MAWBデータの案件番号';
comment on column t_import_awb_base.iab_agency_code is '代理店コード';
comment on column t_import_awb_base.iab_customs_broker_code is '通関業者コード';
comment on column t_import_awb_base.iab_bonded_warehouse_code is '蔵置場コード:保税地域コード';
comment on column t_import_awb_base.iab_departure_date is '出発日';
comment on column t_import_awb_base.iab_arrival_datetime is '到着日時';
comment on column t_import_awb_base.iab_expected_arrival_datetime is '到着予定日時';
comment on column t_import_awb_base.iab_departure_airport_code is '出発空港コード';
comment on column t_import_awb_base.iab_arrival_airport_code is '到着空港コード';
comment on column t_import_awb_base.iab_flight_number is 'フライト番号';
comment on column t_import_awb_base.iab_airport_bonded_warehouse_code is '空港上屋コード';
comment on column t_import_awb_base.iab_case_class is '案件区分:SP, GE';
comment on column t_import_awb_base.iab_transaction_type is '取引形態:B2B, B2C';
comment on column t_import_awb_base.iab_cargo_class is '貨物区分:1: 直載, 2: 混載';
comment on column t_import_awb_base.iab_sequential_number is '項番:MAWB単位の連番';
comment on column t_import_awb_base.iab_cs_remarks is 'CS備考';
comment on column t_import_awb_base.iab_customs_remarks is '通関備考';
comment on column t_import_awb_base.iab_customs_suspend_reason is '通関が留まる理由';
comment on column t_import_awb_base.iab_billing_management_remarks is '請求管理用備考';
comment on column t_import_awb_base.iab_outer_abnormal_state_code is '外装異常状態コード';
comment on column t_import_awb_base.iab_outer_abnormal_state is '外装異常状態';
comment on column t_import_awb_base.iab_outer_abnormal_quantity is '外装異常数量';
comment on column t_import_awb_base.iab_abnormal_correction_content_code is '外装異常修正内容コード';
comment on column t_import_awb_base.iab_abnormal_correction_content is '外装異常修正内容';
comment on column t_import_awb_base.iab_outer_abnormal_report_completed is '外装異常現地報告済フラグ:0: 未, 1: 済';
comment on column t_import_awb_base.iab_outer_abnormal_remarks is '外装異常備考';
comment on column t_import_awb_base.iab_id is 'ID';
comment on column t_import_awb_base.created_datetime is '作成日時';
comment on column t_import_awb_base.created_by is '作成者';
comment on column t_import_awb_base.created_program_id is '作成プログラムID';
comment on column t_import_awb_base.updated_datetime is '更新日時';
comment on column t_import_awb_base.updated_by is '更新者';
comment on column t_import_awb_base.updated_program_id is '更新プログラムID';

comment on table t_naccs_form_import_log is '連携ログ-NACCS帳票';
comment on column t_naccs_form_import_log.nfl_title is 'タイトル';
comment on column t_naccs_form_import_log.nfl_file_name is 'ファイル名:ファイル名 + 拡張子';
comment on column t_naccs_form_import_log.nfl_file_hash is 'ファイルハッシュ値';
comment on column t_naccs_form_import_log.nfl_hash_algorithm is 'ハッシュアルゴリズム';
comment on column t_naccs_form_import_log.nfl_file_path is 'ファイルパス:相対パス';
comment on column t_naccs_form_import_log.nfl_key1 is 'キー１:貿易種別, HOUSE IDを特定するための情報';
comment on column t_naccs_form_import_log.nfl_key2 is 'キー２:貿易種別, HOUSE IDを特定するための情報';
comment on column t_naccs_form_import_log.nfl_key3 is 'キー３:貿易種別, HOUSE IDを特定するための情報';
comment on column t_naccs_form_import_log.nfl_key4 is 'キー４:貿易種別, HOUSE IDを特定するための情報';
comment on column t_naccs_form_import_log.nfl_key5 is 'キー５:貿易種別, HOUSE IDを特定するための情報';
comment on column t_naccs_form_import_log.nfl_trade_type is '貿易種別:AE: 航空輸出, AI: 航空輸入, SE: 海上輸出, SI: 海上輸入';
comment on column t_naccs_form_import_log.nfl_house_id is 'HOUSE ID:AWB ID, B/L ID';
comment on column t_naccs_form_import_log.nfl_processing_result_code is '処理結果コード:0: 正常, 1～19: 条件付, 20～: 異常';
comment on column t_naccs_form_import_log.nfl_processing_result is '処理結果';
comment on column t_naccs_form_import_log.nfl_id is 'ID';
comment on column t_naccs_form_import_log.created_datetime is '作成日時';
comment on column t_naccs_form_import_log.created_by is '作成者';
comment on column t_naccs_form_import_log.created_program_id is '作成プログラムID';
comment on column t_naccs_form_import_log.updated_datetime is '更新日時';
comment on column t_naccs_form_import_log.updated_by is '更新者';
comment on column t_naccs_form_import_log.updated_program_id is '更新プログラムID';

comment on table t_work_order_file is '作業依頼・指示データ-ファイル';
comment on column t_work_order_file.wkf_wko_id is 'WKO ID';
comment on column t_work_order_file.wkf_file_class is 'ファイル種別';
comment on column t_work_order_file.wkf_row_number is '行番号:WKO ID, ファイル種別単位の連番';
comment on column t_work_order_file.wkf_file_name is 'ファイル名:拡張子を除く';
comment on column t_work_order_file.wkf_file_extension is 'ファイル拡張子';
comment on column t_work_order_file.wkf_file_data is 'ファイルデータ';
comment on column t_work_order_file.wkf_id is 'ID';
comment on column t_work_order_file.created_datetime is '作成日時';
comment on column t_work_order_file.created_by is '作成者';
comment on column t_work_order_file.created_program_id is '作成プログラムID';
comment on column t_work_order_file.updated_datetime is '更新日時';
comment on column t_work_order_file.updated_by is '更新者';
comment on column t_work_order_file.updated_program_id is '更新プログラムID';

comment on table t_work_order is '作業依頼・指示データ';
comment on column t_work_order.wko_master_number is 'MASTER番号:MAWB番号, M.B/L番号';
comment on column t_work_order.wko_master_id is 'MASTER ID:MAWB ID, M.B/L ID';
comment on column t_work_order.wko_house_number is 'HOUSE番号:AWB番号, B/L番号';
comment on column t_work_order.wko_house_id is 'HOUSE ID:AWB ID, B/L ID';
comment on column t_work_order.wko_case_number is '案件番号';
comment on column t_work_order.wko_request_date is '依頼日';
comment on column t_work_order.wko_request_class is '依頼分類:AE: 航空輸出, AI: 航空輸入, SE: 海上輸出, SI: 海上輸入';
comment on column t_work_order.wko_request_type is '依頼種別';
comment on column t_work_order.wko_request_type_name is '依頼種別名';
comment on column t_work_order.wko_details_code is '作業内容コード:依頼種別: 作業指示のみ';
comment on column t_work_order.wko_details is '作業内容';
comment on column t_work_order.wko_request_by is '依頼者';
comment on column t_work_order.wko_request_destination is '依頼先';
comment on column t_work_order.wko_description is '備考';
comment on column t_work_order.wko_status is 'ステータス:1: 依頼・指示中, 2: 指示受領, 3: 完了';
comment on column t_work_order.wko_receipt_datetime is '指示受領日時:依頼種別: 作業指示のみ';
comment on column t_work_order.wko_receipt_by is '指示受領者:依頼種別: 作業指示のみ';
comment on column t_work_order.wko_receipt_cancel_datetime is '指示受領取消日時:依頼種別: 作業指示のみ';
comment on column t_work_order.wko_receipt_cancel_by is '指示受領取消者:依頼種別: 作業指示のみ';
comment on column t_work_order.wko_complete_datetime is '完了日時';
comment on column t_work_order.wko_complete_by is '完了者';
comment on column t_work_order.wko_id is 'ID';
comment on column t_work_order.created_datetime is '作成日時';
comment on column t_work_order.created_by is '作成者';
comment on column t_work_order.created_program_id is '作成プログラムID';
comment on column t_work_order.updated_datetime is '更新日時';
comment on column t_work_order.updated_by is '更新者';
comment on column t_work_order.updated_program_id is '更新プログラムID';

comment on table m_api_keys is 'APIキー';
comment on column m_api_keys.aky_key_name is 'キー名';
comment on column m_api_keys.aky_hashed_api_key is 'APIキー:ハッシュ化';
comment on column m_api_keys.aky_description is '説明';
comment on column m_api_keys.aky_created_datetime is '発行日時';
comment on column m_api_keys.aky_expires_date is '有効期限';
comment on column m_api_keys.aky_is_disabled is '無効フラグ:0：有効, 1：無効';
comment on column m_api_keys.aky_id is 'ID';
comment on column m_api_keys.created_datetime is '作成日時';
comment on column m_api_keys.created_by is '作成者';
comment on column m_api_keys.created_program_id is '作成プログラムID';
comment on column m_api_keys.updated_datetime is '更新日時';
comment on column m_api_keys.updated_by is '更新者';
comment on column m_api_keys.updated_program_id is '更新プログラムID';

comment on table m_base is '拠点マスタ';
comment on column m_base.bse_base_code is '拠点コード';
comment on column m_base.bse_base_name is '拠点名';
comment on column m_base.bse_base_name_kana is '拠点名ｶﾅ';
comment on column m_base.bse_postal_code is '郵便番号';
comment on column m_base.bse_address_1 is '住所１:都道府県・市区町村・町域番地';
comment on column m_base.bse_address_2 is '住所２:建物名ほか';
comment on column m_base.bse_tel is '電話番号';
comment on column m_base.bse_fax is 'FAX番号';
comment on column m_base.bse_mail_address is 'メールアドレス';
comment on column m_base.bse_id is 'ID';
comment on column m_base.created_datetime is '作成日時';
comment on column m_base.created_by is '作成者';
comment on column m_base.created_program_id is '作成プログラムID';
comment on column m_base.updated_datetime is '更新日時';
comment on column m_base.updated_by is '更新者';
comment on column m_base.updated_program_id is '更新プログラムID';

comment on table m_exchange_rate is '為替レートマスタ';
comment on column m_exchange_rate.exr_exchange_currency_from is '換算前通貨:通貨コード';
comment on column m_exchange_rate.exr_exchange_currency_to is '換算後通貨:通貨コード';
comment on column m_exchange_rate.exr_start_date is '適用開始日';
comment on column m_exchange_rate.exr_end_date is '適用終了日';
comment on column m_exchange_rate.exr_applicable_class is '適用区分:AE: 航空輸出, AI: 航空輸入, SE: 海上輸出, SI: 海上輸入, AC: 経理';
comment on column m_exchange_rate.exr_rate is 'レート';
comment on column m_exchange_rate.exr_id is 'ID';
comment on column m_exchange_rate.created_datetime is '作成日時';
comment on column m_exchange_rate.created_by is '作成者';
comment on column m_exchange_rate.created_program_id is '作成プログラムID';
comment on column m_exchange_rate.updated_datetime is '更新日時';
comment on column m_exchange_rate.updated_by is '更新者';
comment on column m_exchange_rate.updated_program_id is '更新プログラムID';

comment on table m_currency is '通貨マスタ';
comment on column m_currency.crr_currency_code is '通貨コード';
comment on column m_currency.crr_currency_name is '通貨名';
comment on column m_currency.crr_significant_digits is '有効桁数';
comment on column m_currency.crr_is_unusabled is '使用不可フラグ:0: 使用可, 1: 使用不可';
comment on column m_currency.crr_id is 'ID';
comment on column m_currency.created_datetime is '作成日時';
comment on column m_currency.created_by is '作成者';
comment on column m_currency.created_program_id is '作成プログラムID';
comment on column m_currency.updated_datetime is '更新日時';
comment on column m_currency.updated_by is '更新者';
comment on column m_currency.updated_program_id is '更新プログラムID';

comment on table m_bank_branch is '銀行支店マスタ';
comment on column m_bank_branch.bnb_bank_code is '銀行コード:ゼロパディング4桁';
comment on column m_bank_branch.bnb_bank_branch_code is '銀行支店コード:ゼロパディング3桁';
comment on column m_bank_branch.bnb_bank_branch_name is '銀行支店名';
comment on column m_bank_branch.bnb_bank_branch_kana is '銀行支店名ｶﾅ';
comment on column m_bank_branch.bnb_id is 'ID';
comment on column m_bank_branch.created_datetime is '作成日時';
comment on column m_bank_branch.created_by is '作成者';
comment on column m_bank_branch.created_program_id is '作成プログラムID';
comment on column m_bank_branch.updated_datetime is '更新日時';
comment on column m_bank_branch.updated_by is '更新者';
comment on column m_bank_branch.updated_program_id is '更新プログラムID';

comment on table m_bank is '銀行マスタ';
comment on column m_bank.bnk_bank_code is '銀行コード:ゼロパディング4桁';
comment on column m_bank.bnk_bank_name is '銀行名';
comment on column m_bank.bnk_bank_kana is '銀行名ｶﾅ';
comment on column m_bank.bnk_swift_code is 'SWIFTコード';
comment on column m_bank.bnk_id is 'ID';
comment on column m_bank.created_datetime is '作成日時';
comment on column m_bank.created_by is '作成者';
comment on column m_bank.created_program_id is '作成プログラムID';
comment on column m_bank.updated_datetime is '更新日時';
comment on column m_bank.updated_by is '更新者';
comment on column m_bank.updated_program_id is '更新プログラムID';

comment on table m_tax_class is '税区分マスタ';
comment on column m_tax_class.txc_tax_class is '税区分:ゼロパディング4桁';
comment on column m_tax_class.txc_tax_class_name is '税区分名';
comment on column m_tax_class.txc_sales_purchase_class is '売上仕入区分:1: 売上, 2: 仕入';
comment on column m_tax_class.txc_description is '説明';
comment on column m_tax_class.txc_tax_rate is '税率[%]';
comment on column m_tax_class.txc_is_calculation is '税計算フラグ:0: しない, 1: する';
comment on column m_tax_class.txc_start_date is '適用開始日';
comment on column m_tax_class.txc_end_date is '適用終了日';
comment on column m_tax_class.txc_is_unusabled is '使用不可フラグ:0: 使用可, 1: 使用不可';
comment on column m_tax_class.txc_id is 'ID';
comment on column m_tax_class.created_datetime is '作成日時';
comment on column m_tax_class.created_by is '作成者';
comment on column m_tax_class.created_program_id is '作成プログラムID';
comment on column m_tax_class.updated_datetime is '更新日時';
comment on column m_tax_class.updated_by is '更新者';
comment on column m_tax_class.updated_program_id is '更新プログラムID';

comment on table m_bonded_warehouse is '保税蔵置場マスタ';
comment on column m_bonded_warehouse.bwh_bonded_warehouse_code is '保税蔵置場コード:保税地域コード';
comment on column m_bonded_warehouse.bwh_bonded_warehouse_name is '保税蔵置場名';
comment on column m_bonded_warehouse.bwh_bonded_warehouse_long_name is '保税蔵置場正式名:税関上公開名';
comment on column m_bonded_warehouse.bwn_postal_code is '郵便番号';
comment on column m_bonded_warehouse.bwn_address_1 is '住所１:都道府県・市区町村・町域番地';
comment on column m_bonded_warehouse.bwn_address_2 is '住所２:建物名ほか';
comment on column m_bonded_warehouse.bwn_tel is '電話番号';
comment on column m_bonded_warehouse.bwn_fax is 'FAX番号';
comment on column m_bonded_warehouse.bwh_is_airport_warehouse is '空港上屋フラグ:0: 非空港上屋, 1: 空港上屋';
comment on column m_bonded_warehouse.bwh_is_special_bonded_warehouse is '届出蔵置場フラグ:0: 非届出蔵置場, 1: 届出蔵置場';
comment on column m_bonded_warehouse.bwh_is_used_for_air is '航空利用フラグ:0: 未利用, 1: 利用';
comment on column m_bonded_warehouse.bwh_is_used_for_sea is '海上利用フラグ:0: 未利用, 1: 利用';
comment on column m_bonded_warehouse.bwh_customs_office_code is '税関官署コード';
comment on column m_bonded_warehouse.bwh_is_hidden is '非表示フラグ:0: 表示, 1: 非表示';
comment on column m_bonded_warehouse.bwh_id is 'ID';
comment on column m_bonded_warehouse.created_datetime is '作成日時';
comment on column m_bonded_warehouse.created_by is '作成者';
comment on column m_bonded_warehouse.created_program_id is '作成プログラムID';
comment on column m_bonded_warehouse.updated_datetime is '更新日時';
comment on column m_bonded_warehouse.updated_by is '更新者';
comment on column m_bonded_warehouse.updated_program_id is '更新プログラムID';

comment on table m_customs_office is '税関官署マスタ';
comment on column m_customs_office.cof_customs_office_code is '税関官署コード';
comment on column m_customs_office.cof_customs_office_name is '税関官署名';
comment on column m_customs_office.cof_id is 'ID';
comment on column m_customs_office.created_datetime is '作成日時';
comment on column m_customs_office.created_by is '作成者';
comment on column m_customs_office.created_program_id is '作成プログラムID';
comment on column m_customs_office.updated_datetime is '更新日時';
comment on column m_customs_office.updated_by is '更新者';
comment on column m_customs_office.updated_program_id is '更新プログラムID';

comment on table m_declaration_department is '申告先部門マスタ';
comment on column m_declaration_department.dde_customs_office_code is '税関官署コード';
comment on column m_declaration_department.dde_declaration_department_code is '申告先部門コード';
comment on column m_declaration_department.dde_declaration_department_name is '申告先部門名';
comment on column m_declaration_department.dde_id is 'ID';
comment on column m_declaration_department.created_datetime is '作成日時';
comment on column m_declaration_department.created_by is '作成者';
comment on column m_declaration_department.created_program_id is '作成プログラムID';
comment on column m_declaration_department.updated_datetime is '更新日時';
comment on column m_declaration_department.updated_by is '更新者';
comment on column m_declaration_department.updated_program_id is '更新プログラムID';

comment on table m_city is '都市マスタ';
comment on column m_city.cty_city_code is '都市コード';
comment on column m_city.cty_country_code_2 is '国コード２桁';
comment on column m_city.cty_city_name_en is '都市名-英';
comment on column m_city.cty_city_name_ja is '都市名-日';
comment on column m_city.cty_id is 'ID';
comment on column m_city.created_datetime is '作成日時';
comment on column m_city.created_by is '作成者';
comment on column m_city.created_program_id is '作成プログラムID';
comment on column m_city.updated_datetime is '更新日時';
comment on column m_city.updated_by is '更新者';
comment on column m_city.updated_program_id is '更新プログラムID';

comment on table m_air_fare_wholesale is '航空運賃卸値マスタ';
comment on column m_air_fare_wholesale.afw_departure_city_code is '出発都市コード';
comment on column m_air_fare_wholesale.afw_arrival_city_code is '到着都市コード';
comment on column m_air_fare_wholesale.afw_airline_code is '航空会社コード';
comment on column m_air_fare_wholesale.afw_rate_class is 'レート区分:M: Minimum, N: Normal, Q: Quantittative';
comment on column m_air_fare_wholesale.afw_weight is '重量:単位: kg';
comment on column m_air_fare_wholesale.afw_rate is 'レート:[レート区分]M: 金額, NもしくはQ: kg単価 単位: JPY';
comment on column m_air_fare_wholesale.afw_start_date is '適用開始日';
comment on column m_air_fare_wholesale.afw_end_date is '適用終了日';
comment on column m_air_fare_wholesale.afw_id is 'ID';
comment on column m_air_fare_wholesale.created_datetime is '作成日時';
comment on column m_air_fare_wholesale.created_by is '作成者';
comment on column m_air_fare_wholesale.created_program_id is '作成プログラムID';
comment on column m_air_fare_wholesale.updated_datetime is '更新日時';
comment on column m_air_fare_wholesale.updated_by is '更新者';
comment on column m_air_fare_wholesale.updated_program_id is '更新プログラムID';

comment on table m_fsc is 'FSCマスタ';
comment on column m_fsc.fsc_airline_code is '航空会社コード';
comment on column m_fsc.fsc_prefix is 'プレフィックス';
comment on column m_fsc.fsc_airline_name_en is '航空会社名-英';
comment on column m_fsc.fsc_region is '地域';
comment on column m_fsc.fsc_country is '国';
comment on column m_fsc.fsc_city is '都市';
comment on column m_fsc.fsc_start_date is '適用開始日';
comment on column m_fsc.fsc_end_date is '適用終了日';
comment on column m_fsc.fsc_rate is 'レート:単位: JPY/kg';
comment on column m_fsc.fsc_applied_to is '適用対象';
comment on column m_fsc.fsc_id is 'ID';
comment on column m_fsc.created_datetime is '作成日時';
comment on column m_fsc.created_by is '作成者';
comment on column m_fsc.created_program_id is '作成プログラムID';
comment on column m_fsc.updated_datetime is '更新日時';
comment on column m_fsc.updated_by is '更新者';
comment on column m_fsc.updated_program_id is '更新プログラムID';

comment on table m_tact_air_fare is 'TACT航空運賃マスタ';
comment on column m_tact_air_fare.taf_departure_city_code is '出発都市コード';
comment on column m_tact_air_fare.taf_arrival_city_code is '到着都市コード';
comment on column m_tact_air_fare.taf_airline_code is '航空会社コード';
comment on column m_tact_air_fare.taf_rate_class is 'レート区分:M: Minimum, N: Normal, Q: Quantittative';
comment on column m_tact_air_fare.taf_weight is '重量:単位: kg';
comment on column m_tact_air_fare.taf_rate is 'レート:[レート区分]M: 金額, NもしくはQ: kg単価 単位: JPY';
comment on column m_tact_air_fare.taf_start_date is '適用開始日';
comment on column m_tact_air_fare.taf_end_date is '適用終了日';
comment on column m_tact_air_fare.taf_id is 'ID';
comment on column m_tact_air_fare.created_datetime is '作成日時';
comment on column m_tact_air_fare.created_by is '作成者';
comment on column m_tact_air_fare.created_program_id is '作成プログラムID';
comment on column m_tact_air_fare.updated_datetime is '更新日時';
comment on column m_tact_air_fare.updated_by is '更新者';
comment on column m_tact_air_fare.updated_program_id is '更新プログラムID';

comment on table m_airline is '航空会社マスタ';
comment on column m_airline.arl_airline_code is '航空会社コード:IATA航空会社コード, ２レターコード';
comment on column m_airline.arl_prefix is 'プレフィックス';
comment on column m_airline.arl_airline_name_en is '航空会社名-英';
comment on column m_airline.arl_airline_name_ja is '航空会社名-日';
comment on column m_airline.arl_country_code_2 is '国コード２桁';
comment on column m_airline.arl_eawb_enabled is 'eAWB有効フラグ:0: 無効, 1: 有効';
comment on column m_airline.arl_is_hidden is '非表示フラグ:0: 表示, 1: 非表示';
comment on column m_airline.arl_id is 'ID';
comment on column m_airline.created_datetime is '作成日時';
comment on column m_airline.created_by is '作成者';
comment on column m_airline.created_program_id is '作成プログラムID';
comment on column m_airline.updated_datetime is '更新日時';
comment on column m_airline.updated_by is '更新者';
comment on column m_airline.updated_program_id is '更新プログラムID';

comment on table m_port is '港マスタ';
comment on column m_port.prt_port_code is '港コード';
comment on column m_port.prt_country_code_2 is '国コード２桁';
comment on column m_port.prt_city_code is '都市コード';
comment on column m_port.prt_port_name_en is '港名-英';
comment on column m_port.prt_port_name_ja is '港名-日';
comment on column m_port.prt_is_hidden is '非表示フラグ:0: 表示, 1: 非表示';
comment on column m_port.prt_id is 'ID';
comment on column m_port.created_datetime is '作成日時';
comment on column m_port.created_by is '作成者';
comment on column m_port.created_program_id is '作成プログラムID';
comment on column m_port.updated_datetime is '更新日時';
comment on column m_port.updated_by is '更新者';
comment on column m_port.updated_program_id is '更新プログラムID';

comment on table m_airport is '空港マスタ';
comment on column m_airport.arp_airport_code is '空港コード';
comment on column m_airport.arp_country_code_2 is '国コード２桁';
comment on column m_airport.arp_city_code is '都市コード';
comment on column m_airport.arp_airport_name_en is '空港名-英';
comment on column m_airport.arp_airport_name_ja is '空港名-日';
comment on column m_airport.arp_is_hidden is '非表示フラグ:0: 表示, 1: 非表示';
comment on column m_airport.arp_id is 'ID';
comment on column m_airport.created_datetime is '作成日時';
comment on column m_airport.created_by is '作成者';
comment on column m_airport.created_program_id is '作成プログラムID';
comment on column m_airport.updated_datetime is '更新日時';
comment on column m_airport.updated_by is '更新者';
comment on column m_airport.updated_program_id is '更新プログラムID';

comment on table m_country is '国マスタ';
comment on column m_country.cnt_country_code_2 is '国コード２桁';
comment on column m_country.cnt_country_code_3 is '国コード３桁';
comment on column m_country.cnt_country_number is '国番号';
comment on column m_country.cnt_iata_area_division is 'IATA地域区分:TC1: 北米、中米、南北、ハワイおよび近隣諸島, TC2: ヨーロッパ、アフリカ、中東および近隣諸島, TC3:中東を除くアジア、オセアニアおよび近隣諸島';
comment on column m_country.cnt_iata_sub_area is 'IATAサブエリア';
comment on column m_country.cnt_country_name_en is '国名-英';
comment on column m_country.cnt_country_name_ja is '国名-日';
comment on column m_country.cnt_id is 'ID';
comment on column m_country.created_datetime is '作成日時';
comment on column m_country.created_by is '作成者';
comment on column m_country.created_program_id is '作成プログラムID';
comment on column m_country.updated_datetime is '更新日時';
comment on column m_country.updated_by is '更新者';
comment on column m_country.updated_program_id is '更新プログラムID';

comment on table m_vessel is '船舶マスタ';
comment on column m_vessel.ves_vessel_code is '船舶コード';
comment on column m_vessel.ves_vessel_name is '船舶名';
comment on column m_vessel.ves_shipline_code is '船会社コード';
comment on column m_vessel.ves_call_sign is 'CALL SIGN';
comment on column m_vessel.ves_id is 'ID';
comment on column m_vessel.created_datetime is '作成日時';
comment on column m_vessel.created_by is '作成者';
comment on column m_vessel.created_program_id is '作成プログラムID';
comment on column m_vessel.updated_datetime is '更新日時';
comment on column m_vessel.updated_by is '更新者';
comment on column m_vessel.updated_program_id is '更新プログラムID';

comment on table m_shipline is '船会社マスタ';
comment on column m_shipline.sli_shipline_code is '船会社コード:NACCS用船会社コード';
comment on column m_shipline.sli_shipline_name_en is '船会社名-英';
comment on column m_shipline.sli_shipline_name_ja is '船会社名-日';
comment on column m_shipline.sli_scac_code is 'SCACコード';
comment on column m_shipline.sli_is_hidden is '非表示フラグ:0: 表示, 1: 非表示';
comment on column m_shipline.sli_id is 'ID';
comment on column m_shipline.created_datetime is '作成日時';
comment on column m_shipline.created_by is '作成者';
comment on column m_shipline.created_program_id is '作成プログラムID';
comment on column m_shipline.updated_datetime is '更新日時';
comment on column m_shipline.updated_by is '更新者';
comment on column m_shipline.updated_program_id is '更新プログラムID';

comment on table m_parameter is 'パラメータマスタ';
comment on column m_parameter.par_parameter_name is 'パラメータ名';
comment on column m_parameter.par_parameter_value is 'パラメータ値';
comment on column m_parameter.par_parameter_note is 'パラメータ説明';
comment on column m_parameter.par_id is 'ID';
comment on column m_parameter.created_datetime is '作成日時';
comment on column m_parameter.created_by is '作成者';
comment on column m_parameter.created_program_id is '作成プログラムID';
comment on column m_parameter.updated_datetime is '更新日時';
comment on column m_parameter.updated_by is '更新者';
comment on column m_parameter.updated_program_id is '更新プログラムID';

comment on table t_naccs_text_import_log is '連携ログ-NACCS電文';
comment on column t_naccs_text_import_log.ntl_output_info_code is '出力情報コード';
comment on column t_naccs_text_import_log.ntl_received_datetime is '電文受信日時:秒(00)を補完した上で登録';
comment on column t_naccs_text_import_log.ntl_master_number is 'MASTER番号';
comment on column t_naccs_text_import_log.ntl_house_number is 'HOUSE番号';
comment on column t_naccs_text_import_log.ntl_declaration_number is '申告番号';
comment on column t_naccs_text_import_log.ntl_declaration_class is '審査検査区分識別';
comment on column t_naccs_text_import_log.ntl_declaration_date is '申告年月日';
comment on column t_naccs_text_import_log.ntl_permission_date is '許可年月日';
comment on column t_naccs_text_import_log.ntl_file_name is 'ファイル名:ファイル名 + 拡張子';
comment on column t_naccs_text_import_log.ntl_file_text is 'ファイル内容';
comment on column t_naccs_text_import_log.ntl_processing_result_code is '処理結果コード:0: 正常, 1～19: 条件付, 20～: 異常';
comment on column t_naccs_text_import_log.ntl_processing_result is '処理結果';
comment on column t_naccs_text_import_log.ntl_id is 'ID';
comment on column t_naccs_text_import_log.created_datetime is '作成日時';
comment on column t_naccs_text_import_log.created_by is '作成者';
comment on column t_naccs_text_import_log.created_program_id is '作成プログラムID';
comment on column t_naccs_text_import_log.updated_datetime is '更新日時';
comment on column t_naccs_text_import_log.updated_by is '更新者';
comment on column t_naccs_text_import_log.updated_program_id is '更新プログラムID';

comment on table t_import_bl_progress is '進捗情報-輸入申告B/L';
comment on column t_import_bl_progress.ibp_bl_id is 'B/L ID';
comment on column t_import_bl_progress.ibp_bl_number is '申告B/L番号';
comment on column t_import_bl_progress.ibp_status_class is 'ステータス区分:通関, 貨物';
comment on column t_import_bl_progress.ibp_progress is '進捗情報';
comment on column t_import_bl_progress.ibp_datetime is '日時';
comment on column t_import_bl_progress.ibp_pic_code is '担当者コード';
comment on column t_import_bl_progress.ibp_pic_name is '担当者名';
comment on column t_import_bl_progress.ibp_id is 'ID';
comment on column t_import_bl_progress.created_datetime is '作成日時';
comment on column t_import_bl_progress.created_by is '作成者';
comment on column t_import_bl_progress.created_program_id is '作成プログラムID';
comment on column t_import_bl_progress.updated_datetime is '更新日時';
comment on column t_import_bl_progress.updated_by is '更新者';
comment on column t_import_bl_progress.updated_program_id is '更新プログラムID';

comment on table t_import_mbl_progress is '進捗情報-輸入M.B/L';
comment on column t_import_mbl_progress.smp_mbl_number is 'M.B/L番号';
comment on column t_import_mbl_progress.smp_mbl_id is 'M.B/L ID';
comment on column t_import_mbl_progress.smp_case_number is '案件番号';
comment on column t_import_mbl_progress.smp_status_class is 'ステータス区分:通関, 貨物';
comment on column t_import_mbl_progress.smp_progress is '進捗情報';
comment on column t_import_mbl_progress.smp_datetime is '日時';
comment on column t_import_mbl_progress.smp_pic_code is '担当者コード';
comment on column t_import_mbl_progress.smp_pic_name is '担当者名';
comment on column t_import_mbl_progress.smp_id is 'ID';
comment on column t_import_mbl_progress.created_datetime is '作成日時';
comment on column t_import_mbl_progress.created_by is '作成者';
comment on column t_import_mbl_progress.created_program_id is '作成プログラムID';
comment on column t_import_mbl_progress.updated_datetime is '更新日時';
comment on column t_import_mbl_progress.updated_by is '更新者';
comment on column t_import_mbl_progress.updated_program_id is '更新プログラムID';

comment on table t_import_awb_progress is '進捗情報-輸入申告AWB';
comment on column t_import_awb_progress.iap_awb_id is 'AWB ID';
comment on column t_import_awb_progress.iap_awb_number is '申告AWB番号';
comment on column t_import_awb_progress.iap_status_class is 'ステータス区分:通関, 貨物';
comment on column t_import_awb_progress.iap_progress is '進捗情報';
comment on column t_import_awb_progress.iap_datetime is '日時';
comment on column t_import_awb_progress.iap_pic_code is '担当者コード';
comment on column t_import_awb_progress.iap_pic_name is '担当者名';
comment on column t_import_awb_progress.iap_id is 'ID';
comment on column t_import_awb_progress.created_datetime is '作成日時';
comment on column t_import_awb_progress.created_by is '作成者';
comment on column t_import_awb_progress.created_program_id is '作成プログラムID';
comment on column t_import_awb_progress.updated_datetime is '更新日時';
comment on column t_import_awb_progress.updated_by is '更新者';
comment on column t_import_awb_progress.updated_program_id is '更新プログラムID';

comment on table t_import_mawb_progress is '進捗情報-輸入MAWB';
comment on column t_import_mawb_progress.imp_mawb_number is 'MAWB番号';
comment on column t_import_mawb_progress.imp_ima_id is 'MAWB ID';
comment on column t_import_mawb_progress.imp_case_number is '案件番号';
comment on column t_import_mawb_progress.imp_status_class is 'ステータス区分:通関, 貨物';
comment on column t_import_mawb_progress.imp_progress is '進捗情報';
comment on column t_import_mawb_progress.imp_datetime is '日時';
comment on column t_import_mawb_progress.imp_pic_code is '担当者コード';
comment on column t_import_mawb_progress.imp_pic_name is '担当者名';
comment on column t_import_mawb_progress.imp_id is 'ID';
comment on column t_import_mawb_progress.created_datetime is '作成日時';
comment on column t_import_mawb_progress.created_by is '作成者';
comment on column t_import_mawb_progress.created_program_id is '作成プログラムID';
comment on column t_import_mawb_progress.updated_datetime is '更新日時';
comment on column t_import_mawb_progress.updated_by is '更新者';
comment on column t_import_mawb_progress.updated_program_id is '更新プログラムID';

comment on table m_case_numbering is '案件番号採番マスタ';
comment on column m_case_numbering.cnm_numbering_class is '採番区分:{航空[A]/海上[S]} {輸出[E]/輸入[I]} {SP[P]/一般[G]}';
comment on column m_case_numbering.cnm_current_number is '現在番号';
comment on column m_case_numbering.cnm_use is '用途';
comment on column m_case_numbering.cnm_id is 'ID';
comment on column m_case_numbering.created_datetime is '作成日時';
comment on column m_case_numbering.created_by is '作成者';
comment on column m_case_numbering.created_program_id is '作成プログラムID';
comment on column m_case_numbering.updated_datetime is '更新日時';
comment on column m_case_numbering.updated_by is '更新者';
comment on column m_case_numbering.updated_program_id is '更新プログラムID';

comment on table m_options is '汎用選択肢マスタ';
comment on column m_options.opt_options_class is '選択肢区分';
comment on column m_options.opt_options_class_name is '選択肢区分名';
comment on column m_options.opt_options_code is '選択肢コード:選択肢区分内で一意';
comment on column m_options.opt_options is '選択肢';
comment on column m_options.opt_display_order is '並び順:選択肢区分内の並び順';
comment on column m_options.opt_id is 'ID';
comment on column m_options.created_datetime is '作成日時';
comment on column m_options.created_by is '作成者';
comment on column m_options.created_program_id is '作成プログラムID';
comment on column m_options.updated_datetime is '更新日時';
comment on column m_options.updated_by is '更新者';
comment on column m_options.updated_program_id is '更新プログラムID';

comment on table m_naccs_item_code is 'NACCS用品目コードマスタ:税関 NACCS用品目コード一覧より';
comment on column m_naccs_item_code.nic_item_code is '品目コード';
comment on column m_naccs_item_code.nic_code_for_naccs is 'NACCS用コード';
comment on column m_naccs_item_code.nic_statistical_code is '統計番号:実行関税率表 統計番号および統計細分';
comment on column m_naccs_item_code.nic_description is '品目';
comment on column m_naccs_item_code.nic_unit_1 is '単位１';
comment on column m_naccs_item_code.nic_unit_2 is '単位２';
comment on column m_naccs_item_code.nic_remarks is '備考';
comment on column m_naccs_item_code.nic_id is 'ID';
comment on column m_naccs_item_code.created_datetime is '作成日時';
comment on column m_naccs_item_code.created_by is '作成者';
comment on column m_naccs_item_code.created_program_id is '作成プログラムID';
comment on column m_naccs_item_code.updated_datetime is '更新日時';
comment on column m_naccs_item_code.updated_by is '更新者';
comment on column m_naccs_item_code.updated_program_id is '更新プログラムID';

comment on table m_address is '住所マスタ:日本郵便 郵便番号データ（ローマ字）より';
comment on column m_address.add_post_number is '郵便番号';
comment on column m_address.add_prefectures is '都道府県名';
comment on column m_address.add_municipalities is '市区町村名';
comment on column m_address.add_town_area is '町域名';
comment on column m_address.add_prefectures_roma is '都道府県名(ローマ字)';
comment on column m_address.add_municipalities_roma is '市区町村名(ローマ字)';
comment on column m_address.add_town_area_roma is '町域名(ローマ字)';
comment on column m_address.add_id is 'ID';
comment on column m_address.created_datetime is '作成日時';
comment on column m_address.created_by is '作成者';
comment on column m_address.created_program_id is '作成プログラムID';
comment on column m_address.updated_datetime is '更新日時';
comment on column m_address.updated_by is '更新者';
comment on column m_address.updated_program_id is '更新プログラムID';

comment on table m_container_type is 'コンテナ形式マスタ';
comment on column m_container_type.ctp_container_type_code is 'コンテナ形式コード';
comment on column m_container_type.ctp_container_type_name is 'コンテナ形式名';
comment on column m_container_type.ctp_description is '説明';
comment on column m_container_type.ctp_teu is 'TEU値:Twenty-foot Equivalent Units';
comment on column m_container_type.ctp_is_hidden is '非表示フラグ:0: 表示, 1: 非表示';
comment on column m_container_type.ctp_id is 'ID';
comment on column m_container_type.created_datetime is '作成日時';
comment on column m_container_type.created_by is '作成者';
comment on column m_container_type.created_program_id is '作成プログラムID';
comment on column m_container_type.updated_datetime is '更新日時';
comment on column m_container_type.updated_by is '更新者';
comment on column m_container_type.updated_program_id is '更新プログラムID';

comment on table m_invoice_price_condition is 'インボイス価格条件マスタ:NACCS業務コード集より';
comment on column m_invoice_price_condition.ipc_invoice_price_condition_code is 'インボイス価格条件コード';
comment on column m_invoice_price_condition.ipc_condition_code_description is 'コード内容';
comment on column m_invoice_price_condition.ipc_trade_terms is '取引条件';
comment on column m_invoice_price_condition.ipc_id is 'ID';
comment on column m_invoice_price_condition.created_datetime is '作成日時';
comment on column m_invoice_price_condition.created_by is '作成者';
comment on column m_invoice_price_condition.created_program_id is '作成プログラムID';
comment on column m_invoice_price_condition.updated_datetime is '更新日時';
comment on column m_invoice_price_condition.updated_by is '更新者';
comment on column m_invoice_price_condition.updated_program_id is '更新プログラムID';

comment on table m_packaging_type is '包装種類マスタ:NACCS業務コード集より';
comment on column m_packaging_type.pkg_naccs_packaging_code is '包装種類コード';
comment on column m_packaging_type.pkg_original_language is '原語';
comment on column m_packaging_type.pkg_translation_language is '訳語';
comment on column m_packaging_type.pkg_examples_of_use is '使用例';
comment on column m_packaging_type.pkg_remarks is '備考';
comment on column m_packaging_type.pkg_id is 'ID';
comment on column m_packaging_type.created_datetime is '作成日時';
comment on column m_packaging_type.created_by is '作成者';
comment on column m_packaging_type.created_program_id is '作成プログラムID';
comment on column m_packaging_type.updated_datetime is '更新日時';
comment on column m_packaging_type.updated_by is '更新者';
comment on column m_packaging_type.updated_program_id is '更新プログラムID';

comment on table t_api_log_external is 'APIログ-外部システム向け';
comment on column t_api_log_external.ale_request_path is 'リクエストパス';
comment on column t_api_log_external.ale_request_method is 'リクエストメソッド';
comment on column t_api_log_external.ale_request_body is 'リクエストボディ';
comment on column t_api_log_external.ale_request_datetime is 'リクエスト日時';
comment on column t_api_log_external.ale_response_body is 'レスポンスボディ';
comment on column t_api_log_external.ale_response_datetime is 'レスポンス日時';
comment on column t_api_log_external.ale_elapsed_milliseconds is 'リクエスト処理時間';
comment on column t_api_log_external.ale_status_code is 'ステータスコード';
comment on column t_api_log_external.ale_is_successful is '成功フラグ';
comment on column t_api_log_external.ale_client_ip is 'クライアントIPアドレス';
comment on column t_api_log_external.ale_user_agent is 'ユーザーエージェント';
comment on column t_api_log_external.ale_user_code is 'ユーザーコード';
comment on column t_api_log_external.ale_exception is '例外情報';
comment on column t_api_log_external.ale_created_datetime is '作成日時';
comment on column t_api_log_external.ale_id is 'ID';
comment on column t_api_log_external.created_datetime is '作成日時';
comment on column t_api_log_external.created_by is '作成者';
comment on column t_api_log_external.created_program_id is '作成プログラムID';
comment on column t_api_log_external.updated_datetime is '更新日時';
comment on column t_api_log_external.updated_by is '更新者';
comment on column t_api_log_external.updated_program_id is '更新プログラムID';

comment on table t_api_log_internal is 'APIログ-内部システム向け';
comment on column t_api_log_internal.ali_request_path is 'リクエストパス';
comment on column t_api_log_internal.ali_request_method is 'リクエストメソッド';
comment on column t_api_log_internal.ali_request_body is 'リクエストボディ';
comment on column t_api_log_internal.ali_request_datetime is 'リクエスト日時';
comment on column t_api_log_internal.ali_response_body is 'レスポンスボディ';
comment on column t_api_log_internal.ali_response_datetime is 'レスポンス日時';
comment on column t_api_log_internal.ali_elapsed_milliseconds is 'リクエスト処理時間';
comment on column t_api_log_internal.ali_status_code is 'ステータスコード';
comment on column t_api_log_internal.ali_is_successful is '成功フラグ';
comment on column t_api_log_internal.ali_client_ip is 'クライアントIPアドレス';
comment on column t_api_log_internal.ali_user_agent is 'ユーザーエージェント';
comment on column t_api_log_internal.ali_user_code is 'ユーザーコード';
comment on column t_api_log_internal.ali_exception is '例外情報';
comment on column t_api_log_internal.ali_created_datetime is '作成日時';
comment on column t_api_log_internal.ali_id is 'ID';
comment on column t_api_log_internal.created_datetime is '作成日時';
comment on column t_api_log_internal.created_by is '作成者';
comment on column t_api_log_internal.created_program_id is '作成プログラムID';
comment on column t_api_log_internal.updated_datetime is '更新日時';
comment on column t_api_log_internal.updated_by is '更新者';
comment on column t_api_log_internal.updated_program_id is '更新プログラムID';

comment on table m_own_company_account is '自社マスタ-口座';
comment on column m_own_company_account.oca_ocp_id is '自社ID';
comment on column m_own_company_account.oca_row_number is '行番号';
comment on column m_own_company_account.oca_bank_code is '銀行コード';
comment on column m_own_company_account.oca_bank_branch_code is '銀行支店コード';
comment on column m_own_company_account.oca_deposit_type is '預金種目:普通, 当座';
comment on column m_own_company_account.oca_account_number is '口座番号';
comment on column m_own_company_account.oca_account_name is '口座名義';
comment on column m_own_company_account.oca_invoice_display_order is '請求書表示順:昇順';
comment on column m_own_company_account.oca_is_unusabled is '使用不可フラグ:0: 使用可, 1: 使用不可';
comment on column m_own_company_account.oca_id is 'ID';
comment on column m_own_company_account.created_datetime is '作成日時';
comment on column m_own_company_account.created_by is '作成者';
comment on column m_own_company_account.created_program_id is '作成プログラムID';
comment on column m_own_company_account.updated_datetime is '更新日時';
comment on column m_own_company_account.updated_by is '更新者';
comment on column m_own_company_account.updated_program_id is '更新プログラムID';

comment on table m_own_company is '自社マスタ';
comment on column m_own_company.ocp_company_name_ja is '社名-日';
comment on column m_own_company.ocp_company_kana is '社名ｶﾅ';
comment on column m_own_company.ocp_company_name_en is '社名-英';
comment on column m_own_company.ocp_postal_code is '郵便番号';
comment on column m_own_company.ocp_prefectures is '都道府県:日住所';
comment on column m_own_company.ocp_municipalities is '市区町村:日住所';
comment on column m_own_company.ocp_town_area is '町域・番地:日住所';
comment on column m_own_company.ocp_building_name is '建物名ほか:日住所';
comment on column m_own_company.ocp_address_1_en is '住所１-英';
comment on column m_own_company.ocp_address_2_en is '住所２-英';
comment on column m_own_company.ocp_address_3_en is '住所３-英';
comment on column m_own_company.ocp_address_4_en is '住所４-英';
comment on column m_own_company.ocp_tel_1 is '電話番号１';
comment on column m_own_company.ocp_tel_2 is '電話番号２';
comment on column m_own_company.ocp_fax is 'FAX番号';
comment on column m_own_company.ocp_mail_address_1 is 'メールアドレス１';
comment on column m_own_company.ocp_mail_address_2 is 'メールアドレス２';
comment on column m_own_company.ocp_corporate_number is '法人番号';
comment on column m_own_company.ocp_homepage_url is 'ホームページURL';
comment on column m_own_company.ocp_wca_id is 'WCA ID:World Cargo Alliance ID';
comment on column m_own_company.ocp_id is 'ID';
comment on column m_own_company.created_datetime is '作成日時';
comment on column m_own_company.created_by is '作成者';
comment on column m_own_company.created_program_id is '作成プログラムID';
comment on column m_own_company.updated_datetime is '更新日時';
comment on column m_own_company.updated_by is '更新者';
comment on column m_own_company.updated_program_id is '更新プログラムID';

comment on table m_agency is '代理店マスタ';
comment on column m_agency.agn_agency_code is '代理店コード';
comment on column m_agency.agn_agency_name is '代理店名';
comment on column m_agency.agn_postal_code is '郵便番号';
comment on column m_agency.agn_address_1 is '住所１';
comment on column m_agency.agn_address_2 is '住所２';
comment on column m_agency.agn_tel is '電話番号';
comment on column m_agency.agn_fax is 'FAX番号';
comment on column m_agency.agn_is_used_for_air is '航空利用フラグ:0: 未利用, 1: 利用';
comment on column m_agency.agn_is_used_for_sea is '海上利用フラグ:0: 未利用, 1: 利用';
comment on column m_agency.agn_is_hidden is '非表示フラグ:0: 表示, 1: 非表示';
comment on column m_agency.agn_id is 'ID';
comment on column m_agency.created_datetime is '作成日時';
comment on column m_agency.created_by is '作成者';
comment on column m_agency.created_program_id is '作成プログラムID';
comment on column m_agency.updated_datetime is '更新日時';
comment on column m_agency.updated_by is '更新者';
comment on column m_agency.updated_program_id is '更新プログラムID';

comment on table m_driver is 'ドライバーマスタ';
comment on column m_driver.drv_driver_code is 'ドライバーコード';
comment on column m_driver.drv_driver_name is 'ドライバー名';
comment on column m_driver.drv_driver_name_kana is 'ドライバー名ｶﾅ';
comment on column m_driver.drv_delivery_service_provider_code is '配送業者コード';
comment on column m_driver.drv_tel_1 is '電話番号１';
comment on column m_driver.drv_tel_2 is '電話番号２';
comment on column m_driver.drv_mail_address_1 is 'メールアドレス１';
comment on column m_driver.drv_mail_address_2 is 'メールアドレス２';
comment on column m_driver.drv_remarks is '備考';
comment on column m_driver.drv_is_hidden is '非表示フラグ:0: 表示, 1: 非表示';
comment on column m_driver.drv_id is 'ID';
comment on column m_driver.created_datetime is '作成日時';
comment on column m_driver.created_by is '作成者';
comment on column m_driver.created_program_id is '作成プログラムID';
comment on column m_driver.updated_datetime is '更新日時';
comment on column m_driver.updated_by is '更新者';
comment on column m_driver.updated_program_id is '更新プログラムID';

comment on table m_customs_broker_naccs_account is '通関業者マスタ-NACCS口座';
comment on column m_customs_broker_naccs_account.cba_customs_broker_code is '通関業者コード';
comment on column m_customs_broker_naccs_account.cba_row_number is '行番号';
comment on column m_customs_broker_naccs_account.cba_name is '名称';
comment on column m_customs_broker_naccs_account.cba_bank_code is '銀行コード';
comment on column m_customs_broker_naccs_account.cba_bank_branch_code is '銀行支店コード';
comment on column m_customs_broker_naccs_account.cba_deposit_type is '預金種目:普通, 当座';
comment on column m_customs_broker_naccs_account.cba_account_number is '口座番号';
comment on column m_customs_broker_naccs_account.cba_is_unusabled is '使用不可フラグ:0: 使用可, 1: 使用不可';
comment on column m_customs_broker_naccs_account.cba_id is 'ID';
comment on column m_customs_broker_naccs_account.created_datetime is '作成日時';
comment on column m_customs_broker_naccs_account.created_by is '作成者';
comment on column m_customs_broker_naccs_account.created_program_id is '作成プログラムID';
comment on column m_customs_broker_naccs_account.updated_datetime is '更新日時';
comment on column m_customs_broker_naccs_account.updated_by is '更新者';
comment on column m_customs_broker_naccs_account.updated_program_id is '更新プログラムID';

comment on table m_customer_file is '顧客マスタ-ファイル';
comment on column m_customer_file.cfl_customer_code is '顧客コード';
comment on column m_customer_file.cfl_file_class is 'ファイル種別';
comment on column m_customer_file.cfl_row_number is '行番号:顧客コード, ファイル種別単位の連番';
comment on column m_customer_file.cfl_file_name is 'ファイル名:拡張子を除く';
comment on column m_customer_file.cfl_file_extension is 'ファイル拡張子';
comment on column m_customer_file.cfl_file_data is 'ファイルデータ';
comment on column m_customer_file.cfl_id is 'ID';
comment on column m_customer_file.created_datetime is '作成日時';
comment on column m_customer_file.created_by is '作成者';
comment on column m_customer_file.created_program_id is '作成プログラムID';
comment on column m_customer_file.updated_datetime is '更新日時';
comment on column m_customer_file.updated_by is '更新者';
comment on column m_customer_file.updated_program_id is '更新プログラムID';

comment on table m_customer_pic is '顧客マスタ-自社担当者';
comment on column m_customer_pic.cpi_customer_code is '顧客コード';
comment on column m_customer_pic.cpi_row_number is '行番号';
comment on column m_customer_pic.cpi_employee_code is '社員コード';
comment on column m_customer_pic.cpi_remarks is '備考';
comment on column m_customer_pic.cpi_id is 'ID';
comment on column m_customer_pic.created_datetime is '作成日時';
comment on column m_customer_pic.created_by is '作成者';
comment on column m_customer_pic.created_program_id is '作成プログラムID';
comment on column m_customer_pic.updated_datetime is '更新日時';
comment on column m_customer_pic.updated_by is '更新者';
comment on column m_customer_pic.updated_program_id is '更新プログラムID';

comment on table m_customer_tariff is '顧客マスタ-価格表';
comment on column m_customer_tariff.ctf_customer_code is '顧客コード';
comment on column m_customer_tariff.ctf_service_type is 'サービス種別';
comment on column m_customer_tariff.ctf_tariff_combined_code is '統合価格表コード';
comment on column m_customer_tariff.ctf_start_date is '適用開始日';
comment on column m_customer_tariff.ctf_end_date is '適用終了日';
comment on column m_customer_tariff.ctf_id is 'ID';
comment on column m_customer_tariff.created_datetime is '作成日時';
comment on column m_customer_tariff.created_by is '作成者';
comment on column m_customer_tariff.created_program_id is '作成プログラムID';
comment on column m_customer_tariff.updated_datetime is '更新日時';
comment on column m_customer_tariff.updated_by is '更新者';
comment on column m_customer_tariff.updated_program_id is '更新プログラムID';

comment on table m_dsp_inquiry_number_stock is '送り状番号在庫マスタ';
comment on column m_dsp_inquiry_number_stock.din_dsp_inquiry_number is '送り状番号';
comment on column m_dsp_inquiry_number_stock.din_delivery_service_provider_code is '配送業者コード';
comment on column m_dsp_inquiry_number_stock.din_agency_code is '代理店コード';
comment on column m_dsp_inquiry_number_stock.din_acquisition_date is '取得日';
comment on column m_dsp_inquiry_number_stock.din_expires_date is '有効期限';
comment on column m_dsp_inquiry_number_stock.din_is_used is '使用済フラグ:0: 未, 1: 済';
comment on column m_dsp_inquiry_number_stock.din_used_date is '使用日';
comment on column m_dsp_inquiry_number_stock.din_id is 'ID';
comment on column m_dsp_inquiry_number_stock.created_datetime is '作成日時';
comment on column m_dsp_inquiry_number_stock.created_by is '作成者';
comment on column m_dsp_inquiry_number_stock.created_program_id is '作成プログラムID';
comment on column m_dsp_inquiry_number_stock.updated_datetime is '更新日時';
comment on column m_dsp_inquiry_number_stock.updated_by is '更新者';
comment on column m_dsp_inquiry_number_stock.updated_program_id is '更新プログラムID';

comment on table m_employee is '社員マスタ';
comment on column m_employee.emp_employee_code is '社員コード';
comment on column m_employee.emp_last_name is '姓';
comment on column m_employee.emp_first_name is '名';
comment on column m_employee.emp_last_name_kana is '姓ｶﾅ';
comment on column m_employee.emp_first_name_kana is '名ｶﾅ';
comment on column m_employee.emp_tel is '電話番号';
comment on column m_employee.emp_mail_address is 'メールアドレス';
comment on column m_employee.emp_department_code is '部署コード';
comment on column m_employee.emp_role is '権限:"01": 管理者, "02": 一般, etc.';
comment on column m_employee.emp_id is 'ID';
comment on column m_employee.created_datetime is '作成日時';
comment on column m_employee.created_by is '作成者';
comment on column m_employee.created_program_id is '作成プログラムID';
comment on column m_employee.updated_datetime is '更新日時';
comment on column m_employee.updated_by is '更新者';
comment on column m_employee.updated_program_id is '更新プログラムID';

comment on table m_department is '部署マスタ';
comment on column m_department.dpt_department_code is '部署コード';
comment on column m_department.dpt_department_name is '部署名';
comment on column m_department.dpt_base_code is '拠点コード';
comment on column m_department.dpt_id is 'ID';
comment on column m_department.created_datetime is '作成日時';
comment on column m_department.created_by is '作成者';
comment on column m_department.created_program_id is '作成プログラムID';
comment on column m_department.updated_datetime is '更新日時';
comment on column m_department.updated_by is '更新者';
comment on column m_department.updated_program_id is '更新プログラムID';

comment on table t_refresh_tokens is 'リフレッシュトークン';
comment on column t_refresh_tokens.rft_user_code is 'ユーザーコード';
comment on column t_refresh_tokens.rft_hashed_refresh_token is 'リフレッシュトークン:ハッシュ化';
comment on column t_refresh_tokens.rft_created_datetime is '発行日時';
comment on column t_refresh_tokens.rft_expires_datetime is '有効期限';
comment on column t_refresh_tokens.rft_is_disabled is '無効フラグ:0: 有効, 1: 無効';
comment on column t_refresh_tokens.rft_ip_address is '接続元IPアドレス';
comment on column t_refresh_tokens.rft_id is 'ID';

comment on table t_import_mawb_bonded_delivery is '輸入MAWBデータ-横持';
comment on column t_import_mawb_bonded_delivery.imd_mawb_number is 'MAWB番号';
comment on column t_import_mawb_bonded_delivery.imd_ima_id is 'MAWB ID';
comment on column t_import_mawb_bonded_delivery.imd_case_number is '案件番号';
comment on column t_import_mawb_bonded_delivery.imd_row_number is '行番号';
comment on column t_import_mawb_bonded_delivery.imd_bonded_carrier_code is '横持業者コード';
comment on column t_import_mawb_bonded_delivery.imd_bonded_delivery_number_code is '横持便コード';
comment on column t_import_mawb_bonded_delivery.imd_bonded_delivery_number is '横持便';
comment on column t_import_mawb_bonded_delivery.imd_bonded_delivery_date is '横持日';
comment on column t_import_mawb_bonded_delivery.imd_bonded_delivery_departure_time is '横持出発時刻';
comment on column t_import_mawb_bonded_delivery.imd_bonded_delivery_arrival_time is '横持到着時刻';
comment on column t_import_mawb_bonded_delivery.imd_remarks is '備考';
comment on column t_import_mawb_bonded_delivery.imd_id is 'ID';
comment on column t_import_mawb_bonded_delivery.created_datetime is '作成日時';
comment on column t_import_mawb_bonded_delivery.created_by is '作成者';
comment on column t_import_mawb_bonded_delivery.created_program_id is '作成プログラムID';
comment on column t_import_mawb_bonded_delivery.updated_datetime is '更新日時';
comment on column t_import_mawb_bonded_delivery.updated_by is '更新者';
comment on column t_import_mawb_bonded_delivery.updated_program_id is '更新プログラムID';

comment on table m_air_tariff_details is '航空価格表マスタ-詳細';
comment on column m_air_tariff_details.atd_air_tariff_code is '航空価格表コード';
comment on column m_air_tariff_details.atd_item_class is '荷物内容区分:DOX: Document, SPX: Percel';
comment on column m_air_tariff_details.atd_weight is '重量:単位: kg';
comment on column m_air_tariff_details.atd_freight_class is '運賃区分:1: 運賃(kg金額), 2: kg単価, 3: 問合せ';
comment on column m_air_tariff_details.atd_freight is '運賃';
comment on column m_air_tariff_details.atd_unit_price_per_kg is 'kg単価';
comment on column m_air_tariff_details.atd_id is 'ID';
comment on column m_air_tariff_details.created_datetime is '作成日時';
comment on column m_air_tariff_details.created_by is '作成者';
comment on column m_air_tariff_details.created_program_id is '作成プログラムID';
comment on column m_air_tariff_details.updated_datetime is '更新日時';
comment on column m_air_tariff_details.updated_by is '更新者';
comment on column m_air_tariff_details.updated_program_id is '更新プログラムID';

comment on table m_air_tariff is '航空価格表マスタ';
comment on column m_air_tariff.atr_tariff_combined_code is '統合価格表コード';
comment on column m_air_tariff.atr_air_tariff_code is '航空価格表コード';
comment on column m_air_tariff.atr_tariff_type is '価格表種別:[互換用項目]1: 通常価格表, 2: FP価格表';
comment on column m_air_tariff.atr_departure_country_code is '出発国コード:国コード２桁';
comment on column m_air_tariff.atr_departure_airport_code is '出発空港コード:空港を問わない場合: ALL';
comment on column m_air_tariff.atr_departure_province_class is '出発省区分:[互換用項目]';
comment on column m_air_tariff.atr_arrival_country_code is '到着国コード:国コード２桁';
comment on column m_air_tariff.atr_arrival_airport_code is '到着空港コード:空港を問わない場合: ALL';
comment on column m_air_tariff.atr_arrival_province_class is '到着省区分:[互換用項目]';
comment on column m_air_tariff.atr_description is '説明';
comment on column m_air_tariff.atr_is_unusabled is '使用不可フラグ:0: 使用可, 1: 使用不可';
comment on column m_air_tariff.atr_id is 'ID';
comment on column m_air_tariff.created_datetime is '作成日時';
comment on column m_air_tariff.created_by is '作成者';
comment on column m_air_tariff.created_program_id is '作成プログラムID';
comment on column m_air_tariff.updated_datetime is '更新日時';
comment on column m_air_tariff.updated_by is '更新者';
comment on column m_air_tariff.updated_program_id is '更新プログラムID';

comment on table m_service_type is 'サービス種別マスタ';
comment on column m_service_type.sty_service_type is 'サービス種別';
comment on column m_service_type.sty_service_type_name is 'サービス種別名';
comment on column m_service_type.sty_applicable_class is '適用区分:AE: 航空輸出, AI: 航空輸入, SE: 海上輸出, SI: 海上輸入';
comment on column m_service_type.sty_fp_calculation_class is 'FP計算区分:[互換用項目]0: しない, 1: する';
comment on column m_service_type.sty_id is 'ID';
comment on column m_service_type.created_datetime is '作成日時';
comment on column m_service_type.created_by is '作成者';
comment on column m_service_type.created_program_id is '作成プログラムID';
comment on column m_service_type.updated_datetime is '更新日時';
comment on column m_service_type.updated_by is '更新者';
comment on column m_service_type.updated_program_id is '更新プログラムID';

comment on table m_tariff_combined is '統合価格表マスタ';
comment on column m_tariff_combined.trc_tariff_combined_code is '統合価格表コード';
comment on column m_tariff_combined.trc_service_type is 'サービス種別';
comment on column m_tariff_combined.trc_description is '説明';
comment on column m_tariff_combined.trc_is_unusabled is '使用不可フラグ:0: 使用可, 1: 使用不可';
comment on column m_tariff_combined.trc_id is 'ID';
comment on column m_tariff_combined.created_datetime is '作成日時';
comment on column m_tariff_combined.created_by is '作成者';
comment on column m_tariff_combined.created_program_id is '作成プログラムID';
comment on column m_tariff_combined.updated_datetime is '更新日時';
comment on column m_tariff_combined.updated_by is '更新者';
comment on column m_tariff_combined.updated_program_id is '更新プログラムID';

comment on table m_dsp_delivery_class_control is '配送業者マスタ-配送区分制御:[配送管理向け]配送業者毎に有効な配送区分を指定';
comment on column m_dsp_delivery_class_control.dcc_delivery_service_provider_code is '配送業者コード';
comment on column m_dsp_delivery_class_control.dcc_delivery_class is '配送区分';
comment on column m_dsp_delivery_class_control.dcc_is_enabled is '有効区分:0: 無効, 1: 有効';
comment on column m_dsp_delivery_class_control.dcc_id is 'ID';
comment on column m_dsp_delivery_class_control.created_datetime is '作成日時';
comment on column m_dsp_delivery_class_control.created_by is '作成者';
comment on column m_dsp_delivery_class_control.created_program_id is '作成プログラムID';
comment on column m_dsp_delivery_class_control.updated_datetime is '更新日時';
comment on column m_dsp_delivery_class_control.updated_by is '更新者';
comment on column m_dsp_delivery_class_control.updated_program_id is '更新プログラムID';

comment on table t_naccs_code is 'NACCS輸出入者符号データ:NACCS申告控・許可通知データを蓄積する';
comment on column t_naccs_code.ncd_naccs_code is '輸出入者符号:NACCS輸出入者コード';
comment on column t_naccs_code.ncd_name is '輸出入者名';
comment on column t_naccs_code.ncd_postal_code is '郵便番号';
comment on column t_naccs_code.ncd_address_1 is '住所１（都道府県）';
comment on column t_naccs_code.ncd_address_2 is '住所２（市区町村（行政区名））';
comment on column t_naccs_code.ncd_address_3 is '住所３（町域名・番地）';
comment on column t_naccs_code.ncd_address_4 is '住所４（ビル名ほか）';
comment on column t_naccs_code.ncd_tel is '電話番号';
comment on column t_naccs_code.ncd_realtime_account_number is 'リアルタイム口座番号:{銀行コード}{銀行支店コード}{口座番号}';
comment on column t_naccs_code.ncd_id is 'ID';
comment on column t_naccs_code.created_datetime is '作成日時';
comment on column t_naccs_code.created_by is '作成者';
comment on column t_naccs_code.created_program_id is '作成プログラムID';
comment on column t_naccs_code.updated_datetime is '更新日時';
comment on column t_naccs_code.updated_by is '更新者';
comment on column t_naccs_code.updated_program_id is '更新プログラムID';

comment on table t_import_bl_origin is '輸入申告B/Lデータ-オリジナル';
comment on column t_import_bl_origin.ibo_mbl_number is 'M.B/L番号';
comment on column t_import_bl_origin.ibo_mbl_id is 'M.B/L ID';
comment on column t_import_bl_origin.ibo_case_number is '案件番号';
comment on column t_import_bl_origin.ibo_agency_code is '代理店コード';
comment on column t_import_bl_origin.ibo_bl_number is 'B/L番号';
comment on column t_import_bl_origin.ibo_sequential_number is '項番:M.B/L単位の連番';
comment on column t_import_bl_origin.ibo_cfs_case_class is 'CFS案件区分:0: 非CFS案件, 1: CFS案件';
comment on column t_import_bl_origin.ibo_shpr_name_en is '荷送人名（英語）';
comment on column t_import_bl_origin.ibo_shpr_tel_number is '荷送人電話番号';
comment on column t_import_bl_origin.ibo_shpr_address_en is '荷送人住所（英語）';
comment on column t_import_bl_origin.ibo_cnee_tel_number is '荷受人電話番号';
comment on column t_import_bl_origin.ibo_cnee_name_ja is '荷受人名（日本語）';
comment on column t_import_bl_origin.ibo_cnee_name_en is '荷受人名（英語）';
comment on column t_import_bl_origin.ibo_cnee_post_number is '荷受人郵便番号';
comment on column t_import_bl_origin.ibo_cnee_address_ja is '荷受人住所（日本語）';
comment on column t_import_bl_origin.ibo_gross_weight is '重量（KG）';
comment on column t_import_bl_origin.ibo_length is '長さ（CM）';
comment on column t_import_bl_origin.ibo_width is '幅（CM）';
comment on column t_import_bl_origin.ibo_height is '高さ（CM）';
comment on column t_import_bl_origin.ibo_quantity is '申告商品数量';
comment on column t_import_bl_origin.ibo_outer_package_code is '外装コード:包装種類マスタ.包装種類コード';
comment on column t_import_bl_origin.ibo_price_quotation is '建値:インボイス価格条件マスタ.インボイス価格条件コード';
comment on column t_import_bl_origin.ibo_currency_code is '申告通貨コード';
comment on column t_import_bl_origin.ibo_is_realtime_account_used is 'リアルタイム口座利用有無:0: (輸入者のリアルタイム口座を)利用しない, 1: 利用する';
comment on column t_import_bl_origin.ibo_requester_tel_number is '依頼人電話番号';
comment on column t_import_bl_origin.ibo_requester_name is '依頼人名';
comment on column t_import_bl_origin.ibo_requester_post_number is '依頼人郵便番号';
comment on column t_import_bl_origin.ibo_requester_address is '依頼人住所';
comment on column t_import_bl_origin.ibo_payment_class is '支払区分:0: 対象外（代理店払）, 1: 荷受人, 2: 輸入者';
comment on column t_import_bl_origin.ibo_collect_class is '代引有無:0: 元払, 1: 代引';
comment on column t_import_bl_origin.ibo_collect_amount is '代金引換額';
comment on column t_import_bl_origin.ibo_cnee_caution is '配達注意事項';
comment on column t_import_bl_origin.ibo_cnee_remarks is '顧客備考';
comment on column t_import_bl_origin.ibo_transport_location_identification is '運送場所識別:７次NACCS追加項目';
comment on column t_import_bl_origin.ibo_transport_location_post_number is '運送場所郵便番号:７次NACCS追加項目';
comment on column t_import_bl_origin.ibo_transport_location_address_1 is '運送場所住所１（都道府県）:７次NACCS追加項目';
comment on column t_import_bl_origin.ibo_transport_location_address_2 is '運送場所住所２（市区町村）:７次NACCS追加項目';
comment on column t_import_bl_origin.ibo_transport_location_address_3 is '運送場所住所３（町域・番地）:７次NACCS追加項目';
comment on column t_import_bl_origin.ibo_transport_location_address_4 is '運送場所住所４（建物名ほか）:７次NACCS追加項目';
comment on column t_import_bl_origin.ibo_name_identification is '名称等識別:７次NACCS追加項目';
comment on column t_import_bl_origin.ibo_transport_location_name is '運送場所名:７次NACCS追加項目';
comment on column t_import_bl_origin.ibo_transport_location_tel_number is '運送場所電話番号:７次NACCS追加項目';
comment on column t_import_bl_origin.ibo_ec_goods_identification is '通販貨物等識別:７次NACCS追加項目';
comment on column t_import_bl_origin.ibo_platform_code is 'プラットフォーム等コード:７次NACCS追加項目';
comment on column t_import_bl_origin.ibo_platform_name is 'プラットフォーム名等:７次NACCS追加項目';
comment on column t_import_bl_origin.ibo_origin_code1 is '原産地コード1';
comment on column t_import_bl_origin.ibo_goods_name1 is '品名1（英語）';
comment on column t_import_bl_origin.ibo_material1 is '材質1（英語）';
comment on column t_import_bl_origin.ibo_quantity1 is '数量1';
comment on column t_import_bl_origin.ibo_price1 is '単価1';
comment on column t_import_bl_origin.ibo_origin_code2 is '原産地コード2';
comment on column t_import_bl_origin.ibo_goods_name2 is '品名2（英語）';
comment on column t_import_bl_origin.ibo_material2 is '材質2（英語）';
comment on column t_import_bl_origin.ibo_quantity2 is '数量2';
comment on column t_import_bl_origin.ibo_price2 is '単価2';
comment on column t_import_bl_origin.ibo_origin_code3 is '原産地コード3';
comment on column t_import_bl_origin.ibo_goods_name3 is '品名3（英語）';
comment on column t_import_bl_origin.ibo_material3 is '材質3（英語）';
comment on column t_import_bl_origin.ibo_quantity3 is '数量3';
comment on column t_import_bl_origin.ibo_price3 is '単価3';
comment on column t_import_bl_origin.ibo_origin_code4 is '原産地コード4';
comment on column t_import_bl_origin.ibo_goods_name4 is '品名4（英語）';
comment on column t_import_bl_origin.ibo_material4 is '材質4（英語）';
comment on column t_import_bl_origin.ibo_quantity4 is '数量4';
comment on column t_import_bl_origin.ibo_price4 is '単価4';
comment on column t_import_bl_origin.ibo_origin_code5 is '原産地コード5';
comment on column t_import_bl_origin.ibo_goods_name5 is '品名5（英語）';
comment on column t_import_bl_origin.ibo_material5 is '材質5（英語）';
comment on column t_import_bl_origin.ibo_quantity5 is '数量5';
comment on column t_import_bl_origin.ibo_price5 is '単価5';
comment on column t_import_bl_origin.ibo_origin_code6 is '原産地コード6';
comment on column t_import_bl_origin.ibo_goods_name6 is '品名6（英語）';
comment on column t_import_bl_origin.ibo_material6 is '材質6（英語）';
comment on column t_import_bl_origin.ibo_quantity6 is '数量6';
comment on column t_import_bl_origin.ibo_price6 is '単価6';
comment on column t_import_bl_origin.ibo_origin_code7 is '原産地コード7';
comment on column t_import_bl_origin.ibo_goods_name7 is '品名7（英語）';
comment on column t_import_bl_origin.ibo_material7 is '材質7（英語）';
comment on column t_import_bl_origin.ibo_quantity7 is '数量7';
comment on column t_import_bl_origin.ibo_price7 is '単価7';
comment on column t_import_bl_origin.ibo_origin_code8 is '原産地コード8';
comment on column t_import_bl_origin.ibo_goods_name8 is '品名8（英語）';
comment on column t_import_bl_origin.ibo_material8 is '材質8（英語）';
comment on column t_import_bl_origin.ibo_quantity8 is '数量8';
comment on column t_import_bl_origin.ibo_price8 is '単価8';
comment on column t_import_bl_origin.ibo_origin_code9 is '原産地コード9';
comment on column t_import_bl_origin.ibo_goods_name9 is '品名9（英語）';
comment on column t_import_bl_origin.ibo_material9 is '材質9（英語）';
comment on column t_import_bl_origin.ibo_quantity9 is '数量9';
comment on column t_import_bl_origin.ibo_price9 is '単価9';
comment on column t_import_bl_origin.ibo_origin_code10 is '原産地コード10';
comment on column t_import_bl_origin.ibo_goods_name10 is '品名10（英語）';
comment on column t_import_bl_origin.ibo_material10 is '材質10（英語）';
comment on column t_import_bl_origin.ibo_quantity10 is '数量10';
comment on column t_import_bl_origin.ibo_price10 is '単価10';
comment on column t_import_bl_origin.ibo_origin_code11 is '原産地コード11';
comment on column t_import_bl_origin.ibo_goods_name11 is '品名11（英語）';
comment on column t_import_bl_origin.ibo_material11 is '材質11（英語）';
comment on column t_import_bl_origin.ibo_quantity11 is '数量11';
comment on column t_import_bl_origin.ibo_price11 is '単価11';
comment on column t_import_bl_origin.ibo_origin_code12 is '原産地コード12';
comment on column t_import_bl_origin.ibo_goods_name12 is '品名12（英語）';
comment on column t_import_bl_origin.ibo_material12 is '材質12（英語）';
comment on column t_import_bl_origin.ibo_quantity12 is '数量12';
comment on column t_import_bl_origin.ibo_price12 is '単価12';
comment on column t_import_bl_origin.ibo_origin_code13 is '原産地コード13';
comment on column t_import_bl_origin.ibo_goods_name13 is '品名13（英語）';
comment on column t_import_bl_origin.ibo_material13 is '材質13（英語）';
comment on column t_import_bl_origin.ibo_quantity13 is '数量13';
comment on column t_import_bl_origin.ibo_price13 is '単価13';
comment on column t_import_bl_origin.ibo_origin_code14 is '原産地コード14';
comment on column t_import_bl_origin.ibo_goods_name14 is '品名14（英語）';
comment on column t_import_bl_origin.ibo_material14 is '材質14（英語）';
comment on column t_import_bl_origin.ibo_quantity14 is '数量14';
comment on column t_import_bl_origin.ibo_price14 is '単価14';
comment on column t_import_bl_origin.ibo_origin_code15 is '原産地コード15';
comment on column t_import_bl_origin.ibo_goods_name15 is '品名15（英語）';
comment on column t_import_bl_origin.ibo_material15 is '材質15（英語）';
comment on column t_import_bl_origin.ibo_quantity15 is '数量15';
comment on column t_import_bl_origin.ibo_price15 is '単価15';
comment on column t_import_bl_origin.ibo_origin_code16 is '原産地コード16';
comment on column t_import_bl_origin.ibo_goods_name16 is '品名16（英語）';
comment on column t_import_bl_origin.ibo_material16 is '材質16（英語）';
comment on column t_import_bl_origin.ibo_quantity16 is '数量16';
comment on column t_import_bl_origin.ibo_price16 is '単価16';
comment on column t_import_bl_origin.ibo_origin_code17 is '原産地コード17';
comment on column t_import_bl_origin.ibo_goods_name17 is '品名17（英語）';
comment on column t_import_bl_origin.ibo_material17 is '材質17（英語）';
comment on column t_import_bl_origin.ibo_quantity17 is '数量17';
comment on column t_import_bl_origin.ibo_price17 is '単価17';
comment on column t_import_bl_origin.ibo_origin_code18 is '原産地コード18';
comment on column t_import_bl_origin.ibo_goods_name18 is '品名18（英語）';
comment on column t_import_bl_origin.ibo_material18 is '材質18（英語）';
comment on column t_import_bl_origin.ibo_quantity18 is '数量18';
comment on column t_import_bl_origin.ibo_price18 is '単価18';
comment on column t_import_bl_origin.ibo_origin_code19 is '原産地コード19';
comment on column t_import_bl_origin.ibo_goods_name19 is '品名19（英語）';
comment on column t_import_bl_origin.ibo_material19 is '材質19（英語）';
comment on column t_import_bl_origin.ibo_quantity19 is '数量19';
comment on column t_import_bl_origin.ibo_price19 is '単価19';
comment on column t_import_bl_origin.ibo_origin_code20 is '原産地コード20';
comment on column t_import_bl_origin.ibo_goods_name20 is '品名20（英語）';
comment on column t_import_bl_origin.ibo_material20 is '材質20（英語）';
comment on column t_import_bl_origin.ibo_quantity20 is '数量20';
comment on column t_import_bl_origin.ibo_price20 is '単価20';
comment on column t_import_bl_origin.ibo_id is 'ID';
comment on column t_import_bl_origin.created_datetime is '作成日時';
comment on column t_import_bl_origin.created_by is '作成者';
comment on column t_import_bl_origin.created_program_id is '作成プログラムID';
comment on column t_import_bl_origin.updated_datetime is '更新日時';
comment on column t_import_bl_origin.updated_by is '更新者';
comment on column t_import_bl_origin.updated_program_id is '更新プログラムID';

comment on table t_import_mbl_container is '輸入M.B/Lデータ-コンテナ情報';
comment on column t_import_mbl_container.smc_mbl_number is 'M.B/L番号';
comment on column t_import_mbl_container.smc_ism_id is 'M.B/L ID';
comment on column t_import_mbl_container.smc_case_number is '案件番号';
comment on column t_import_mbl_container.smc_row_number is '行番号';
comment on column t_import_mbl_container.smc_container_type is 'コンテナ種別:コンテナ形式マスタ.コンテナ形式コード';
comment on column t_import_mbl_container.smc_container_number is 'コンテナ番号';
comment on column t_import_mbl_container.smc_seal_number is 'シール番号';
comment on column t_import_mbl_container.smc_quantity is '個数';
comment on column t_import_mbl_container.smc_weight is '重量:単位: kg';
comment on column t_import_mbl_container.smc_volume is '容積:単位: m3';
comment on column t_import_mbl_container.smc_container_pickup_date is 'コンテナ引取日';
comment on column t_import_mbl_container.smc_id is 'ID';
comment on column t_import_mbl_container.created_datetime is '作成日時';
comment on column t_import_mbl_container.created_by is '作成者';
comment on column t_import_mbl_container.created_program_id is '作成プログラムID';
comment on column t_import_mbl_container.updated_datetime is '更新日時';
comment on column t_import_mbl_container.updated_by is '更新者';
comment on column t_import_mbl_container.updated_program_id is '更新プログラムID';

comment on table t_import_mbl_file is '輸入M.B/Lデータ-ファイル';
comment on column t_import_mbl_file.isf_mbl_number is 'M.B/L番号';
comment on column t_import_mbl_file.isf_ism_id is 'M.B/L ID';
comment on column t_import_mbl_file.isf_case_number is '案件番号';
comment on column t_import_mbl_file.isf_file_class is 'ファイル種別';
comment on column t_import_mbl_file.isf_row_number is '行番号:M.B/L ID, ファイル種別単位の連番';
comment on column t_import_mbl_file.isf_file_name is 'ファイル名:拡張子を除く';
comment on column t_import_mbl_file.isf_file_extension is 'ファイル拡張子';
comment on column t_import_mbl_file.isf_file_data is 'ファイルデータ';
comment on column t_import_mbl_file.isf_id is 'ID';
comment on column t_import_mbl_file.created_datetime is '作成日時';
comment on column t_import_mbl_file.created_by is '作成者';
comment on column t_import_mbl_file.created_program_id is '作成プログラムID';
comment on column t_import_mbl_file.updated_datetime is '更新日時';
comment on column t_import_mbl_file.updated_by is '更新者';
comment on column t_import_mbl_file.updated_program_id is '更新プログラムID';

comment on table t_import_awb_origin is '輸入申告AWBデータ-オリジナル';
comment on column t_import_awb_origin.iao_mawb_number is 'MAWB番号';
comment on column t_import_awb_origin.iao_mawb_id is 'MAWB ID';
comment on column t_import_awb_origin.iao_case_number is '案件番号';
comment on column t_import_awb_origin.iao_agency_code is '代理店コード';
comment on column t_import_awb_origin.iao_awb_number is 'AWB番号';
comment on column t_import_awb_origin.iao_sequential_number is '項番:MAWB単位の連番';
comment on column t_import_awb_origin.iao_shpr_name_en is '荷送人名（英語）';
comment on column t_import_awb_origin.iao_shpr_tel_number is '荷送人電話番号';
comment on column t_import_awb_origin.iao_shpr_address_en is '荷送人住所（英語）';
comment on column t_import_awb_origin.iao_cnee_tel_number is '荷受人電話番号';
comment on column t_import_awb_origin.iao_cnee_name_ja is '荷受人名（日本語）';
comment on column t_import_awb_origin.iao_cnee_name_en is '荷受人名（英語）';
comment on column t_import_awb_origin.iao_cnee_post_number is '荷受人郵便番号';
comment on column t_import_awb_origin.iao_cnee_address_ja is '荷受人住所（日本語）';
comment on column t_import_awb_origin.iao_gross_weight is '重量（KG）';
comment on column t_import_awb_origin.iao_length is '長さ（CM）';
comment on column t_import_awb_origin.iao_width is '幅（CM）';
comment on column t_import_awb_origin.iao_height is '高さ（CM）';
comment on column t_import_awb_origin.iao_quantity is '申告商品数量';
comment on column t_import_awb_origin.iao_outer_package_code is '外装コード:包装種類マスタ.包装種類コード';
comment on column t_import_awb_origin.iao_price_quotation is '建値:インボイス価格条件マスタ.インボイス価格条件コード';
comment on column t_import_awb_origin.iao_currency_code is '申告通貨コード';
comment on column t_import_awb_origin.iao_is_realtime_account_used is 'リアルタイム口座利用有無:0: (輸入者のリアルタイム口座を)利用しない, 1: 利用する';
comment on column t_import_awb_origin.iao_requester_tel_number is '依頼人電話番号';
comment on column t_import_awb_origin.iao_requester_name is '依頼人名';
comment on column t_import_awb_origin.iao_requester_post_number is '依頼人郵便番号';
comment on column t_import_awb_origin.iao_requester_address is '依頼人住所';
comment on column t_import_awb_origin.iao_payment_class is '支払区分:0: 対象外（代理店払）, 1: 荷受人, 2: 輸入者';
comment on column t_import_awb_origin.iao_collect_class is '代引有無:0: 元払, 1: 代引';
comment on column t_import_awb_origin.iao_collect_amount is '代金引換額';
comment on column t_import_awb_origin.iao_cnee_caution is '配達注意事項';
comment on column t_import_awb_origin.iao_cnee_remarks is '顧客備考';
comment on column t_import_awb_origin.iao_transport_location_identification is '運送場所識別:７次NACCS追加項目';
comment on column t_import_awb_origin.iao_transport_location_post_number is '運送場所郵便番号:７次NACCS追加項目';
comment on column t_import_awb_origin.iao_transport_location_address_1 is '運送場所住所１（都道府県）:７次NACCS追加項目';
comment on column t_import_awb_origin.iao_transport_location_address_2 is '運送場所住所２（市区町村）:７次NACCS追加項目';
comment on column t_import_awb_origin.iao_transport_location_address_3 is '運送場所住所３（町域・番地）:７次NACCS追加項目';
comment on column t_import_awb_origin.iao_transport_location_address_4 is '運送場所住所４（建物名ほか）:７次NACCS追加項目';
comment on column t_import_awb_origin.iao_name_identification is '名称等識別:７次NACCS追加項目';
comment on column t_import_awb_origin.iao_transport_location_name is '運送場所名:７次NACCS追加項目';
comment on column t_import_awb_origin.iao_transport_location_tel_number is '運送場所電話番号:７次NACCS追加項目';
comment on column t_import_awb_origin.iao_ec_goods_identification is '通販貨物等識別:７次NACCS追加項目';
comment on column t_import_awb_origin.iao_platform_code is 'プラットフォーム等コード:７次NACCS追加項目';
comment on column t_import_awb_origin.iao_platform_name is 'プラットフォーム名等:７次NACCS追加項目';
comment on column t_import_awb_origin.iao_origin_code1 is '原産地コード1';
comment on column t_import_awb_origin.iao_goods_name1 is '品名1（英語）';
comment on column t_import_awb_origin.iao_material1 is '材質1（英語）';
comment on column t_import_awb_origin.iao_quantity1 is '数量1';
comment on column t_import_awb_origin.iao_price1 is '単価1';
comment on column t_import_awb_origin.iao_origin_code2 is '原産地コード2';
comment on column t_import_awb_origin.iao_goods_name2 is '品名2（英語）';
comment on column t_import_awb_origin.iao_material2 is '材質2（英語）';
comment on column t_import_awb_origin.iao_quantity2 is '数量2';
comment on column t_import_awb_origin.iao_price2 is '単価2';
comment on column t_import_awb_origin.iao_origin_code3 is '原産地コード3';
comment on column t_import_awb_origin.iao_goods_name3 is '品名3（英語）';
comment on column t_import_awb_origin.iao_material3 is '材質3（英語）';
comment on column t_import_awb_origin.iao_quantity3 is '数量3';
comment on column t_import_awb_origin.iao_price3 is '単価3';
comment on column t_import_awb_origin.iao_origin_code4 is '原産地コード4';
comment on column t_import_awb_origin.iao_goods_name4 is '品名4（英語）';
comment on column t_import_awb_origin.iao_material4 is '材質4（英語）';
comment on column t_import_awb_origin.iao_quantity4 is '数量4';
comment on column t_import_awb_origin.iao_price4 is '単価4';
comment on column t_import_awb_origin.iao_origin_code5 is '原産地コード5';
comment on column t_import_awb_origin.iao_goods_name5 is '品名5（英語）';
comment on column t_import_awb_origin.iao_material5 is '材質5（英語）';
comment on column t_import_awb_origin.iao_quantity5 is '数量5';
comment on column t_import_awb_origin.iao_price5 is '単価5';
comment on column t_import_awb_origin.iao_origin_code6 is '原産地コード6';
comment on column t_import_awb_origin.iao_goods_name6 is '品名6（英語）';
comment on column t_import_awb_origin.iao_material6 is '材質6（英語）';
comment on column t_import_awb_origin.iao_quantity6 is '数量6';
comment on column t_import_awb_origin.iao_price6 is '単価6';
comment on column t_import_awb_origin.iao_origin_code7 is '原産地コード7';
comment on column t_import_awb_origin.iao_goods_name7 is '品名7（英語）';
comment on column t_import_awb_origin.iao_material7 is '材質7（英語）';
comment on column t_import_awb_origin.iao_quantity7 is '数量7';
comment on column t_import_awb_origin.iao_price7 is '単価7';
comment on column t_import_awb_origin.iao_origin_code8 is '原産地コード8';
comment on column t_import_awb_origin.iao_goods_name8 is '品名8（英語）';
comment on column t_import_awb_origin.iao_material8 is '材質8（英語）';
comment on column t_import_awb_origin.iao_quantity8 is '数量8';
comment on column t_import_awb_origin.iao_price8 is '単価8';
comment on column t_import_awb_origin.iao_origin_code9 is '原産地コード9';
comment on column t_import_awb_origin.iao_goods_name9 is '品名9（英語）';
comment on column t_import_awb_origin.iao_material9 is '材質9（英語）';
comment on column t_import_awb_origin.iao_quantity9 is '数量9';
comment on column t_import_awb_origin.iao_price9 is '単価9';
comment on column t_import_awb_origin.iao_origin_code10 is '原産地コード10';
comment on column t_import_awb_origin.iao_goods_name10 is '品名10（英語）';
comment on column t_import_awb_origin.iao_material10 is '材質10（英語）';
comment on column t_import_awb_origin.iao_quantity10 is '数量10';
comment on column t_import_awb_origin.iao_price10 is '単価10';
comment on column t_import_awb_origin.iao_origin_code11 is '原産地コード11';
comment on column t_import_awb_origin.iao_goods_name11 is '品名11（英語）';
comment on column t_import_awb_origin.iao_material11 is '材質11（英語）';
comment on column t_import_awb_origin.iao_quantity11 is '数量11';
comment on column t_import_awb_origin.iao_price11 is '単価11';
comment on column t_import_awb_origin.iao_origin_code12 is '原産地コード12';
comment on column t_import_awb_origin.iao_goods_name12 is '品名12（英語）';
comment on column t_import_awb_origin.iao_material12 is '材質12（英語）';
comment on column t_import_awb_origin.iao_quantity12 is '数量12';
comment on column t_import_awb_origin.iao_price12 is '単価12';
comment on column t_import_awb_origin.iao_origin_code13 is '原産地コード13';
comment on column t_import_awb_origin.iao_goods_name13 is '品名13（英語）';
comment on column t_import_awb_origin.iao_material13 is '材質13（英語）';
comment on column t_import_awb_origin.iao_quantity13 is '数量13';
comment on column t_import_awb_origin.iao_price13 is '単価13';
comment on column t_import_awb_origin.iao_origin_code14 is '原産地コード14';
comment on column t_import_awb_origin.iao_goods_name14 is '品名14（英語）';
comment on column t_import_awb_origin.iao_material14 is '材質14（英語）';
comment on column t_import_awb_origin.iao_quantity14 is '数量14';
comment on column t_import_awb_origin.iao_price14 is '単価14';
comment on column t_import_awb_origin.iao_origin_code15 is '原産地コード15';
comment on column t_import_awb_origin.iao_goods_name15 is '品名15（英語）';
comment on column t_import_awb_origin.iao_material15 is '材質15（英語）';
comment on column t_import_awb_origin.iao_quantity15 is '数量15';
comment on column t_import_awb_origin.iao_price15 is '単価15';
comment on column t_import_awb_origin.iao_origin_code16 is '原産地コード16';
comment on column t_import_awb_origin.iao_goods_name16 is '品名16（英語）';
comment on column t_import_awb_origin.iao_material16 is '材質16（英語）';
comment on column t_import_awb_origin.iao_quantity16 is '数量16';
comment on column t_import_awb_origin.iao_price16 is '単価16';
comment on column t_import_awb_origin.iao_origin_code17 is '原産地コード17';
comment on column t_import_awb_origin.iao_goods_name17 is '品名17（英語）';
comment on column t_import_awb_origin.iao_material17 is '材質17（英語）';
comment on column t_import_awb_origin.iao_quantity17 is '数量17';
comment on column t_import_awb_origin.iao_price17 is '単価17';
comment on column t_import_awb_origin.iao_origin_code18 is '原産地コード18';
comment on column t_import_awb_origin.iao_goods_name18 is '品名18（英語）';
comment on column t_import_awb_origin.iao_material18 is '材質18（英語）';
comment on column t_import_awb_origin.iao_quantity18 is '数量18';
comment on column t_import_awb_origin.iao_price18 is '単価18';
comment on column t_import_awb_origin.iao_origin_code19 is '原産地コード19';
comment on column t_import_awb_origin.iao_goods_name19 is '品名19（英語）';
comment on column t_import_awb_origin.iao_material19 is '材質19（英語）';
comment on column t_import_awb_origin.iao_quantity19 is '数量19';
comment on column t_import_awb_origin.iao_price19 is '単価19';
comment on column t_import_awb_origin.iao_origin_code20 is '原産地コード20';
comment on column t_import_awb_origin.iao_goods_name20 is '品名20（英語）';
comment on column t_import_awb_origin.iao_material20 is '材質20（英語）';
comment on column t_import_awb_origin.iao_quantity20 is '数量20';
comment on column t_import_awb_origin.iao_price20 is '単価20';
comment on column t_import_awb_origin.iao_id is 'ID';
comment on column t_import_awb_origin.created_datetime is '作成日時';
comment on column t_import_awb_origin.created_by is '作成者';
comment on column t_import_awb_origin.created_program_id is '作成プログラムID';
comment on column t_import_awb_origin.updated_datetime is '更新日時';
comment on column t_import_awb_origin.updated_by is '更新者';
comment on column t_import_awb_origin.updated_program_id is '更新プログラムID';

comment on table t_import_mbl is '輸入M.B/Lデータ';
comment on column t_import_mbl.ism_mbl_number is 'M.B/L番号';
comment on column t_import_mbl.ism_case_number is '案件番号';
comment on column t_import_mbl.ism_agency_code is '代理店コード';
comment on column t_import_mbl.ism_customs_broker_code is '通関業者コード';
comment on column t_import_mbl.ism_bonded_warehouse_code is '蔵置場コード';
comment on column t_import_mbl.ism_departure_date is '出港日';
comment on column t_import_mbl.ism_arrival_date is '入港日';
comment on column t_import_mbl.ism_expected_arrival_date is '入港予定日';
comment on column t_import_mbl.ism_departure_port_code is '出発港コード';
comment on column t_import_mbl.ism_arrival_port_code is '到着港コード';
comment on column t_import_mbl.ism_main_vessel_code is '本船コード';
comment on column t_import_mbl.ism_main_vessel is '本船名';
comment on column t_import_mbl.ism_voyage_number is '航海番号';
comment on column t_import_mbl.ism_call_sign is 'CALL SIGN';
comment on column t_import_mbl.ism_transport_type is '輸送形態:FCL, LCL';
comment on column t_import_mbl.ism_case_class is '案件区分:SP, GE';
comment on column t_import_mbl.ism_transaction_type is '取引形態:B2B, B2C';
comment on column t_import_mbl.ism_total_weight_of_naccs is 'NACCS総重量:単位: kg';
comment on column t_import_mbl.ism_outer_package_count is '外装個数';
comment on column t_import_mbl.ism_outer_package_code is '外装荷姿コード:包装種類マスタ.包装種類コード';
comment on column t_import_mbl.ism_outer_package_remarks is '外装備考';
comment on column t_import_mbl.ism_edi_status_code is 'EDI実行状態コード:国内配送業者へのEDI連携';
comment on column t_import_mbl.ism_edi_status is 'EDI実行状態:国内配送業者へのEDI連携';
comment on column t_import_mbl.ism_declaration_expected_date is '申告予定日';
comment on column t_import_mbl.ism_permit_wish_date is '許可希望日';
comment on column t_import_mbl.ism_tokai_work_request_class is '東海作業依頼区分:0: なし, 1: あり';
comment on column t_import_mbl.ism_container_pickup_yard is 'コンテナ引取先ヤード';
comment on column t_import_mbl.ism_drayage_carrier_code is 'ドレージ業者コード';
comment on column t_import_mbl.ism_drayage_carrier is 'ドレージ業者';
comment on column t_import_mbl.ism_pki_completed is 'PKI済フラグ:0: 未, 1: 済';
comment on column t_import_mbl.ism_rss_completed is 'RSS済フラグ:0: 未, 1: 済, 2: 不要';
comment on column t_import_mbl.ism_blanket_number is '包括番号:包括保税運送承認番号';
comment on column t_import_mbl.ism_individual_blanket_number is '個別包括番号:包括保税運送承認番号';
comment on column t_import_mbl.ism_olc_completed is 'OLC済フラグ:0: 未, 1: 済, 2: 不要';
comment on column t_import_mbl.ism_is_bond_matching_pending is '保税突合保留フラグ:0: 非保留, 1: 保留';
comment on column t_import_mbl.ism_is_surrendered is 'サレンダー済フラグ:0: 未, 1: 済';
comment on column t_import_mbl.ism_devanning_datetime is 'デバン日時';
comment on column t_import_mbl.ism_bia_remarks_code is 'BIA備考コード';
comment on column t_import_mbl.ism_bia_remarks is 'BIA備考';
comment on column t_import_mbl.ism_an_shipline_status_code is 'A/N（船社）状態コード';
comment on column t_import_mbl.ism_an_shipline_status is 'A/N（船社）状態';
comment on column t_import_mbl.ism_customs_documents_printed is '通関書類印刷済:0: 未, 1: 済';
comment on column t_import_mbl.ism_ic_creation_status_code is 'IC作成状況コード';
comment on column t_import_mbl.ism_ic_creation_status is 'IC作成状況';
comment on column t_import_mbl.ism_ic_completed is 'IC申告済フラグ:0: 未, 1: 済';
comment on column t_import_mbl.ism_mic_creation_status_code is 'MIC作成状況コード';
comment on column t_import_mbl.ism_mic_creation_status is 'MIC作成状況';
comment on column t_import_mbl.ism_mic_completed is 'MIC申告済フラグ:0: 未, 1: 済';
comment on column t_import_mbl.ism_customs_office_staff_code is '通関事務担当者コード';
comment on column t_import_mbl.ism_customs_office_staff_name is '通関事務担当者名';
comment on column t_import_mbl.ism_customs_specialist_code is '通関士コード';
comment on column t_import_mbl.ism_customs_specialist_name is '通関士名';
comment on column t_import_mbl.ism_customs_completion_time is '通関申告完了時刻';
comment on column t_import_mbl.ism_case_completed is 'END済フラグ:0: 未END, 1: END';
comment on column t_import_mbl.ism_arrival_notice_freight is 'A/N運賃';
comment on column t_import_mbl.ism_freight_allocation_executed_datetime is '運賃按分最終実行日時';
comment on column t_import_mbl.ism_freight_allocation_executed_by is '運賃按分最終実行者';
comment on column t_import_mbl.ism_note is '備考';
comment on column t_import_mbl.ism_canceled is 'キャンセル済フラグ:0: 非キャンセル, 1: キャンセル';
comment on column t_import_mbl.ism_cancellation_reason is 'キャンセル理由';
comment on column t_import_mbl.ism_canceled_datetime is 'キャンセル日時';
comment on column t_import_mbl.ism_canceled_by is 'キャンセル実行者';
comment on column t_import_mbl.ism_hold_reason_code is 'HOLD理由コード';
comment on column t_import_mbl.ism_hold_reason is 'HOLD理由名';
comment on column t_import_mbl.ism_overseas_work_and_freight_return is '海外作業・運賃返却フラグ:0: 無, 1: 有';
comment on column t_import_mbl.ism_is_outside_create_data is '外部連携データフラグ:0: 基幹, 1: 基幹以外';
comment on column t_import_mbl.ism_id is 'ID';
comment on column t_import_mbl.created_datetime is '作成日時';
comment on column t_import_mbl.created_by is '作成者';
comment on column t_import_mbl.created_program_id is '作成プログラムID';
comment on column t_import_mbl.updated_datetime is '更新日時';
comment on column t_import_mbl.updated_by is '更新者';
comment on column t_import_mbl.updated_program_id is '更新プログラムID';

comment on table m_customs_broker is '通関業者マスタ';
comment on column m_customs_broker.cbr_customs_broker_code is '通関業者コード';
comment on column m_customs_broker.cbr_customs_broker_name is '通関業者名';
comment on column m_customs_broker.cbr_naccs_user_code is 'NACCS利用者コード';
comment on column m_customs_broker.cbr_own_company_class is '自社区分:0: 非自社, 1: 自社';
comment on column m_customs_broker.cbr_is_hidden is '非表示フラグ:0: 表示, 1: 非表示';
comment on column m_customs_broker.cbr_id is 'ID';
comment on column m_customs_broker.created_datetime is '作成日時';
comment on column m_customs_broker.created_by is '作成者';
comment on column m_customs_broker.created_program_id is '作成プログラムID';
comment on column m_customs_broker.updated_datetime is '更新日時';
comment on column m_customs_broker.updated_by is '更新者';
comment on column m_customs_broker.updated_program_id is '更新プログラムID';

comment on table t_import_mawb_file is '輸入MAWBデータ-ファイル';
comment on column t_import_mawb_file.imf_mawb_number is 'MAWB番号';
comment on column t_import_mawb_file.imf_ima_id is 'MAWB ID';
comment on column t_import_mawb_file.imf_case_number is '案件番号';
comment on column t_import_mawb_file.imf_file_class is 'ファイル種別';
comment on column t_import_mawb_file.imf_row_number is '行番号:MAWB ID, ファイル種別単位の連番';
comment on column t_import_mawb_file.imf_file_name is 'ファイル名:拡張子を除く';
comment on column t_import_mawb_file.imf_file_extension is 'ファイル拡張子';
comment on column t_import_mawb_file.imf_file_data is 'ファイルデータ';
comment on column t_import_mawb_file.imf_id is 'ID';
comment on column t_import_mawb_file.created_datetime is '作成日時';
comment on column t_import_mawb_file.created_by is '作成者';
comment on column t_import_mawb_file.created_program_id is '作成プログラムID';
comment on column t_import_mawb_file.updated_datetime is '更新日時';
comment on column t_import_mawb_file.updated_by is '更新者';
comment on column t_import_mawb_file.updated_program_id is '更新プログラムID';

comment on table m_delivery_service_provider is '配送業者マスタ';
comment on column m_delivery_service_provider.dsp_delivery_service_provider_code is '配送業者コード';
comment on column m_delivery_service_provider.dsp_delivery_service_provider_name is '配送業者名';
comment on column m_delivery_service_provider.dsp_postal_code is '郵便番号';
comment on column m_delivery_service_provider.dsp_address_1 is '住所１:都道府県・市区町村・町域番地';
comment on column m_delivery_service_provider.dsp_address_2 is '住所２:建物名ほか';
comment on column m_delivery_service_provider.dsp_tel is '電話番号';
comment on column m_delivery_service_provider.dsp_fax is 'FAX番号';
comment on column m_delivery_service_provider.dsp_is_hidden is '非表示フラグ:0: 表示, 1: 非表示';
comment on column m_delivery_service_provider.dsp_id is 'ID';
comment on column m_delivery_service_provider.created_datetime is '作成日時';
comment on column m_delivery_service_provider.created_by is '作成者';
comment on column m_delivery_service_provider.created_program_id is '作成プログラムID';
comment on column m_delivery_service_provider.updated_datetime is '更新日時';
comment on column m_delivery_service_provider.updated_by is '更新者';
comment on column m_delivery_service_provider.updated_program_id is '更新プログラムID';

comment on table m_user is 'ユーザーマスタ';
comment on column m_user.usr_user_code is 'ユーザーコード';
comment on column m_user.usr_last_name is 'ユーザー姓';
comment on column m_user.usr_first_name is 'ユーザー名';
comment on column m_user.usr_password is 'パスワード';
comment on column m_user.usr_menu_group_code is 'メニューグループコード';
comment on column m_user.usr_employee_code is '社員コード';
comment on column m_user.usr_id is 'ID';
comment on column m_user.created_datetime is '作成日時';
comment on column m_user.created_by is '作成者';
comment on column m_user.created_program_id is '作成プログラムID';
comment on column m_user.updated_datetime is '更新日時';
comment on column m_user.updated_by is '更新者';
comment on column m_user.updated_program_id is '更新プログラムID';

comment on table m_menu_group_detail is 'メニューグループ詳細マスタ';
comment on column m_menu_group_detail.mgd_menu_group_code is 'メニューグループコード';
comment on column m_menu_group_detail.mgd_menu_code is 'メニューコード';
comment on column m_menu_group_detail.mgd_id is 'ID';
comment on column m_menu_group_detail.created_datetime is '作成日時';
comment on column m_menu_group_detail.created_by is '作成者';
comment on column m_menu_group_detail.created_program_id is '作成プログラムID';
comment on column m_menu_group_detail.updated_datetime is '更新日時';
comment on column m_menu_group_detail.updated_by is '更新者';
comment on column m_menu_group_detail.updated_program_id is '更新プログラムID';

comment on table m_menu_group is 'メニューグループマスタ';
comment on column m_menu_group.mgr_menu_group_code is 'メニューグループコード';
comment on column m_menu_group.mgr_menu_group_name is 'メニューグループ名';
comment on column m_menu_group.mgr_id is 'ID';
comment on column m_menu_group.created_datetime is '作成日時';
comment on column m_menu_group.created_by is '作成者';
comment on column m_menu_group.created_program_id is '作成プログラムID';
comment on column m_menu_group.updated_datetime is '更新日時';
comment on column m_menu_group.updated_by is '更新者';
comment on column m_menu_group.updated_program_id is '更新プログラムID';

comment on table m_system_menu is 'システムメニューマスタ';
comment on column m_system_menu.sym_menu_code is 'メニューコード';
comment on column m_system_menu.sym_menu_pointer_code is 'メニューポインタコード';
comment on column m_system_menu.sym_side_menu_visibility is 'サイドメニュー表示フラグ:0: 表示しない, 1: 表示する';
comment on column m_system_menu.sym_menu_name is 'メニュー名';
comment on column m_system_menu.sym_screen_code is '画面コード';
comment on column m_system_menu.sym_id is 'ID';
comment on column m_system_menu.created_datetime is '作成日時';
comment on column m_system_menu.created_by is '作成者';
comment on column m_system_menu.created_program_id is '作成プログラムID';
comment on column m_system_menu.updated_datetime is '更新日時';
comment on column m_system_menu.updated_by is '更新者';
comment on column m_system_menu.updated_program_id is '更新プログラムID';

comment on table t_import_mawb is '輸入MAWBデータ';
comment on column t_import_mawb.ima_mawb_number is 'MAWB番号';
comment on column t_import_mawb.ima_case_number is '案件番号';
comment on column t_import_mawb.ima_agency_code is '代理店コード';
comment on column t_import_mawb.ima_customs_broker_code is '通関業者コード';
comment on column t_import_mawb.ima_bonded_warehouse_code is '蔵置場コード:保税地域コード';
comment on column t_import_mawb.ima_departure_date is '出発日';
comment on column t_import_mawb.ima_arrival_datetime is '到着日時';
comment on column t_import_mawb.ima_expected_arrival_datetime is '到着予定日時';
comment on column t_import_mawb.ima_departure_airport_code is '出発空港コード';
comment on column t_import_mawb.ima_arrival_airport_code is '到着空港コード';
comment on column t_import_mawb.ima_flight_number is 'フライト番号';
comment on column t_import_mawb.ima_airport_bonded_warehouse_code is '空港上屋コード:保税地域コード';
comment on column t_import_mawb.ima_pkg_time is '突合時刻';
comment on column t_import_mawb.ima_total_weight_of_naccs is 'NACCS総重量:単位: kg';
comment on column t_import_mawb.ima_outer_package_count is '外装個数';
comment on column t_import_mawb.ima_case_class is '案件区分:SP, GE';
comment on column t_import_mawb.ima_transaction_type is '取引形態:B2B, B2C';
comment on column t_import_mawb.ima_blanket_number is '包括番号:包括保税運送承認番号';
comment on column t_import_mawb.ima_individual_blanket_number is '個別包括番号:包括保税運送承認番号';
comment on column t_import_mawb.ima_olt_completed is 'OLT済フラグ:0: 未, 1: 済';
comment on column t_import_mawb.ima_is_domestic_goods is '内貨フラグ:0: 外貨, 1: 内貨';
comment on column t_import_mawb.ima_hpk_remarks_code is 'HPK備考コード';
comment on column t_import_mawb.ima_hpk_remarks is 'HPK備考';
comment on column t_import_mawb.ima_outer_package_code is '外装荷姿コード:包装種類マスタ.包装種類コード';
comment on column t_import_mawb.ima_outer_package_remarks is '外装荷姿備考';
comment on column t_import_mawb.ima_paid_emergency is '有料緊急:0: 未, 1: 手配済, 2: 不要';
comment on column t_import_mawb.ima_is_bond_matching_pending is '保税突合保留フラグ:0: 非保留, 1: 保留中';
comment on column t_import_mawb.ima_hdm_completed is 'HDM済フラグ:0: 未, 1: 済';
comment on column t_import_mawb.ima_hch_completed is 'HCH済フラグ:0: 未, 1: 済';
comment on column t_import_mawb.ima_customs_documents_printed is '通関書類印刷済:0: 未, 1: 済';
comment on column t_import_mawb.ima_ic_creation_status_code is 'IC作成状況コード';
comment on column t_import_mawb.ima_ic_creation_status is 'IC作成状況';
comment on column t_import_mawb.ima_ic_completed is 'IC申告済フラグ:0: 未, 1: 済';
comment on column t_import_mawb.ima_mic_creation_status_code is 'MIC作成状況コード';
comment on column t_import_mawb.ima_mic_creation_status is 'MIC作成状況';
comment on column t_import_mawb.ima_mic_completed is 'MIC申告済フラグ:0: 未, 1: 済';
comment on column t_import_mawb.ima_customs_office_staff_code is '通関事務担当者コード';
comment on column t_import_mawb.ima_customs_office_staff_name is '通関事務担当者名';
comment on column t_import_mawb.ima_customs_specialist_code is '通関士コード';
comment on column t_import_mawb.ima_customs_specialist_name is '通関士名';
comment on column t_import_mawb.ima_customs_completion_time is '通関申告完了時刻';
comment on column t_import_mawb.ima_case_completed is 'END済フラグ:0: 未END, 1: END';
comment on column t_import_mawb.ima_over_hawb_numbers is 'OVER HAWB';
comment on column t_import_mawb.ima_over_local_support_requested is 'OVER現地対応依頼済フラグ:[OVER向け]0: 未, 1: 済';
comment on column t_import_mawb.ima_documents_received is '資料受領済フラグ:[OVER向け]0: 未, 1: 済';
comment on column t_import_mawb.ima_additional_data_registered is '追加データ登録済フラグ:[OVER向け]0: 未, 1: 済';
comment on column t_import_mawb.ima_customs_declaration_completed is '通関申告済フラグ:[OVER向け]0: 未, 1: 済';
comment on column t_import_mawb.ima_over_hpk_completed is 'OVER HPK済フラグ:[OVER向け]0: 未, 1: 済';
comment on column t_import_mawb.ima_short_hawb_numbers is 'SHORT HAWB';
comment on column t_import_mawb.ima_short_local_support_requested is 'SHORT現地対応依頼済フラグ:[SHORT向け]0: 未, 1: 済';
comment on column t_import_mawb.ima_local_instruction_received is '現地指示受領済フラグ:[SHORT向け]0: 未, 1: 済';
comment on column t_import_mawb.ima_declaration_withdrawal_requested is '申告撤回依頼済フラグ:[SHORT向け]0: 未, 1: 済';
comment on column t_import_mawb.ima_customs_declaration_withdrawn is '通関申告撤回済フラグ:[SHORT向け]0: 未, 1: 済';
comment on column t_import_mawb.ima_cha_completed is 'CHA済フラグ:[SHORT向け]0: 未, 1: 済';
comment on column t_import_mawb.ima_short_hpk_completed is 'SHORT HPK済フラグ:[SHORT向け]0: 未, 1: 済';
comment on column t_import_mawb.ima_over_short_remarks is 'OVER/SHORT 備考';
comment on column t_import_mawb.ima_note is '備考';
comment on column t_import_mawb.ima_canceled is 'キャンセル済フラグ:0: 非キャンセル, 1: キャンセル';
comment on column t_import_mawb.ima_cancellation_reason is 'キャンセル理由';
comment on column t_import_mawb.ima_canceled_datetime is 'キャンセル日時';
comment on column t_import_mawb.ima_canceled_by is 'キャンセル実行者';
comment on column t_import_mawb.ima_hold_reason_code is 'HOLD理由コード';
comment on column t_import_mawb.ima_hold_reason is 'HOLD理由';
comment on column t_import_mawb.ima_cardboard_box_count is '段ボール数';
comment on column t_import_mawb.ima_wrap_and_jute_bag_count is 'ラップ/麻袋数';
comment on column t_import_mawb.ima_other_count is 'その他数';
comment on column t_import_mawb.ima_other_details is 'その他内容';
comment on column t_import_mawb.ima_is_outside_create_data is '外部連携データフラグ:0: 基幹, 1: 基幹以外';
comment on column t_import_mawb.ima_id is 'ID';
comment on column t_import_mawb.created_datetime is '作成日時';
comment on column t_import_mawb.created_by is '作成者';
comment on column t_import_mawb.created_program_id is '作成プログラムID';
comment on column t_import_mawb.updated_datetime is '更新日時';
comment on column t_import_mawb.updated_by is '更新者';
comment on column t_import_mawb.updated_program_id is '更新プログラムID';

comment on table m_customer is '顧客マスタ';
comment on column m_customer.ctm_customer_code is '顧客コード';
comment on column m_customer.ctm_customer_name_1_en is '顧客名１-英';
comment on column m_customer.ctm_customer_name_2_en is '顧客名２-英';
comment on column m_customer.ctm_customer_name_1_ja is '顧客名１-日';
comment on column m_customer.ctm_customer_name_2_ja is '顧客名２-日';
comment on column m_customer.ctm_customer_kana is '顧客名ｶﾅ';
comment on column m_customer.ctm_customer_short_name is '略称';
comment on column m_customer.ctm_title is '敬称';
comment on column m_customer.ctm_country_code_2 is '国コード２桁';
comment on column m_customer.ctm_postal_code is '郵便番号';
comment on column m_customer.ctm_address_1_en is '住所１-英';
comment on column m_customer.ctm_address_2_en is '住所２-英';
comment on column m_customer.ctm_address_3_en is '住所３-英';
comment on column m_customer.ctm_address_4_en is '住所４-英';
comment on column m_customer.ctm_prefectures is '都道府県:日住所';
comment on column m_customer.ctm_municipalities is '市区町村:日住所';
comment on column m_customer.ctm_town_area is '町域・番地:日住所';
comment on column m_customer.ctm_building_name is '建物名ほか:日住所';
comment on column m_customer.ctm_tel_1 is '電話番号１';
comment on column m_customer.ctm_tel_2 is '電話番号２';
comment on column m_customer.ctm_fax is 'FAX番号';
comment on column m_customer.ctm_mail_address_1 is 'メールアドレス１';
comment on column m_customer.ctm_mail_address_2 is 'メールアドレス２';
comment on column m_customer.ctm_person_name is '担当者名';
comment on column m_customer.ctm_person_kana is '担当者名ｶﾅ';
comment on column m_customer.ctm_person_department_name is '担当者部署名';
comment on column m_customer.ctm_person_tel is '担当者電話番号';
comment on column m_customer.ctm_person_mail_address is '担当者メールアドレス';
comment on column m_customer.ctm_date_of_establishment is '設立年月日';
comment on column m_customer.ctm_representative is '代表者';
comment on column m_customer.ctm_capital is '資本金';
comment on column m_customer.ctm_number_of_employees is '従業員数';
comment on column m_customer.ctm_category_of_business is '業種';
comment on column m_customer.ctm_main_client is '主要取引先';
comment on column m_customer.ctm_main_supplier is '主要仕入先';
comment on column m_customer.ctm_main_bank is '主要取引銀行';
comment on column m_customer.ctm_emergency_tel is '緊急連絡先';
comment on column m_customer.ctm_homepage_url is 'ホームページURL';
comment on column m_customer.ctm_corporate_number is '法人番号';
comment on column m_customer.ctm_naccs_code is '輸出入者符号';
comment on column m_customer.ctm_remarks is '備考';
comment on column m_customer.ctm_transaction_class is '取引区分:1: 掛, 2: 都度';
comment on column m_customer.ctm_closing_date is '締日';
comment on column m_customer.ctm_is_suspended_transaction is '取引停止フラグ:0: 取引可, 1: 取引停止';
comment on column m_customer.ctm_usci_code is 'USCIコード:[中国]統一社会信用コード';
comment on column m_customer.ctm_id is 'ID';
comment on column m_customer.created_datetime is '作成日時';
comment on column m_customer.created_by is '作成者';
comment on column m_customer.created_program_id is '作成プログラムID';
comment on column m_customer.updated_datetime is '更新日時';
comment on column m_customer.updated_by is '更新者';
comment on column m_customer.updated_program_id is '更新プログラムID';

