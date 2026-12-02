//%attributes = {"invisible":true}
// Scenario helper (runs in the Main form's process): create an order through
// the NewOrder form class instance exactly as btnNewOrder does, then apply
// the advised hand-off — read the entity off the instance and grow the
// orders selection in place with .add() (no dataSource reassignment) — and
// screenshot page 1 to verify the appended row renders as the selected one.

#DECLARE($path : Text)


If (Form.__hop=Null)
	Form.__hop:=1
	CALL FORM(Current form window; Formula(capture_neworder_added); $path)
	return
End if

If (Form.__hop=1)
	Form.__hop:=2
	LOG EVENT(Into system standard outputs; "fmpo added before rows="+String(Form.orders.length))

	// temporary stock so the cart can hold 2× アイスコーヒー (restored headlessly)
	var $coffee : cs.MenusEntity
	$coffee:=ds.Menus.query("menuName = :1"; "アイスコーヒー").first()
	$coffee.stock:=5
	$coffee.save()

	var $form : cs.NewOrderForm
	$form:=cs.NewOrderForm.new()
	var $cart : Object
	For each ($cart; $form.cart)
		If ($cart.name="アイスコーヒー")
			$cart.qty:=2
		End if
	End for each

	var $res : Object
	$res:=$form.create()
	LOG EVENT(Into system standard outputs; "fmpo added create success="+String($res.success))

	var $new : cs.OrdersEntity
	$new:=$form.createdOrder
	If ($new=Null)
		LOG EVENT(Into system standard outputs; "fmpo added FAIL no createdOrder")
		QUIT 4D
	End if
	LOG EVENT(Into system standard outputs; "fmpo added orderNo="+$new.orderNo)

		// the advised cross-window ORDA hand-off: mutate the selection
		// in place instead of reassigning the dataSource
	Form.orders.add($new)
	LOG EVENT(Into system standard outputs; "fmpo added after rows="+String(Form.orders.length))

	// the entity travels on Form (later hops run in fresh invocations where
	// $new does not exist)
	Form.__newOrder:=$new
	Form.__hop:=3
	CALL FORM(Current form window; Formula(capture_neworder_added); $path)
	return
End if

If (Form.__hop=3)
	Form.__hop:=4
	// run the production two-stage deferred select; OrderSelectDeferred
	// posts capture_and_accept itself through __selectFollowup
	Form.__screenshotPath:=$path
	Form.__selectFollowup:=Formula(capture_and_accept)
	CALL FORM(Current form window; Formula(OrderSelectDeferred); Form.__newOrder)
	return
End if
