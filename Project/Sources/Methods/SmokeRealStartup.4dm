//%attributes = {"invisible":true}
// Real-startup smoke test: run WITHOUT --skip-onstartup. On Startup
// (SeedData → Start) opens the Main window in worker 1; this endpoint hops
// into worker 1 with CALL WORKER so the window search runs in the window's
// own process (cross-process WINDOW LIST proved unreliable).
// Usage: --startup-method SmokeRealStartup --user-param "/abs/path/out.png"
// Diagnostics: <out>.log (GUI stdout is unreliable).

var $userParamValue : Text
var $unused : Real
$unused:=Get database parameter(User param value; $userParamValue)

If ($userParamValue="")
	QUIT 4D
	return
End if

CALL WORKER(1; "SmokeInWorker"; $userParamValue)

// wait for the worker to produce its artifact, then quit (the GUI process
// must not outlive the capture)
var $png; $log : 4D.File
$png:=File($userParamValue)
$log:=File($userParamValue+".log")
var $wait : Integer
For ($wait; 1; 120)
	DELAY PROCESS(Current process; 30)
	If ($png.exists() || $log.exists())
		DELAY PROCESS(Current process; 60)  // let the write settle
		QUIT 4D
		return
	End if
End for
QUIT 4D
