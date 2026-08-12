// Methods for basic rocket actions regarding launch safety

// Launch Sounds
GLOBAL voice IS getVoice(0).
GLOBAL voiceTickNote IS NOTE(480, 0.1).
GLOBAL voiceTakeoffNote IS NOTE(720, 0.5).

// Counts down from 3 with "ding" sounds
GLOBAL FUNCTION launchCountdown {
    CLEARSCREEN.
    LOCK STEERING TO UP. // Safe clearance of launch site
    PRINT "Launch sequence initiated...".
    PRINT "".
    WAIT 1.
    PRINT "3".
    voice:PLAY(voiceTickNote).
    WAIT 1.
    lock throttle to 1. // Full throttle
    PRINT "2".
    voice:PLAY(voiceTickNote).
    WAIT 1.
    PRINT "1".
    voice:PLAY(voiceTickNote).
    WAIT 1.
    voice:PLAY(voiceTakeoffNote).
    STAGE.
    CLEARSCREEN.
    WAIT 2. // Wait until ship is clear of launch site
}

// Waits until ship reaches an apogee
GLOBAL FUNCTION waitToApo {
    WAIT UNTIL SHIP:VERTICALSPEED < 0. // Ship is descending
    PRINT "Apogee: " + SHIP:ALTITUDE + " m".
}

// Destroys ship ("ABORT" range safety action group must be initialized first)
GLOBAL FUNCTION rangeAbort {
    WAIT UNTIL SHIP:ALTITUDE < 25000. // Ship will not blow up above 25km
    PRINT " ".
    PRINT "Abort sequence initiated . . .".
    PRINT "3".
    PRINT "2".
    PRINT "1".
    PRINT "ABORT".
    ABORT ON.
    CLEARSCREEN.
}