// Gather coefficient of drag data for a vertical flight

IF (STATUS = "PRELAUNCH") {
    CORE:PART:GETMODULE("kOSProcessor"):DOEVENT("Open Terminal").
    SWITCH TO 0.
    RUNPATH("0:/boot/cdDataRecorderBoot.ks").
}