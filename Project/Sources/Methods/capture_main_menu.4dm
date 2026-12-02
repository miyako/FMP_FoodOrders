//%attributes = {"invisible":true}
// Scenario helper (runs in the form's process): go to メニュー管理, select
// the first menu row (steppers enabled, values shown), screenshot, quit.

#DECLARE($path : Text)

If (Form.__hop=Null)
	Form.__hop:=1
	CALL FORM(Current form window; Formula(capture_main_menu); $path)
	return
End if

FORM GOTO PAGE(3)

If (Form.menus.length>0)
	Form.selectedMenu:=Form.menus[0]
	OBJECT SET ENABLED(*; "stepperStock"; True)
	OBJECT SET ENABLED(*; "stepperPrice"; True)
End if

Form.__screenshotPath:=$path
CALL FORM(Current form window; Formula(capture_and_accept))

