// 新規メニューを作成 — the button is not focusable, so the focus stays in
// the list and lands in the new row's メニュー名 cell (CreateMenuRow).

If (FORM Event.code=On Clicked)
	var $menu : cs.MenusEntity

	$menu:=CreateMenuRow(True)
	If ($menu=Null)
		ALERT("メニューを作成できませんでした")
	End if
End if
