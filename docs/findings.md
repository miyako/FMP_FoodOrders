# 移植メモ: FileMaker app0137「オーダー管理」→ 4D 21.2

FileMaker サンプルを 4D 21.2 LTS プロジェクトに移植した際に詰まった点・
得られた知見の記録。ツール固有の話は対応するスキル（4dfmp12 / 4dcatalog /
4dform / 4dorda / 4dcli / 4dlsp / 4dlang）の一般的な記述と重なる部分だけ要約し、
この移植で初めて確認したものを中心に記載する。

## fmptools (fmp2json) 関連

- `fmp2json` の `values` は**レコードごとに列名をキーとしたオブジェクト**。
  配列想定でパースすると全件落ちる。
- 計算フィールド（unstored calc）はレコード値に現れない。移植側で
  再計算する必要がある（本移植では ORDA computed attributes に対応）。
- フィールド名や値に私用領域文字（PUA, U+E000–U+F8FF）が混入していることが
  ある。4D 側へ持っていく前に剥す。フィルタは `Character code` で判定して
  空文字に置換するのが確実。
- レコードの主キーが FileMaker UUID の場合、4D 側は longint 自動採番の `ID` に
  置き換え、元の UUID を逐語保存する `fmUUID` (Text) 列を用意すると
  サンプルデータの外部キー解決（子→親の突き合わせ）が機械的にできる。

## catalog.4DCatalog

- `<schema name="DEFAULT_SCHEMA"/>` は `<base>` の**最初の子**でないと
  4D が読まない（DTD 的には後ろでも通るが、4D が拒否する）。
- 外部キー索引は `type="3"`、一意索引は `type="1"`。どちらも自動生成される
  名前より固定名（`Orders_orderNo_UNIQ` 等）を付けた方がテスト出力が読みやすい。
- デモ配布用には `<base_extra><journal_file journal_file_enabled="false"/></base_extra>`
  でジャーナルを無効にしておくと、初回起動時のジャーナル警告が出ない。
- DTD 検証: `xmllint --noout --nonet --dtdvalid schemas/4dcatalog/base.dtd <file>`
  （tools/4dcatalog の xmllint）。

## 4D 言語仕様の落とし穴（本移植で実際に踏んだもの）

### 左から右へ評価される演算子

```4d
If ($o.orderTime=(11*3600)+26)  // ✗ (X=(11*3600))+26 と解釈されエラー 15
If ($o.orderTime=((11*3600)+26))  // ○ 右辺を括る
```

代入の右辺が式で始まる場合でも、比較演算子は左結合で解釈されるため
`変数=(式)` の形は右辺全体を括る必要がある。エラーは
「This operation is not compatible with the two arguments」(エラー 15) で、
一見型の問題に見えるので原因特定に時間がかかる。

### Time() はゼロ埋め必須

```4d
Time("9:13:57")   // ✗ エラー 54 "Argument types are incompatible"
Time("09:13:57")  // ○
```

FileMaker 側の時刻文字列が 1 桁時刻のままでも、4D へ渡す前に
ゼロ埋め（`String($h; "00")` 等）する。

### String(date; ISO date) に Z は付かない

```4d
String(!2024-01-25!; ISO date)  // → "2024-01-25T00:00:00"（Z なし）
```

ISO 8601 の UTC 表記（`...Z`）を期待したアサーションを書くと失敗する。
タイムゾーンは付かないので、日付のみの比較なら先頭 10 文字の比較が安全。

### 文字列のゼロ埋め

`String($n; "0000")` で 4 桁ゼロ埋めになる（注文番号 "0008" の生成に使用）。

### var 宣言と ARRAY 宣言の衝突

```4d
var $wins : Integer      // スカラー宣言
ARRAY LONGINT($wins; 0)  // 同名の配列は作れない（黙って失敗する）
Size of array($wins)     // → 空文字（エラーにならないので気づきにくい）
```

配列変数は `var` で宣言せず、`ARRAY LONGINT($name; 0)` 単独で宣言する。
`WINDOW LIST` / `PROCESS LIST` で空配列しか得られない場合はまずこれを疑う。

### EntitySelection.drop() はステータスを返さない

`$sel.drop()` の戻り値はエンティティセレクション自身（`JSON Stringify` すると
`"[object EntityCollection]"`）。ここから `.success` を読むと
「The 'success' attribute cannot be found in The 'OrderItems' dataclass」
(エラー 1500) になる。ステータスが欲しいのは `entity.drop()` の方。

### リレーション子の削除が親エンティティの stamp を古くする

```4d
$order.orderItems.drop()
$order.reload()   // 子を削除した後に再読込しないと…
$order.drop()     // ✗ "Given stamp does not match current one"
```

1対多リレーションの子エンティティを `drop()` すると親レコードの
optimistic-lock stamp が進む。**reload は子の削除の後**に入れる。
逆順（reload → 子削除 → 親削除）だと親削除が必ず失敗する。
テストの後片付けで全件消せず、次回実行に一意制約違反が波及する
（「Duplicated key」で失敗する原因が前回のテスト残骸、という事故になる）。

## tool4d / 4D CLI

- `--data` は**絶対パスかつ実在するファイル**であること。相対パスや
  存在しないパスは `[-10524] current data file not found`。
  初回は `--create-data` を付けると `<root>/Data/data.4DD` を自動生成する。
- テストの合否は終了コードではなく**標準出力のマーカーで判定**する。
  失敗した ASSERT でも終了コードは 0。出力は
  `LOG EVENT(Into system standard outputs; $msg)`（`logToConsole` は存在しない）。
  さらに、GUI の 4D を直後に QUIT すると標準出力がフラッシュ前に失われる
  ことがあるため、GUI 実行の診断はファイルに書く方が確実。
- GUI (`4D.app`) は `--headless` を付けない。tool4d には DIALOG が無く、
  ヘッドレス 4D は DIALOG を自動.dismiss するため、フォームの
  スクリーンショットには GUI バイナリ + `FORM SCREENSHOT` が必要。
- 実起動経路（On Startup → Start → 最初のウィンドウ）の確認は
  `--skip-onstartup` を**付けずに**起動し、別プロセスから
  `CALL WORKER(1; ...)` で worker 1 に入って `WINDOW LIST`（自プロセス分）を
  見るのが確実。他プロセスのウィンドウは `WINDOW LIST(...; *)` でも
  列挙されなかった（少なくともこの構成では）。

### dialog_screenshot の formClass 問題

`DIALOG($formName; $form; *)` に渡したオブジェクトは `formClass` の
自動インスタンス化より優先される。formClass を持つフォーム
（本移植の NewOrder）に `dialog_screenshot` を使うと、`__page` 等を
詰めたオブジェクトを渡した瞬間にクラスが作られずカートが空になる。

対策: formClass フォーム用には**データオブジェクトを渡さない**別の
startup method を用意し、パスは `--user-param` から直接読む
（`Form.__screenshotPath` の事前代入も、DIALOG 前の `Form` が
フォームクラスのインスタンスと別物なので届かない）。

### FORM GOTO PAGE とタブオブジェクト

`FORM GOTO PAGE` でページを切り替えても静的ラベルのタブオブジェクトの
選択表示は追従しない。`dialog_screenshot` で page 2/3 を撮ると
タブのハイライトが「注文受付」のままになる。実アプリではタブクリック
（gotoPage アクション）が主経路なので問題ないが、キャプチャの
見栄面では説明が必要。

## 4dlsp (tool4d-lsp-stdio check-syntax)

- 実バグを捕捉した例: `ds.Orders.max("orderNo")` →
  warning 550.2 "The function or property max does not exist on type cs.Orders"
  （正しくは `ds.Orders.all().max("orderNo")`）。
- ネガティブコントロール（わざとエラーにする検証）の注意:
  - `BogusCommand xyz` のような未知コマンド行は**プロジェクトメソッド呼び出しと
    同型**としてパースされ、警告が出ない（検証にならない）。
  - `String(1;2;3;4)` のような引数過多も許容される（アリティは緩い）。
  - 確実なネガティブコントロールは、型の付いた変数に対する未知メンバー呼び出し
    （例: entity selection 型の `$sel.bogusMember()`）→ 1 件の診断が出る。

## 画像確認

- モデル側に画像入力がない場合でも、macOS Vision による OCR
  （`swift` で VNRecognizeTextRequest、ja-JP + en-US）で
  キャプチャの内容検証は十分できる。列の対応関係は座標付き出力
  （x, y 付き）で確認する方が確実。
- fourdform の静的プレビューは式（`This.orderNo` 等）がそのまま
  プレースホルダとして表示される。データが入った見た目の確認には
  実行キャプチャが必要。

## テスト設計

- 一時データには本番と衝突しない番号（"9991"–"9996"）を使い、
  セクション冒頭で残骸を掃除してから本編に入る。
- 掃除の順序: 一意索引がある列の max を使うテスト（nextOrderNo 等）は、
  **一時データの掃除をそのテストの前に**置かないと max が汚れる。
- 在庫 0 のメニューを使うテストは、テスト内で在庫を設定し、
  終了時に元の値へ戻す。
- 後片付けの対象コレクションは、途中で掃除したら空にし直す
  （同じコレクションを二周すると、削除済みエンティティの再削除で
  stamp エラーのノイズが出る）。
