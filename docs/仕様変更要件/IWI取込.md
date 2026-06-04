# IWI電文対応 保税倉庫貨物在庫更新バッチプログラム
## 1. 概要

HULFTにて受信し、指定されたフォルダにセットされたIWI電文ファイル（固定長テキスト）を読み込み、ファイル内に記載された「HAWB番号」をキーにして保税倉庫データベースに接続し、ハウステーブルを更新する。

## 2. 動作環境
*   **実行言語**: Python 3.x
*   **実行形態**: HULFT 許可電文受信フォルダ - 受信後ジョブ にて、実施

## 3. 入出力仕様
### 3.1. 入力ファイル（HPK送信電文ファイル）
*   **格納フォルダ**: `[設定ファイルで指定した入力フォルダパス]`
*   **ファイル形式**: NACCS EDI形式（固定長テキスト）
*   **文字コード**: `EUC-JP` (※SimGateサーバのファイルインターフェースを利用する場合はEUC-JP)
*   **ファイル名規則**: 任意のファイル名（拡張子 `.txt`） 注) 現行ファイル名規則にて調整

### 3.3. データベース（更新対象）
* 設計書_定義値ステータス管理.xlsx (ワークシート)ステータスマッピング を修正

## 4. 処理フロー
1.  **初期化処理**　config.ini の読み込み
2.  **データベース接続**
3.  **指定したファイルを取得**
4.  **貨物レコード毎に反復処理（メインループ）-- ステータス変更 **
5.  **ファイルの移動**
6.  **終了処理**

## Usage

```
Usage:
    python stock_check_iwi.py --input <file_path> --config <config_path> --log-dir <log_dir>

Description:
    IWI電文ファイルを読み込み、ハウステーブルを更新・登録する。
    処理ログを通常ログに出力し、エラー発生時はエラーログを出力する。
    ジョブ管理ソフトからの実行を想定し、終了ステータスを返します。

Arguments:
    --input <file_path>
        取込対象の入力ファイルパスを指定します。
    --config <config_path>
        データベース接続情報などを記載した設定ファイルを指定します。
    --log-dir <log_dir>
        通常ログおよびエラーログの出力先ディレクトリを指定します。

Return Codes:
    0　正常終了
    1　入力ファイルエラー　例: ファイルが存在しない、読み取り不可、形式不正
    2　データベース接続エラー
    3　データ更新エラー
    9　想定外エラー
```

## シーケンス図 IWI要求電文、IWI結果電文

```mermaid
sequenceDiagram
autonumber

participant CC01 as カーゴチェック補機
participant CC00 as カーゴチェック主機
participant HulftSnd(CC) as HULFT<br>主機 配信F

participant Hulft(sg) as HULFT<br>on SimGate.
participant SimGateSnd as SimGate<br>送信フォルダ
participant NACCS

%%1 IWI要求電文
CC01-->>CC00: IWI要求
CC00->>HulftSnd(CC): IWI要求電文出力
HulftSnd(CC)-->>HulftSnd(CC): ファイル監視
HulftSnd(CC)->>Hulft(sg): IWI要求電文
Hulft(sg)->>SimGateSnd: IWI要求電文
SimGateSnd->>NACCS: IWI要求電文
```
```mermaid
sequenceDiagram
autonumber

participant CC01 as カーゴチェック補機
participant CC00 as カーゴチェック主機
participant HulftRcv(CC) as HULFT<br>主機 集信F

participant Hulft(sg) as HULFT<br>on SimGate.
participant SimGateRcv as SimGate<br>受信フォルダ
participant NACCS

%%2 IWI結果電文
NACCS->>SimGateRcv: IWI結果電文
Hulft(sg)-->>SimGateRcv: ファイル監視
SimGateRcv->>HulftRcv(CC): IWI結果電文
HulftRcv(CC)-->>CC00: 航空ハウス情報<br>更新バッチP
```

