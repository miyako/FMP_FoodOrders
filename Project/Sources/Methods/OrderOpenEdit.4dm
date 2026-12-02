//%attributes = {"invisible":true}
// Opens the NewOrder dialog in edit mode for $order (the dialog is
// pre-filled with the order's current items) and re-selects the order on
// return. Shared by btnEditOrder and the lbOpen double-click on a row.
// The caller guards: $order must exist and be neither paid nor served.

#DECLARE($order : cs.OrdersEntity)

var $form : cs.NewOrderForm
var $window : Integer
var $edited : cs.OrdersEntity

$form:=cs.NewOrderForm.new()
$form.loadOrder($order)

$window:=Open form window("NewOrder"; Plain form window; Horizontally centered; Vertically centered)
DIALOG("NewOrder"; $form)
CLOSE WINDOW($window)

// cancelled: the lists are untouched, keep the current selection
$edited:=$form.createdOrder
If ($edited=Null)
	return
End if

// the entity is already in the selection — no list content change, but the
// same two-stage deferred select re-points the highlight at it (the row
// position is unchanged; the detail pane refreshes through the binding)
CALL FORM(Current form window; Formula(OrderSelectDeferred); $edited)
