// 注文受付 list — selection drives the detail pane and the status buttons.
// Keep the selected element in its own property (Form.selectedOrder): a
// re-assignment of the dataSource resets the highlight (4dform listbox.md).
// The 会計/提供 buttons are enabled only while a row is selected.

If (FORM Event.code=On Selection Change)
	OrderSelectSync
End if
