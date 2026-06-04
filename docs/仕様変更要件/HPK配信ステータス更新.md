# HPK送信電文連動 搬入貨物ステータス更新バッチプログラム
## 1. 概要

指定された入力フォルダに配置されているHPK業務の送信電文ファイル（固定長テキスト）を順次読み込み、ファイル内に記載された「マスタ番号（MAWB番号）」および「HAWB番号」を抽出します。抽出した情報をキーにして保税倉庫データベースに接続し、該当する搬入貨物レコードのステータスを「配信済」に更新します。

## 2. 動作環境
*   **実行言語**: Python 3.x
*   **実行形態**: HULFT HPK配信 - 正常時ジョブ にて、実施

## 3. 入出力仕様
### 3.1. 入力ファイル（HPK送信電文ファイル）
*   **格納フォルダ**: `[設定ファイルで指定した入力フォルダパス]`
*   **ファイル形式**: NACCS EDI形式（固定長テキスト）
*   **文字コード**: `EUC-JP` (※SimGateサーバのファイルインターフェースを利用する場合はEUC-JP)
*   **ファイル名規則**: 任意のファイル名（拡張子 `.txt`） 注) 現行ファイル名規則にて調整

### 3.2. データベース（更新対象）
* 設計書_定義値ステータス管理.xlsx (ワークシート)ステータスマッピング を修正

## 4. 処理フロー
1.  **初期化処理**　config.ini の読み込み
2.  **データベース接続**
3.  **指定したファイルを取得**
4.  **貨物レコード毎に反復処理（メインループ）-- ステータス変更**
5.  **ファイルの移動**
6.  **終了処理**

## Usage

```
Usage:
    python status_update_hpk.py --input <file_path> --config <config_path> --log-dir <log_dir>

Description:
    HPK電文ファイルを読み込み、貨物ステータスをHPK送信済に変更する。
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

## シーケンス図 HPK配信とステータス更新

```mermaid
sequenceDiagram
autonumber

participant CC01 as カーゴチェック補機
participant CC00 as カーゴチェック主機
participant HPK-F as 主機 HPK出力F
participant Hulft(CC) as HULFT<br>主機 配信F
participant Hulft(sg) as HULFT<br>on SimGate.
participant SimGate as SimGate<br>送信フォルダ
participant NACCS

%%1 HPK出力
Hulft(CC)-->>Hulft(CC): ファイル監視
alt HPK配信
CC01-->>CC00: HPK配信指示
CC00->>Hulft(CC): HPK出力
Hulft(CC)->>Hulft(sg): ファイル転送(圧縮)
Hulft(CC)-->>CC00: ステータス更新バッチ実行(配信済)
Hulft(sg)->>SimGate: HPK電文ファイル
SimGate->>NACCS: HPK
end
alt HPK出力のみ
CC01-->>CC00: HPK出力指示
CC00->>HPK-F: HPK出力
HPK-F-->>Hulft(CC): 手動でHPKファイル配置
Hulft(CC)->>Hulft(sg): ファイル転送(圧縮)
Hulft(CC)-->>CC00: ステータス更新バッチ実行(配信済)
Hulft(sg)->>SimGate: HPK電文ファイル
SimGate->>NACCS: HPK
end
```