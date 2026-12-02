//%attributes = {"invisible":true}
// Capture helper: selects order 0007 in the running Main form, then opens
// the NewOrder dialog in edit mode (loadOrder) non-blocking and screenshots
// it after its first render cycle.

#DECLARE($path : Text)

var $order : cs.OrdersEntity
$order:=Form.orders.query("orderNo = :1"; "0007").first()
If ($order=Null)
	LOG EVENT(Into system standard outputs; "fmpo capture_edit: 0007 not found")
	return
End if
Form.selectedOrder:=$order
OrderSelectSync

var $form : cs.NewOrderForm
$form:=cs.NewOrderForm.new()
$form.loadOrder($order)

		// a non-blocking DIALOG(...; *) runs in the current form window —
		// open a dedicated one first (the Main window already runs a form)
var $dialog : Integer
$dialog:=Open form window("NewOrder"; Plain form window; Horizontally centered; Vertically centered)
DIALOG("NewOrder"; $form; *)
		// target the dialog window itself: Current form window here still
		// resolves to the Main window, and the 1-arg FORM SCREENSHOT
		// captures the current form window of the task's process
CALL FORM($dialog; Formula(capture_edit_shot); $path)
