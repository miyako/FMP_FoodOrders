//%attributes = {"invisible":true}
// Scenario helper (runs in the form's process): exercise the real
// 新規メニュー flow (CreateMenuRow → EDIT ITEM on the new row) and screenshot
// the form with the new row and its name cell in edit mode.
// Cycle map: hop 1 requeues until the form is displayed, hop 2 switches to
// メニュー管理 and creates the row (the refreshed list renders at the end of
// that cycle), hop 3 screenshots. The created row is removed after the run
// by a headless clean-up (code after ACCEPT does not execute: ACCEPT returns
// to the DIALOG caller, so no in-form cleanup is possible).

#DECLARE($path : Text)

If (Form.__hop=Null)
	Form.__hop:=1
	CALL FORM(Current form window; Formula(capture_newmenu); $path)
	return
End if

If (Form.__hop=1)
	Form.__hop:=2
	FORM GOTO PAGE(3)
	var $menu : cs.MenusEntity
	$menu:=CreateMenuRow
	Form.__hop:=3
	CALL FORM(Current form window; Formula(capture_newmenu); $path)
	return
End if

var $screenshot : Picture
FORM SCREENSHOT($screenshot)
var $file : 4D.File
$file:=File($path)
WRITE PICTURE FILE($file.platformPath; $screenshot)

QUIT 4D
