//%attributes = {"invisible":true}
// Creates a menu row with a unique default name (no duplicate names),
// refreshes the メニュー管理 list, selects the new row and drops the focus
// straight into its メニュー名 cell with EDIT ITEM.
// Shared by the 新規メニューを作成 button and the capture/test scenarios.
// Returns the new entity, or Null when the save failed.

var $base; $name : Text
var $i; $row : Integer
var $menu : cs.MenusEntity
var $status : Object

// unique default name: 新しいメニュー, 新しいメニュー 2, …
$base:="新しいメニュー"
$name:=$base
$i:=1
While (ds.Menus.query("menuName = :1"; $name).length>0)
	$i:=$i+1
	$name:=$base+" "+String($i)
End while

$menu:=ds.Menus.new()
$menu.menuName:=$name
$menu.unitPrice:=0
$menu.stock:=0
$status:=$menu.save()
If ($status.success=False)
	return Null
End if

Form.menus:=ds.Menus.all().orderBy("menuName")
Form.selectedMenu:=$menu
Form.menuNameBackup:=$menu.menuName
OBJECT SET ENABLED(*; "stepperStock"; True)
OBJECT SET ENABLED(*; "stepperPrice"; True)

// highlight the new row (the dataSource sync alone can leave the list
// without a visible selection) and focus its first enterable cell
$row:=$menu.indexOf(Form.menus)
If ($row>=0)
	LISTBOX SELECT ROW(*; "lbMenus"; $row+1)
	EDIT ITEM(*; "lbMenus"; $row+1)
End if

return $menu
