# MIY-1618 DB・ステータス設計更新案

作成日: 2026-06-03

## 目的

SimGate導入に伴うDB・ステータス設計の変更点を整理し、基本設計のDB設計、ステータス遷移、View更新候補へ反映する。

本資料では、現行DDLと現行ソースで確認できる事実をもとに、既存DBで表現できる範囲と追加検討が必要な範囲を分離する。

## 現行DB・ステータス確認結果

### ハウステーブル

航空輸入・海上輸入ハウスには、SimGate導入後も利用候補となる以下の項目が存在する。

| テーブル | 主な項目 | 用途 |
| --- | --- | --- |
| `t_import_air_houses` | `house_status` | ハウスステータス |
| `t_import_air_houses` | `cargo_status` | 貨物ステータス |
| `t_import_air_houses` | `clearance_permit_date` | 通関許可日時 |
| `t_import_air_houses` | `last_inventory_check_at` | 最終在庫確認日時 |
| `t_import_air_houses` | `is_inventory_check_target` | 在庫確認対象 |
| `t_import_air_houses` | `naccs_inventory_quantity` | NACCS在庫個数 |
| `t_import_sea_houses` | 同上 | 海上輸入ハウス用 |

### NACCSファイル履歴

| テーブル | 主な項目 | 用途 |
| --- | --- | --- |
| `t_naccs_files` | `file_type` | HPK/BIA/OUT/IWI/IWS等のファイル種別 |
| `t_naccs_files` | `file_name` | 出力ファイル名 |
| `t_naccs_files` | `created_at` | ファイル作成日時 |
| `t_naccs_files` | `transaction_count` | ファイル内件数 |
| `t_naccs_files` | `api_linked` | API送信完了フラグ |
| `t_import_air_naccs_transactions` | `naccs_file_id`、`import_air_house_id` | 航空NACCSファイルとハウスの対応 |
| `t_import_sea_naccs_transactions` | `naccs_file_id`、`import_sea_house_id` | 海上NACCSファイルとハウスの対応 |
| `t_import_*_naccs_transactions` | `output_cargo` | 出力済貨物数 |
| `t_import_*_naccs_transactions` | `is_reoutput` | 再出力フラグ |

### 現行ステータス

`ApiValues.cs` で確認できる主なステータスは以下。

| 区分 | 値 | 用途 |
| --- | --- | --- |
| 貨物 | `HPK_COMPLETED` | HPK済 |
| 貨物 | `BIA_COMPLETED` | BIA済 |
| 貨物 | `OUT_COMPLETED` | 搬出済 |
| 貨物 | `OUTBOUND` | OUT済 |
| ハウス | `PENDING_APPROVAL` | 許可待ち |
| ハウス | `APPROVED` | 許可済 |
| 画面表示用 | `PENDING_OUTBOUND` | 未出力/未搬出 |
| 画面表示用 | `OUTBOUND` | 出力済 |

現行ソース内に `HPK_FILEOUT` の定義は確認できない。

## ステータス設計方針

### 基本方針

HPK/BIA/OUTでは、ファイル作成とHULFT配信後ステータス更新を分離する。

| 状態 | 表現案 | DB更新主体 |
| --- | --- | --- |
| ファイル未出力 | NACCS履歴なし | なし |
| ファイル出力済 | `t_naccs_files`、`t_import_*_naccs_transactions` の登録 | CargoCheck画面 |
| HULFT配信済 | `cargo_status` を `HPK_COMPLETED` / `BIA_COMPLETED` / `OUTBOUND` へ更新 | 配信後ステータス更新バッチ |
| 再出力 | `is_reoutput`、NACCS履歴追加 | CargoCheck画面 |

### 新規ステータス追加について

`HPK_FILEOUT` などの出力済専用ステータスは、現行ソースでは確認できない。出力済状態は既存NACCS履歴で判定できるため、基本設計案では新規貨物ステータス追加を必須としない。

ただし、画面やAPIで「出力済」と「配信済」を明示的に分ける要件が確定した場合は、以下の追加検討が必要。

- `CargoStatusAll` への新規定義追加。
- 既存画面の検索条件・表示条件変更。
- Androidアプリ/APIレスポンスへの影響確認。
- 既存データの移行方針。

## ステータス遷移表

### HPK

| 契機 | 現行 | 変更後案 |
| --- | --- | --- |
| HPKファイル出力 | `HPK_COMPLETED` へ更新される | NACCS履歴を登録し、貨物ステータスは配信済へ更新しない |
| HULFT配信成功 | 該当なし | `status_update_hpk.py` が `HPK_COMPLETED` へ更新 |
| 未送信/再送 | 該当なし | 運用手順でファイル管理し、再出力時はNACCS履歴に再出力として記録 |

### BIA

| 契機 | 現行 | 変更後案 |
| --- | --- | --- |
| BIAファイル出力 | `BIA_COMPLETED` へ更新される | NACCS履歴を登録し、貨物ステータスは配信済へ更新しない |
| HULFT配信成功 | 該当なし | BIA用ステータス更新バッチが `BIA_COMPLETED` へ更新 |
| 未送信/再送 | 該当なし | HPKに準じる |

### OUT

| 契機 | 現行 | 変更後案 |
| --- | --- | --- |
| OUTファイル出力 | `OUTBOUND` へ更新される | NACCS履歴を登録し、貨物ステータスはOUT済へ更新しない |
| HULFT配信成功 | 該当なし | `status_update_out.py` が `OUTBOUND` へ更新 |

### IWI/IWS

| 契機 | 変更後案 |
| --- | --- |
| IWI要求作成 | IWI要求ファイルを作成。要求履歴のDB登録有無は詳細設計で判断 |
| IWI結果取込 | 航空輸入ハウスの在庫確認関連項目を更新 |
| IWS要求作成 | IWS要求ファイルを作成。IWIに準じる |
| IWS結果取込 | 海上輸入ハウスの在庫確認関連項目を更新 |

IWI/IWSの更新項目候補:

- `house_status`
- `last_inventory_check_at`
- `is_inventory_check_target`
- `naccs_inventory_quantity`

### 許可通知

| 契機 | 変更後案 |
| --- | --- |
| 許可通知結果取込 | 許可通知ファイルから航空/海上ハウスを特定し、許可済情報を更新 |

更新項目候補:

- `house_status`
- `clearance_permit_date`
- 必要に応じて `cargo_status`

詳細な検索キー、更新対象、更新条件は `MIY-1650` の資料確定後に反映する。

## DB影響範囲一覧

| 対象 | 影響 | 方針 |
| --- | --- | --- |
| `t_import_air_houses` | HPK/OUT/IWI/許可通知の更新対象 | 既存項目を優先利用 |
| `t_import_sea_houses` | BIA/IWS/許可通知の更新対象 | 既存項目を優先利用 |
| `m_naccs_file_configs` | HULFTフォルダ、ファイル名規則、件数上限 | 既存設定で表現できるか確認 |
| `t_naccs_files` | 出力済状態、ファイル履歴 | 既存テーブルを継続利用 |
| `t_import_air_naccs_transactions` | 航空HPK/OUT履歴 | 既存テーブルを継続利用 |
| `t_import_sea_naccs_transactions` | 海上BIA履歴 | 既存テーブルを継続利用 |
| バッチログテーブル | バッチ実行結果、エラー内容 | 既存ログ手段が不足する場合は追加検討 |

## テーブル/View更新候補

### 追加なしで対応する候補

以下は既存テーブルで表現可能と判断する。

- HPK/BIA/OUTのファイル出力済判定。
- HPK/BIA/OUTのファイル作成日時・担当者表示。
- IWI/IWS結果取込による在庫関連項目更新。
- 許可通知取込による許可日時更新。

### 追加検討が必要な候補

| 候補 | 必要となる条件 |
| --- | --- |
| 配信済日時 | HULFT配信済の日時をCargoCheck画面/DBで管理する場合 |
| 配信結果ステータス | HULFT配信成功/失敗をCargoCheck側で検索・表示する場合 |
| バッチ実行ログテーブル | バッチの実行結果、対象ファイル、処理件数、エラーをDBで追跡する場合 |
| 処理済みファイル管理テーブル | HULFT受信フォルダ内ファイルの二重取込をDBで防止する場合 |
| 新規貨物ステータス | 出力済をNACCS履歴ではなく `cargo_status` で表現する場合 |

## 基本設計への反映方針

| 設計領域 | 反映内容 |
| --- | --- |
| DB設計 | 既存テーブルの利用方針、追加テーブル候補 |
| ステータス設計 | ファイル出力済と配信済の分離 |
| 画面設計 | 出力済/配信済の表示定義 |
| バッチ設計 | HPK/BIA/OUTステータス更新、IWI/IWS取込、許可通知更新 |
| 運用設計 | 未送信ファイル管理、再送、エラー時再処理 |

## 未確定事項

| 未確定事項 | 管理Issue |
| --- | --- |
| IWI要求電文作成時にDB履歴を登録するか | `MIY-1648` |
| IWS要求電文作成時にDB履歴を登録するか | `MIY-1649` |
| 許可通知更新の対象テーブル、検索キー、更新条件 | `MIY-1650` |
| バッチログ/処理済みファイル管理をDBで持つか、ログファイルとフォルダ運用で管理するか | レビュー判断 |
| HULFT配信済日時・配信結果をCargoCheck DBで保持するか | レビュー判断 |

## MIY-1618の結論

HPK/BIA/OUTの「ファイル出力済」は、既存のNACCSファイル履歴で表現できる。したがって、現時点では `HPK_FILEOUT` などの新規貨物ステータス追加を必須とはしない。

一方、HULFT配信済日時、配信結果、バッチ実行結果をCargoCheck画面やDBで管理する場合は、追加項目または追加テーブルが必要となる。基本設計では、既存DB利用を第一案とし、配信結果管理・バッチログ管理を追加検討事項として扱う。
