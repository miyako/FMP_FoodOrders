// Opens the NewOrder dialog as a modal child (blocking DIALOG: the method
// resumes when the dialog closes, then refreshes the lists).

If (FORM Event.code=On Clicked)
	var $window : Integer

	$window:=Open form window("NewOrder"; Plain form window; Horizontally centered; Vertically centered)
	DIALOG("NewOrder")
	CLOSE WINDOW($window)

	Form.orders:=ds.Orders.query("served = :1"; False).orderBy("orderNo")
	Form.menus:=ds.Menus.all().orderBy("menuName")
	Form.selectedOrder:=Null
	Form.selectedItems:=ds.OrderItems.newSelection()
End if
