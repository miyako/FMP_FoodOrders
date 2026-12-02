// 在庫数 stepper — no-keyboard stock editing for the selected menu.
// The stepper writes through the Form.selectedMenu.stock binding; the
// entity still needs an explicit save (auto-save is a list box feature).

If (FORM Event.code=On Data Change)
	If (Form.selectedMenu#Null)
		Form.selectedMenu.save()
	End if
End if
