//%attributes = {"invisible":true}
// Commits a menu-name edit: rejects duplicates (case-insensitive by
// default) by reverting to the last accepted name, otherwise saves.
// Shared by the メニュー管理 list's On Data Change and the test suite.
// Returns {duplicate : Boolean, menuName : Text} — menuName is the name
// actually stored after the commit.

#DECLARE($menu : cs.MenusEntity; $backup : Text) -> $result : Object

var $dups : cs.MenusSelection

$dups:=ds.Menus.query("menuName = :1 and ID # :2"; $menu.menuName; $menu.ID)
If ($dups.length>0)
	$menu.menuName:=$backup
	$menu.save()
	return {duplicate: True; menuName: $backup}
End if

$menu.save()
return {duplicate: False; menuName: $menu.menuName}
