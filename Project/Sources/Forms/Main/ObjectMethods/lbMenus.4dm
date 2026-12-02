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
		var $row : Integer

		$menu:=Form.selectedMenu
		If ($menu=Null)
			return
		End if

		$result:=MenuNameCommit($menu; Form.menuNameBackup)
		If ($result.duplicate)
			ALERT("「"+$result.menuName+"」と同じ名前のメニューがあります")
		Else
			Form.menuNameBackup:=$result.menuName
			// keep the list sorted by name; re-select the renamed row
			// (re-assigning the dataSource resets the highlight, and the
			// currentItemSource sync does not bring it back on its own)
			Form.menus:=ds.Menus.all().orderBy("menuName")
			Form.selectedMenu:=$menu
			$row:=$menu.indexOf(Form.menus)
			If ($row>=0)
				LISTBOX SELECT ROW(*; "lbMenus"; $row+1)
			End if
		End if
End case
