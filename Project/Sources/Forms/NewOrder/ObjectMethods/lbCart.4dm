// カート list — enable the ＋／－ buttons only while a row is selected.

If (FORM Event.code=On Selection Change)
	If (Form.selectedCart=Null)
		OBJECT SET ENABLED(*; "btnQtyMinus"; False)
		OBJECT SET ENABLED(*; "btnQtyPlus"; False)
	Else
		OBJECT SET ENABLED(*; "btnQtyMinus"; True)
		OBJECT SET ENABLED(*; "btnQtyPlus"; True)
	End if
End if
