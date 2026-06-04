# MIY-1615 既存ソース影響調査

作成日: 2026-06-03

## 目的

SimGate導入に伴う仕様変更について、現行 CargoCheck ソースの影響箇所を調査し、基本設計書へ反映すべき変更点を整理する。

本資料では、回答済みの確認事項と現行ソースから確認できた事実のみを記載する。IWI要求電文、IWS要求電文、許可通知情報の取得・更新仕様は未確定資料が残っているため、詳細設計判断は残件Issueへ分離する。

## 調査対象

- 現行ソース: `cargo_check_android_win`
- 既存基本設計: `docs/04.基本設計`
- 仕様変更要件: `docs/仕様変更要件`
- 確認済み事項: `docs/MIY-1614_requirement整理.md`

## 確認済みの前提

- 設計対象は CargoCheck と関連バッチプログラム。
- HULFTジョブ名は CargoCheck 基本設計書には記載しない。
- HULFT連携の文字コードは EUC-JP。
- ファイル転送時の圧縮は行わない。
- HPK/BIAの未送信ファイルは運用手順で管理し、再送信は手動で行う。
- HPK/BIA/OUTの出力制限は行わない。
- BIA送信後ステータス更新はHPKに準じる。
- IWS関連はStage1に含め、IWIと同等の方式を前提とする。

## 現行ソースの主な構造

### NACCSファイル出力

現行のHPK/BIA/OUT出力は、WindowsアプリのC#ロジックに実装されている。

| 区分 | 呼出画面 | 出力ロジック | 現行動作 |
| --- | --- | --- | --- |
| HPK | `windows/AsiaxDev/BondedWarehouse/SubPages/ImportSubPages/AirCarryInPage.xaml.cs` | `Logic/NaccsLogic/HPKWriter.cs` | ファイル作成、NACCS取引履歴登録、貨物ステータス更新を同一処理で実施 |
| BIA | `windows/AsiaxDev/BondedWarehouse/SubPages/ImportSubPages/SeaCarryINPage.xaml.cs` | `Logic/NaccsLogic/BIAWriter.cs` | ファイル作成、NACCS取引履歴登録、貨物ステータス更新を同一処理で実施 |
| OUT | `windows/AsiaxDev/BondedWarehouse/SubPages/ImportSubPages/AirCarryOutPage.xaml.cs` | `Logic/NaccsLogic/OutWriter.cs` | ファイル作成、NACCS取引履歴登録、貨物ステータス更新を同一処理で実施 |

根拠:

- `AirCarryInPage.xaml.cs` では `HPKWriter(masterId, houseIds, hpkParam)` を生成し、`WriteToFiles()` を呼び出している。
- `SeaCarryINPage.xaml.cs` では `BIAWriter(masterId, houseIds)` を生成し、`WriteToFiles()` を呼び出している。
- `AirCarryOutPage.xaml.cs` では `OutWriter(masterId, houseIds)` を生成し、`WriteToFiles()` を呼び出している。
- `HPKWriter.cs` は `PreProcessHouse` 内で `CargoStatusAll.HPK_COMPLETED` へ更新している。
- `BIAWriter.cs` は `PreProcessHouse` 内で `CargoStatusAll.BIA_COMPLETED` へ更新している。
- `OutWriter.cs` は `PreProcessHouse` 内で `CargoStatusAll.OUTBOUND` へ更新している。

### NACCSファイル管理

NACCSファイル名、出力先、件数上限、履歴登録は既存のNACCS共通ロジックで管理されている。

| 要素 | 現行実装 |
| --- | --- |
| ファイル設定マスタ | `m_naccs_file_configs` |
| ファイル履歴 | `t_naccs_files` |
| 航空NACCS取引履歴 | `t_import_air_naccs_transactions` |
| 海上NACCS取引履歴 | `t_import_sea_naccs_transactions` |
| 共通処理 | `windows/AsiaxDev/BondedWarehouse/Logic/NaccsLogic/NaccsLogicBase.cs` |

根拠:

- `NaccsLogicBase.cs` の `GetNewNaccsFileName` は `m_naccs_file_configs.file_name_format` を使用してファイル名を生成する。
- `NaccsLogicBase.cs` の `SaveNaccsTransaction` は `t_naccs_files` と航空/海上NACCS取引履歴を登録する。
- DDLでは `m_naccs_file_configs`、`t_naccs_files`、`t_import_air_naccs_transactions`、`t_import_sea_naccs_transactions` が定義されている。

### IWI/IWS取込

現行のIWI/IWSは、Windowsアプリから手動実行する取込処理として実装されている。

| 区分 | 呼出画面 | 取込ロジック | 現行動作 |
| --- | --- | --- | --- |
| IWI | `StockPage.xaml.cs`、`AirCarryOutPage.xaml.cs` | `Logic/NaccsLogic/IWIReader.cs` | 指定フォルダ内の `*.txt` を読込、成功時バックアップ、失敗時エラーフォルダ移動 |
| IWS | `StockPage.xaml.cs`、`SeaCarryOutPage.xaml.cs` | `Logic/NaccsLogic/IWSReader.cs` | 指定フォルダ内の `*.txt` を読込、成功時バックアップ、失敗時エラーフォルダ移動 |

根拠:

- `StockPage.xaml.cs` は `IWIReader` と `IWSReader` を呼び出している。
- `AirCarryOutPage.xaml.cs` は `IWIReader` を呼び出している。
- `SeaCarryOutPage.xaml.cs` は `IWSReader` を呼び出している。
- `IWIReader.cs` は `NaccsFileType.IWI`、`IWSReader.cs` は `NaccsFileType.IWS` を使用している。

### ステータス定義

貨物ステータスは `windows/AsiaxDev/BondedWarehouseCore/api/ApiValues.cs` の `CargoStatusAll` に定義されている。

| ステータス | 用途 |
| --- | --- |
| `HPK_COMPLETED` | HPK済 |
| `BIA_COMPLETED` | BIA済 |
| `OUTBOUND` | OUT済 |

現行ソース内に `HPK_FILEOUT` というステータス定義は確認できなかった。HPK/BIA/OUTの出力状況は、画面ロジック上ではNACCS取引履歴の作成日時有無から判定している箇所がある。

根拠:

- `AirCarryInLogic.cs` は HPK出力状況をNACCS取引履歴の `CreatedAt` 有無で判定している。
- `SeaCarryInLogic.cs` は BIA出力状況をNACCS取引履歴の `CreatedAt` 有無で判定している。
- `AirCarryOutLogic.cs` は OUT出力状況をNACCS取引履歴の `CreatedAt` 有無で判定している。

## 仕様変更による影響

### 1. HPK/BIA/OUTの出力処理とステータス更新の分離

現行では、HPK/BIA/OUTのファイル作成処理内でステータス更新まで行っている。SimGate導入後は、HULFT配信フォルダへファイルを配置した時点と、HULFT配信後にステータスを完了へ更新する時点を分ける必要がある。

基本設計で決めること:

- CargoCheck画面からのHPK/BIA/OUT出力は「ファイル作成のみ」とするか。
- 出力時にNACCS取引履歴は現行通り登録するか。
- `HPK_COMPLETED`、`BIA_COMPLETED`、`OUTBOUND` への更新は、配信後ステータス更新バッチへ移すか。
- 出力済状態を既存のNACCS取引履歴で表現するか、新しい貨物ステータスを追加するか。

設計方針案:

- 出力済状態は、既存の `t_naccs_files` と `t_import_*_naccs_transactions` による判定を優先する。
- `HPK_COMPLETED`、`BIA_COMPLETED`、`OUTBOUND` はHULFT配信後の更新結果として扱う。
- 現行Writerは「ファイル作成・履歴登録」と「貨物ステータス更新」を分離できる構造へ変更する前提で基本設計に反映する。

### 2. HULFT配信フォルダへの出力先変更

確認済みのHULFT配信フォルダは以下。

| 区分 | 出力ファイル名 | CargoCheck側フォルダ |
| --- | --- | --- |
| HPK要求 | `HPK-{保税蔵置場CD}-YYMMDDHHMI-999.txt` | `c:\hulft\snd\hpk` |
| BIA要求 | `BIA-{保税蔵置場CD}-YYMMDDHHMI-999.txt` | `c:\hulft\snd\bia` |
| OUT要求 | `OUT-{保税蔵置場CD}-YYMMDDHHMI-999.txt` | `c:\hulft\snd\out` |
| IWI要求 | `IWI-{保税蔵置場CD}-YYMMDDHHMI-999.txt` | `c:\hulft\snd\iwi` |
| IWS要求 | `IWS-{保税蔵置場CD}-YYMMDDHHMI-999.txt` | `c:\hulft\snd\iws` |

基本設計で決めること:

- 既存の `m_naccs_file_configs` に上記フォルダ/ファイル名規則を設定するか。
- `保税蔵置場CD` を既存CargoCheck設定から取得するか、バッチ専用 `config.ini` から取得するか。
- 既存の `file_name_format` で `HPK-{保税蔵置場CD}-YYMMDDHHMI-999.txt` 形式を表現できるか。

### 3. IWI/IWS要求電文作成バッチの追加

現行ソースでは、IWI/IWSの取込Readerは存在するが、IWI/IWS要求電文を作成するWriterまたはPythonバッチは確認できなかった。

確認できなかったもの:

- `stock_request_iwi.py`
- IWS要求電文作成バッチ
- IWI要求Writer
- IWS要求Writer

基本設計で決めること:

- IWI/IWS要求電文作成はPythonバッチとして新規作成するか。
- 既存C#のNACCS共通ロジックとDB設定を参照するか、Python側で独立した設定ファイルを持つか。
- IWI/IWS要求電文フォーマットは残件Issueの資料確定後に反映する。

残件Issue:

- `MIY-1648` 資料作成: IWI要求電文仕様
- `MIY-1649` 資料作成: IWS要求電文仕様

### 4. IWI/IWS結果取込の自動化

現行のIWI/IWS取込はWindowsアプリ画面からの手動実行である。SimGate導入後は、HULFT受信後に以下のバッチで自動取込する前提となる。

| 区分 | 受信フォルダ | 起動プログラム |
| --- | --- | --- |
| IWI結果 | `c:\hulft\rcv\iwi` | `stock_check_iwi.py` |
| IWS結果 | `c:\hulft\rcv\iws` | `stock_check_iws.py` |

基本設計で決めること:

- 現行 `IWIReader.cs` / `IWSReader.cs` と同等ロジックをPythonバッチへ移植するか。
- 既存Windowsアプリの手動取込機能を残すか、運用上非推奨にするか。
- 取込済み/エラー/バックアップのフォルダ構成を現行方式に合わせるか、HULFT受信フォルダ配下で新設するか。

### 5. 許可通知情報取得・更新バッチの追加

現行ソースでは、許可通知結果を受信してCargoCheckの通関許可情報を更新するPythonバッチは確認できなかった。

確認できなかったもの:

- `update_cargo_cleared.py`
- 許可通知結果専用Reader

既存DBには、航空/海上ハウスに以下の更新候補項目が存在する。

- `house_status`
- `clearance_permit_date`
- `cargo_status`

基本設計で決めること:

- 許可通知結果の対象ファイル種別判定方法。
- 航空/海上ハウスの検索キー。
- `house_status`、`clearance_permit_date`、`cargo_status` の更新条件。
- 更新済みファイル、エラーファイル、ログ、戻り値。

残件Issue:

- `MIY-1650` 資料作成: 許可通知情報の取得・更新仕様

### 6. Androidアプリへの影響

今回確認した範囲では、Androidアプリ側にHPK/BIA/OUTのNACCSファイル作成処理は見つからなかった。Android側は搬入/搬出などのスキャン種別を扱っており、SimGate連携そのものはWindowsアプリおよびバッチ側の変更が中心となる。

ただし、貨物ステータス定義やAPIレスポンス仕様を変更する場合は、Android表示・同期処理への影響確認が必要となる。

## 基本設計書への反映候補

| 設計書領域 | 反映内容 |
| --- | --- |
| 機能設計 | HPK/BIA/OUT出力と配信後ステータス更新の責務分離、IWI/IWS要求作成、IWI/IWS結果取込、許可通知更新 |
| 画面設計 | HPK/BIA/OUTの出力操作、送信済/未送信の表示、手動再送運用との関係 |
| DB設計 | NACCS履歴テーブルの利用方針、必要ならステータス追加、バッチ実行ログ/エラー管理 |
| 外部連携設計 | HULFTフォルダ、ファイル名規則、EUC-JP、圧縮なし、ファイル検出単位 |
| バッチ設計 | `status_update_hpk.py`、`status_update_bia.py`、`status_update_out.py`、`stock_request_iwi.py`、IWS要求作成、`stock_check_iwi.py`、`stock_check_iws.py`、`update_cargo_cleared.py` |
| 運用設計 | 未送信ファイル管理、手動再送、エラー時の再処理単位 |

## 未確定事項

以下は残件Issueの回答・資料化後に、基本設計へ反映する。

- IWI要求電文のフォーマット、出力項目、固定値/設定値/DB取得元。
- IWS要求電文のフォーマット、出力項目、IWIとの差分。
- 許可通知結果のファイル判定、航空/海上更新キー、更新項目、更新条件。

## MIY-1615の結論

現行ソース上、SimGate導入で最も影響が大きいのは、NACCSファイル出力時に貨物ステータスを即時更新している点である。基本設計では、HPK/BIA/OUTの「ファイル出力」と「HULFT配信後ステータス更新」を分離する方針を明確化する必要がある。

IWI/IWS結果取込は既存C#ロジックがあるため、処理仕様の参考にできる。一方で、IWI/IWS要求作成および許可通知更新は現行ソースに該当バッチが確認できないため、新規バッチとして基本設計に起こす必要がある。
