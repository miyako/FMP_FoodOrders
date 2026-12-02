// メニュー管理 list — selection drives the no-keyboard editors (steppers),
// and the only enterable column (メニュー名) is checked for duplicates.

Case of
	: (FORM Event.code=On Selection Change)
		If (Form.selectedMenu=Null)
			Form.menuNameBackup:=""
			OBJECT SET ENABLED(*; "stepperStock"; False)
			OBJECT SET ENABLED(*; "stepperPrice"; False)
		Else
			// remember the last accepted name: a duplicate edit reverts to it
			Form.menuNameBackup:=Form.selectedMenu.menuName
			OBJECT SET ENABLED(*; "stepperStock"; True)
			OBJECT SET ENABLED(*; "stepperPrice"; True)
		End if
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
			// keep the list sorted by name; re-select the renamed row
			// (re-assigning the dataSource resets the highlight)
			Form.menus:=ds.Menus.all().orderBy("menuName")
			Form.selectedMenu:=$menu
		End if
End case
