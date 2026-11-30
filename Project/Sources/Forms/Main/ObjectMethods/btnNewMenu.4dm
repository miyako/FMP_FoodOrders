// Creates a placeholder menu row; the editable メニュー管理 list saves the
// edits back to the entity automatically.

If (FORM Event.code=On Clicked)
	var $menu : cs.MenusEntity
	var $status : Object

	$menu:=ds.Menus.new()
	$menu.menuName:="新しいメニュー"
	$menu.unitPrice:=0
	$menu.stock:=0
	$status:=$menu.save()
	If ($status.success)
		Form.menus:=ds.Menus.all().orderBy("menuName")
	End if
End if
