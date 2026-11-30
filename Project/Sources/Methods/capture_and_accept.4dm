//%attributes = {"invisible":true}
// Called via CALL FORM inside a DIALOG context: screenshot, save, accept, quit.
// Reads the output path from --user-param directly: with a formClass form the
// Form object is the auto-instantiated class, so a pre-DIALOG Form.__path
// assignment never reaches it (the object passed to DIALOG takes precedence
// over formClass, and there is no object here).

var $screenshotPath : Text

If (Form.__screenshotPath#Null)
	$screenshotPath:=Form.__screenshotPath
Else
	var $unused : Real
	$unused:=Get database parameter(User param value; $screenshotPath)
End if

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
