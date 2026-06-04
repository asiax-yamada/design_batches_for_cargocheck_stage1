# 【航空輸入】TOP画面

## 1. MAWB一覧取得API

### リクエスト
```http
GET /api/v1/masters
?masterNumber=98812345678
&houseNumber=1234567890
&barcodeNumber=1234567890
&destinationDateFrom=2025-02-01
&destinationDateTo=2025-02-11
&drayageDateFrom=2025-02-01
&drayageDateTo=2025-02-11
&cargoStatus=INBOUND
&houseStatus=APPROVED
&warehouseCode=1AW98
&customsCode=J3CGB
&carrierName=佐川急便
&drayageDelivery=AM便
&businessModelType=B2C
&sort=destinationDate:desc,masterNumber:asc
&page=1
&pageSize=500
```

| APIフィールド       | ERテーブル.カラム             | 説明              |
| ------------------- | ----------------------------- | ----------------- |
| masterNumber        | t_masters.number              | MAWB              |
| houseNumber         | t_houses.number               | HAWB              |
| barcodeNumber       | t_cargos.barcode_number       | 送り状番号        |
| destinationDateFrom | t_masters.destination_date    | 到着日From        |
| destinationDateTo   | t_masters.destination_date    | 到着日To          |
| drayageDateFrom     | t_masters.drayage_date        | 横持日From        |
| drayageDateTo       | t_masters.drayage_date        | 横持日To          |
| cargoStatus         | t_cargos.status               | 貨物状況          |
| houseStatus         | t_houses.status               | 通関状況          |
| warehouseCode       | m_warehouses.code             | 蔵置場コード      |
| customsCode         | m_customs_brokers.code        | 通関業者コード    |
| carrierName         | m_carriers.name               | 配送業者          |
| drayageDelivery     | t_masters.drayage_delivery    | 横持便            |
| businessModelType   | t_masters.business_model_type | 取引種別(B2B/B2C) |
| sort                | -                             | ソート条件        |
| page                | -                             | ページ番号        |
| pageSize            | -                             | ページサイズ      |

### レスポンス
```json
{
    "data": [
        {
            "master": {
                "masterId": 1,
                "masterNumber": "98812345678",
                "destinationDate": "2025-02-11T00:00:00Z",
                "flightVesselNumber": "JL123",
                "origin": "HKG",
                "destination": "NRT",
                "packageQuantity": 100,
                "declarationRejectCount": 0,
                "partnerName": "CN-JP"
            },
            "houses": {
                "totalCount": 5,
                "status": "APPROVED"
            },
            "cargos": {
                "status": "INBOUND",
                "warehouseIds": [
                    "W001",
                    "W002"
                ]
            }
        }
    ],
    "meta": {
        "timestamp": "2025-02-11T10:00:00Z",
        "version": "1.0"
    },
    "pagination": {
        "currentPage": 1,
        "totalPages": 2,
        "pageSize": 500,
        "totalCount": 1000
    }
}
```

| APIフィールド                 | ERテーブル.カラム                  | 説明       |
| ----------------------------- | ---------------------------------- | ---------- |
| master.masterId               | t_masters.master_id                | MAWBID     |
| master.masterNumber           | t_masters.number                   | MAWB       |
| master.destinationDate        | t_masters.destination_date         | 到着日     |
| master.flightVesselNumber     | t_masters.flight_vessel_name       | 便名       |
| master.origin                 | t_masters.origin                   | 出発地     |
| master.destination            | t_masters.destination              | 到着地     |
| master.packageQuantity        | t_masters.package_quantity         | 外装個数   |
| houses.totalCount             | count(t_houses.id)                 | 総HAWB数   |
| cargos.status                 | t_cargos.status                    | 搬入状況   |
| houses.status                 | t_houses.status                    | 通関状態   |
| cargos.warehouseIds           | t_cargos.warehouse_id              | 蔵置場     |
| master.declarationRejectCount | t_masters.declaration_reject_count | 申告NG件数 |
| master.partnerName            | t_masters.partner_name             | 代理店名   |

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
| masterId      | t_masters.master_id | MAWBID       |
| sort          | -                   | ソート条件   |
| page          | -                   | ページ番号   |
| pageSize      | -                   | ページサイズ |

### レスポンス
```json
{
    "data": {
        "master": {
            "masterId": 1,
            "masterNumber": "988-12345678"
        },
        "houses": [
            {
                "houseId": 1,
                "houseNumber": "1234567890",
                "status": "APPROVED",
                "cargoQuantity": 2,
                "totalWeight": 50.2,
                "preliminaryDeclarationType": 1,
                "customsHoldReason": null,
                "clearancePermitDate": "2025-02-11T15:00:00Z",
                "cargos": [
                    {
                        "cargoId": 101,
                        "status": "INBOUND",
                        "barcodeNumber": "1234567890",
                        "description": "Electronics",
                        "weight": null,
                        "actualCargo": 1,
                        "scan": {
                            "inboundScanAt": "2025-02-09T10:00:00Z",
                            "outboundScanAt": null
                        },
                        "transfer": {
                            "transferDate": null
                        }
                    },
                    {
                        "cargoId": 102,
                        "status": "INBOUND",
                        "barcodeNumber": "1234567890",
                        "description": "Electronics",
                        "weight": null,
                        "actualCargo": 1,
                        "scan": {
                            "inboundScanAt": "2025-02-09T10:05:00Z",
                            "outboundScanAt": null
                        },
                        "transfer": {
                            "transferDate": null
                        }
                    }
                ]
            }
        ]
    },
    "meta": {
        "timestamp": "2025-02-11T10:00:00Z",
        "version": "1.0"
    },
    "pagination": {
        "currentPage": 1,
        "totalPages": 1,
        "pageSize": 50,
        "totalCount": 1
    }
}
```

| APIフィールド                           | ERテーブル.カラム                     | 説明         |
| --------------------------------------- | ------------------------------------- | ------------ |
| master.masterId                         | t_masters.master_id                   | MAWBID       |
| master.masterNumber                     | t_masters.number                      | MAWB         |
| houses[].houseId                        | t_houses.house_id                     | HAWBID       |
| houses[].houseNumber                    | t_houses.number                       | HAWB         |
| houses[].status                         | t_houses.status                       | 通関状況     |
| houses[].cargoQuantity                  | t_houses.cargo_quantity               | 予定個数     |
| houses[].totalWeight                    | t_houses.total_weight                 | 重量（kg）   |
| houses[].preliminaryDeclarationType     | t_houses.preliminary_declaration_type | 申告審査区分 |
| houses[].customsHoldReason              | t_houses.customs_hold_reason          | 通関留め理由 |
| houses[].clearancePermitDate            | t_houses.clearance_permit_date        | 通関許可日時 |
| houses[].cargos[].cargoId               | t_cargos.cargo_id                     | 貨物ID       |
| houses[].cargos[].status                | t_cargos.status                       | 貨物状況     |
| houses[].cargos[].barcodeNumber         | t_cargos.barcode_number               | 送り状番号   |
| houses[].cargos[].description           | t_cargos.description                  | 品名         |
| houses[].cargos[].weight                | t_cargos.weight                       | 重量（kg）   |
| houses[].cargos[].actualCargo           | t_cargos.actual_cargo                 | 実数         |
| houses[].cargos[].scan.inboundScanAt    | t_scan_records.scanned_at             | 搬入日時     |
| houses[].cargos[].scan.outboundScanAt   | t_scan_records.scanned_at             | 搬出日時     |
| houses[].cargos[].transfer.transferDate | t_cargo_transfers.transfer_date       | 出荷日時     |
