// Main form method — loads the three list data sources on form load and
// leaves the status buttons and the menu steppers disabled until a row is
// selected (they are enabled in the list boxes' On Selection Change).

Case of
	: (FORM Event.code=On Load)
		// .copy() makes the selection alterable: btnNewOrder appends the
		// created order with .add() instead of reassigning this dataSource
		// (a reassignment re-renders the list and wipes the highlight), and
		// .add() on the shareable selection a query() returns raises
		// 1637 このエンティティセレクションは変更できません. The selection
		// stays inside this process, so alterable is safe here.
		Form.orders:=ds.Orders.query("served = :1"; False).orderBy("orderNo").copy()
		Form.past:=ds.Orders.query("served = :1"; True).orderBy("orderNo")
		Form.menus:=ds.Menus.all().orderBy("menuName")
		Form.selectedOrder:=Null
		Form.selectedItems:=ds.OrderItems.newSelection()
		Form.selectedMenu:=Null
		Form.menuNameBackup:=""
		OBJECT SET ENABLED(*; "btnTogglePaid"; False)
		OBJECT SET ENABLED(*; "btnServe"; False)
		OBJECT SET ENABLED(*; "stepperStock"; False)
		OBJECT SET ENABLED(*; "btnDeleteMenu"; False)
		OBJECT SET ENABLED(*; "stepperPrice"; False)
End case
