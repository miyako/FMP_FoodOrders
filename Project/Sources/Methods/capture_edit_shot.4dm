//%attributes = {"invisible":true}
// Runs one cycle after the edit dialog opens, so the screenshot shows the
// rendered pre-filled cart. FORM SCREENSHOT takes the picture variable and
// the path goes through WRITE PICTURE FILE (same as capture_and_accept).

#DECLARE($path : Text)

var $screenshot : Picture
FORM SCREENSHOT($screenshot)
var $file : 4D.File
$file:=File($path)
$file.parent.create()
WRITE PICTURE FILE($file.platformPath; $screenshot)
LOG EVENT(Into system standard outputs; "fmpo capture_edit shot saved")
