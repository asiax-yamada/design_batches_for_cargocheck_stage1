# MIY-1620 バッチ設計更新案

作成日: 2026-06-04

## 1. 目的

SimGate Stage 1 対応で追加・変更されるバッチ処理について、基本設計書へ反映するためのバッチ一覧、起動契機、処理フロー、引数、戻り値、ログ、エラー処理を整理する。

## 2. 根拠資料

| 区分 | 根拠 |
| --- | --- |
| NACCS/SimGate/HULFT連携 | `docs/MIY-1619_naccs_simgate_hulft_design.md` |
| 機能設計更新案 | `docs/MIY-1616_function_design_update.md` |
| DB・ステータス設計更新案 | `docs/MIY-1618_db_status_update.md` |
| IWI/IWS要求電文 | `docs/MIY-1648_1649_iwi_iws_material_check.md` |
| 許可通知取込 | `docs/MIY-1650_clearance_update_check.md` |
| 現行ソース確認 | `cargo_check_android_win/windows/AsiaxDev/BondedWarehouse/Pages/StockPage.xaml.cs`、`SeaCarryOutPage.xaml.cs`、`IWIReader`、`IWSReader` |

## 3. 設計前提

- バッチプログラムは Python を優先する。
- CargoCheck既存設定を優先し、不足する設定のみ専用 `config.ini` に定義する。
- HULFTジョブ名は基本設計書には記載しない。
- HULFT配信・集信そのものはHULFTの責務とし、CargoCheck側バッチは配信後/集信後のDB反映を担当する。
- 文字コードは `EUC-JP` とする。
- ファイル転送時の圧縮は行わない。
- 要求電文作成時は、原則として `t_naccs_files` / `t_import_*_naccs_transactions` へ登録しない。ただしHPK/BIA/OUTの既存NACCS履歴登録は継続利用する。

## 4. バッチ一覧

| バッチID | プログラム名 | 区分 | 対象 | 起動契機 | 状態 |
| --- | --- | --- | --- | --- | --- |
| BT-HPK-01 | `status_update_hpk.py` | ステータス更新 | HPK | HULFT配信成功後 | 新規設計 |
| BT-BIA-01 | `status_update_bia.py` | ステータス更新 | BIA | HULFT配信成功後 | 名称案 |
| BT-OUT-01 | `status_update_out.py` | ステータス更新 | OUT | HULFT配信成功後 | 新規設計 |
| BT-IWI-REQ-01 | `stock_request_iwi.py` | 要求電文作成 | IWI | CargoCheck操作または運用バッチ起動 | 新規設計 |
| BT-IWS-REQ-01 | `stock_request_iws.py` | 要求電文作成 | IWS | CargoCheck操作または運用バッチ起動 | 新規設計 |
| BT-IWI-RCV-01 | `stock_check_iwi.py` | 結果取込 | IWI | HULFT集信後 | 現行IWI取込ロジックをバッチ化 |
| BT-IWS-RCV-01 | `stock_check_iws.py` | 結果取込 | IWS | HULFT集信後 | 現行IWS取込ロジックをバッチ化 |
| BT-CLR-01 | `update_cargo_cleared.py` | 結果取込 | 許可通知 | HULFT集信後 | 新規設計 |

## 5. 共通仕様

### 5.1 共通引数

| 引数 | 必須 | 内容 |
| --- | --- | --- |
| `--config <path>` | 任意 | 専用 `config.ini` のパス。未指定時は既定パスを使用 |
| `--input <path>` | 条件付き | 対象ファイルまたは対象ディレクトリ。HULFT後続起動ではファイル単位またはフォルダ単位のどちらも許容 |
| `--log-dir <path>` | 任意 | ログ出力先。未指定時は設定ファイル値を使用 |
| `--processed-dir <path>` | 任意 | 処理済ファイル退避先 |
| `--error-dir <path>` | 任意 | エラーファイル退避先 |
| `--dry-run` | 任意 | DB更新せず検証のみ行う。実装時に必要性を判断 |

### 5.2 共通戻り値

| 戻り値 | 意味 | 扱い |
| --- | --- | --- |
| `0` | 正常終了 | 全対象ファイル・全対象レコードを処理完了 |
| `1` | 処理対象なし | 対象ファイルなし、または更新対象データなし |
| `2` | 一部エラー | 一部ファイルまたは一部レコードでエラー。処理可能分は反映済み |
| `3` | 入力・設定エラー | 設定不足、引数不正、対象フォルダなし |
| `9` | システムエラー | DB接続失敗、想定外例外など |

### 5.3 共通ログ

| ログ項目 | 内容 |
| --- | --- |
| 実行開始/終了日時 | バッチ単位で出力 |
| プログラム名・バージョン | 追跡用 |
| 引数・設定ファイルパス | 秘密情報は出力しない |
| 対象ファイル名 | ファイル単位で出力 |
| 処理件数 | 読取件数、更新件数、スキップ件数、エラー件数 |
| 対象キー | MAWB/HAWB、B/L番号、保税蔵置場CDなど |
| エラー詳細 | ファイル名、行番号、対象キー、例外内容 |

### 5.4 共通エラー処理

| エラー | 処理方針 |
| --- | --- |
| 対象ファイルなし | 戻り値 `1`。異常扱いにはしない |
| ファイル読取不可 | 対象ファイルをエラー退避し、戻り値 `2` または `9` |
| 文字コード不正 | エラー退避し、ログへ出力 |
| 対象データ未検出 | スキップまたは警告としてログへ出力。ファイル単位の扱いは詳細設計で確定 |
| DB更新失敗 | トランザクションをロールバックし、戻り値 `9` |
| 一部レコード失敗 | 可能な場合は正常分を継続し、戻り値 `2` |

## 6. バッチ別設計

### 6.1 `status_update_hpk.py`

| 項目 | 内容 |
| --- | --- |
| 目的 | HULFT配信成功後、HPK対象貨物をHPK配信済相当へ更新する |
| 起動契機 | HPK要求ファイルのHULFT配信成功後 |
| 入力 | HPK要求ファイル、またはファイル名から特定できるNACCSファイル履歴 |
| 更新対象 | 航空輸入ハウス、NACCSファイル履歴、NACCSトランザクション |
| 更新内容 | `cargo_status` を `HPK_COMPLETED` 相当へ更新 |
| 主キー候補 | `t_naccs_files.file_name`、`t_import_air_naccs_transactions`、MAWB/HAWB |

処理フロー:
1. 引数・設定を検証する。
2. HPK対象ファイルを特定する。
3. NACCSファイル履歴または電文内容から対象ハウスを特定する。
4. 対象ハウスを `HPK_COMPLETED` 相当へ更新する。
5. 処理件数をログ出力する。

### 6.2 `status_update_bia.py`

| 項目 | 内容 |
| --- | --- |
| 目的 | HULFT配信成功後、BIA対象貨物をBIA配信済相当へ更新する |
| 起動契機 | BIA要求ファイルのHULFT配信成功後 |
| 入力 | BIA要求ファイル、またはファイル名から特定できるNACCSファイル履歴 |
| 更新対象 | 海上輸入ハウス、NACCSファイル履歴、NACCSトランザクション |
| 更新内容 | `cargo_status` を `BIA_COMPLETED` 相当へ更新 |
| 備考 | 処理仕様はHPKに準じる |

処理フロー:
1. 引数・設定を検証する。
2. BIA対象ファイルを特定する。
3. NACCSファイル履歴または電文内容から対象ハウスを特定する。
4. 対象ハウスを `BIA_COMPLETED` 相当へ更新する。
5. 処理件数をログ出力する。

### 6.3 `status_update_out.py`

| 項目 | 内容 |
| --- | --- |
| 目的 | HULFT配信成功後、OUT対象貨物をOUT送信済相当へ更新する |
| 起動契機 | OUT要求ファイルのHULFT配信成功後 |
| 入力 | OUT要求ファイル、またはファイル名から特定できるNACCSファイル履歴 |
| 更新対象 | 航空/海上輸入ハウス、NACCSファイル履歴、NACCSトランザクション |
| 更新内容 | `cargo_status` を `OUTBOUND` 相当へ更新 |

処理フロー:
1. 引数・設定を検証する。
2. OUT対象ファイルを特定する。
3. NACCSファイル履歴または電文内容から対象ハウスを特定する。
4. 対象ハウスを `OUTBOUND` 相当へ更新する。
5. 処理件数をログ出力する。

### 6.4 `stock_request_iwi.py`

| 項目 | 内容 |
| --- | --- |
| 目的 | IWI要求電文を作成し、HULFT送信フォルダへ配置する |
| 起動契機 | CargoCheck操作または運用バッチ起動 |
| 出力先 | `c:\hulft\snd\iwi` |
| ファイル名 | `IWI-{保税蔵置場CD}-YYMMDDHHMI-999.txt` |
| 文字コード | `EUC-JP` |
| DB履歴登録 | 要求電文作成時は登録しない |

入力項目方針:
- `HWH` に保税蔵置場CDを設定する。
- `HWH` 以外の任意条件はCargoCheckから出力しない。
- `SIG`、`PST` は `config.ini` 設定値を使用する。
- 1業務最大30件単位でファイルを分割作成する。

処理フロー:
1. 設定から保税蔵置場CD、`SIG`、`PST`、出力先を取得する。
2. IWI要求対象を抽出する。
3. 30件単位に分割する。
4. NACCS共通入力項目とIWI入力項目を組み立てる。
5. `EUC-JP` でファイル出力する。
6. 出力ファイル名と件数をログ出力する。

### 6.5 `stock_request_iws.py`

| 項目 | 内容 |
| --- | --- |
| 目的 | IWS要求電文を作成し、HULFT送信フォルダへ配置する |
| 起動契機 | CargoCheck操作または運用バッチ起動 |
| 出力先 | `c:\hulft\snd\iws` |
| ファイル名 | `IWS-{保税蔵置場CD}-YYMMDDHHMI-999.txt` |
| 文字コード | `EUC-JP` |
| DB履歴登録 | 要求電文作成時は登録しない |

入力項目方針:
- `PLC` に保税蔵置場CDまたは保税地域コードを設定する。
- `KND`、`IES`、`STS`、`ODD` は `config.ini` 設定値を使用する。
- `KND` 初期値は `B`、`IES` 初期値は `23`。
- `STS`、`ODD` 初期値はブランク。
- コンテナ、コンテナ番号一覧、蔵入承認済貨物も出力対象に含める。

処理フロー:
1. 設定から保税蔵置場CD、`KND`、`IES`、`STS`、`ODD`、出力先を取得する。
2. IWS要求対象を抽出する。
3. NACCS共通入力項目とIWS入力項目を組み立てる。
4. `EUC-JP` でファイル出力する。
5. 出力ファイル名と件数をログ出力する。

### 6.6 `stock_check_iwi.py`

| 項目 | 内容 |
| --- | --- |
| 目的 | IWI結果ファイルを取り込み、航空輸入ハウスの在庫確認関連情報を更新する |
| 起動契機 | HULFT集信後 |
| 入力先 | `c:\hulft\rcv\iwi` |
| 対象ファイル | フォルダ内の全ファイル。プログラム内部でファイル種別を判定 |
| 更新対象 | `t_import_air_houses` |

更新項目候補:
- `house_status`
- `last_inventory_check_at`
- `is_inventory_check_target`
- `naccs_inventory_quantity`
- `clearance_permit_date` は現行IWI取込仕様に従う

処理フロー:
1. 受信フォルダから対象ファイルを取得する。
2. ファイル種別と文字コードを判定する。
3. IWI結果を解析する。
4. HAWB等のキーで航空輸入ハウスを検索する。
5. 在庫確認関連項目を更新する。
6. 処理済ファイルを退避する。

### 6.7 `stock_check_iws.py`

| 項目 | 内容 |
| --- | --- |
| 目的 | IWS結果ファイルを取り込み、海上輸入ハウスの在庫確認関連情報を更新する |
| 起動契機 | HULFT集信後 |
| 入力先 | `c:\hulft\rcv\iws` |
| 対象ファイル | フォルダ内の全ファイル。プログラム内部でファイル種別を判定 |
| 更新対象 | `t_import_sea_houses` |

更新項目候補:
- `house_status`
- `last_inventory_check_at`
- `is_inventory_check_target`
- `naccs_inventory_quantity`
- `clearance_permit_date` は現行IWS取込仕様に従う

処理フロー:
1. 受信フォルダから対象ファイルを取得する。
2. ファイル種別と文字コードを判定する。
3. IWS結果を解析する。
4. B/L番号系キーで海上輸入ハウスを検索する。
5. 在庫確認関連項目を更新する。
6. 処理済ファイルを退避する。

### 6.8 `update_cargo_cleared.py`

| 項目 | 内容 |
| --- | --- |
| 目的 | 許可通知関連の処理結果電文を取り込み、航空/海上ハウスを許可済へ更新する |
| 起動契機 | HULFT集信後 |
| 入力先 | `c:\hulft\rcv\clear` |
| 対象ファイル | フォルダ内の全ファイル。プログラム内部で出力情報コードを判定 |
| 更新対象 | `t_import_air_houses`、`t_import_sea_houses` |
| モード | `--mode air` / `--mode sea` |

判定方針:
- IDC処理結果電文の出力情報コードで許可・承認を判定する。
- 許可・承認対象の出力情報コードは `config.ini` に定義する。
- C2電文の申告控コードは許可済更新対象コードとは分けて扱う。

検索キー:
- 航空: 項番4をHAWB、項番5をMAWBとして扱う。
- 海上: B/L番号系キーで検索する。

更新方針:
- `house_status=APPROVED` を基本とする。
- `clearance_permit_date` は電文内許可日時を優先し、なければ取込日時を使用する。
- `cargo_status` はIWI/IWS取込仕様に合わせる。許可通知取込で独自更新は原則行わない。

処理フロー:
1. 引数・設定を検証する。
2. 受信フォルダから対象ファイルを取得する。
3. 出力情報コードを取得する。
4. `approved_output_codes` に含まれる場合のみ許可済更新対象とする。
5. `--mode` に応じて航空/海上の検索キーを抽出する。
6. 対象ハウスを検索し、許可済情報を更新する。
7. 処理済/エラーファイルを退避し、ログ出力する。

## 7. `config.ini` 設定案

```ini
[common]
encoding = EUC-JP
log_dir = c:\hulft\logs
processed_dir = c:\hulft\processed
error_dir = c:\hulft\error

[hpk]
send_dir = c:\hulft\snd\hpk

[bia]
send_dir = c:\hulft\snd\bia

[out]
send_dir = c:\hulft\snd\out

[iwi_request]
send_dir = c:\hulft\snd\iwi
sig =
pst =
max_records_per_file = 30

[iws_request]
send_dir = c:\hulft\snd\iws
knd = B
ies = 23
sts =
odd =

[iwi_result]
receive_dir = c:\hulft\rcv\iwi

[iws_result]
receive_dir = c:\hulft\rcv\iws

[clearance]
receive_dir = c:\hulft\rcv\clear
approved_output_codes = AAD1AG3,AAX1AG3,AAD1DG3,AAD1GG3,AAD1KG3,AAD1NG3,AAD1BJ2,AAD1RG2
```

補足:
- 許可・承認対象コードの初期値一覧は、MIY-1650の内容をもとに基本設計ドラフト作成時に再確認する。
- 既存CargoCheck設定で保持できる項目は、専用 `config.ini` では重複管理しない。

## 8. バッチ実行結果管理

基本設計上は、まずログファイルと処理済/エラー退避フォルダで運用管理する案とする。DBでバッチ実行結果を管理する場合は、以下の追加設計が必要となる。

| 追加管理項目 | 用途 |
| --- | --- |
| バッチ実行ID | 実行単位の追跡 |
| 対象ファイル名 | ファイル単位の処理状況 |
| 処理開始/終了日時 | 処理時間と障害調査 |
| 戻り値 | HULFT後続ジョブ・運用監視との連携 |
| 処理件数 | 正常/警告/エラー件数 |
| エラー内容 | 再処理判断 |

DB管理を行うかは `MIY-1622` のレビュー課題とする。

## 9. 基本設計書への反映先

| 反映先 | 反映内容 |
| --- | --- |
| 機能一覧 | バッチ対象機能の追加、既存取込機能の自動起動扱い |
| NACCS電文設計 | 電文別バッチ、フォルダ、ファイル名、文字コード |
| DB・ステータス設計 | バッチによるステータス更新タイミング |
| 運用設計 | HULFT後続起動、再処理、処理済/エラー退避 |
| 新規バッチ設計資料 | 本資料のバッチ一覧、引数、戻り値、ログ、エラー処理 |

## 10. 残課題

| 課題 | 扱い |
| --- | --- |
| `status_update_bia.py` の正式名称 | 実装設計時に確定 |
| HULFTからバッチへ渡す引数形式 | HULFT設定確定時に確認 |
| 配信成功/失敗をファイル単位でどう受け取るか | HULFT設定確定時に確認 |
| 処理済/エラー退避をDB管理するか | MIY-1622レビュー課題 |
| 許可・承認対象コードの初期値一覧 | MIY-1621ドラフト作成時に確認 |
| 海上許可通知のB/L番号系項目 | MIY-1621ドラフト作成時に確認 |

## 11. MIY-1620の結論

Stage 1 のバッチ設計は、HULFT配信後にHPK/BIA/OUTのステータス更新を行うバッチ群と、HULFT集信後にIWI/IWS/許可通知を取り込むバッチ群に分ける。IWI/IWS要求電文は、CargoCheck操作または運用バッチ起動で作成し、HULFT送信フォルダへ配置する。

共通の引数、戻り値、ログ、エラー処理を定義することで、後続の詳細設計・実装時に各バッチの責務を明確にできる。HULFT設定やDBでの実行結果管理は未確定要素が残るため、レビュー課題として扱う。
