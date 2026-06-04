# MIY-1621 基本設計書更新ドラフト

作成日: 2026-06-04

## 1. 目的

CargoCheck SimGate Stage 1 対応について、これまで作成した要件整理、影響調査、機能設計、画面・操作設計、DB・ステータス設計、NACCS/SimGate/HULFT連携設計、バッチ設計を、既存基本設計書の構成に合わせて反映するためのドラフトを作成する。

本資料は既存Excel/PDFへ転記する前の反映案であり、未確定事項は「要確認」または「レビュー課題」として明記する。

## 2. 反映対象の基本設計資料

| 既存資料 | 反映方針 |
| --- | --- |
| `docs/04.基本設計/01.システム全体構成図/構成図.xlsx` | CargoCheck主機、HULFT、SimGate、NACCSのファイル連携を追加 |
| `docs/04.基本設計/02.機能一覧/機能一覧.xlsx` | FN303、FN304、FN304-1、FN306、FN403、FN404、FN501の変更・追加を反映 |
| `docs/04.基本設計/03.画面一覧・画面遷移図/画面一覧.xlsx` | 画面追加なしを基本とし、既存画面の操作変更・表示変更を反映 |
| `docs/04.基本設計/04.画面設計/C300.航空輸入/【航空輸入】画面設計.xlsx` | HPK、OUT、IWI、許可通知関連の操作・表示方針を反映 |
| `docs/04.基本設計/04.画面設計/D400.海上輸入/【海上輸入】画面設計.xlsx` | BIA、IWS、許可通知関連の操作・表示方針を反映 |
| `docs/04.基本設計/04.画面設計/E500.在庫管理/【在庫管理】画面設計.xlsx` | IWI/IWS結果取込、在庫確認結果表示の扱いを反映 |
| `docs/04.基本設計/05.データベース設計/` | ステータス更新、NACCSファイル履歴、許可日時、在庫確認関連項目の利用方針を反映 |
| `docs/04.基本設計/07.NACCS電文/` | HPK/OUT/BIA/IWI/IWS/許可通知の電文、フォルダ、ファイル名、文字コードを反映 |
| 新規または既存バッチ設計資料 | Stage 1対象バッチ一覧、起動契機、引数、戻り値、ログ、エラー処理を追加 |
| `docs/04.基本設計/09.課題管理表/課題管理表.xlsx` | 残課題、レビュー課題、実装前確認事項を反映 |

## 3. システム全体構成図 反映ドラフト

### 3.1 追加構成要素

| 構成要素 | 役割 |
| --- | --- |
| CargoCheck主機 | 電文ファイル作成、HULFT送受信フォルダ配置、受信後DB更新 |
| HULFT | CargoCheck主機とSimGate間のファイル転送 |
| SimGate | NACCS連携の中継。CargoCheck基本設計では内部処理詳細は対象外 |
| NACCS | HPK/OUT/BIA/IWI/IWS/許可通知の接続先 |
| バッチプログラム | 配信後ステータス更新、IWI/IWS要求作成、IWI/IWS結果取込、許可通知取込 |

### 3.2 追加する接続

```mermaid
flowchart LR
    CC["CargoCheck主機"]
    SND["c:\\hulft\\snd\\*"]
    RCV["c:\\hulft\\rcv\\*"]
    HULFT["HULFT"]
    SG["SimGate"]
    NACCS["NACCS"]
    BATCH["Batch Programs"]
    DB["CargoCheck DB"]

    CC --> SND
    SND --> HULFT
    HULFT --> SG
    SG --> NACCS
    NACCS --> SG
    SG --> HULFT
    HULFT --> RCV
    RCV --> BATCH
    BATCH --> DB
```

設計注記:
- 文字コードは `EUC-JP`。
- ファイル圧縮は行わない。
- HULFTジョブ名は基本設計書には記載しない。
- 設計範囲はCargoCheckとバッチプログラム。

## 4. 機能一覧 反映ドラフト

| 機能ID | 機能名 | 区分 | 反映内容 |
| --- | --- | --- | --- |
| FN303 | HPK出力・送信 | 変更 | HPK電文をHULFT送信フォルダへ配置し、HULFT配信後にステータス更新バッチを実行 |
| FN304 | IWI電文取込 | 変更 | 既存の手動取込に加え、HULFT受信後の自動取込バッチを設計対象に追加 |
| FN304-1 | 許可通知情報取込 | 追加 | HULFT受信後、処理結果電文の出力情報コードを判定し、航空/海上ハウスを許可済へ更新 |
| FN306 | OUT送信 | 変更 | OUT電文をHULFT送信フォルダへ配置し、HULFT配信後にOUT送信済相当へ更新 |
| FN403 | BIA出力・送信 | 変更 | BIA電文をHULFT送信フォルダへ配置し、HULFT配信後にステータス更新バッチを実行 |
| FN404 | IWS電文取込 | 変更 | IWS要求作成とHULFT受信後の自動取込をStage 1対象に追加 |
| FN501 | IWI電文取込（搬出後） | 変更 | 搬出後のIWI要求作成と結果取込をバッチ連携として追加 |

## 5. 画面・操作設計 反映ドラフト

### 5.1 共通方針

- Stage 1では大規模な新規画面は追加しない。
- HPK/BIA/OUTの「ファイル出力」と「配信済ステータス更新」は責務を分離する。
- HPK/BIAの未送信ファイルは運用手順で管理し、手動再送を許容する。
- IWI/IWS結果取込はHULFT受信後の自動取込を基本設計へ追加する。
- 取込結果の画面確認は既存の在庫確認・取込結果確認の導線を優先する。

### 5.2 航空輸入 C300

| 対象 | 反映内容 |
| --- | --- |
| HPK出力 | 出力先をHULFT送信フォルダ `c:\hulft\snd\hpk` とする |
| OUT送信 | 出力先をHULFT送信フォルダ `c:\hulft\snd\out` とする |
| IWI要求 | `stock_request_iwi.py` により `c:\hulft\snd\iwi` へ出力 |
| IWI結果取込 | `stock_check_iwi.py` によるHULFT受信後自動取込を追加 |
| 許可通知取込 | `update_cargo_cleared.py --mode air` によりMAWB/HAWBで許可済更新 |

### 5.3 海上輸入 D400

| 対象 | 反映内容 |
| --- | --- |
| BIA出力 | 出力先をHULFT送信フォルダ `c:\hulft\snd\bia` とする |
| IWS要求 | `stock_request_iws.py` により `c:\hulft\snd\iws` へ出力 |
| IWS結果取込 | `stock_check_iws.py` によるHULFT受信後自動取込を追加 |
| 許可通知取込 | `update_cargo_cleared.py --mode sea` によりB/L番号系キーで許可済更新 |

### 5.4 在庫管理 E500

| 対象 | 反映内容 |
| --- | --- |
| IWI結果 | 航空輸入ハウスの在庫確認関連項目を更新 |
| IWS結果 | 海上輸入ハウスの在庫確認関連項目を更新 |
| 取込結果 | ログまたは既存画面で確認。新規画面要否はレビュー課題 |

## 6. NACCS電文設計 反映ドラフト

| 電文 | 要求/結果 | ファイル名規則 | CargoCheck側フォルダ | 処理 |
| --- | --- | --- | --- | --- |
| HPK | 要求 | `HPK-{保税蔵置場CD}-YYMMDDHHMI-999.txt` | `c:\hulft\snd\hpk` | HPK電文作成、HULFT配信 |
| BIA | 要求 | `BIA-{保税蔵置場CD}-YYMMDDHHMI-999.txt` | `c:\hulft\snd\bia` | BIA電文作成、HULFT配信 |
| OUT | 要求 | `OUT-{保税蔵置場CD}-YYMMDDHHMI-999.txt` | `c:\hulft\snd\out` | OUT電文作成、HULFT配信 |
| IWI | 要求 | `IWI-{保税蔵置場CD}-YYMMDDHHMI-999.txt` | `c:\hulft\snd\iwi` | `stock_request_iwi.py` |
| IWS | 要求 | `IWS-{保税蔵置場CD}-YYMMDDHHMI-999.txt` | `c:\hulft\snd\iws` | `stock_request_iws.py` |
| IWI | 結果 | 指定なし。フォルダ内全ファイルを取込対象 | `c:\hulft\rcv\iwi` | `stock_check_iwi.py` |
| IWS | 結果 | 指定なし。フォルダ内全ファイルを取込対象 | `c:\hulft\rcv\iws` | `stock_check_iws.py` |
| 許可通知 | 結果 | 指定なし。フォルダ内全ファイルを取込対象 | `c:\hulft\rcv\clear` | `update_cargo_cleared.py` |

## 7. バッチ設計 反映ドラフト

| バッチ | 起動契機 | 主処理 | 戻り値 |
| --- | --- | --- | --- |
| `status_update_hpk.py` | HPK HULFT配信成功後 | HPK配信済相当へ更新 | 0/1/2/3/9 |
| `status_update_bia.py` | BIA HULFT配信成功後 | BIA配信済相当へ更新 | 0/1/2/3/9 |
| `status_update_out.py` | OUT HULFT配信成功後 | OUT送信済相当へ更新 | 0/1/2/3/9 |
| `stock_request_iwi.py` | CargoCheck操作または運用起動 | IWI要求電文作成 | 0/1/2/3/9 |
| `stock_request_iws.py` | CargoCheck操作または運用起動 | IWS要求電文作成 | 0/1/2/3/9 |
| `stock_check_iwi.py` | IWI HULFT集信後 | 航空在庫確認結果取込 | 0/1/2/3/9 |
| `stock_check_iws.py` | IWS HULFT集信後 | 海上在庫確認結果取込 | 0/1/2/3/9 |
| `update_cargo_cleared.py` | 許可通知 HULFT集信後 | 許可済更新 | 0/1/2/3/9 |

共通戻り値:
- `0`: 正常終了
- `1`: 処理対象なし
- `2`: 一部エラー
- `3`: 入力・設定エラー
- `9`: システムエラー

## 8. DB・ステータス設計 反映ドラフト

### 8.1 既存テーブル利用方針

| テーブル | 利用方針 |
| --- | --- |
| `t_naccs_files` | HPK/BIA/OUT等のNACCSファイル履歴に継続利用 |
| `t_import_air_naccs_transactions` | 航空NACCSファイルとハウスの対応に継続利用 |
| `t_import_sea_naccs_transactions` | 海上NACCSファイルとハウスの対応に継続利用 |
| `t_import_air_houses` | HPK/OUT/IWI/許可通知の更新対象 |
| `t_import_sea_houses` | BIA/IWS/許可通知の更新対象 |

### 8.2 ステータス更新方針

| 対象 | 更新タイミング | 更新内容 |
| --- | --- | --- |
| HPK | HULFT配信成功後 | `HPK_COMPLETED` 相当 |
| BIA | HULFT配信成功後 | `BIA_COMPLETED` 相当 |
| OUT | HULFT配信成功後 | `OUTBOUND` 相当 |
| IWI結果 | HULFT集信後 | 航空ハウスの在庫確認関連項目 |
| IWS結果 | HULFT集信後 | 海上ハウスの在庫確認関連項目 |
| 許可通知 | HULFT集信後 | `house_status=APPROVED`、`clearance_permit_date` |

### 8.3 追加DB検討事項

| 検討事項 | 判断 |
| --- | --- |
| ファイル出力済専用ステータス | NACCSファイル履歴で表現可能なため必須追加しない |
| バッチ実行結果テーブル | レビュー課題。ログ/処理済/エラー退避で開始する案 |
| HULFT配信結果保持 | レビュー課題 |

## 9. 運用設計 反映ドラフト

| 運用項目 | 方針 |
| --- | --- |
| 未送信ファイル | 運用手順で管理し、手動でHULFT送信フォルダへ移動して再送可能とする |
| 処理済ファイル | `processed_dir` へ退避する |
| エラーファイル | `error_dir` へ退避する |
| ログ | バッチ単位、ファイル単位、対象キー単位で出力する |
| 再処理 | エラー原因解消後、対象ファイルを受信フォルダへ戻して再実行する案 |
| 監視 | 戻り値とログを運用監視対象とする |

## 10. 差分一覧

| No | 区分 | 既存 | 変更後 |
| --- | --- | --- | --- |
| 1 | 連携方式 | CargoCheck内のファイル出力・手動取込中心 | HULFT経由でSimGateへ送受信 |
| 2 | HPK | 出力時点で処理が完結する設計が中心 | HULFT配信後のステータス更新へ分離 |
| 3 | BIA | HPK類似だが詳細整理不足 | HPK準拠でHULFT配信後更新へ分離 |
| 4 | OUT | 出力・搬出処理中心 | HULFT配信後にOUT送信済相当へ更新 |
| 5 | IWI | 既存手動取込あり | 要求作成バッチ、HULFT受信後自動取込を追加 |
| 6 | IWS | 既存手動取込あり | Stage 1対象として要求作成・結果自動取込を追加 |
| 7 | 許可通知 | 基本設計に機能なし | 新規FN304-1として追加 |
| 8 | ファイル名 | 電文別に未整理 | 修正版資料の規則で統一 |
| 9 | 文字コード | 資料上 `EUC` / `EUC-JP` 表記揺れ | `EUC-JP` に統一 |
| 10 | HULFTジョブ名 | 記載要否未確定 | 基本設計書には記載しない |
| 11 | AsiaxOne連携 | 許可通知連携対象の可能性あり | CargoCheck基本設計の対象外 |
| 12 | バッチ設計 | 個別仕様未整理 | 共通引数、戻り値、ログ、エラー処理を追加 |

## 11. 要確認・レビュー課題

| 課題 | 反映先 |
| --- | --- |
| `status_update_bia.py` の正式名称 | バッチ設計 |
| HULFTからバッチへ渡す引数形式 | バッチ設計、運用設計 |
| HULFT配信成功/失敗のファイル単位取得方法 | バッチ設計、運用設計 |
| バッチ実行結果をDBで管理するか | DB設計、運用設計 |
| 許可・承認対象コード初期値一覧 | 許可通知取込設計、`config.ini` |
| 海上許可通知のB/L番号系項目詳細 | 許可通知取込設計 |
| 取込結果確認用の新規画面が必要か | 画面設計 |

## 12. MIY-1621の結論

基本設計書ドラフトとしては、既存資料を直接編集する前に、以下の単位で更新するのが妥当である。

1. システム全体構成図に、CargoCheck主機、HULFT、SimGate、NACCS、バッチプログラムの連携を追加する。
2. 機能一覧に、FN304-1を追加し、FN303/FN304/FN306/FN403/FN404/FN501を変更扱いで更新する。
3. NACCS電文設計に、電文別の送受信フォルダ、ファイル名規則、文字コード、処理バッチを追加する。
4. バッチ設計資料を新規作成または既存資料へ追加し、共通仕様とバッチ別仕様を反映する。
5. DB・ステータス設計には、既存テーブル利用を基本とし、追加DB管理はレビュー課題として残す。
6. 画面設計は新規画面追加を前提にせず、既存画面の操作・表示注記を中心に反映する。
