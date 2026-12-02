//%attributes = {"invisible":true}
// Scenario helper (runs in the form's process): select the first open order,
// enable the status buttons, screenshot, accept, quit.

#DECLARE($path : Text)


If (Form.__hop=Null)
	Form.__hop:=1
	CALL FORM(Current form window; Formula(capture_main_selected); $path)
	return
End if

If (Form.orders.length>0)
	Form.selectedOrder:=Form.orders[0]
	Form.selectedItems:=Form.selectedOrder.orderItems
	If (Form.selectedOrder.paid)
		OBJECT SET TITLE(*; "btnTogglePaid"; "未会計にする")
	End if
	OBJECT SET ENABLED(*; "btnTogglePaid"; True)
	OBJECT SET ENABLED(*; "btnServe"; True)
End if

Form.__screenshotPath:=$path
CALL FORM(Current form window; Formula(capture_and_accept))
