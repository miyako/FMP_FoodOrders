// メニュー管理 list — selection drives the no-keyboard editors (steppers),
// and the only enterable column (メニュー名) is checked for duplicates.

Case of
	: (FORM Event.code=On Selection Change)
		MenuSelectSync
	: (FORM Event.code=On Data Change)
		// メニュー名 is the only enterable column, so any Data Change here
		// is a name edit: reject duplicates (case-insensitive by default).
		var $menu : cs.MenusEntity
		var $result : Object

		$menu:=Form.selectedMenu
		If ($menu=Null)
			return
		End if

		$result:=MenuNameCommit($menu; Form.menuNameBackup)
		If ($result.duplicate)
			ALERT("「"+$result.menuName+"」と同じ名前のメニューがあります")
		Else
			Form.menuNameBackup:=$result.menuName
			// keep the list sorted by name; re-select the renamed row —
			// deferred via CALL FORM, because re-assigning the dataSource
			// re-renders the list at the end of the cycle and wipes any
			// same-cycle selection (see MenuSelectDeferred)
			Form.menus:=ds.Menus.all().orderBy("menuName")
			Form.selectedMenu:=$menu
			CALL FORM(Current form window; Formula(MenuSelectDeferred); $menu; False)
		End if
End case
