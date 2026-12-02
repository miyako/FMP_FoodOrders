// Opens the NewOrder dialog as a modal child (blocking DIALOG: the method
// resumes when the dialog closes). The form class instance is created here
// and passed to DIALOG as formData — DIALOG formData takes priority over
// the form class, so Form inside the dialog IS this instance, and the
// created order entity is read straight off it after the dialog closes.

If (FORM Event.code=On Clicked)
	var $form : cs.NewOrderForm
	var $window : Integer
	var $new : cs.OrdersEntity

	$form:=cs.NewOrderForm.new()

	$window:=Open form window("NewOrder"; Plain form window; Horizontally centered; Vertically centered)
	DIALOG("NewOrder"; $form)
	CLOSE WINDOW($window)

	// cancelled: the lists are untouched, keep the current selection
	$new:=$form.createdOrder
	If ($new=Null)
		return
	End if

	// grow the selection in place. Reassigning the dataSource
	// (Form.orders:=ds.Orders.query(...)) re-renders the list and wipes the
	// highlight; .add() keeps the same selection object, so the current row
	// stays selected and the new row can simply become the current one.
	// The new order carries the highest orderNo, so appending preserves the
	// orderNo sort.
	Form.orders.add($new)
	// the visible selection takes two deferred cycles (see
	// OrderSelectDeferred): the binding must land after the re-render that
	// absorbs the appended row, and LISTBOX SELECT ROW only resolves the
	// new row one cycle after that
	CALL FORM(Current form window; Formula(OrderSelectDeferred); $new)
End if
