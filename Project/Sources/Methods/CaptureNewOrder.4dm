//%attributes = {"invisible":true}
// CLI capture endpoint for the NewOrder form. Unlike dialog_screenshot, it
// passes NO data object to DIALOG so the formClass (cs.NewOrderForm) is
// auto-instantiated and the cart fills.
// Usage: --startup-method CaptureNewOrder --user-param "/abs/path/out.png"

var $userParamValue : Text
var $unused : Real
$unused:=Get database parameter(User param value; $userParamValue)

If ($userParamValue="")
	QUIT 4D
	return
End if

// no Form assignment here: Form is undefined outside a form context, and
// with a formClass form a pre-DIALOG assignment would not reach the
// instance anyway — capture_and_accept reads the user param directly.

var $window : Integer
$window:=Open form window("NewOrder"; Plain form window; Horizontally centered; Vertically centered)
DIALOG("NewOrder"; *)

CALL FORM($window; Formula(capture_and_accept))
