//%attributes = {"invisible":true}
// Runs in worker 1: find the Main window opened by Start, screenshot it
// through the form's own process, quit.

#DECLARE($path : Text)

var $i; $tries; $win : Integer
var $done : Boolean
var $title; $report : Text

$title:="オーダー管理"
$win:=0
$tries:=0
$report:=""

While (($win=0) && ($tries<60))
	DELAY PROCESS(Current process; 30)  // 0.5 s
	ARRAY LONGINT($wins; 0)
	WINDOW LIST($wins)  // this process (worker 1)
	$report:=$report+"try "+String($tries)+" windows="+String(Size of array($wins))+"\n"
	For ($i; 1; Size of array($wins))
		$report:=$report+"  "+String($wins{$i})+" ["+Get window title($wins{$i})+"]\n"
		If (Get window title($wins{$i})=$title)
			$win:=$wins{$i}
		End if
	End for
	$tries:=$tries+1
End while

var $reportFile : 4D.File
$reportFile:=File($path+".log")
$reportFile.parent.create()
$reportFile.setText($report)

If ($win=0)
	QUIT 4D
	return
End if

Form.__screenshotPath:=$path
CALL FORM($win; Formula(capture_and_accept))
