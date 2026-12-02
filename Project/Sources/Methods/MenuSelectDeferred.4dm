//%attributes = {"invisible":true}
// Runs one cycle LATER via CALL FORM: after a dataSource reassignment the
// list re-renders at the end of the cycle, which wipes any selection made
// in the same cycle — even a LISTBOX SELECT ROW issued right after
// Form.selectedMenu:=. Deferring the select (and the optional EDIT ITEM)
// to the next cycle makes it stick.

#DECLARE($menu : cs.MenusEntity; $edit : Boolean)

var $row : Integer
$row:=$menu.indexOf(Form.menus)
If ($row<0)
	return
End if

LISTBOX SELECT ROW(*; "lbMenus"; $row+1)
If ($edit)
	EDIT ITEM(*; "lbMenus"; $row+1)
End if
