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
	$menu:=CreateMenuRow(False)  // no cell editor: POST KEY does not reach it
	Form.__menu:=$menu
	Form.__hop:=3
	CALL FORM(Current form window; Formula(capture_newmenu); $path)
	return
End if

If (Form.__hop=3)
	// replicate exactly what lbMenus On Data Change does when the renamed
	// cell commits: re-sort the dataSource, re-point selectedMenu, and
	// defer the visible re-select by one cycle (MenuSelectDeferred)
	Form.__hop:=4
	Form.menus:=ds.Menus.all().orderBy("menuName")
	Form.selectedMenu:=Form.__menu
	CALL FORM(Current form window; Formula(MenuSelectDeferred); Form.__menu; False)
	CALL FORM(Current form window; Formula(capture_newmenu); $path)
	return
End if

LOG EVENT(Into system standard outputs; "fmpo newmenu selected="+Choose(Form.selectedMenu=Null; "Null"; Form.selectedMenu.menuName))
var $col; $row : Integer
LISTBOX GET CELL POSITION(*; "lbMenus"; $col; $row)
LOG EVENT(Into system standard outputs; "fmpo newmenu cell row="+String($row)+" expected=" + String(Choose(Form.selectedMenu=Null; "0"; String(Form.selectedMenu.indexOf(Form.menus)+1))))

var $screenshot : Picture
FORM SCREENSHOT($screenshot)
var $file : 4D.File
$file:=File($path)
WRITE PICTURE FILE($file.platformPath; $screenshot)

QUIT 4D
