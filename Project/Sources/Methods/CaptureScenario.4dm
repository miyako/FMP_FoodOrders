//%attributes = {"invisible":true}
// Scenario captures for UI states that need a selection or a cart entry.
// Usage: --startup-method CaptureScenario --user-param "<scenario>:<abs/out.png>"
// Scenarios: main-selected | main-menu-selected | neworder-added | neworder-qty | newmenu
// | order-edit (screenshot of the edit-mode dialog) | dblclick-test (Main idles
// for external synthetic double clicks)
// The output path travels to the form's process as a CALL FORM parameter:
// Form is undefined in the startup process (no form context yet), and with a
// formClass form a pre-DIALOG Form assignment never reaches the instance.

var $userParamValue : Text
var $unused : Real
$unused:=Get database parameter(User param value; $userParamValue)

var $scenario : Text
var $path : Text
$scenario:=Substring($userParamValue; 1; Position(":"; $userParamValue)-1)
$path:=Substring($userParamValue; Position(":"; $userParamValue)+1; 255)


If (($scenario="") | ($path=""))
	QUIT 4D
	return
End if

var $window : Integer

Case of
	: ($scenario="main-selected")
		$window:=Open form window("Main"; Plain form window; Horizontally centered; Vertically centered)
				DIALOG("Main"; *)
				CALL FORM($window; Formula(capture_main_selected); $path)
	: ($scenario="main-menu-selected")
		$window:=Open form window("Main"; Plain form window; Horizontally centered; Vertically centered)
		DIALOG("Main"; *)
		CALL FORM($window; Formula(capture_main_menu); $path)
	: ($scenario="newmenu")
		$window:=Open form window("Main"; Plain form window; Horizontally centered; Vertically centered)
		DIALOG("Main"; *)
		CALL FORM($window; Formula(capture_newmenu); $path)
	: ($scenario="neworder-host")
		// the real btnNewOrder path: the form class instance is created here
		// and passed to DIALOG as formData (Form inside the dialog IS the
		// instance) — verifies the formData-instance pattern renders correctly
		// untyped on purpose: the scenario writes its dynamic __screenshotPath
		// property on the instance (typed access would warn 550.26)
		var $form : Object
		$form:=cs.NewOrderForm.new()
		$form.__screenshotPath:=$path
		$window:=Open form window("NewOrder"; Plain form window; Horizontally centered; Vertically centered)
		DIALOG("NewOrder"; $form; *)
		CALL FORM($window; Formula(capture_and_accept))
	: ($scenario="dblclick-test")
		$window:=Open form window("Main"; Plain form window; Horizontally centered; Vertically centered)
		DIALOG("Main"; *)
		LOG EVENT(Into system standard outputs; "fmpo dblclick ready")

	: ($scenario="order-edit")
		$window:=Open form window("Main"; Plain form window; Horizontally centered; Vertically centered)
		DIALOG("Main"; *)
		CALL FORM($window; Formula(capture_edit); $path)

	: ($scenario="neworder-added")
		// the advised hand-off verified at the pixel level: create through
		// the form class instance, Form.orders.add($new) (no dataSource
		// reassignment), select the new row, screenshot page 1
		$window:=Open form window("Main"; Plain form window; Horizontally centered; Vertically centered)
		DIALOG("Main"; *)
		CALL FORM($window; Formula(capture_neworder_added); $path)
	: ($scenario="neworder-qty")
		// temporary stock so the cart can demonstrate ＋: restored after capture
		var $coffee : cs.MenusEntity
		var $gateau : cs.MenusEntity
		$coffee:=ds.Menus.query("menuName = :1"; "アイスコーヒー").first()
		If ($coffee#Null)
			$coffee.stock:=5
			$coffee.save()
		End if
		$gateau:=ds.Menus.query("menuName = :1"; "ガトーショコラ").first()
		If ($gateau#Null)
			$gateau.stock:=3
			$gateau.save()
		End if
		$window:=Open form window("NewOrder"; Plain form window; Horizontally centered; Vertically centered)
		DIALOG("NewOrder"; *)
		CALL FORM($window; Formula(capture_neworder_qty); $path)
End case
