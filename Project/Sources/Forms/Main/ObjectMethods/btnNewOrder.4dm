// Opens the NewOrder dialog as a modal child (blocking DIALOG: the method
// resumes when the dialog closes). The dialog's form class instance is
// created here and passed to DIALOG as formData, so Form inside the dialog
// IS this instance; it writes the created order back through the host
// property — same process, so the caller's Form object is shared by
// reference (an entity travels the Form object in both directions).
// On return the new order is selected in the list (DIALOG formData takes
// priority over the form class: without the explicit instance the class
// would be auto-instantiated and there would be no channel back).

If (FORM Event.code=On Clicked)
	var $form : cs.NewOrderForm
	var $window : Integer
	var $new : cs.OrdersEntity

	$form:=cs.NewOrderForm.new()
	$form.host:=Form

	$window:=Open form window("NewOrder"; Plain form window; Horizontally centered; Vertically centered)
	DIALOG("NewOrder"; $form)
	CLOSE WINDOW($window)

	// cancelled: the lists are untouched, keep the current selection
	$new:=Form.returnOrder
	Form.returnOrder:=Null
	If ($new=Null)
		return
	End if

	Form.orders:=ds.Orders.query("served = :1"; False).orderBy("orderNo")
	Form.menus:=ds.Menus.all().orderBy("menuName")
	Form.selectedOrder:=$new
	OrderSelectSync
End if
