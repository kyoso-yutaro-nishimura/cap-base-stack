# Plan: freestyle-demo UI5アプリ実装

## TL;DR
`app/freestyle-demo/` 配下にUI5 FreestyleアプリをゼロからBuild。  
CAPに新エンティティ `demo.DemoItem` を追加し、OData V4サービスとして公開。  
OpenUI5標準コントロール（sap.m.Table + sap.m.SearchField）のみ使用し、SmartTable/SmartFilterBarは一切使わない。

## 現状
- `app/freestyle-demo/` → `context.md` のみ、webappは空ディレクトリ群
- `db/schema.cds` → `capDemo.User` のみ（demo.cdsは未存在）
- `srv/service.cds` → `capDemoService` のみ（demo-service.cdsは未存在）
- `app/services.cds` → project1/project2のannotationsのみ

---

## Phase 1: CAPバックエンド（依存なし・並列実施可）

1. `db/demo.cds` 作成  
   - `namespace demo` / `entity DemoItem { key ID : UUID; name : String(100); category : String(50); price : Decimal(10,2); }`

2. `db/data/demo-DemoItem.csv` 作成  
   - サンプル3件（UUID固定、日本語データ）

3. `srv/demo-service.cds` 作成  
   - `service DemoService { entity DemoItems as projection on demo.DemoItem; }`  
   - サービスパス: `/odata/v4/demo/`

---

## Phase 2: UI5 Freestyleアプリ（Phase1完了後）

4. `app/freestyle-demo/package.json` 作成  
   - project1/package.json をテンプレートに `name: "freestyle-demo"` へ変更

5. `app/freestyle-demo/ui5.yaml` 作成  
   - project1/ui5.yaml をテンプレートに `metadata.name: freestyle-demo` へ変更

6. `app/freestyle-demo/webapp/manifest.json` 作成  
   - `sap.app.id: "freestyle-demo"` / `dataSources.mainService.uri: "/odata/v4/demo/"` / `odataVersion: "4.0"`
   - `sap.ui5.rootView`: `freestyle-demo.ext.view.App` (必須)
   - `sap.ui5.dependencies.libs`: `sap.m`, `sap.ui.core` のみ（sap.ui.comp不要）
   - routing: `sap.m.routing.Router` / controlId: `"app"` / pattern: `""` → target: `Main`

7. `app/freestyle-demo/webapp/Component.js` 作成  
   - `sap/ui/core/UIComponent` 継承 / `init()` で `this.getRouter().initialize()` 呼び出し

8. `app/freestyle-demo/webapp/index.html` 作成  
   - `ComponentContainer` 経由で `freestyle-demo` をplaceAt（直接 `new Component().placeAt()` は使わない）

9. `app/freestyle-demo/webapp/ext/view/App.view.xml` 作成  
   - `<mvc:View>` / `<App id="app" />`

10. `app/freestyle-demo/webapp/ext/view/Main.view.xml` 作成  
    - `<Page>` 内に `<Toolbar>`（Title + SearchField）と `<Table id="demoItemTable" items="{/DemoItems}">`
    - Columns: ID, name, category, price

11. `app/freestyle-demo/webapp/ext/controller/Main.controller.js` 作成  
    - `sap/ui/core/mvc/Controller` 継承  
    - `onInit()`: ログのみ（V4バインディングに任せる、`oModel.read()` は**使わない**）
    - `onSearch()`: `oBinding.filter(aFilters)` で SearchField フィルタ実装（V4 API）

12. `app/freestyle-demo/webapp/i18n/i18n.properties` 作成  
    - appTitle, Columnラベル, searchPlaceholder などi18nキー定義

---

## Phase 3: 統合（Phase 1,2 完了後）

13. `app/services.cds` の更新  
    - freestyle-demo用アノテーション参照を追加（`annotations.cds` が不要なら追加なし）

---

## 作成ファイル一覧

| ファイル | 新規/更新 |
|---|---|
| `db/demo.cds` | 新規 |
| `db/data/demo-DemoItem.csv` | 新規 |
| `srv/demo-service.cds` | 新規 |
| `app/freestyle-demo/package.json` | 新規 |
| `app/freestyle-demo/ui5.yaml` | 新規 |
| `app/freestyle-demo/webapp/manifest.json` | 新規 |
| `app/freestyle-demo/webapp/Component.js` | 新規 |
| `app/freestyle-demo/webapp/index.html` | 新規 |
| `app/freestyle-demo/webapp/ext/view/App.view.xml` | 新規 |
| `app/freestyle-demo/webapp/ext/view/Main.view.xml` | 新規 |
| `app/freestyle-demo/webapp/ext/controller/Main.controller.js` | 新規 |
| `app/freestyle-demo/webapp/i18n/i18n.properties` | 新規 |
| `app/services.cds` | 更新（必要に応じて） |

## Verification
1. `cds watch` でCAPサーバー起動後、`http://localhost:4004/odata/v4/demo/$metadata` でDemoItemsエンティティが確認できること
2. `http://localhost:4004/odata/v4/demo/DemoItems` でCSV初期データ3件が返ること
3. `app/freestyle-demo/` で `ui5 serve` 起動後、Tableにデータが表示されること
4. SearchFieldにキーワード入力でフィルタが効くこと

## Decisions
- SmartTable/SmartFilterBar は使わない（CDN 404/モジュールエラー回避）
- OData V4 API に統一（`oModel.read()` 禁止）
- DemoItemエンティティはexistingのcapDemo.Userとは別ファイル（db/demo.cds）で管理
- namespace は `freestyle-demo`（ハイフン含む）
