// TestAll — headless verification of the ported business logic.
// Run: tool4d --startup-method=TestAll --skip-onstartup --project=... --data=<abs path>
// Gate on the PASS/FAIL marker, never on the exit code (4dcli "Exit Behavior").
// LOG EVENT(Into system standard outputs; ...) is the stdout channel.

var $failures : Integer
var $log : Text

// 1. seed
LOG EVENT(Into system standard outputs; "S1 before seed")
SeedData
LOG EVENT(Into system standard outputs; "S2 after seed")

var $menus : cs.MenusSelection
var $orders : cs.OrdersSelection
var $items : cs.OrderItemsSelection
$menus:=ds.Menus.all()
$orders:=ds.Orders.all()
$items:=ds.OrderItems.all()

If ($menus.length=7)
	$log:=$log+"menus=7 OK\n"
Else
	$failures:=$failures+1
	$log:=$log+"FAIL menus length "+String($menus.length)+" (expected 7)\n"
End if

If ($orders.length=7)
	$log:=$log+"orders=7 OK\n"
Else
	$failures:=$failures+1
	$log:=$log+"FAIL orders length "+String($orders.length)+" (expected 7)\n"
End if

If ($items.length=9)
	$log:=$log+"items=9 OK\n"
Else
	$failures:=$failures+1
	$log:=$log+"FAIL items length "+String($items.length)+" (expected 9)\n"
End if

LOG EVENT(Into system standard outputs; "S3 counts")
// 2. order 0007 — the screenshot case: 小計 950, 消費税額 95, 請求合計額 1045
var $o7 : cs.OrdersEntity
$o7:=ds.Orders.query("orderNo = :1"; "0007").first()

If ($o7=Null)
	$failures:=$failures+1
	$log:=$log+"FAIL order 0007 not found\n"
Else
	If ($o7.subtotal=950)
		$log:=$log+"0007 subtotal=950 OK\n"
	Else
		$failures:=$failures+1
		$log:=$log+"FAIL 0007 subtotal "+String($o7.subtotal)+" (expected 950)\n"
	End if
	If ($o7.taxAmount=95)
		$log:=$log+"0007 tax=95 OK\n"
	Else
		$failures:=$failures+1
		$log:=$log+"FAIL 0007 tax "+String($o7.taxAmount)+" (expected 95)\n"
	End if
	If ($o7.total=1045)
		$log:=$log+"0007 total=1045 OK\n"
	Else
		$failures:=$failures+1
		$log:=$log+"FAIL 0007 total "+String($o7.total)+" (expected 1045)\n"
	End if
	If ($o7.itemCount=2)
		$log:=$log+"0007 itemCount=2 OK\n"
	Else
		$failures:=$failures+1
		$log:=$log+"FAIL 0007 itemCount "+String($o7.itemCount)+" (expected 2)\n"
	End if
	If ($o7.orderItems.length=2)
		$log:=$log+"0007 orderItems.length=2 OK\n"
	Else
		$failures:=$failures+1
		$log:=$log+"FAIL 0007 orderItems.length "+String($o7.orderItems.length)+"\n"
	End if
	If (Position("11:00:26"; $o7.dateTimeText)>0)
		$log:=$log+"0007 dateTimeText OK ("+$o7.dateTimeText+")\n"
	Else
		$failures:=$failures+1
		$log:=$log+"FAIL 0007 dateTimeText "+$o7.dateTimeText+"\n"
	End if
	// ORDA Time fields come back as seconds since midnight
		// left-to-right evaluation: the whole right side needs its own parentheses
	If ($o7.orderTime=((11*3600)+26))
		$log:=$log+"0007 orderTime seconds OK\n"
	Else
		$failures:=$failures+1
		$log:=$log+"FAIL 0007 orderTime "+String($o7.orderTime)+"\n"
	End if
	If (String($o7.orderDate; ISO date)="2024-01-25T00:00:00")
		$log:=$log+"0007 orderDate ISO OK\n"
	Else
		$failures:=$failures+1
		$log:=$log+"FAIL 0007 orderDate "+String($o7.orderDate; ISO date)+"\n"
	End if
End if

LOG EVENT(Into system standard outputs; "S4 o7 checks")
// 3. tax rounding modes (subtotal 954 → raw 95.4; 955 → raw 95.5)
var $rounding : Collection
$rounding:=New collection()
$rounding.push(New object("mode"; "切捨"; "price"; 954; "expected"; 95))
$rounding.push(New object("mode"; "四捨五入"; "price"; 954; "expected"; 95))
$rounding.push(New object("mode"; "切上げ"; "price"; 954; "expected"; 96))
$rounding.push(New object("mode"; "切捨"; "price"; 955; "expected"; 95))
$rounding.push(New object("mode"; "四捨五入"; "price"; 955; "expected"; 96))
$rounding.push(New object("mode"; "切上げ"; "price"; 955; "expected"; 96))

var $testOrder : cs.OrdersEntity
var $testItem : cs.OrderItemsEntity
var $status : Object
var $createdOrders : Collection
$createdOrders:=New collection()

var $case : Object
var $caseNo : Integer := 0
For each ($case; $rounding)
	$caseNo:=$caseNo+1
	$testOrder:=ds.Orders.new()
	$testOrder.orderNo:="999"+String($caseNo)
	$testOrder.orderDate:=Current date
	$testOrder.orderTime:=Current time
	$testOrder.paid:=False
	$testOrder.served:=False
	$testOrder.taxRate:=0.1
	$testOrder.taxRounding:=$case.mode
	$status:=$testOrder.save()
	If ($status.success)
		$createdOrders.push($testOrder)
		$testItem:=ds.OrderItems.new()
		$testItem.order:=$testOrder
		$testItem.quantity:=1
		$testItem.unitPrice:=$case.price
		$testItem.menuName:="テスト"
		$status:=$testItem.save()
		If ($status.success)
			If ($testOrder.taxAmount=$case.expected)
				$log:=$log+$case.mode+" "+String($case.price)+" tax="+String($testOrder.taxAmount)+" OK\n"
			Else
				$failures:=$failures+1
				$log:=$log+"FAIL "+$case.mode+" "+String($case.price)+" tax "+String($testOrder.taxAmount)+" (expected "+String($case.expected)+")\n"
			End if
		Else
			$failures:=$failures+1
			$log:=$log+"FAIL test item save\n"
		End if
	Else
		$failures:=$failures+1
		$log:=$log+"FAIL test order save\n"
	End if
End for each

LOG EVENT(Into system standard outputs; "S5 rounding done")
// drop the transient rounding-test orders so they do not pollute max(orderNo)
var $created : cs.OrdersEntity
For each ($created; $createdOrders)
	$created.orderItems.drop()
	$created.reload()
	$created.drop()
End for each

$createdOrders:=New collection()  // already dropped above

// 4. OrderManager: next number, stock check, creation, stock decrement
var $manager : cs.OrderManager
var $coffee : cs.MenusEntity
$coffee:=ds.Menus.query("menuName = :1"; "アイスコーヒー").first()
$coffee.stock:=5
$coffee.save()

$manager:=cs.OrderManager.new()

If ($manager.nextOrderNo()="0008")
	$log:=$log+"nextOrderNo=0008 OK\n"
Else
	$failures:=$failures+1
	$log:=$log+"FAIL nextOrderNo "+$manager.nextOrderNo()+" (expected 0008)\n"
End if

// over-stock must be rejected
var $cart : Collection
var $result : Object
$cart:=New collection(New object("menuID"; $coffee.ID; "name"; $coffee.menuName; "price"; $coffee.unitPrice; "stock"; 5; "qty"; 6))
$result:=$manager.createOrder($cart)
If ($result.success=False) && (Position("在庫数が足りません"; $result.error)>0)
	$log:=$log+"over-stock rejected OK ("+$result.error+")\n"
Else
	$failures:=$failures+1
	$log:=$log+"FAIL over-stock not rejected\n"
End if

// valid order: 2 coffees (900) + 1 gâteau (500) = 1400, tax 140, total 1540
var $gateau : cs.MenusEntity
$gateau:=ds.Menus.query("menuName = :1"; "ガトーショコラ").first()
$gateau.stock:=10
$gateau.save()
$cart:=New collection()
$cart.push(New object("menuID"; $coffee.ID; "name"; $coffee.menuName; "price"; $coffee.unitPrice; "stock"; 5; "qty"; 2))
$cart.push(New object("menuID"; $gateau.ID; "name"; $gateau.menuName; "price"; $gateau.unitPrice; "stock"; 50; "qty"; 1))
$result:=$manager.createOrder($cart)
If ($result.success)
	$createdOrders.push($result.order)
	var $newOrder : cs.OrdersEntity
	$newOrder:=$result.order
	If ($newOrder.orderNo="0008")
		$log:=$log+"created orderNo=0008 OK\n"
	Else
		$failures:=$failures+1
		$log:=$log+"FAIL created orderNo "+$newOrder.orderNo+"\n"
	End if
	If ($newOrder.subtotal=1400) && ($newOrder.taxAmount=140) && ($newOrder.total=1540)
		$log:=$log+"created order totals 1400/140/1540 OK\n"
	Else
		$failures:=$failures+1
		$log:=$log+"FAIL created order totals "+String($newOrder.subtotal)+"/"+String($newOrder.taxAmount)+"/"+String($newOrder.total)+"\n"
	End if
	$coffee.reload()
	If ($coffee.stock=3)
		$log:=$log+"stock decremented 5→3 OK\n"
	Else
		$failures:=$failures+1
		$log:=$log+"FAIL stock after order "+String($coffee.stock)+" (expected 3)\n"
	End if
Else
	$failures:=$failures+1
	$log:=$log+"FAIL createOrder failed: "+$result.error+"\n"
End if

LOG EVENT(Into system standard outputs; "S6 manager done")
$coffee.reload()
$coffee.stock:=0
$coffee.save()

// clean up the order created in section 4
For each ($created; $createdOrders)
	$created.orderItems.drop()
	$created.reload()
	$created.drop()
End for each

$coffee.reload()
$coffee.stock:=0
$coffee.save()
$gateau.reload()
$gateau.stock:=0
$gateau.save()

// 7. menu-name duplicate rejection (MenuNameCommit — backs the メニュー管理
// On Data Change duplicate check)
LOG EVENT(Into system standard outputs; "S7 menu name")
var $m1; $m2 : cs.MenusEntity
var $res : Object
$m1:=ds.Menus.new()
$m1.menuName:="テストA"
$m1.unitPrice:=100
$m1.stock:=0
$m1.save()
$m2:=ds.Menus.new()
$m2.menuName:="テストB"
$m2.unitPrice:=200
$m2.stock:=0
$m2.save()

// duplicate (case-insensitive): renaming m2 to テストA is rejected and reverted
$m2.menuName:="テストa"
$res:=MenuNameCommit($m2; "テストB")
If ($res.duplicate) && ($m2.menuName="テストB")
	$log:=$log+"duplicate menu name rejected OK\n"
Else
	$failures:=$failures+1
	$log:=$log+"FAIL duplicate menu name: dup="+String($res.duplicate)+" name="+$m2.menuName+"\n"
End if

// unique rename is accepted
$m2.menuName:="テストC"
$res:=MenuNameCommit($m2; "テストB")
If ($res.duplicate=False) && ($m2.menuName="テストC")
	$log:=$log+"unique menu name accepted OK\n"
Else
	$failures:=$failures+1
	$log:=$log+"FAIL unique menu name: dup="+String($res.duplicate)+" name="+$m2.menuName+"\n"
End if

$m1.drop()
$m2.drop()

// ---------------------------------------------------------------- section 8
// NewOrderForm host write-back: the dialog passes the created entity back
// to the caller's Form object through This.host (the DIALOG formData round
// trip used by btnNewOrder).
LOG EVENT(Into system standard outputs; "S8 host round trip")

var $coffee8 : cs.MenusEntity
$coffee8:=ds.Menus.query("menuName = :1"; "アイスコーヒー").first()
$coffee8.stock:=5
$coffee8.save()

var $form : cs.NewOrderForm
$form:=cs.NewOrderForm.new()
$form.host:=New object("returnOrder"; Null)

var $row : Object
For each ($row; $form.cart)
	If ($row.name="アイスコーヒー")
		$row.qty:=2
	End if
End for each

$res:=$form.create()

var $back : cs.OrdersEntity
$back:=$form.host.returnOrder
If ($res.success) && ($back#Null) && ($back.orderNo="0008") && ($back.orderItems.length=1)
	$log:=$log+"host round trip OK\n"
Else
	$failures:=$failures+1
	$log:=$log+"FAIL host round trip: success="+String($res.success)+" back="+(Choose($back=Null; "Null"; $back.orderNo))+"\n"
End if

// cleanup: the created order and its items, and the borrowed stock
If ($back#Null)
	$back.orderItems.drop()
	$back.reload()
	$back.drop()
End if
// createOrder decremented the stock through its own entity instance:
// reload or the restore save fails on a stale stamp
$coffee8.reload()
$coffee8.stock:=0
$coffee8.save()

// ---------------------------------------------------------------- section 9
// MenuDelete: a menu without orders is removed, a menu referenced by order
// history is refused (Menus ← OrderItems is integrity="reject").
LOG EVENT(Into system standard outputs; "S9 menu delete")

var $testD : cs.MenusEntity
$testD:=ds.Menus.new()
$testD.menuName:="テストD"
$testD.unitPrice:=100
$testD.stock:=0
$testD.save()

$res:=MenuDelete($testD)
If ($res.success) && (ds.Menus.query("menuName = :1"; "テストD").length=0)
	$log:=$log+"unreferenced menu deleted OK\n"
Else
	$failures:=$failures+1
	$log:=$log+"FAIL unreferenced menu delete: "+(Choose($res.success; "still there"; $res.error))+"\n"
End if

// referenced menu: create an order containing it, then deletion is refused
$testD:=ds.Menus.new()
$testD.menuName:="テストD"
$testD.unitPrice:=100
$testD.stock:=5
$testD.save()

var $delCart : Collection
$delCart:=New collection(New object("menuID"; $testD.ID; "name"; $testD.menuName; "price"; $testD.unitPrice; "stock"; 5; "qty"; 1))
$res:=$manager.createOrder($delCart)
var $delOrder : cs.OrdersEntity
$delOrder:=$res.order

$res:=MenuDelete($testD)
If ($res.success=False) && (Position("注文履歴"; $res.error)>0) && (ds.Menus.query("menuName = :1"; "テストD").length=1)
	$log:=$log+"referenced menu delete refused OK\n"
Else
	$failures:=$failures+1
	$log:=$log+"FAIL referenced menu delete: success="+String($res.success)+"\n"
End if

// cleanup: the temp order and its items, the temp menu, borrowed stock
If ($delOrder#Null)
	$delOrder.orderItems.drop()
	$delOrder.reload()
	$delOrder.drop()
End if
$testD.reload()
$testD.drop()
LOG EVENT(Into system standard outputs; $log)

// gate on the marker, never on the exit code
If ($failures=0)
	LOG EVENT(Into system standard outputs; "PASS")
Else
	LOG EVENT(Into system standard outputs; "FAIL ("+String($failures)+")")
End if

QUIT 4D
