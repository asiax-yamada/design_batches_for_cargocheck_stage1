# IWI電文対応 保税倉庫貨物在庫要求バッチプログラム
## 1. 概要

HULFTにて、SimGateサーバに送信する IWI要求電文ファイルの作成と所定フォルダへの配置。

## 2. 動作環境
*   **実行言語**: Python 3.x
*   **実行形態**: CargoCheckの実施ボタンにて起動し、IWI要求電文を作成。HULFTはファイル監視機能にて、要求電文ファイルを発見し、ファイルをSIMGATEに配信。

## 3. 入出力仕様

## 4. 処理フロー
1.  **初期化処理**　config.ini(or CargoCheck用設定ファイル) の読み込み
2.  
3.  
4.  
5.  **ファイルの移動**
6.  **終了処理**

## Usage

```
Usage:
    python stock_request_iwi.py --config <config_path> --log-dir <log_dir>

Description:
    処理ログを通常ログに出力し、エラー発生時はエラーログを出力する。
    ジョブ管理ソフトからの実行を想定し、終了ステータスを返します。

Arguments:
    --config <config_path>
        蔵置場コードなどを記載した設定ファイルを指定します。(CargoCheckの設定ファイルを利用可能か検討、利用不可の場合は、専用の設定ファイルを用意)
    --log-dir <log_dir>
        通常ログおよびエラーログの出力先ディレクトリを指定します。

Return Codes:
    0　正常終了
    1　設定ファイルエラー　例: ファイルが存在しない、読み取り不可、形式不正
    2　データベース接続エラー　(未使用) 
    3　データ更新エラー (未使用)
    9　想定外エラー
```

## シーケンス図 IWI要求電文、IWI結果電文

```mermaid
sequenceDiagram
autonumber

participant CC01 as カーゴチェック補機
participant CC00 as カーゴチェック主機<br>stock_request_iwi.py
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

