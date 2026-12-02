// NewOrder form method — the ＋／－ quantity buttons start disabled and are
// enabled by the cart list's On Selection Change once a row is selected.

Case of
	: (FORM Event.code=On Load)
		OBJECT SET ENABLED(*; "btnQtyMinus"; False)
		OBJECT SET ENABLED(*; "btnQtyPlus"; False)
		If (Form.editingOrder#Null)
			OBJECT SET TITLE(*; "btnCreate"; "注文を変更")
		End if
End case
