// SeedData — seeds the FileMaker sample data (app0137 「オーダー管理」) verbatim.
// Source of truth: fm/オーダー管理.fmp12 dumped with fmp2json (fmp.json).
// Idempotent: runs only when the database is empty.
// The FileMaker dump has 在庫数=0 for every menu — the original workflow is
// that the owner enters the day's stock before opening (see README).

var $menus : cs.MenusSelection
var $orders : cs.OrdersSelection
var $items : cs.OrderItemsSelection

$menus:=ds.Menus.all()
$orders:=ds.Orders.all()
$items:=ds.OrderItems.all()

If (($menus.length>0) || ($orders.length>0) || ($items.length>0))
	return
End if

// --- menus: fmUUID, menuName, unitPrice, stock (dump values verbatim) ---
var $menuRows : Collection
$menuRows:=New collection()
$menuRows.push(New object("fmUUID"; "3E681278-C634-4BC7-9B48-52E0556782D3"; "menuName"; "アイスコーヒー"; "unitPrice"; 450; "stock"; 0))
$menuRows.push(New object("fmUUID"; "E64E729D-FA05-4B33-AC2F-56C28FE85CA1"; "menuName"; "アイスティー"; "unitPrice"; 450; "stock"; 0))
$menuRows.push(New object("fmUUID"; "6DF95373-4E35-4078-87EF-A62E88B79C5A"; "menuName"; "ガトーショコラ"; "unitPrice"; 500; "stock"; 0))
$menuRows.push(New object("fmUUID"; "445B8D98-1B26-4A94-BDBC-4FE22B775A9B"; "menuName"; "ニューヨークチーズケーキ（抹茶）"; "unitPrice"; 500; "stock"; 0))
$menuRows.push(New object("fmUUID"; "97EB457A-21ED-4478-90E8-5D3A37C822CF"; "menuName"; "マフィン"; "unitPrice"; 380; "stock"; 0))
$menuRows.push(New object("fmUUID"; "F326EBA0-262A-494E-90B3-7E001F96A613"; "menuName"; "ダージリンティー"; "unitPrice"; 500; "stock"; 0))
$menuRows.push(New object("fmUUID"; "6B170D82-2D69-4BE4-9D84-E2535830A3ED"; "menuName"; "レモンティー"; "unitPrice"; 500; "stock"; 0))

// --- orders: fmUUID, orderNo, paid(支払flg), served(注文状況flg), 注文日時 ---
var $orderRows : Collection
$orderRows:=New collection()
$orderRows.push(New object("fmUUID"; "F7536FEF-6040-445C-AB3D-06A0FA1E63B3"; "orderNo"; "0001"; "paid"; True; "served"; True; "date"; "2023-09-04"; "time"; "14:12:14"))
$orderRows.push(New object("fmUUID"; "BDAA54E8-5D77-4CC8-B06F-96BE9412CB75"; "orderNo"; "0002"; "paid"; True; "served"; False; "date"; "2023-09-04"; "time"; "14:12:15"))
$orderRows.push(New object("fmUUID"; "9270A810-198C-4ADA-AA00-EB7154CCC135"; "orderNo"; "0003"; "paid"; False; "served"; False; "date"; "2023-09-04"; "time"; "14:12:16"))
$orderRows.push(New object("fmUUID"; "33199717-E798-4E4B-87BA-4151D81E3375"; "orderNo"; "0004"; "paid"; False; "served"; False; "date"; "2023-09-08"; "time"; "11:27:42"))
$orderRows.push(New object("fmUUID"; "374EA5B7-DAB6-4B53-BA1A-02D42268CC86"; "orderNo"; "0005"; "paid"; True; "served"; False; "date"; "2023-09-13"; "time"; "09:13:57"))
$orderRows.push(New object("fmUUID"; "68B11870-395B-40D7-B390-F00F4F472C3F"; "orderNo"; "0006"; "paid"; False; "served"; False; "date"; "2023-09-13"; "time"; "09:41:26"))
$orderRows.push(New object("fmUUID"; "1D02589B-E709-4ABB-8A65-6558BE0F30B7"; "orderNo"; "0007"; "paid"; True; "served"; False; "date"; "2024-01-25"; "time"; "11:00:26"))

// --- orderItems: fmUUID, orderUUID, menuUUID, quantity, unitPrice, menuName ---
var $itemRows : Collection
$itemRows:=New collection()
$itemRows.push(New object("fmUUID"; "E7439847-F927-438F-9608-FE0AD1CDD84D"; "orderUUID"; "F7536FEF-6040-445C-AB3D-06A0FA1E63B3"; "menuUUID"; "3E681278-C634-4BC7-9B48-52E0556782D3"; "quantity"; 1; "unitPrice"; 450; "menuName"; "アイスコーヒー"))
$itemRows.push(New object("fmUUID"; "30321F59-38FF-4EBB-B90D-1E5F54EB35F5"; "orderUUID"; "F7536FEF-6040-445C-AB3D-06A0FA1E63B3"; "menuUUID"; "6DF95373-4E35-4078-87EF-A62E88B79C5A"; "quantity"; 1; "unitPrice"; 500; "menuName"; "ガトーショコラ"))
$itemRows.push(New object("fmUUID"; "92786331-C31C-4E83-B0C0-E17E8277D148"; "orderUUID"; "BDAA54E8-5D77-4CC8-B06F-96BE9412CB75"; "menuUUID"; "E64E729D-FA05-4B33-AC2F-56C28FE85CA1"; "quantity"; 4; "unitPrice"; 450; "menuName"; "アイスティー"))
$itemRows.push(New object("fmUUID"; "AB714A22-1E46-4C2D-8C16-7EE24C74CB9C"; "orderUUID"; "9270A810-198C-4ADA-AA00-EB7154CCC135"; "menuUUID"; "6DF95373-4E35-4078-87EF-A62E88B79C5A"; "quantity"; 1; "unitPrice"; 500; "menuName"; "ガトーショコラ"))
$itemRows.push(New object("fmUUID"; "C86429DD-B646-435B-86E4-7561B8FFF7AB"; "orderUUID"; "9270A810-198C-4ADA-AA00-EB7154CCC135"; "menuUUID"; "E64E729D-FA05-4B33-AC2F-56C28FE85CA1"; "quantity"; 1; "unitPrice"; 450; "menuName"; "アイスティー"))
$itemRows.push(New object("fmUUID"; "6ABC4D92-49D3-4DAD-9150-00E2A376ED42"; "orderUUID"; "33199717-E798-4E4B-87BA-4151D81E3375"; "menuUUID"; "E64E729D-FA05-4B33-AC2F-56C28FE85CA1"; "quantity"; 6; "unitPrice"; 450; "menuName"; "アイスティー"))
$itemRows.push(New object("fmUUID"; "772C5365-919A-4C16-B2CA-7CDB60630E63"; "orderUUID"; "374EA5B7-DAB6-4B53-BA1A-02D42268CC86"; "menuUUID"; "E64E729D-FA05-4B33-AC2F-56C28FE85CA1"; "quantity"; 2; "unitPrice"; 450; "menuName"; "アイスティー"))
$itemRows.push(New object("fmUUID"; "FD23E6F8-DD3A-4D8E-A8CE-BD63EAEB94C5"; "orderUUID"; "1D02589B-E709-4ABB-8A65-6558BE0F30B7"; "menuUUID"; "3E681278-C634-4BC7-9B48-52E0556782D3"; "quantity"; 1; "unitPrice"; 450; "menuName"; "アイスコーヒー"))
$itemRows.push(New object("fmUUID"; "E56E8FEA-94D9-418A-AB94-27F9C79D9D9D"; "orderUUID"; "1D02589B-E709-4ABB-8A65-6558BE0F30B7"; "menuUUID"; "6DF95373-4E35-4078-87EF-A62E88B79C5A"; "quantity"; 1; "unitPrice"; 500; "menuName"; "ガトーショコラ"))

var $row : Object
var $e : cs.MenusEntity
var $o : cs.OrdersEntity
var $i : cs.OrderItemsEntity
var $status : Object
var $failures : Integer

For each ($row; $menuRows)
	$e:=ds.Menus.new()
	$e.menuName:=$row.menuName
	$e.unitPrice:=$row.unitPrice
	$e.stock:=$row.stock
	$e.fmUUID:=$row.fmUUID
	$status:=$e.save()
	If ($status.success=False)
		$failures:=$failures+1
	End if
End for each

For each ($row; $orderRows)
	$o:=ds.Orders.new()
	$o.orderNo:=$row.orderNo
	$o.orderDate:=Date($row.date)
	$o.orderTime:=Time($row.time)
	$o.paid:=$row.paid
	$o.served:=$row.served
	$o.taxRate:=0.1
	$o.taxRounding:="切捨"
	$o.fmUUID:=$row.fmUUID
	$status:=$o.save()
	If ($status.success=False)
		$failures:=$failures+1
	End if
End for each

// foreign keys resolve through the verbatim FileMaker UUID columns
For each ($row; $itemRows)
	$i:=ds.OrderItems.new()
	$i.order:=ds.Orders.query("fmUUID = :1"; $row.orderUUID).first()
	$i.menu:=ds.Menus.query("fmUUID = :1"; $row.menuUUID).first()
	$i.quantity:=$row.quantity
	$i.unitPrice:=$row.unitPrice
	$i.menuName:=$row.menuName
	$i.fmUUID:=$row.fmUUID
	$status:=$i.save()
	If ($status.success=False)
		$failures:=$failures+1
	End if
End for each

If ($failures>0)
	ALERT("SeedData: "+String($failures)+" 件の保存に失敗しました")
End if
