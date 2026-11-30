// Main form method — loads the three list data sources on form load.
// List boxes are entity-selection bound; computed attributes (cs.OrdersEntity)
// provide the FileMaker unstored calculations.

Case of
	: (FORM Event.code=On Load)
		Form.orders:=ds.Orders.query("served = :1"; False).orderBy("orderNo")
		Form.past:=ds.Orders.query("served = :1"; True).orderBy("orderNo")
		Form.menus:=ds.Menus.all().orderBy("menuName")
		Form.selectedOrder:=Null
		Form.selectedItems:=ds.OrderItems.newSelection()
End case
