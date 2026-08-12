// A-4G Sounding Rocket

IF (STATUS = "PRELAUNCH") {
    CORE:PART:GETMODULE("kOSProcessor"):DOEVENT("Open Terminal").
    SWITCH TO 0.
    RUNPATH("0:/boot/A4GGuidedAscentBoot.ks").
}