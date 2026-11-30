// 注文受付 list — selection drives the detail pane and the status buttons.
// Keep the selected element in its own property (Form.selectedOrder): a
// re-assignment of the dataSource resets the highlight (4dform listbox.md).

If (FORM Event.code=On Selection Change)
	If (Form.selectedOrder=Null)
		Form.selectedItems:=ds.OrderItems.newSelection()
		OBJECT SET TITLE(*; "btnTogglePaid"; "会計済にする")
		OBJECT SET TITLE(*; "btnServe"; "お渡し済みにする")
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
	End if
End if
