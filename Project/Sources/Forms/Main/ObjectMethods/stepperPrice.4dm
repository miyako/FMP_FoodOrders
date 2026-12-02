// 単価 stepper — no-keyboard price editing for the selected menu
// (step 10, so prices stay round yen amounts).

If (FORM Event.code=On Data Change)
	If (Form.selectedMenu#Null)
		Form.selectedMenu.save()
	End if
End if
