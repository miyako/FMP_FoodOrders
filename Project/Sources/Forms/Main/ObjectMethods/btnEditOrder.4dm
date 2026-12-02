// 注文を編集 — opens the NewOrder dialog in edit mode for the selected
// order (see OrderOpenEdit). Enabled only while the selection is neither
// paid nor served (OrderSelectSync); the double-click path re-checks.

If (FORM Event.code=On Clicked)
	If (Form.selectedOrder=Null)
		return
	End if
	If (Form.selectedOrder.paid) | (Form.selectedOrder.served)
		return
	End if
	OrderOpenEdit(Form.selectedOrder)
End if
