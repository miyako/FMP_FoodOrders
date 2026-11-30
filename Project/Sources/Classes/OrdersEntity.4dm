// cs.OrdersEntity — computed attributes porting the FileMaker unstored
// calculations (c合計注文数, c小計, 消費税額, c合計). FileMaker drops
// unstored calculations from fmp2json dumps, so the port recomputes them.

Class extends Entity

// c合計注文数 — total quantity across the order's items
Function get itemCount() : Integer

	var $total : Integer
	var $item : cs.OrderItemsEntity

	For each ($item; This.orderItems)
		$total:=$total+$item.quantity
	End for each

	return $total

// c小計 — quantity × unitPrice summed over the order's items
Function get subtotal() : Real

	var $sum : Real
	var $item : cs.OrderItemsEntity

	For each ($item; This.orderItems)
		$sum:=$sum+($item.quantity*$item.unitPrice)
	End for each

	return $sum

// 消費税額 — rounded per 消費税端数処理 (切捨/四捨五入/切上げ)
Function get taxAmount() : Real

	var $raw : Real

	$raw:=This.subtotal*This.taxRate

	Case of
		: (This.taxRounding="切上げ")
			$raw:=Int($raw)+(Int($raw)<$raw ? 1 : 0)
		: (This.taxRounding="四捨五入")
			$raw:=Round($raw; 0)
		Else
			$raw:=Int($raw)  // 切捨
	End case

	return $raw

// c合計 — 請求合計額
Function get total() : Real

	return This.subtotal+This.taxAmount

// 注文日時 display text ("2024/01/25 11:00:26")
Function get dateTimeText() : Text

	return String(This.orderDate)+" "+Time string(Time(This.orderTime))

// 支払flg display text
Function get paidText() : Text

	return Choose(This.paid; "未会計"; "会計済")

// 注文状況flg display text
Function get servedText() : Text

	return Choose(This.served; "準備中"; "お渡し済み")
