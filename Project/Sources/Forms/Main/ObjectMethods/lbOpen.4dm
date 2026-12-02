// 注文受付 list — selection drives the detail pane and the status buttons.
// Keep the selected element in its own property (Form.selectedOrder): a
// re-assignment of the dataSource resets the highlight (4dform listbox.md).
// The 会計/提供 buttons are enabled only while a row is selected.
// Double click: on a row, edit that order; on the empty area below the
// rows, create a new one.

If (FORM Event.code=On Selection Change)
	OrderSelectSync
End if

If (FORM Event.code=On Double Clicked)
	var $col : Integer
	var $row : Integer
	LISTBOX GET CELL POSITION(*; "lbOpen"; $col; $row)
	If (($row>=1) & ($row<=Form.orders.length))
		If (Form.selectedOrder#Null)
			OrderOpenEdit(Form.selectedOrder)
		End if
	Else
		OrderOpenCreate
	End if
End if
