// 注文を作成 — validates through cs.NewOrderForm.create(); ACCEPT closes the
// dialog only on success.

If (FORM Event.code=On Clicked)
	var $result : Object

	$result:=Form.create()
	If ($result.success)
		ACCEPT
	Else
		ALERT($result.error)
	End if
End if
