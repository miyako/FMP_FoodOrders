//%attributes = {"invisible":true}
// Syncs the メニュー管理 no-keyboard editors (steppers) and the 削除 button
// with the menu selected in Form.selectedMenu. Called by lbMenus' On
// Selection Change and after a programmatic selection change (creating or
// deleting a menu does not fire the event).

If (Form.selectedMenu=Null)
	Form.menuNameBackup:=""
	OBJECT SET ENABLED(*; "stepperStock"; False)
	OBJECT SET ENABLED(*; "stepperPrice"; False)
	OBJECT SET ENABLED(*; "btnDeleteMenu"; False)
Else
	// remember the last accepted name: a duplicate edit reverts to it
	Form.menuNameBackup:=Form.selectedMenu.menuName
	OBJECT SET ENABLED(*; "stepperStock"; True)
	OBJECT SET ENABLED(*; "stepperPrice"; True)
	OBJECT SET ENABLED(*; "btnDeleteMenu"; True)
End if
