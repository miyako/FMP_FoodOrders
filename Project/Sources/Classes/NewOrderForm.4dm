// cs.NewOrderForm — form class for the NewOrder dialog. 4D auto-instantiates
// it on form load (formClass), so the constructor builds the cart.

property cart : Collection
property selectedCart : Object
// createdOrder — the order entity created by create(), Null until then.
// The instance is passed to DIALOG as formData (Form inside the dialog IS
// this instance), so after DIALOG returns the caller reads the entity
// straight off the instance it created — no host object needed.
property createdOrder : cs.OrdersEntity
// editingOrder — the order being changed, Null in create mode. Set by
// loadOrder(); create() branches on it.
property editingOrder : cs.OrdersEntity

Class constructor

	var $menus : cs.MenusSelection
	var $menu : cs.MenusEntity

	$menus:=ds.Menus.all().orderBy("menuName")
	This.cart:=New collection()
	For each ($menu; $menus)
		This.cart.push(New object("menuID"; $menu.ID; "name"; $menu.menuName; "price"; $menu.unitPrice; "stock"; $menu.stock; "qty"; 0; "loaded"; 0))
	End for each

// c小計
Function get subtotal() : Real

	var $sum : Real
	var $row : Object

	For each ($row; This.cart)
		$sum:=$sum+($row.price*$row.qty)
	End for each

	return $sum

// 消費税額 — 切捨 at 10%, matching the seeded orders
Function get taxAmount() : Real

	return Int(This.subtotal*0.1)

// 請求合計額
Function get total() : Real

	return This.subtotal+This.taxAmount

// 点数 — total quantity in the cart
Function get itemCount() : Integer

	var $total : Integer
	var $row : Object

	For each ($row; This.cart)
		$total:=$total+$row.qty
	End for each

	return $total

// addQty — +/- buttons: adjust the selected cart row without the keyboard.
// Clamped to 0…在庫数. Changing the row object updates the cart collection
// in place; the bound totals re-evaluate on the next display cycle.
Function addQty($delta : Integer)

	var $row : Object

	If (This.selectedCart=Null)
		return
	End if

	$row:=This.selectedCart
	$row.qty:=$row.qty+$delta
	If ($row.qty<0)
		$row.qty:=0
	End if
		// the ceiling is the current stock plus what the edited order
		// already holds (reducing the row releases it back)
	If ($row.qty>($row.stock+$row.loaded))
		$row.qty:=$row.stock+$row.loaded
	End if

// loadOrder — switch the dialog into edit mode: pre-fill the cart with the
// order's current items and remember the order. loaded records the quantity
// the order already holds so the ＋ clamp allows keeping it even when the
// shelf stock is lower.
Function loadOrder($order : cs.OrdersEntity)

	var $row : Object
	var $item : cs.OrderItemsEntity
	var $menu : cs.MenusEntity

	This.editingOrder:=$order
	For each ($item; $order.orderItems)
		$menu:=$item.menu
		For each ($row; This.cart)
			If ($row.menuID=$menu.ID)
				$row.qty:=$item.quantity
				$row.loaded:=$item.quantity
			End if
		End for each
	End for each

// create — creates an order from the cart, or applies the cart to
// editingOrder when the dialog was opened in edit mode (loadOrder);
// returns {success, order, error}
Function create() : Object

	var $manager : cs.OrderManager

	var $result : Object

	$manager:=cs.OrderManager.new()
	If (This.editingOrder=Null)
		$result:=$manager.createOrder(This.cart)
	Else
		$result:=$manager.editOrder(This.editingOrder; This.cart)
	End if
	If ($result.success)
		// hand the created entity back to the caller: it stays on this
		// instance, which the caller still holds after DIALOG returns
		This.createdOrder:=$result.order
	End if
	return $result
