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

// editOrder — applies a cart to an existing order: each quantity is a delta
// against the order's current items, and the stock is adjusted by the same
// difference. Same promise as createOrder — never beyond the current stock —
// checked against the delta, not the absolute quantity (the order already
// holds part of it). Items whose quantity reaches 0 are dropped; items for
// new menus are created with the current price/name snapshot. The order's
// own date/time/status fields are untouched.
// $cart rows: {menuID, name, price, stock, qty}
// Returns {success, order, error}
Function editOrder($order : cs.OrdersEntity; $cart : Collection) : Object

	var $result : Object
	var $row : Object
	var $key : Text
	var $menu : cs.MenusEntity
	var $item : cs.OrderItemsEntity
	var $existing : cs.OrderItemsEntity
	var $oldQty : Real
	var $delta : Real
	var $old : Object
	var $status : Object

	// current quantities by menu ID
	$old:=New object()
	For each ($item; $order.orderItems)
		$key:=String($item.menu.ID)
		$old[$key]:=$item.quantity
	End for each

	// validate every delta against the current stock first
	For each ($row; $cart)
		$key:=String($row.menuID)
		$oldQty:=0
		If ($old[$key]#Null)
			$oldQty:=$old[$key]
		End if
		$delta:=$row.qty-$oldQty
		If ($delta>0)
			$menu:=ds.Menus.get($row.menuID)
			If ($menu=Null)
				return New object("success"; False; "error"; "メニューが見つかりません")
			End if
			If ($delta>$menu.stock)
				return New object("success"; False; "error"; ("在庫数が足りません："+$menu.menuName))
			End if
		End if
	End for each

	// apply: stock by the delta, items upserted or dropped
	For each ($row; $cart)
		$key:=String($row.menuID)
		$oldQty:=0
		If ($old[$key]#Null)
			$oldQty:=$old[$key]
		End if
		$delta:=$row.qty-$oldQty
		If ($delta=0)
			continue
		End if
		$menu:=ds.Menus.get($row.menuID)
		$menu.stock:=$menu.stock-$delta
		$status:=$menu.save()
		If ($status.success=False)
			return New object("success"; False; "error"; "在庫を更新できませんでした")
		End if
		// find the order's item for this menu by traversing the relation:
		// an entity passed as a query value raises -10716 (Object or
		// Collection Expected) — navigate relations instead of querying
		// them (4dorda)
		$item:=Null
		For each ($existing; $order.orderItems)
			If ($existing.menu.ID=$row.menuID)
				$item:=$existing
			End if
		End for each
		If ($row.qty>0)
			If ($item=Null)
				$item:=ds.OrderItems.new()
				$item.order:=$order
				$item.menu:=$menu
				$item.unitPrice:=$row.price
				$item.menuName:=$menu.menuName
			End if
			$item.quantity:=$row.qty
			$status:=$item.save()
			If ($status.success=False)
				return New object("success"; False; "error"; "注文明細を保存できませんでした")
			End if
		Else
			If ($item#Null)
				$status:=$item.drop()
				If ($status.success=False)
					return New object("success"; False; "error"; "注文明細を削除できませんでした")
				End if
			End if
		End if
	End for each

	// dropping children stales the parent's stamp — reload before anything
	// else touches the order (see 4dorda: reload before save)
	$order.reload()
	return New object("success"; True; "order"; $order)
