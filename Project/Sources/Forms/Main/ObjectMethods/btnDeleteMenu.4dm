// 削除 — removes the selected menu (never one with order history; see
// MenuDelete), then refreshes the list and clears the selection.

If (FORM Event.code=On Clicked)
	var $menu : cs.MenusEntity
	var $result : Object

	$menu:=Form.selectedMenu
	If ($menu=Null)
		return
	End if

		// CONFIRM is a procedure: it has no return value and reports the
		// choice in the OK system variable (1 = OK). Not(CONFIRM(...))
		// compiles clean but evaluates nothing, so the cancel path would
		// still delete (4dlang pitfalls: CONFIRM as a function).
	CONFIRM("「"+$menu.menuName+"」を削除しますか？")
	If (OK#1)
		return
	End if

	$result:=MenuDelete($menu)
	If ($result.success=False)
		ALERT($result.error)
		return
	End if

	// re-assigning the dataSource resets the highlight
	Form.menus:=ds.Menus.all().orderBy("menuName")
	Form.selectedMenu:=Null
	MenuSelectSync
End if
