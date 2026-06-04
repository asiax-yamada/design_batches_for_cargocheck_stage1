# 【海上輸入】TOP画面

## 1. MAWB一覧取得API

### リクエスト
```http
GET /api/v1/masters
?masterNumber=CGB12345678
&destinationDateFrom=2024-10-01
&destinationDateTo=2024-10-31
&clearancePermitDateFrom=2024-11-01
&clearancePermitDateTo=2024-11-30
&drayageDateFrom=2024-10-01
&drayageDateTo=2024-10-31
&cargoStatus=INBOUND
&houseStatus=APPROVED
&warehouseCode=1AW98
&customsCode=J3CGB
&carrierName=佐川急便
&drayageName=A社
&businessModelType=B2B
&permitInfo=あり
&sort=destinationDate:desc,masterNumber:asc
&page=1
&pageSize=500
```

| APIフィールド           | ERテーブル.カラム                       | 説明            |
| ----------------------- | --------------------------------------- | --------------- |
| masterNumber            | t_masters.number                        | MasterB/L       |
| destinationDateFrom     | t_masters.destination_date              | 到着日From      |
| destinationDateTo       | t_masters.destination_date              | 到着日To        |
| clearancePermitDateFrom | t_houses.clearance_permit_date          | 許可日From      |
| clearancePermitDateTo   | t_houses.clearance_permit_date          | 許可日To        |
| drayageDateFrom         | t_masters.drayage_date                  | ドレージ日From  |
| drayageDateTo           | t_masters.drayage_date                  | ドレージ日To    |
| cargoStatus             | t_cargos.status                         | 貨物状況        |
| houseStatus             | t_houses.status                         | 通関状況        |
| warehouseCode           | m_warehouses.code                       | 蔵置場コード    |
| customsCode             | m_customs_brokers.code                  | 通関業者/営業所 |
| carrierName             | m_carriers.name                         | 配送業者        |
| drayageName             | m_drayage_companies.name                | ドレージ業者    |
| businessModelType       | t_masters.business_model_type           | 取引種別        |
| permitInfo              | t_external_documents.external_reference | 輸入許可書      |
| sort                    | -                                       | ソート条件      |
| page                    | -                                       | ページ番号      |
| pageSize                | -                                       | ページサイズ    |

### レスポンス
```json
{
    "data": [
        {
            "master": {
                "masterId": 1,
                "masterNumber": "CGB12345678",
                "destinationDate": "2024-10-01T00:00:00Z",
                "flightVesselNumber": "EVER URANUS",
                "voyageNumber": "123E",
                "origin": "CNNGB",
                "destination": "JPTKY",
                "packageQuantity": 3,
                "declarationRejectCount": 0,
                "partnerName": "CNJP",
                "drayageCompany": "OOOO",
                "drayageDate": "2024-10-01T00:00:00Z"
            },
            "houses": {
                "totalCount": 3,
                "status": "APPROVED"
            },
            "cargos": {
                "status": "INBOUND",
                "warehouseIds": [
                    {"id": 1, "name": "BIA湾", "code": "底日1AW98"}
                ]
            }
        },
        {
            "master": {
                "masterId": 2,
                "masterNumber": "CGB123456789",
                "destinationDate": "2024-10-02T00:00:00Z",
                "flightVesselNumber": "ONE OLYMPUS",
                "voyageNumber": "456W",
                "origin": "CNYTN",
                "destination": "JPTKY",
                "packageQuantity": 2,
                "declarationRejectCount": 1,
                "partnerName": "CNJP",
                "drayageCompany": "OOOO",
                "drayageDate": "2024-10-01T00:00:00Z"
            },
            "houses": {
                "totalCount": 2,
                "status": "APPROVED"
            },
            "cargos": {
                "status": "INBOUND",
                "warehouseIds": [
                    {"id": 1, "name": "BIA湾", "code": "底日1AW98"}
                ]
            }
        }
    ],
    "meta": {
        "timestamp": "2024-11-10T10:00:00Z",
        "version": "1.0"
    },
    "pagination": {
        "currentPage": 1,
        "totalPages": 1,
        "pageSize": 500,
        "totalCount": 2
    }
}
```

| APIフィールド                 | ERテーブル.カラム                  | 説明         |
| ----------------------------- | ---------------------------------- | ------------ |
| master.masterId               | t_masters.master_id                | MasterB/L ID |
| master.masterNumber           | t_masters.number                   | MasterB/L    |
| master.destinationDate        | t_masters.destination_date         | 到着日       |
| master.flightVesselNumber     | t_masters.flight_vessel_name       | 本船名       |
| master.voyageNumber           | t_masters.voyage_number            | voyage No    |
| master.origin                 | t_masters.origin                   | 発地港       |
| master.destination            | t_masters.destination              | 着地港       |
| master.packageQuantity        | t_masters.package_quantity         | 外装個数     |
| houses.totalCount             | count(t_houses.id)                 | 総HouseB/L数 |
| cargos.status                 | t_cargos.status                    | 搬入状況     |
| cargos.warehouseIds           | t_cargos.warehouse_id              | 蔵置場       |
| master.declarationRejectCount | t_masters.declaration_reject_count | 申告NG件数   |
| master.partnerName            | t_masters.partner_name             | 代理店名     |
| master.drayageCompany         | -                                  | ドレージ会社 |
| master.drayageDate            | t_masters.drayage_date             | ドレージ日   |

## 2. House一覧取得 API

### リクエスト
```http
GET /api/v1/masters/{masterId}/houses
?sort=houseNumber:asc
&page=1
&pageSize=500
```

| APIフィールド | ERテーブル.カラム   | 説明         |
| ------------- | ------------------- | ------------ |
| masterId      | t_masters.master_id | MasterB/L ID |
| sort          | -                   | ソート条件   |
| page          | -                   | ページ番号   |
| pageSize      | -                   | ページサイズ |

### レスポンス
```json
{
    "data": {
        "master": {
            "masterId": 1,
            "masterNumber": "CGB12345678"
        },
        "houses": [
            {
                "houseId": 1,
                "houseNumber": "1234567899",
                "status": "APPROVED",
                "cargoQuantity": 1,
                "totalWeight": 5.0,
                "preliminaryDeclarationType": 1,
                "customsHoldReason": null,
                "clearancePermitDate": "2024-11-11T11:00:00Z",
                "cargos": [
                    {
                        "cargoId": 101,
                        "status": "INBOUND_COMPLETE",
                        "barcodeNumber": "1234567899",
                        "description": "電子部品",
                        "weight": 5.0,
                        "actualCargo": 1,
                        "scan": {
                            "inboundScanAt": "2024-11-11T11:00:00Z",
                            "outboundScanAt": "2024-11-11T13:00:00Z"
                        },
                        "transfer": {
                            "transferDate": "2024-11-11T15:00:00Z"
                        },
                        "importPermit": {
                            "preview": true,
                            "url": "/api/v1/external-documents/preview/123"
                        }
                    }
                ]
            },
            {
                "houseId": 2,
                "houseNumber": "1234567890",
                "status": "PENDING_APPROVAL",
                "cargoQuantity": 2,
                "totalWeight": 90.0,
                "preliminaryDeclarationType": 1,
                "customsHoldReason": null,
                "clearancePermitDate": "2024-11-11T11:00:00Z",
                "cargos": [
                    {
                        "cargoId": 102,
                        "status": "INBOUND_COMPLETE",
                        "barcodeNumber": "1234567890",
                        "description": "自動車部品",
                        "weight": 90.0,
                        "actualCargo": 2,
                        "scan": {
                            "inboundScanAt": "2024-11-11T11:00:00Z",
                            "outboundScanAt": "2024-11-11T15:00:00Z"
                        },
                        "transfer": {
                            "transferDate": "2024-11-11T13:00:00Z"
                        },
                        "importPermit": {
                            "preview": true,
                            "url": "/api/v1/external-documents/preview/124"
                        }
                    }
                ]
            }
        ]
    },
    "meta": {
        "timestamp": "2024-11-10T10:00:00Z",
        "version": "1.0"
    },
    "pagination": {
        "currentPage": 1,
        "totalPages": 1,
        "pageSize": 500,
        "totalCount": 2
    }
}
```

| APIフィールド                           | ERテーブル.カラム                       | 説明                           |
| --------------------------------------- | --------------------------------------- | ------------------------------ |
| master.masterId                         | t_masters.master_id                     | MasterB/L ID                   |
| master.masterNumber                     | t_masters.number                        | MasterB/L                      |
| houses[].houseId                        | t_houses.house_id                       | HouseB/L ID                    |
| houses[].houseNumber                    | t_houses.number                         | HouseB/L                       |
| houses[].status                         | t_houses.status                         | 通関状況                       |
| houses[].cargoQuantity                  | t_houses.cargo_quantity                 | 予定個数                       |
| houses[].totalWeight                    | t_houses.total_weight                   | 重量（kg）                     |
| houses[].preliminaryDeclarationType     | t_houses.preliminary_declaration_type   | 申告審査区分                   |
| houses[].customsHoldReason              | t_houses.customs_hold_reason            | 通関留め理由                   |
| houses[].clearancePermitDate            | t_houses.clearance_permit_date          | 通関許可日時                   |
| houses[].cargos[].cargoId               | t_cargos.cargo_id                       | 貨物ID                         |
| houses[].cargos[].status                | t_cargos.status                         | 貨物状況                       |
| houses[].cargos[].barcodeNumber         | t_cargos.barcode_number                 | 送り状番号                     |
| houses[].cargos[].description           | t_cargos.description                    | 品名                           |
| houses[].cargos[].weight                | t_cargos.weight                         | 重量（kg）                     |
| houses[].cargos[].actualCargo           | t_cargos.actual_cargo                   | 実数                           |
| houses[].cargos[].scan.inboundScanAt    | t_scan_records.scanned_at               | 搬入日時                       |
| houses[].cargos[].scan.outboundScanAt   | t_scan_records.scanned_at               | 搬出日時                       |
| houses[].cargos[].transfer.transferDate | t_cargo_transfers.transfer_date         | 出荷日時                       |
| houses[].cargos[].importPermit.preview  | -                                       | 輸入許可書プレビュー可能フラグ |
| houses[].cargos[].importPermit.url      | t_external_documents.external_reference | 輸入許可書プレビューURL        |