# MIY-1613 入力資料・現行設計の棚卸

作成日: 2026-06-02

## 1. 目的

CargoCheck SimGate導入に伴う基本設計書作成の前段として、参照すべき入力資料、既存基本設計書の構成、現行ソースの構成を整理する。

本資料は、後続タスクの以下に引き渡す。

- MIY-1614 仕様変更要件の整理
- MIY-1615 既存ソース影響調査
- MIY-1616 以降の基本設計更新案作成

## 2. 参照資料一覧

### 2.1 既存基本設計

ルート:

- `docs/04.基本設計`

| 区分 | ファイル数 | 主な形式 | 後続調査での用途 |
|---|---:|---|---|
| `01.システム全体構成図` | 4 | xlsx, txt | SimGate/HULFT/NACCSを含む構成図更新 |
| `02.機能一覧` | 1 | xlsx | FN303/FN304/FN304-1/FN306/FN403/FN404/FN501 の変更反映 |
| `03.画面一覧・画面遷移図` | 3 | xlsx, pdf | 画面追加・操作変更・遷移変更の確認 |
| `04.画面設計` | 103 | xlsx, html, ほか | HPK/BIA出力、IWI/IWS取込、在庫・搬入搬出画面の更新 |
| `05.データベース設計` | 79 | xlsx, sql, pdf, md, a5er | ステータス、NACCSファイル管理、航空/海上ハウス更新の確認 |
| `06.API設計` | 77 | xlsx, md, pdf, html, csv | 主機/補機/API同期とNACCS関連データ同期の確認 |
| `07.NACCS電文` | 19 | pdf, txt | HPK/OUT/IWI/BIA/IWS の電文仕様・サンプル確認 |
| `08.帳票` | 3 | xlsx | 今回の直接対象外。未許可貨物一覧など影響があれば確認 |
| `09.課題管理表` | 8 | xlsx, html, md | 未決事項・確認事項の集約先候補 |

### 2.2 仕様変更要件

ルート:

- `docs/仕様変更要件`

| 資料 | 内容の要約 | 後続調査での用途 |
|---|---|---|
| `HPK配信ステータス更新.md` | HPK送信電文ファイル読込、MAWB/HAWB抽出、搬入貨物ステータスを配信済へ更新 | HPK配信後バッチ、ステータス遷移、HULFT後続ジョブ |
| `OUT配信ステータス更新.md` | OUT送信電文ファイル読込、MAWB/HAWB抽出、搬入貨物ステータスをOUT済へ更新 | OUT配信後バッチ、ステータス遷移 |
| `許可通知取込.md` | 許可通知電文ファイル読込、MAWB/HAWB抽出、搬入貨物ステータスを許可済へ更新 | 許可通知受信後バッチ、ハウス更新仕様 |
| `IWI要求.md` | CargoCheck操作でIWI要求電文を作成し、HULFT監視フォルダへ配置 | IWI要求電文出力機能、設定ファイル、送信フォルダ |
| `IWI取込.md` | HULFT受信したIWI電文を読み込み、HAWBをキーにハウステーブルを更新 | IWI受信後バッチ、在庫・許可状態更新 |
| `打合せ20260501_要件一覧.pptx` | SimGate対応方針、対象機能、HPK/BIA/OUT/IWI/IWS/許可通知の変更概要 | 仕様変更全体の一次資料。BIA/IWSはこの資料側の記載が重要 |

### 2.3 既存ソース

ルート:

- `cargo_check_android_win`

| ディレクトリ | ファイル数 | 主な形式 | 役割 |
|---|---:|---|---|
| `windows` | 320 | cs, xaml, config, sln | Windows主機アプリ、ローカルAPIサーバ、共通ロジック |
| `android` | 128 | kt, kts, xml, mp3 | Android補機アプリ |
| `tools` | 104 | py, json, html, md | APIモック、検証用データ |
| `document` | 18 | sql, xlsx, dump | Windows DB DDL、差分SQL、サンプルDB |

リポジトリ状態:

- ブランチ: `master`
- upstream: `origin/master`
- `git status --short --branch` の結果は `## master...origin/master`

## 3. 既存基本設計書構成一覧

### 3.1 システム・機能・画面

- `01.システム全体構成図`
  - `構成図.xlsx`
  - 検証環境接続情報、KVMリソース割当表など
- `02.機能一覧`
  - `機能一覧.xlsx`
- `03.画面一覧・画面遷移図`
  - `画面一覧.xlsx`
  - 作業者用・管理者用の画面遷移図PDF
- `04.画面設計`
  - 画面設計基本方針
  - `C300.航空輸入`
  - `D400.海上輸入`
  - `E500.在庫管理`
  - `F600.共通`
  - `G700.業務選択`
  - `H800.スキャン`
  - モックアップ一式

### 3.2 DB・API・NACCS

- `05.データベース設計`
  - `テーブル定義書_250807.xlsx`
  - `ddl_ver25.sql`
  - `ER図`
  - `View設計`
  - 次期基幹システムの設計書
- `06.API設計`
  - `APIエンドポイント一覧.xlsx`
  - ガイドライン
  - 航空輸入、海上輸入、在庫確認、スキャン業務、オフライン対応、バリデーションエラー、基幹システムAPI
- `07.NACCS電文`
  - HPK、OUT、IWI、BIA、IWS の入力項目表PDFと電文サンプル
- `08.帳票`
  - 航空・海上帳票レイアウト、帳票まとめ
- `09.課題管理表`
  - `課題管理表.xlsx`
  - 個別課題資料

### 3.3 NACCS電文資料

| 電文 | 既存資料 |
|---|---|
| HPK | `HPK_03_入力項目表.pdf`、HPKサンプル3件 |
| OUT | `OUT_06_入力項目表(OUT).pdf`、OUTサンプル3件 |
| IWI | `iwi-05.pdf`、IWIサンプル4件 |
| BIA | `BIA_03_入力項目表.pdf`、BIAサンプル3件 |
| IWS | `IWS_05_貨物在庫状況照会情報（貨物）.pdf`、IWSサンプル1件 |

## 4. 現行ソース構成メモ

### 4.1 Windowsソリューション

`windows/AsiaxDev/AsiaxDev.sln` には以下のプロジェクトが含まれる。

| プロジェクト | パス | 役割 |
|---|---|---|
| `BondedWarehouse` | `windows/AsiaxDev/BondedWarehouse` | Windows主機アプリ。画面、NACCS出力/取込ロジック、バックグラウンドタスク |
| `BondedWarehouseCore` | `windows/AsiaxDev/BondedWarehouseCore` | 共通ロジック、DBモデル、NACCS電文DTO/Parser、API値定義 |
| `BondedWarehouseSharedFiles` | `windows/AsiaxDev/BondedWarehouseSharedFiles` | 共有ファイルプロジェクト |
| `BondedWarehouseHandyServer` | `windows/AsiaxDev/BondedWarehouseHandyServer` | Android補機向けローカルサーバ |
| `BondedWarehouseTests` | `windows/AsiaxDev/BondedWarehouseTests` | テスト |

### 4.2 NACCS関連ソース

NACCS電文のDTO/Parser:

- `windows/AsiaxDev/BondedWarehouseCore/naccs/HPKFile.cs`
- `windows/AsiaxDev/BondedWarehouseCore/naccs/OUTFile.cs`
- `windows/AsiaxDev/BondedWarehouseCore/naccs/IWIFile.cs`
- `windows/AsiaxDev/BondedWarehouseCore/naccs/IWSFile.cs`
- `windows/AsiaxDev/BondedWarehouseCore/naccs/BIAFile.cs`
- `windows/AsiaxDev/BondedWarehouseCore/naccs/NasscFileBase.cs`

NACCS出力・取込ロジック:

- `windows/AsiaxDev/BondedWarehouse/Logic/NaccsLogic/HPKWriter.cs`
- `windows/AsiaxDev/BondedWarehouse/Logic/NaccsLogic/OutWriter.cs`
- `windows/AsiaxDev/BondedWarehouse/Logic/NaccsLogic/BIAWriter.cs`
- `windows/AsiaxDev/BondedWarehouse/Logic/NaccsLogic/IWIReader.cs`
- `windows/AsiaxDev/BondedWarehouse/Logic/NaccsLogic/IWSReader.cs`
- `windows/AsiaxDev/BondedWarehouse/Logic/NaccsLogic/NaccsLogicBase.cs`

確認した事実:

- `ApiValues.cs` に `NaccsFileType` として `HPK/OUT/IWI/BIA/IWS` が定義済み。
- `ApiValues.cs` に `CargoStatusAll` として `HPK_COMPLETED`、`BIA_COMPLETED`、`OUT_COMPLETED`、`OUTBOUND` が定義済み。
- `ApiValues.cs` に `HouseStatus` として `PENDING_APPROVAL`、`APPROVED` が定義済み。
- `IWIReader.cs`、`IWSReader.cs` は受信ファイル読込後にハウス情報を更新する実装を持つ。
- `HPKWriter.cs`、`BIAWriter.cs`、`OutWriter.cs` は現行でも電文出力後に貨物ステータス更新を行う箇所がある。SimGate対応では「出力時更新」か「HULFT配信後バッチ更新」かの責任分界確認が必要。

### 4.3 DB関連ソース

主な関連モデル:

- `windows/AsiaxDev/BondedWarehouseCore/dao/MNaccsFileConfig.cs`
- `windows/AsiaxDev/BondedWarehouseCore/dao/TNaccsFile.cs`
- `windows/AsiaxDev/BondedWarehouseCore/dao/TImportAirNaccsTransaction.cs`
- `windows/AsiaxDev/BondedWarehouseCore/dao/TImportSeaNaccsTransaction.cs`
- `windows/AsiaxDev/BondedWarehouseCore/dao/TImportAirHouse.cs`
- `windows/AsiaxDev/BondedWarehouseCore/dao/TImportSeaHouse.cs`
- `windows/AsiaxDev/BondedWarehouseCore/dao/MyDbContext.cs`

DB設計上の重点確認対象:

- `m_naccs_file_configs`
- `t_naccs_files`
- `t_import_air_naccs_transactions`
- `t_import_sea_naccs_transactions`
- `t_import_air_houses`
- `t_import_sea_houses`

### 4.4 バックグラウンドタスク・同期

主な関連ファイル:

- `windows/AsiaxDev/BondedWarehouse/Logic/BackgroundTask/BackgroundTasks.cs`
- `windows/AsiaxDev/BondedWarehouse/Logic/BackgroundTask/BackgroundTaskService.cs`
- `windows/AsiaxDev/BondedWarehouse/Logic/BackgroundTask/SyncNaccsTransactionTask.cs`
- `windows/AsiaxDev/BondedWarehouse/Logic/BackgroundTask/SyncHouseStatusTask.cs`
- `windows/AsiaxDev/BondedWarehouse/Logic/BackgroundTask/SyncScanRecordTask.cs`
- `windows/AsiaxDev/BondedWarehouse/Logic/BackgroundTask/SyncScanSessionTask.cs`
- `windows/AsiaxDev/BondedWarehouse/Logic/BackgroundTask/RefreshApiAuthTask.cs`

SimGate対応では、HULFT後続ジョブで実行するPythonバッチと、現行Windowsアプリ内のバックグラウンド同期処理の責任範囲を分離して確認する必要がある。

### 4.5 Android補機

主な構成:

- `android/bonded_warehouse`
- `android/bondedwarehousehandytest`

主な確認対象:

- `RestApiClient.kt`
- `RestApiClientLocal.kt`
- `RestApiClientServer.kt`
- `ScanInboundActivity.kt`
- `StatusActivity.kt`
- `AirCargoMenuActivity.kt`
- `SeaCargoMenuActivity.kt`

現時点の見立て:

- SimGate/HULFT連携は主機側のNACCS電文・バッチ・DB更新が中心。
- Android補機は、ステータス確認・搬入/搬出/在庫スキャン結果の表示や同期に影響が出る可能性があるため、後続の影響調査では画面表示・API応答値の変更有無を確認する。

### 4.6 APIモック・DDL

APIモック:

- `tools/api_mock`
- `tools/api_mock/ajiax/Server/naccs.py`
- `tools/api_mock/ajiax/Server/data`

DDL:

- `document/Windows/DDL`
- `document/Windows/DDL/201_create_table_*.sql`
- `document/Windows/DDL/301_create_view_scan.sql`
- `document/Windows/DDL/302_create_view_master_house.sql`
- `document/Windows/DDL/差分`

後続調査では、設計書側DB定義とソース側DDL/DAOの差分を確認する。

## 5. 後続タスクへの申し送り

### 5.1 MIY-1614 仕様変更要件の整理へ

重点確認対象:

- `打合せ20260501_要件一覧.pptx` の FN303/FN304/FN304-1/FN306/FN403/FN404/FN501
- `HPK配信ステータス更新.md`
- `OUT配信ステータス更新.md`
- `許可通知取込.md`
- `IWI要求.md`
- `IWI取込.md`

注意:

- BIAとIWSは、Markdown個別仕様が不足している。打合せ資料と既存設計・既存ソースを根拠に確認事項化する必要がある。

### 5.2 MIY-1615 既存ソース影響調査へ

重点確認対象:

- `BondedWarehouse/Logic/NaccsLogic`
- `BondedWarehouseCore/naccs`
- `BondedWarehouseCore/api/ApiValues.cs`
- `BondedWarehouseCore/dao`
- `BondedWarehouse/Pages/StockPage.xaml.cs`
- `BondedWarehouse/SubPages/ImportSubPages/*`
- `BondedWarehouse/Logic/BackgroundTask`

確認すべき論点:

- 現行の出力時ステータス更新と、仕様変更案のHULFT配信後バッチ更新の差分。
- HPK/BIAの「出力のみ」と「送信実施」を既存ステータスで表現できるか。
- IWI/IWS取込の現行手動取込と、HULFT受信後自動取込の差分。
- Pythonバッチ新設時に、既存C#ロジックを再利用するか、DB更新仕様を別途定義するか。

## 6. 現時点でユーザー確認が必要な事項

MIY-1613の完了時点では、ユーザー側で直ちに実施が必要な作業はない。

ただし、MIY-1614以降で以下の確認が必要になる見込み。

- BIA送信後ステータス更新バッチの個別仕様資料が存在するか。
- IWS要求電文の出力機能を今回Stage 1に含めるか。
- SimGate/HULFTの正式なフォルダ構成、ジョブ名、文字コード、ファイル名規則。
- HPK/BIAの「未送信ファイル管理」を画面で行うか、運用手順で行うか。

## 7. 調査時の注意

PowerShellでは日本語パスの参照に問題はなかった。一方、Pythonで一部の日本語パスが文字化けし、固定パス指定に失敗するケースがあった。Excel/PPTX等を機械的に読む場合は、PowerShell側でパス解決してから処理するか、ファイル列挙結果を入力として渡す方法を使う。
