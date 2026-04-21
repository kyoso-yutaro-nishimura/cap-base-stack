# UI5 Freestyleアプリ設計コンテキスト（OpenUI5対応 Table表示・初期データ投入・エラー回避）

## 目的
- CAPの新規エンティティ（例: DemoItem）をOData V4サービスとして公開し、UI5 FreestyleアプリでSmartTable＋SmartFilterBar表示・検索を実現する。
- UI5/Fioriのベストプラクティス・命名規約・i18n・依存管理・レスポンシブ設計を徹底する。

## 技術スタック・制約
- SAP CAP (Node.js)
- CDS（db/配下に新規モデルファイル）
- OData V4 サービス（srv/配下で公開）
- OpenUI5 Freestyle（app/freestyle-demo/webapp）
- sap.m.Table, sap.m.Column, sap.m.Toolbar, sap.m.SearchField などOpenUI5標準コントロールのみ利用
- i18n（app/freestyle-demo/webapp/i18n）
- sap.ui.comp, sap.m.FilterBar, SmartTable, SmartFilterBar等は一切使わない（CDN 404/モジュールエラー回避）

## ディレクトリ構成（例）
```
app/
  freestyle-demo/
    webapp/
      Component.js
      index.html
      manifest.json
      ext/
        view/
          App.view.xml
          Main.view.xml
        controller/
          Main.controller.js
      i18n/
        i18n.properties
```
db/
  demo.cds
srv/
  demo-service.cds
```

## 命名規約
- 変数: ハンガリアン記法（oModel, aItems, sId, iCount, fnHandler など）
- コントローラ: `project名.ext.controller.Main`
- ビュー: `project名.ext.view.Main`、`App`（ルート）
- i18n: すべてのUIテキストはi18n参照

## UI設計
- App.view.xml: <App id="app" /> のみ
- Main.view.xml:
  - <Page>直下にToolbar（Title, SearchField）
  - Table（itemsバインド、Column定義、ToolbarのSearchFieldで検索連携）
- レイアウトはVBox等でレスポンシブ対応

## manifest.json・ODataサービス設計
- sap.ui5/routing: Freestyle標準（sap.m.routing.Router, controlId: "app"）
- sap.ui5/dependencies/libs: sap.m, sap.ui.core
- **`rootView` の設定が必須**（未設定だと `"Control with ID app could not be found"` エラーが発生する）:
  ```json
  "sap.ui5": {
    "rootView": {
      "viewName": "<namespace>.ext.view.App",
      "type": "XML",
      "id": "app"
    },
    ...
  }
  ```
- ODataモデル: mainService, uriは必ずCAPサービスのエンドポイント（例：/demo-service/）に合わせる
- mainServiceのuri例：
  - CAPデフォルト: /odata/v4/<namespace>/
  - サービス名やnamespaceに応じて、実際の公開パス（例：/odata/v4/demo/）を確認し、manifest.jsonのuriに設定すること
- Tableのitemsバインディングは必ずODataのエンティティセット名「DemoItems」をルート（"{/DemoItems}"）でバインドする

## Component.js
- sap/ui/core/UIComponent継承
- initでthis.getRouter().initialize()呼び出し

## i18n
- すべてのテキストはi18n.propertiesで管理

- Table: items="{/DemoItems}" でODataバインド（ODataサービスでDemoItemsとして公開されていること）
- Toolbar: Title, SearchField配置
- SearchField: onSearchでTableのitemsバインディングをフィルタ

## OData V4 コントローラー実装の注意

**重要: OData V4 では V2 の `read()` / `create()` / `update()` は使用できない。**

| 操作 | V2（NG） | V4（OK） |
|------|----------|----------|
| 一覧取得 | `oModel.read("/DemoItems", {...})` | バインディングが自動ロード / `oBinding.requestContexts()` |
| 検索フィルタ | `oModel.read(..., {filters: [...]})` | `oBinding.filter(aFilters)` |
| 作成 | `oModel.create(...)` | `oBinding.create({...})` |

コントローラーの `onInit()` では OData V4 の場合、データの明示的ロードは**不要**。
バインディング（`items="{/DemoItems}"`）が自動的にデータをロードする。

```javascript
// NG（V2 API - V4 では TypeError になる）
onInit: function () {
    const oModel = this.getOwnerComponent().getModel();
    oModel.read("/DemoItems", { ... }); // oModel.read is not a function エラー
},

// OK（V4 - onInit での明示的ロードは不要、バインディングに任せる）
onInit: function () {
    Log.info("コントローラー初期化完了");
},

// OK（V4 - 明示的にデータ取得したい場合）
onInit: function () {
    const oModel = this.getOwnerComponent().getModel();
    const oBinding = oModel.bindList("/DemoItems");
    oBinding.requestContexts().then(function (aContexts) {
        Log.info("件数: " + aContexts.length);
    });
},
```

検索フィルタは V4 でもバインディングの `.filter()` で実装可能：
```javascript
onSearch: function (oEvent) {
    const sQuery = oEvent.getParameter("query");
    const oBinding = this.byId("demoItemTable").getBinding("items");
    const aFilters = sQuery
        ? [new Filter({ filters: [new Filter("name", FilterOperator.Contains, sQuery), new Filter("category", FilterOperator.Contains, sQuery)], and: false })]
        : [];
    oBinding.filter(aFilters);
}
```


## サンプルエンティティ・初期データ・OData公開例
- db/demo.cds:
```
namespace demo;
entity DemoItem {
  key ID : UUID;
  name  : String(100);
  category : String(50);
  price : Decimal(10,2);
}
```
- db/data/demo-DemoItem.csv:
```
ID,name,category,price
11111111-1111-1111-1111-111111111111,サンプル商品A,カテゴリ1,1000
22222222-2222-2222-2222-222222222222,サンプル商品B,カテゴリ2,2000
33333333-3333-3333-3333-333333333333,サンプル商品C,カテゴリ1,1500
```
- srv/demo-service.cds:
```
using { demo as my } from '../db/demo';
service DemoService {
  entity DemoItems as projection on my.DemoItem;
}
```
- manifest.json例：
```
{
  ...
  "sap.app": {
    ...
    "dataSources": {
      "mainService": {
        "uri": "/odata/v4/demo/",
        "type": "OData",
        "settings": { "odataVersion": "4.0" }
      }
    }
  },
  ...
  "sap.ui5": {
    ...
    "models": {
      "": {
        "dataSource": "mainService",
        ...
      }
    }
  }
}
```
- Main.view.xmlのTableバインディング：
```
<Table id="DemoItemTable" items="{/DemoItems}">
```

---


## CDN/依存/エラー回避の注意

- index.htmlでUIComponentを配置する場合は、必ずComponentContainerを利用すること（Componentを直接newしてplaceAtしない）。
  例：
    sap.ui.require(["sap/ui/core/ComponentContainer"], function(ComponentContainer) {
      new ComponentContainer({
        name: "<namespace>",
        settings: { id: "appComponent" },
        async: true
      }).placeAt("content");
    });
  これにより「placeAt is not a function」エラーを回避できる。
  ※OpenUI5/FioriのUIComponentベースアプリはComponentContainer経由が必須。



## CAPサーバー起動・確認手順
- `cds watch` でCAPサーバーを起動し、http://localhost:4004/demo-service/$metadata でODataメタデータが取得できることを確認
- http://localhost:4004/demo-service/DemoItems で初期データが取得できることを確認

---


【重要】
- manifest.jsonのmainService.uriは必ず「/odata/v4/demo/」など、実際の公開パスに合わせること
- Tableのitemsバインディングは必ず「{/DemoItems}」とする
- これによりODataメタデータ404やNot Foundエラー、バインディングエラーは発生しない
- **`sap.ui5.rootView` は必ず設定すること**（未設定だと `"Control with ID app could not be found"` エラー）
- **コントローラーで OData V4 の `read()` は絶対に使わないこと**（`oModel.read is not a function` エラー）

この設計方針・構成に従い、各種ファイルを作成・実装してください。
（OpenUI5のみで動作・初期データ投入・CDN/依存/コントロール制約・ODataサービス/パス/バインディング/起動手順まで徹底）
