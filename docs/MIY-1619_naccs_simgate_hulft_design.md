# MIY-1619 NACCS電文・SimGate/HULFT連携設計案

作成日: 2026-06-04

## 1. 目的

CargoCheck SimGate Stage 1 対応として、HPK、OUT、BIA、IWI、IWS、許可通知について、CargoCheck、HULFT、SimGate 間のファイル連携方式を基本設計へ反映できる粒度で整理する。

本資料は基本設計書へ転記するための更新案であり、HULFTの正式ジョブ名は今回の基本設計書には記載しない前提とする。

## 2. 根拠資料

| 区分 | 根拠 |
| --- | --- |
| 仕様変更要件 | `docs/仕様変更要件/` 配下資料 |
| 連携フォルダ・ファイル名 | Linear `MIY-1641` コメント、修正版 `配信受信フォルダなど2.xlsx` の確認結果 |
| 機能設計方針 | `docs/MIY-1616_function_design_update.md` |
| DB・ステータス方針 | `docs/MIY-1618_db_status_update.md` |
| IWI/IWS要求電文 | `docs/MIY-1648_1649_iwi_iws_material_check.md`、Linear `MIY-1648`、`MIY-1649` コメント |
| 許可通知更新 | `docs/MIY-1650_clearance_update_check.md`、Linear `MIY-1650` コメント |
| NACCS共通仕様 | `docs/仕様変更要件/EDI電文仕様/3_1.pdf` |
| IWI資料 | `docs/仕様変更要件/IWI/` |
| IWS資料 | `docs/仕様変更要件/IWS/` |

## 3. 設計前提

- 設計範囲は CargoCheck とバッチプログラムとする。
- SimGate との直接通信仕様、HULFTの正式ジョブ名、SimGate側の内部処理は本基本設計の対象外とする。
- CargoCheck 主機と SimGate 間の電文ファイル転送は HULFT で行う。
- 文字コードは `EUC-JP` とする。
- ファイル転送時の圧縮は行わない。
- HULFTジョブ名は本基本設計書には記載しない。
- `拠点CD` の表記は `保税蔵置場CD` に統一する。
- 受信結果系の IWI、IWS、許可通知は、指定受信フォルダ内の全ファイルを対象とし、取込プログラム内部でファイル種別などを判定する。

## 4. ファイル配置一覧

| 電文 | 区分 | ファイル名規則 | CargoCheck側フォルダ | SimGate側フォルダ | CargoCheck側処理 |
| --- | --- | --- | --- | --- | --- |
| HPK | 要求 | `HPK-{保税蔵置場CD}-YYMMDDHHMI-999.txt` | `c:\hulft\snd\hpk` | `/home/hulft/rcv` | HPK電文作成、配置 |
| BIA | 要求 | `BIA-{保税蔵置場CD}-YYMMDDHHMI-999.txt` | `c:\hulft\snd\bia` | `/home/hulft/rcv` | BIA電文作成、配置 |
| OUT | 要求 | `OUT-{保税蔵置場CD}-YYMMDDHHMI-999.txt` | `c:\hulft\snd\out` | `/home/hulft/rcv` | OUT電文作成、配置 |
| IWI | 要求 | `IWI-{保税蔵置場CD}-YYMMDDHHMI-999.txt` | `c:\hulft\snd\iwi` | `/home/hulft/rcv` | `stock_request_iwi.py` |
| IWS | 要求 | `IWS-{保税蔵置場CD}-YYMMDDHHMI-999.txt` | `c:\hulft\snd\iws` | `/home/hulft/rcv` | `stock_request_iws.py` |
| IWI | 結果 | 指定なし。受信フォルダ内の全ファイルを取込対象とし、プログラム内部で判定 | `c:\hulft\rcv\iwi` | `/home/hulft/snd` | `stock_check_iwi.py` |
| IWS | 結果 | 指定なし。受信フォルダ内の全ファイルを取込対象とし、プログラム内部で判定 | `c:\hulft\rcv\iws` | `/home/hulft/snd` | `stock_check_iws.py` |
| 許可通知 | 結果 | 指定なし。受信フォルダ内の全ファイルを取込対象とし、プログラム内部で判定 | `c:\hulft\rcv\clear` | `/home/hulft/snd` | `update_cargo_cleared.py` |

## 5. 電文別連携フロー

### 5.1 HPK要求

1. CargoCheckの航空輸入搬入処理でHPK電文を作成する。
2. 作成ファイルを `c:\hulft\snd\hpk` に配置する。
3. HULFTが対象ファイルを検知し、SimGate側 `/home/hulft/rcv` へ転送する。
4. HULFT配信成功後、`status_update_hpk.py` を実行する。
5. 対象貨物のステータスを HPK配信済相当へ更新する。

補足:
- HPK/BIA/OUTのファイル出力時点では、配信済ステータスへ更新しない。
- 未送信ファイルは運用手順で管理し、手動でHULFT配信フォルダへ移動する再送運用を許容する。

### 5.2 BIA要求

1. CargoCheckの海上輸入搬入処理でBIA電文を作成する。
2. 作成ファイルを `c:\hulft\snd\bia` に配置する。
3. HULFTが対象ファイルを検知し、SimGate側 `/home/hulft/rcv` へ転送する。
4. HULFT配信成功後、BIA用ステータス更新バッチを実行する。
5. 対象貨物のステータスを BIA配信済相当へ更新する。

補足:
- BIAの処理仕様はHPKに準じる。
- バッチ名およびステータス定義値は後続のバッチ設計で確定する。

### 5.3 OUT要求

1. CargoCheckの搬出処理でOUT電文を作成する。
2. 作成ファイルを `c:\hulft\snd\out` に配置する。
3. HULFTが対象ファイルを検知し、SimGate側 `/home/hulft/rcv` へ転送する。
4. HULFT配信成功後、`status_update_out.py` を実行する。
5. 対象貨物のステータスをOUT送信済相当へ更新する。

補足:
- OUTもファイル出力時点では配信済ステータスへ更新しない。
- 現時点では、HULFT配信フォルダへの出力を標準動作とする。

### 5.4 IWI要求・結果取込

1. `stock_request_iwi.py` がIWI要求電文を作成する。
2. 作成ファイルを `c:\hulft\snd\iwi` に配置する。
3. HULFTが対象ファイルを検知し、SimGate側 `/home/hulft/rcv` へ転送する。
4. NACCS/SimGate側でIWI結果が作成される。
5. HULFTが結果ファイルを `c:\hulft\rcv\iwi` に集信する。
6. `stock_check_iwi.py` が受信フォルダ内ファイルを読み取り、対象航空輸入ハウス情報を更新する。

IWI要求電文の設計反映事項:
- 業務コードは `IWI`。
- 保税蔵置場コードは `HWH` に設定する。
- `HWH` 以外の任意条件はCargoCheckから出力しない。
- `SIG`、`PST` は `config.ini` 設定値とする。
- `stock_request_iwi.py` は1業務最大30件単位で要求電文を分割作成する。
- 要求電文作成時にNACCS履歴テーブルへは登録しない。

### 5.5 IWS要求・結果取込

1. `stock_request_iws.py` がIWS要求電文を作成する。
2. 作成ファイルを `c:\hulft\snd\iws` に配置する。
3. HULFTが対象ファイルを検知し、SimGate側 `/home/hulft/rcv` へ転送する。
4. NACCS/SimGate側でIWS結果が作成される。
5. HULFTが結果ファイルを `c:\hulft\rcv\iws` に集信する。
6. `stock_check_iws.py` が受信フォルダ内ファイルを読み取り、対象海上輸入ハウス情報を更新する。

IWS要求電文の設計反映事項:
- 業務コードは `IWS`。
- 起動プログラムは `stock_request_iws.py`。
- `PLC` は保税蔵置場CDまたは保税地域コードを設定する。
- `KND`、`IES`、`STS`、`ODD` は `config.ini` 設定値とする。
- `KND` 初期値は `B`、`IES` 初期値は `23` とする。
- `STS`、`ODD` 初期値はブランクとする。
- コンテナ、コンテナ番号一覧、蔵入承認済貨物も出力対象とする。
- 要求電文作成時にNACCS履歴テーブルへは登録しない。

### 5.6 許可通知結果取込

1. NACCS/SimGate側でIDC処理結果電文などの許可通知関連ファイルが作成される。
2. HULFTが結果ファイルを `c:\hulft\rcv\clear` に集信する。
3. `update_cargo_cleared.py` が受信フォルダ内ファイルを読み取る。
4. 電文内の出力情報コードが `config.ini` の許可・承認対象コードに含まれる場合、許可済更新対象として扱う。
5. 航空はMAWB/HAWB、海上はB/L番号系キーで対象ハウスを検索する。
6. 対象ハウスを許可済相当へ更新する。

許可通知取込の設計反映事項:
- CargoCheck基本設計ではAsiaxOne取込用フォルダへの連携は対象外とする。
- 航空・海上とも対象とする。
- `update_cargo_cleared.py` はオプション設定で航空用・海上用を区別する。
- 航空用はIDC処理結果電文の項番4をHAWB、項番5をMAWBとして扱う。
- 海上用はB/L番号系キーで検索する。
- `clearance_permit_date` は電文内許可日時を優先し、取得できない場合は取込日時を使用する。
- ステータス更新はCargoCheckのIWI/IWSファイル取込の更新仕様に合わせる。

## 6. 共通シーケンス

### 6.1 要求電文送信

```mermaid
sequenceDiagram
    participant CC as CargoCheck / Batch
    participant SND as Send Folder
    participant HULFT as HULFT
    participant SG as SimGate / NACCS
    participant UPD as Status Update Batch

    CC->>CC: 要求電文作成
    CC->>SND: 電文ファイル配置
    HULFT->>SND: 監視・検知
    HULFT->>SG: ファイル転送
    HULFT->>UPD: 配信後バッチ起動
    UPD->>CC: CargoCheck DB更新
```

### 6.2 結果電文受信

```mermaid
sequenceDiagram
    participant SG as SimGate / NACCS
    participant HULFT as HULFT
    participant RCV as Receive Folder
    participant BATCH as Import Batch
    participant DB as CargoCheck DB

    SG->>HULFT: 結果電文ファイル配置
    HULFT->>RCV: CargoCheck主機へ集信
    HULFT->>BATCH: 受信後バッチ起動
    BATCH->>RCV: 対象ファイル読取
    BATCH->>DB: ハウス情報・ステータス更新
    BATCH->>RCV: 処理済/エラー退避
```

## 7. HULFT連携設計への反映事項

| 項目 | 設計方針 |
| --- | --- |
| 監視対象 | `c:\hulft\snd\hpk`、`c:\hulft\snd\bia`、`c:\hulft\snd\out`、`c:\hulft\snd\iwi`、`c:\hulft\snd\iws` |
| 集信対象 | `c:\hulft\rcv\iwi`、`c:\hulft\rcv\iws`、`c:\hulft\rcv\clear` |
| 文字コード | `EUC-JP` |
| 圧縮 | なし |
| HULFTジョブ名 | 基本設計書には記載しない |
| 配信後処理 | HPK/BIA/OUTは配信成功後にステータス更新バッチを実行 |
| 集信後処理 | IWI/IWS/許可通知は集信後に取込バッチを実行 |
| エラー時 | バッチ設計でログ、戻り値、処理済/エラー退避を定義 |

## 8. DB・ステータス設計との接続

| 対象 | 更新方針 |
| --- | --- |
| HPK | HULFT配信成功後に `HPK_COMPLETED` 相当へ更新 |
| BIA | HULFT配信成功後に `BIA_COMPLETED` 相当へ更新 |
| OUT | HULFT配信成功後に `OUTBOUND` 相当へ更新 |
| IWI結果 | 航空輸入ハウスの在庫確認関連項目を更新 |
| IWS結果 | 海上輸入ハウスの在庫確認関連項目を更新 |
| 許可通知 | `house_status=APPROVED`、`clearance_permit_date` 更新を基本とする |

補足:
- HPK/BIA/OUTのファイル出力済状態は、既存のNACCSファイル履歴で表現できるため、新規貨物ステータス追加は必須としない。
- 配信日時、配信結果、バッチ実行結果をCargoCheck DBで保持するかは、バッチ設計またはレビュー課題として扱う。

## 9. 基本設計書への反映先

| 反映先 | 反映内容 |
| --- | --- |
| `01.システム全体構成図` | CargoCheck主機、HULFT、SimGate、NACCS間のファイル連携構成 |
| `02.機能一覧` | FN303、FN304、FN304-1、FN306、FN403、FN404、FN501の連携概要 |
| `05.データベース設計` | NACCSファイル履歴、ハウスステータス、許可日時、在庫確認関連項目 |
| `07.NACCS電文` | 電文別ファイル名、フォルダ、文字コード、要求/結果区分 |
| 新規または既存バッチ設計資料 | バッチ一覧、起動契機、引数、戻り値、ログ、エラー処理 |
| 運用設計 | 未送信ファイルの手動再送、処理済/エラー退避、再取込手順 |

## 10. 残課題

| 課題 | 扱い |
| --- | --- |
| BIA用ステータス更新バッチの正式ファイル名 | MIY-1620 バッチ設計で確定 |
| HULFT配信成功/失敗の取得方法 | MIY-1620 バッチ設計で確定 |
| バッチログ、戻り値、処理済/エラー退避の詳細 | MIY-1620 バッチ設計で確定 |
| 許可・承認対象の出力情報コード初期値一覧 | MIY-1650成果を基本設計ドラフトへ反映時に確認 |
| 海上許可通知のB/L番号系キーの詳細項目 | MIY-1650成果を基本設計ドラフトへ反映時に確認 |
| 配信結果・バッチ実行結果をDB管理するか | MIY-1622 レビュー課題として整理 |

## 11. MIY-1619の結論

Stage 1 のNACCS/SimGate/HULFT連携は、CargoCheck主機上の `c:\hulft\snd\*` と `c:\hulft\rcv\*` を境界として設計する。要求電文はCargoCheckまたはバッチが作成して送信フォルダへ配置し、結果電文はHULFT集信後にバッチがCargoCheck DBへ反映する。

HPK/BIA/OUTは、ファイル出力と配信後ステータス更新を分離する。IWI/IWSは、要求電文作成と結果取込をそれぞれバッチ化する。許可通知は、処理結果電文の出力情報コードを `config.ini` で判定し、航空・海上の対象ハウスを許可済へ更新する。
