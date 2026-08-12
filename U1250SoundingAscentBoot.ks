// Ascent program for unguided ascent of a sounding rocket.

RUNPATH("0:/library/launchLib.ks").
RUNPATH("0:/library/aerodynamicTestLib.ks").

// ===========================================

CLEARSCREEN.

PRINT "Press any key to initiate launch sequence...".
UNTIL NOT TERMINAL:INPUT:HASCHAR {
    TERMINAL:INPUT:GETCHAR().
}
TERMINAL:INPUT:GETCHAR().

launchCountdown().
initialAscent().
waitToApo().
rangeAbort().