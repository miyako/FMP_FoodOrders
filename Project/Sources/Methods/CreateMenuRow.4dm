//%attributes = {"invisible":true}
// Creates a menu row with a unique default name (no duplicate names),
// refreshes the メニュー管理 list and selects the new row (deferred — see
// MenuSelectDeferred). With $edit it also drops the focus straight into
// the new row's メニュー名 cell with EDIT ITEM.
// Shared by the 新規メニューを作成 button and the capture/test scenarios.
// Returns the new entity, or Null when the save failed.

#DECLARE($edit : Boolean) -> $menu : cs.MenusEntity

var $base; $name : Text
var $i : Integer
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

// highlight the new row (and edit it, if requested) — deferred via CALL
// FORM: the list re-renders at the end of this cycle and would wipe a
// same-cycle selection (see MenuSelectDeferred)
CALL FORM(Current form window; Formula(MenuSelectDeferred); $menu; $edit)

return $menu
