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

// --startup-method runs in process 1 (measured 21.2 LTS), and the Start
// task that On Startup queued via CALL WORKER(1; ...) is starved behind us:
// our wait loop never lets process 1 go idle. So open the Main window here,
// in this very process — which is also the window's own process, exactly
// what the SmokeInWorker window search needs.
Start(New object())
SmokeInWorker($userParamValue)

// return so process 1 goes idle: only then is the CALL FORM
// (capture_and_accept) task delivered — it writes the PNG and quits the
// application. Waiting here (DELAY PROCESS / QUIT 4D) would starve it.
