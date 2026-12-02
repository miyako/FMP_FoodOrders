//%attributes = {"invisible":true}
// Scenario helper (runs in the form's process): select cart rows and add
// quantities with Form.addQty (the same code the ＋ button calls), restore
// the temporary stock, screenshot, quit.

#DECLARE($path : Text)

If (Form.__hop=Null)
	Form.__hop:=1
	CALL FORM(Current form window; Formula(capture_neworder_qty); $path)
	return
End if

If (Form.cart.length>0)
	Form.selectedCart:=Form.cart[0]
	OBJECT SET ENABLED(*; "btnQtyMinus"; True)
	OBJECT SET ENABLED(*; "btnQtyPlus"; True)
	Form.addQty(2)
End if
If (Form.cart.length>1)
	Form.selectedCart:=Form.cart[1]
	Form.addQty(1)
End if

// restore the temporary stock (the cart keeps its own snapshot for display)
var $coffee : cs.MenusEntity
var $gateau : cs.MenusEntity
$coffee:=ds.Menus.query("menuName = :1"; "アイスコーヒー").first()
If ($coffee#Null)
	$coffee.stock:=0
	$coffee.save()
End if
$gateau:=ds.Menus.query("menuName = :1"; "ガトーショコラ").first()
If ($gateau#Null)
	$gateau.stock:=0
	$gateau.save()
End if

Form.__screenshotPath:=$path
CALL FORM(Current form window; Formula(capture_and_accept))

