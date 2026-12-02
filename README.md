# オーダー管理 (FMP_FoodOrders)

Claris FileMaker サンプルアプリ **app0137「オーダー管理」**（屋台向け注文管理）を
**4D 21.2 LTS** プロジェクトに移植したものです。

- 原典: <https://content.claris.com/jpapps/0137>（`fm/オーダー管理.fmp12`）
- 移植先: 4D 21.2 LTS (build 100695)、プロジェクトモード、ORDA + フォームクラス
- 検証: tool4d によるヘッドレステスト 24 項目（`Project/Sources/Methods/TestAll.4dm`）と
  4D GUI での実行キャプチャ（`docs/captures/run-*.png`）

## 起動方法

4D 21.2 LTS で `FMP_FoodOrders.4DProject` を開くか、CLI から:

```sh
"/Applications/4D 21.2 LTS (100695)/4D.app/Contents/MacOS/4D" \
  --project /path/to/FMP_FoodOrders/Project/FMP_FoodOrders.4DProject \
  --data    /path/to/FMP_FoodOrders/Data/data.4DD
```

初回起動時に On Startup が `SeedData`（FileMaker からの逐語的なサンプルデータ）を
流し込み、`Start` がメインウィンドウを開きます。

## 画面構成

| タブ | 内容 | 元の FileMaker 画面 |
|---|---|---|
| 注文受付 | 未会計・未提供の注文一覧 + 選択注文の明細と合計、会計/提供ボタン（行選択時のみ操作可） | スクリーン 1 |
| 過去の注文 | 提供済み注文の一覧（番号/日時/点数/小計/消費税額/合計） | スクリーン 1 の切替 |
| メニュー管理 | メニュー名・単価・在庫数のメンテナンス | スクリーン 2 |
| 新しい注文 | カートに数量を入れて注文作成（在庫チェック、税計算） | ポップアップ相当 |

## FileMaker → 4D 対応

| FileMaker | 4D |
|---|---|
| テーブル Menus / Orders / OrderItems（UUID 主キー） | 同名テーブル、`ID` は longint 自動採番、元 UUID は `fmUUID` (Text) 列に逐語保存 |
| リレーション OrderItems::orderID → Orders | Many-to-one `order` / One-to-many `orderItems`（catalog の D001/D002） |
| OrderItems::menuID → Menus | `menu` / `menus` |
| 計算フィールド（明細金額・小計・税・合計・点数） | エンティティクラスの computed attributes（`OrdersEntity` / `OrderItemsEntity`） |
| 注文番号の自動採番 | `cs.OrderManager.nextOrderNo()`（`max(orderNo)+1` をゼロ埋め 4 桁） |
| 消費税（税率 0.1、端数処理 切捨/四捨五入/切上げ） | `taxRate` / `taxRounding` を注文に保存、`taxAmount` で計算 |
| レイアウト | `.4DForm`（`Project/Sources/Forms/Main` / `NewOrder`） |
| スクリプト | プロジェクトメソッド + フォームクラス `cs.NewOrderForm` / `cs.OrderManager` |

## 移植上の判断

- **UI は日本語固定**。原典が日本語専用サンプルのため XLIFF 化は見送り、
  文字列はフォーム/メソッドに直接記述しています。
- **在庫 0 のメニューをそのまま再現**。原典のスクリーンショット（`docs/ref/`）では
  在庫が入力された状態で撮られていますが、ファイル内の実データは 0 のため
  データを優先しました（メニュー管理タブで在庫を入力すると注文できます）。
- FileMaker 固有の要素（gSystem / systemDefault のグローバル、書式用テーブル等）は
  移植対象から除外しました。
- ジャーナルは無効化（`journal_file_enabled="false"`。デモでジャーナル警告を出さないため）。
- 税率 0.1 と端数処理のデフォルト「切捨」はコード内定数です。

## 検証

```sh
# ヘッドレステスト（24 項目、PASS マーカーを標準出力へ）
tool4d --startup-method=TestAll --skip-onstartup \
  --project "$PWD/Project/FMP_FoodOrders.4DProject" \
  --data "$PWD/Data/data.4DD" --create-data
```

**操作方針（キーボード入力の最小化）**: キーボード入力が必要なのは
メニュー名だけ。それ以外は —
- メニューの 在庫数・単価: 一覧下の stepper（単価は 10 円刻み）
- メニューの削除: 行を選んで 削除（確認ダイアログ付き）。注文履歴のある
  メニューは削除できない（Menus ← OrderItems は integrity="reject"）
- カートの数量: 行を選んで ／ ＋ ボタン（在庫数で頭打ち）
- 数値列は表示・編集とも右揃え
- 新規メニューは重複しない既定名で作成し、直ちにその行の メニュー名 セルへ
  フォーカス（`EDIT ITEM`）。メニュー名の重複は登録時に拒否される。

`docs/captures/` には 4D GUI での実行キャプチャ（`run-*.png`、`ui2-*.png`）と
fourdform による静的プレビュー（`static-*.png`）、原典のスクリーンショット
（`docs/ref/ss-0137-*.png`）があります。移植過程で判明した落とし穴は
`docs/findings.md` にまとめています。
