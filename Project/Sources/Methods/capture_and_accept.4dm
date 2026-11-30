//%attributes = {"invisible":true}
// Called via CALL FORM inside a DIALOG context: screenshot, save, accept, quit.
// (Same as the 4dcli asset screenshot_and_accept; local copy for CaptureNewOrder.)

var $screenshotPath : Text
$screenshotPath:=Form.__screenshotPath

If ($screenshotPath#"")
	var $screenshot : Picture
	FORM SCREENSHOT($screenshot)
	var $file : 4D.File
	$file:=File($screenshotPath)
	$file.parent.create()
	WRITE PICTURE FILE($file.platformPath; $screenshot)
End if

ACCEPT
QUIT 4D
