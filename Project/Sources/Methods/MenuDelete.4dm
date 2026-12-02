//%attributes = {"invisible":true}
// Deletes a menu, refusing menus that appear in order history: the
// Menus ← OrderItems relation is integrity="reject", so past orders keep
// their snapshots and the datastore itself would refuse the drop.
// Returns {success, error}.

#DECLARE($menu : cs.MenusEntity) -> $result : Object

If ($menu=Null)
	return New object("success"; False; "error"; "メニューが選択されていません")
End if

If ($menu.orderItems.length>0)
	return New object("success"; False; "error"; "「"+$menu.menuName+"」は注文履歴があるので削除できません")
End if

var $status : Object
$status:=$menu.drop()
If ($status.success=False)
	return New object("success"; False; "error"; "削除できませんでした:"+$status.statusText)
End if

return New object("success"; True)
