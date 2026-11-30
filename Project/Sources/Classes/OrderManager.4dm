// cs.OrderManager — order creation with stock control. The original app's
// core promise: 「現在の在庫数以上に注文を受けてしまうことはなくなります」
// (you can never take an order beyond the current stock).

// 注文番号 — next zero-padded sequential number ("0001", "0002", ...)
Function nextOrderNo() : Text

	var $max : Text
	var $n : Integer

	$max:=ds.Orders.all().max("orderNo")
	If ($max=Null)
		$n:=1
	Else
		$n:=Num($max)+1
	End if

	return String($n; "0000")

// createOrder — validates the cart against current stock, then creates the
// Order, its OrderItems and decrements the Menus stock.
// $cart rows: {menuID, name, price, stock, qty}
// Returns {success, order, error}
Function createOrder($cart : Collection) : Object

	var $result : Object
	var $row : Object
	var $menu : cs.MenusEntity
	var $order : cs.OrdersEntity
	var $orderItem : cs.OrderItemsEntity
	var $status : Object

	// stock check first: never take an order beyond the current stock
	For each ($row; $cart)
		If ($row.qty>0)
			$menu:=ds.Menus.get($row.menuID)
			If ($menu=Null)
				return New object("success"; False; "error"; "メニューが見つかりません")
			End if
			If ($row.qty>$menu.stock)
				return New object("success"; False; "error"; ("在庫数が足りません："+$menu.menuName))
			End if
		End if
	End for each

	$order:=ds.Orders.new()
	$order.orderNo:=This.nextOrderNo()
	$order.orderDate:=Current date
	$order.orderTime:=Current time
	$order.paid:=False
	$order.served:=False
	$order.taxRate:=0.1
	$order.taxRounding:="切捨"
	$status:=$order.save()
	If ($status.success=False)
		return New object("success"; False; "error"; "注文を保存できませんでした")
	End if

	For each ($row; $cart)
		If ($row.qty>0)
			$menu:=ds.Menus.get($row.menuID)
			$orderItem:=ds.OrderItems.new()
			$orderItem.order:=$order
			$orderItem.menu:=$menu
			$orderItem.quantity:=$row.qty
			$orderItem.unitPrice:=$row.price
			$orderItem.menuName:=$menu.menuName
			$status:=$orderItem.save()
			If ($status.success=False)
				return New object("success"; False; "error"; "注文明細を保存できませんでした")
			End if
			$menu.stock:=$menu.stock-$row.qty
			$status:=$menu.save()
			If ($status.success=False)
				return New object("success"; False; "error"; "在庫を更新できませんでした")
			End if
		End if
	End for each

	return New object("success"; True; "order"; $order)
