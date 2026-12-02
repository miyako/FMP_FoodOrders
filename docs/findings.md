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

## フォーム改修（第2弾）で踏んだ落とし穴

- **`Form` はフォームコンテキストの外では未定義**。スタートアップメソッドの
  DIALOG 前に `Form.__x:=…` と書くと実行時エラー「未定義のオブジェクトです」
  （ダイアログタイトルは「シンタックスエラー」なので紛らわしい）。
  - 値をフォームへ渡す正解は2通り: ① `DIALOG($form; *)` に渡すオブジェクトに
    入れる（formClass 無しのフォーム向け。formClass があるとこのオブジェクトが
    クラスインスタンスを**上書き**するので使えない）、② `CALL FORM($win;
    Formula(helper); $param)` のパラメータで渡す。
- **`ACCEPT` 以降のコードは実行されない**。ACCEPT は DIALOG の呼び出し元へ
  制御を返す。後片付けは DIALOG の呼び出し側で行うか、別ワーカーに任せる。
- **`WRITE PICTURE FILE` に生の POSIX パス（`/tmp/...`）を渡すと黙って失敗する**。
  `File($path).platformPath` を経由する（capture_and_accept がそうしていたのは
  必然だった）。
- **セル編集中は `ACCEPT` が効かない**（編集セッションが先にキーを吸う）。
  `POST KEY(13)`（Return）で編集を確定してから ACCEPT する。
- **`EDIT ITEM(*; listbox; row)` 直後の同一サイクル内 `FORM SCREENSHOT` は
  編集前の見た目になる**。行追加 → リスト再描画 → スクリーンショットは
  各々 1 サイクルずつ空ける（`CALL FORM` の再キューイング hop を重ねる）。
- **`EntitySelection` に `indexOf()` はない**。位置を知りたい側が主語:
  `$entity.indexOf($entitySelection)`（見つからなければ -1、0 始まり）。
  LSP の check-syntax はこの誤り（`$sel.indexOf($e)`）を出してくれないので、
  ネガティブコントロールに加えておくとよい。
- **`ON ERR CALL` はスペース区切り**（`ON ERR_CALL` と書くと
  「:= が必要です」という不可解なパースエラーになる）。
- **`timeout` は 4D GUI に効かない**（SIGTERM を無視する）。GUI の自動化は
  バックグラウンド起動 → 成果物の有無で成功判定 → `pkill -9` で掃除、が確実。
  エラーダイアログの内容は `osascript` で該当 PID のウィンドウ位置を取り、
  `screencapture -R` で切り出してから OCR する（全面スクリーンショットだと
  他アプリのウィンドウが重なり OCR が混読する）。
- **数値列の右揃えは列の `textAlign: "right"` 一つ**。編集時の入力欄も
  これに追従する。併せて、キーボードを介さない編集は stepper（メニューの
  在庫数・単価）や ＋／－ ボタン（カートの数量）で実装した。stepper の
  書き込みはリストボックスの自動保存対象外なので、On Data Change で
  `entity.save()` が必要。

## フォーム間での受け渡し（同一プロセスの DIALOG 往復）

- **formClass フォームに `DIALOG($form; $formData)` と formData を渡すと、
  フォームクラスは自動インスタンス化されない**（formData が優先）。
  逆にこれを利用する: 呼び出し側で `cs.NewOrderForm.new()` して自分で
  インスタンスを作り、**そのインスタンスを formData として渡す**と、
  ダイアログ内の `Form` がそのインスタンスそのものになり、バインディングも
  メソッドも全部生きる。実行キャプチャで、自動インスタンス化と
  バイト等価の描画になることを確認済み。
- 同一プロセスなら、呼び出し側の `Form` オブジェクトへの参照を
  インスタンスに持たせれば**エンティティを双方向で受け渡しできる**:
  `$form.host:=Form` → ダイアログ側の `create()` が
  `This.host.returnOrder:=$result.order` → DIALOG 復帰後に呼び出し側が
  `Form.returnOrder` を読む。キャンセル時は書き込まないので
  `Null` 判定で区別できる。
- プログラムで `Form.selectedOrder:=entity` としてもリストボックスの
  選択ハイライトは currentItemSource バインディングで動くが、
  **On Selection Change イベントは飛ばない**。明細ペインやボタン状態の
  同期は lbOpen から `OrderSelectSync`（プロジェクトメソッド）に切り出し、
  呼び出し側から明示的に呼ぶ。
- エンティティを長く保持してから `save()` すると、その間に別インスタンス
  （createOrder 内部の `ds.Menus.get()` など）が同じレコードを保存した場合に
  stamp エラーになる。保存前に `reload()`。
- 共有マシンで複数セッションが同じ .4DD を開いていると、他セッションの
  テストがレコードを書き込む（今日の実例: 見知らぬ注文 0008/0009 と
  Menus stamp エラー）。TestAll の失敗はまず**データの汚染**を疑い、
  S1 の seed 数チェックで切り分ける。

- 削除ボタンは参照整合性を考慮する。catalog で `integrity="reject"` の
  リレーション（Menus ← OrderItems）を持つメニューは、履歴があると
  `drop()` が拒否される。UI では事前に `$menu.orderItems.length>0` を
  見て理由を表示し（`MenuDelete` に切り出して TestAll からも検証）、
  確認ダイアログ（`CONFIRM`）を挟む。

## フォーカスとボタン

- **クリックでフォーカスを奪いたくないボタンは、メソッド側の追い回しではなく
  フォーム JSON の `"focusable": false` で始めから非フォーカスにする**。
  クリックしてもフォーカスはリストボックスに残り、矢印キーでの行移動が
  続けられる（EDIT ITEM の編集セルも保護される）。全アクションボタン
  （会計済にする／お渡し済みにする／新しい注文を作成／新規メニュー／削除／
  ＋／－／作成／キャンセル）に設定済み。Tab では届かなくなるが、
  このアプリではキーボードはメニュー名入力だけなので問題ない。
- プログラムでフォーカスを戻す必要がある場合の唯一のコマンドは
  `GOTO OBJECT(*; "objectName")`（`Focus object` は取得のみ）。
  ただし繰り返しクリックを前提とするボタン（＋／－、stepper）には使わない
  — フォーカスがボタンに残る方が連打に向いている。
- **`OBJECT Get pointer` に `*` 構文はない**。セレクタ定数を取る:
  `OBJECT Get pointer(Object named; "lbOpen")`、`Object with focus` 等
  （`*` を渡すのは OBJECT SET ENABLED/TITLE 系）。検証用の一次コードで
  `OBJECT Get pointer(*; "lbOpen")` と書いてしまった。

## 実起動のスモークテスト（--startup-method と process 1）

GUI の 4D で `--startup-method=<method>` を付けて起動すると、そのメソッドは
**process 1 で実行される**（LOG EVENT で Current process を確認、21.2 LTS）。
On Startup → Start が `CALL WORKER(1; Current method name; {})` で worker 1
に積んだタスクは、startup method が process 1 を離さない限り実行されない
（wait ループが process 1 を占有し続けるため飢餓状態になる）。そこで:

- スモーク側から `Start(New object())` を直接呼んで同じプロセス内で
  メインウィンドウを開く（Start の再利用チェックにより、後から届く
  キュー済み Start が二重ウィンドウを作ることもない）。
- `CALL WORKER(1; ...)` を process 1 から呼ぶのは自己キューイングで、
  `QUIT 4D` の前には一度も走らない。
- `CALL FORM` のタスクは対象プロセスがアイドルになったときに初めて
  届く。`CALL FORM` の後に `DELAY PROCESS` の待ちループを回すと、
  そのキャプチャタスクは永遠に実行されない — メソッドを return して
  プロセスをアイドルさせ、キャプチャ側の `QUIT 4D` に後始末を任せる。
- フォームメソッドでない場所での `Form.xxx:=` は実行時エラー
  （「未定義のオブジェクトです」）。capture_and_accept は
  `--user-param` からのフォールバックを持つので、それに委ねる。

## リストボックスの選択表示と dataSource 再代入

- `Form.menus:=…orderBy(...)` のように dataSource を再代入すると選択表示が
  変わり、その後に `Form.selectedMenu:=$entity` で current item source を
  結び直しても**可視のハイライトは必ずしも戻らない**。
  明示的に `LISTBOX SELECT ROW(*; "lbMenus"; $row+1)` を呼ぶ
  （row は 1 基準。`$entity.indexOf(Form.menus)` は 0 基準）。
  新規行の作成（CreateMenuRow）と、セル編集の確定で並べ替える
  lbMenus On Data Change の両方に適用。
- セル編集の確定後の選択は `LISTBOX GET CELL POSITION(*; obj; $col; $row)`
  で検証できる（最後のクリック/キーボード選択のセルを返す）。
  新規メニューのキャプチャでは Return 確定後も row=8 が保持される
  （期待値と一致）を確認済み。

## 同一サイクルの選択は再描画に消される — CALL FORM で 1 サイクル遅らせる

dataSource の再代入（`Form.menus:=…orderBy(...)`）の**同じサイクル内**で
選択を操作しても、サイクル末の再描画がそれを上書きする。これは
`Form.selectedMenu:=$entity` も、直後の `LISTBOX SELECT ROW` も同じで、
「新規行を作って選択したのに選択表示が出ない」原因だった
（FORM SCREENSHOT が同じサイクルの描画前状態を撮るのと同型の問題）。

対処: 選択（と必要なら EDIT ITEM）を `CALL FORM(Current form window;
Formula(MenuSelectDeferred); $menu; $edit)` で **次のサイクルへ送る**。
MenuSelectDeferred はその時点の `indexOf(Form.menus)` で行位置を計算し
`LISTBOX SELECT ROW` するので、並べ替え後の位置でも正しい。

検証上の注意（2つつまずいた点）:
- `LISTBOX GET CELL POSITION` は「最後のクリック/キーボード選択のセル」を
  返すだけなので、可視ハイライトの証拠にならない（編集中も row を返す）。
- セルエディタへの `POST KEY` は CALL FORM のヘルパからは届かなかった
  （値が変わらないので On Data Change も発火しない）。コミット経路は、
  On Data Change が実行するのと同じ文（再代入 + selectedMenu + 
  MenuSelectDeferred）をヘルパから直接実行して再現した。
- 可視ハイライトの判定は PNG の行背景色の差分で行った
  （非選択行 (30,30,30) に対し選択行 (69,69,69)、行ピッチ 28px）。

## NewOrder の ORDA 受け渡しを作り直す (2026-12-02)

ユーザーの指摘で作り直した経緯。host オブジェクトも returnOrder も撤去。

- **エンティティセレクションは既定で shareable**: `query()` / `all()` が
  返す selection に `.add()` すると
  `1637 このエンティティセレクションは変更できません`。alterable にする
  には生成時に `.copy()` — Main form の On Load で
  `Form.orders:=ds.Orders.query(...).orderBy(...).copy()` として保持する
  (フォームと同じプロセス内で完結するので安全)。`.or(entity)` は非破壊
  で新しい selection を返すが、それを Form.orders に再代入すると
  dataSource 再代入になり再描画で選択表示が消える — 結局同じ罠。
- **窓渡しはインスタンス自身で**: DIALOG に渡したフォームクラス
  インスタンスは呼び出し側でまだ手元にある (formData は formClass より
  優先 so Form===インスタンス)。create() が `This.createdOrder:=$entity`
  しておけば、DIALOG 後に `$form.createdOrder` を読むだけ。host オブジェ
  クトや Form.returnOrder は不要。
- **リストは in-place で伸ばす**: `Form.orders.add($new)` なら dataSource
  を再代入しないので現在行の選択表示が生き残り、新しい行は末尾
  (orderNo 最大) に付加される。
- **選択表示は 2 段階で固定する** (OrderSelectDeferred):
  - N+1 サイクル: `Form.selectedOrder:=$order` + OrderSelectSync。詳細
    ペインは更新されるが行ハイライトは描かれない。
  - N+1 で `LISTBOX SELECT ROW` を同時に実行してはならない: 追加行はまだ
    リストボックスに索引されておらず、コマンドが currentItemSource
    binding 経由で Null を書き戻し、次に `Form.selectedOrder.orderNo` を
    読むと `オブジェクトあるいはコレクションが想定されています` で落ちる
    (シンタックスエラーダイアログは「オブジェクトあるいはコレクションが
    想定されています」+ 該当行のソースを表示)。
  - N+2 サイクル: `LISTBOX SELECT ROW(*; "lbOpen"; indexOf+1)` — これが
    ハイライトを描く。ピクセル検証は行背景 (70,70,70) (以前 (69,69,69)
    と記録したのはアンチエイリアスの隣接値)。
- TestAll はシード前提の数値チェック (orders=7, nextOrderNo=0008) をする
  ので、ライブデータやキャプチャ後のデータでは失敗する。検証は Data を
  全消去して SeedData に再シードさせたコピーで行う (SeedData は 3 表が
  すべて空のときだけシードする)。
