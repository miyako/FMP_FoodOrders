![version](https://img.shields.io/badge/version-21.2%20LTS-3B69E9)

# FMP_FoodOrders

A 4D 21.2 LTS port of the Claris FileMaker sample app **app0137 "オーダー管理"**
(order management for a food stall). The schema, the sample data and the
workflows are carried over from the FileMaker file; the UI is rebuilt in
project mode with ORDA and form classes.

- Original: <https://content.claris.com/jpapps/0137> (`fm/オーダー管理.fmp12`)
- Target: 4D 21.2 LTS (build 100695), project mode, ORDA + form classes
- Verified by 24 headless tests run with tool4d
  (`Project/Sources/Methods/TestAll.4dm`) and by runtime captures taken in
  the 4D GUI (`docs/captures/run-*.png`, `docs/captures/ui2-*.png`)

## Requirements

- 4D 21.2 LTS or later (verified with build 100695 on macOS)
- No network access, no components, no API keys -- everything runs locally
- The sample data file `Data/data.4DD` is committed to the repository

## Getting started

Open `Project/FMP_FoodOrders.4DProject` in 4D 21.2 LTS, or from the command
line:

```sh
"/Applications/4D 21.2 LTS (100695)/4D.app/Contents/MacOS/4D" \
  --project /path/to/FMP_FoodOrders/Project/FMP_FoodOrders.4DProject \
  --data    /path/to/FMP_FoodOrders/Data/data.4DD
```

On startup, `SeedData` loads the sample data carried over verbatim from the
FileMaker original, and `Start` opens the main window:

![First launch](docs/captures/run-startup.png)

## Running the demo

The UI is Japanese only (see "Porting decisions" below); tab names are given
here with an English gloss.

| Tab | Content | Original FileMaker screen |
|---|---|---|
| 注文受付 (order taking) | Open (not yet paid, not yet served) orders + the items and total of the selected order; Pay / Serve buttons, enabled only when a row is selected | Screen 1 |
| 過去の注文 (past orders) | Served orders (number / date / item count / subtotal / tax / total) | Toggle on screen 1 |
| メニュー管理 (menu management) | Maintenance of menu names, prices and stock counts | Screen 2 |
| 新しい注文 (new order) | Build an order into the cart (stock check, tax calculation) | Equivalent of the pop-up |

### Order taking (注文受付)

![Order taking tab](docs/captures/ui2-Main-p1-base.png)

Selecting a row shows its items and total and enables the Pay / Serve
buttons:

![Order selected](docs/captures/ui2-Main-p1-selected.png)

### Past orders (過去の注文)

![Past orders tab](docs/captures/run-Main-p2.png)

### Menu management (メニュー管理)

![Menu management tab](docs/captures/ui2-Main-p3-selected.png)

### New order (新しい注文)

Quantities are entered per row and capped at the stock count:

![New order form](docs/captures/ui2-NewOrder-qty.png)

### The original FileMaker app

For comparison, the original sample app (`docs/ref/ss-0137-1.png`):

![Original FileMaker screen 1](docs/ref/ss-0137-1.png)

## How it works

| FileMaker | 4D |
|---|---|
| Tables Menus / Orders / OrderItems (UUID primary keys) | Tables of the same name; `ID` is an auto-increment longint, the original UUID is kept verbatim in a `fmUUID` (Text) column |
| Relation OrderItems::orderID → Orders | Many-to-one `order` / one-to-many `orderItems` (catalog D001/D002) |
| OrderItems::menuID → Menus | `menu` / `menus` |
| Calculated fields (line amount, subtotal, tax, total, item count) | Computed attributes on the entity classes (`OrdersEntity` / `OrderItemsEntity`) |
| Automatic order numbering | `cs.OrderManager.nextOrderNo()` (`max(orderNo)+1`, zero-padded to 4 digits) |
| Consumption tax (rate 0.1; rounding down / nearest / up) | `taxRate` / `taxRounding` stored on the order, computed by `taxAmount` |
| Layouts | `.4DForm` (`Project/Sources/Forms/Main` / `NewOrder`) |
| Scripts | Project methods + form classes `cs.NewOrderForm` / `cs.OrderManager` |

## Points of interest

The most intricate piece of the port is the hand off between the orders /
menus list boxes and the NewOrder dialog: how an entity travels out of the
modal form class, and how the row highlight survives the round trip.

- **Entity out of a modal dialog.** The caller instantiates `cs.NewOrderForm`
  itself (`OrderOpenCreate` / `OrderOpenEdit`) and still holds the instance
  after `DIALOG` returns, so `create()` hands the resulting entity back as
  `This.createdOrder` -- no process or interprocess variables, and a cancelled
  dialog is simply `Null`.
- **Growing the list without losing the highlight.** On return the created
  order is folded into the list with `Form.orders.add($new)`. Reassigning the
  dataSource (`Form.orders:=ds.Orders.query(...)`) re-renders the list box and
  wipes the highlight; `.add()` keeps the same entity selection object, so the
  current row stays selected and the appended row only has to become current.
  A cancelled dialog returns without touching either list.
- **The two-stage deferred select** (`OrderSelectDeferred`). The list box
  needs one cycle to absorb an appended row and one more before that row
  position resolves. Stage 1 (next cycle, via `CALL FORM`) sets the
  `Form.selectedOrder` binding and syncs the detail pane -- set in the same
  cycle as the `.add()`, it is wiped by the end-of-cycle re-render. Stage 2
  (the cycle after) runs `LISTBOX SELECT ROW` by the entity's position in the
  selection: the binding alone populates the detail pane but paints nothing,
  and running the command in stage 1 would write Null back through the
  `currentItemSource` binding, because the appended row is not indexed yet.
- **The same choreography on the menu list.** `MenuSelectDeferred` re-selects
  (and optionally `EDIT ITEM`s) one cycle after a dataSource reassignment for
  the same reason. And because a programmatic binding assignment moves the
  highlight without firing `On Selection Change`, `OrderSelectSync` /
  `MenuSelectSync` keep the detail panes and button states in step after
  programmatic selections too.

Worth reading: `Project/Sources/Methods/OrderOpenCreate.4dm`,
`OrderSelectDeferred.4dm`, `MenuSelectDeferred.4dm` and
`Project/Sources/Classes/NewOrderForm.4dm`.

## Porting decisions

- **The UI stays Japanese.** The original is a Japanese-only sample, so XLIFF
  localisation was skipped; strings are written directly in the forms and
  methods.
- **Menus with 0 stock are reproduced as-is.** The original screenshots
  (`docs/ref/`) were taken with stock filled in, but the data inside the file
  has 0, so the data wins (enter stock on the menu management tab and the
  items become orderable).
- FileMaker-specific plumbing (the gSystem / systemDefault globals, the
  formatting tables and similar) was left out of the port.
- The journal is disabled (`journal_file_enabled="false"`, so the demo does
  not show journal warnings).
- The tax rate 0.1 and the default rounding (down) are constants in the code.

## Operating the demo

The demo is designed to need minimal keyboard input. The only field that
requires typing is the menu name. Everything else:

- Menu stock and price: steppers below the list (price steps of 10 yen)
- Deleting a menu: select a row, then Delete (with a confirmation dialog).
  A menu that appears in past orders cannot be deleted (Menus ← OrderItems
  is `integrity="reject"`)
- Cart quantities: select a row, then the − / ＋ buttons (capped at stock)
- Numeric columns are right-aligned for display and editing
- A new menu is created with a non-conflicting default name and focus moves
  straight to its メニュー名 cell (`EDIT ITEM`). Duplicate menu names are
  rejected on save.

## Verification

```sh
# headless tests (24 checks, PASS markers on stdout)
tool4d --startup-method=TestAll --skip-onstartup \
  --project "$PWD/Project/FMP_FoodOrders.4DProject" \
  --data "$PWD/Data/data.4DD" --create-data
```

## Repository layout

- `docs/captures/` -- runtime captures taken in the 4D GUI (`run-*.png`,
  `ui2-*.png`) and static previews rendered with fourdform (`static-*.png`)
- `docs/ref/` -- screenshots of the original FileMaker sample
- `docs/findings.md` -- pitfalls discovered during the port
- `fm/` -- the original `.fmp12` file
