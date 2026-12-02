// cs.NewOrderForm — form class for the NewOrder dialog. 4D auto-instantiates
// it on form load (formClass), so the constructor builds the cart.

property cart : Collection
property selectedCart : Object
// host — the object (typically the caller's Form) that receives the created
// order after a successful create(). Same-process dialogs can pass an entity
// back through it; Null when the form is opened without a host (DIALOG
// without formData, e.g. captures).
property host : Object

Class constructor

	var $menus : cs.MenusSelection
	var $menu : cs.MenusEntity

	$menus:=ds.Menus.all().orderBy("menuName")
	This.cart:=New collection()
	For each ($menu; $menus)
		This.cart.push(New object("menuID"; $menu.ID; "name"; $menu.menuName; "price"; $menu.unitPrice; "stock"; $menu.stock; "qty"; 0))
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
	If ($row.qty>$row.stock)
		$row.qty:=$row.stock
	End if

// create — validates the cart and creates the order; returns {success, error}
Function create() : Object

	var $manager : cs.OrderManager

	var $result : Object

	$manager:=cs.OrderManager.new()
	$result:=$manager.createOrder(This.cart)
	If ($result.success)
		// hand the created entity back to the caller (see btnNewOrder)
		If (This.host#Null)
			This.host.returnOrder:=$result.order
		End if
	End if
	return $result
