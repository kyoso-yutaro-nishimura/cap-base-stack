# Copilotコンテキストエンジニアリング サンプル

## 目的
project2/webappで、ODataサービス（capDemoService）のUserエンティティをテーブル表示し、FilterBarで検索できるFioriアプリを作成する。

## 前提
- OData V4サービス `/odata/v4/service/capDemoService/` がCAPで公開済み
- Userエンティティの定義：
  - key ID : UUID
  - userid : String
  - username : String

## 要件
- SAPUI5（Fiori ElementsまたはFreestyle）でテーブル（sap.m.Tableまたはsap.ui.table.Table）を表示
- OData V4モデルをmanifest.jsonで定義し、Userエンティティをバインド
- FilterBar（SmartFilterBar等）でuserid/usernameで検索可能
- i18n対応（テキストはi18n.properties経由で表示）
- レスポンシブ対応

## 期待するファイル・構成
- `webapp/manifest.json`：ODataモデルとルーティング設定
- `webapp/ext/view/Main.view.xml`：テーブル＋FilterBarのUI定義
- `webapp/ext/view/Main.controller.js`：検索・データ取得ロジック（必要に応じて）
- `webapp/i18n/i18n.properties`：UIテキスト
- 必要に応じて`annotations.cds`でUI.LineItemやSelectionFields注釈

## 追加指示例
- テーブルのカラムはuserid, usernameを表示
- FilterBarの検索項目もuserid, username
- 検索時はODataの$filterクエリでサーバサイドフィルタ
- 標準のFioriデザインガイドラインに準拠
