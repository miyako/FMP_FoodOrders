// 会計済/未会計 toggle for the selected order (支払flg).

If (FORM Event.code=On Clicked)
	var $order : cs.OrdersEntity
	var $status : Object

	$order:=Form.selectedOrder
	If ($order=Null)
		ALERT("注文を選択してください")
		return
	End if

	$order.paid:=Not($order.paid)
	$status:=$order.save()
	If ($status.success=False)
		ALERT("保存できませんでした")
		return
	End if

	// keep the button label in sync
	If ($order.paid)
		OBJECT SET TITLE(*; "btnTogglePaid"; "未会計にする")
	Else
		OBJECT SET TITLE(*; "btnTogglePaid"; "会計済にする")
	End if

End if
