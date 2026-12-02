// お渡し済み toggle for the selected order (注文状況flg).
// The row moves between 注文受付 and 過去の注文, so both lists refresh.

If (FORM Event.code=On Clicked)
	var $order : cs.OrdersEntity
	var $status : Object

	$order:=Form.selectedOrder
	If ($order=Null)
		ALERT("注文を選択してください")
		return
	End if

	$order.served:=Not($order.served)
	$status:=$order.save()
	If ($status.success=False)
		ALERT("保存できませんでした")
		return
	End if

	Form.orders:=ds.Orders.query("served = :1"; False).orderBy("orderNo")
	Form.past:=ds.Orders.query("served = :1"; True).orderBy("orderNo")
	Form.selectedOrder:=Null
	Form.selectedItems:=ds.OrderItems.newSelection()
	OBJECT SET TITLE(*; "btnTogglePaid"; "会計済にする")
	OBJECT SET TITLE(*; "btnServe"; "お渡し済みにする")
	OBJECT SET ENABLED(*; "btnTogglePaid"; False)
	OBJECT SET ENABLED(*; "btnServe"; False)

End if
