// U-1250 Sounding Rocket

IF (STATUS = "PRELAUNCH") {
    CORE:PART:GETMODULE("kOSProcessor"):DOEVENT("Open Terminal").
    SWITCH TO 0.
    PRINT "U-1250 Sounding Rocket . . . launch init".
    PRINT "".
    PRINT "".
    PRINT "LAUNCH".
    RUNPATH("0:/boot/U1250SoundingAscentBoot.ks").
}