// Ascent program for guided ascent of a sounding rocket.

RUNPATH("0:/library/aerodynamicTestLib.ks").
RUNPATH("0:/library/launchLib.ks").

// ===========================================

CLEARSCREEN.

PRINT "c_d vertical flight data collection".

launchCountdown().
//logDrag().
initialAscent().
waitToApo().