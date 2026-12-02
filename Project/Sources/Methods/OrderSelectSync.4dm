//%attributes = {"invisible":true}
// Syncs the 注文受付 detail pane and the 会計/提供 buttons with the order
// selected in Form.selectedOrder. Called by lbOpen's On Selection Change and
// by btnNewOrder after the NewOrder dialog returns a newly created order
// (a programmatic Form.selectedOrder assignment moves the list highlight
// through the currentItemSource binding but does not fire the event).

If (Form.selectedOrder=Null)
	Form.selectedItems:=ds.OrderItems.newSelection()
	OBJECT SET TITLE(*; "btnTogglePaid"; "会計済にする")
	OBJECT SET TITLE(*; "btnServe"; "お渡し済みにする")
	OBJECT SET ENABLED(*; "btnTogglePaid"; False)
	OBJECT SET ENABLED(*; "btnServe"; False)
	OBJECT SET ENABLED(*; "btnEditOrder"; False)
Else
	Form.selectedItems:=Form.selectedOrder.orderItems
	If (Form.selectedOrder.paid)
		OBJECT SET TITLE(*; "btnTogglePaid"; "未会計にする")
	Else
		OBJECT SET TITLE(*; "btnTogglePaid"; "会計済にする")
	End if
	If (Form.selectedOrder.served)
		OBJECT SET TITLE(*; "btnServe"; "準備中に戻す")
	Else
		OBJECT SET TITLE(*; "btnServe"; "お渡し済みにする")
	End if
	OBJECT SET ENABLED(*; "btnTogglePaid"; True)
	OBJECT SET ENABLED(*; "btnServe"; True)
		// editing is for orders still being taken: not paid, not served
	OBJECT SET ENABLED(*; "btnEditOrder"; (Not(Form.selectedOrder.paid)) & (Not(Form.selectedOrder.served)))
End if
