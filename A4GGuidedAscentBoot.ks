// Ascent program for guided ascent of A-4G sounding rocket.

RUNPATH("0:/library/launchLib.ks").
RUNPATH("0:/library/guidanceLib.ks").

// ===========================================

LOCAL time_0_A4G IS 12.14.
LOCAL alt_0_A4G IS 628.
LOCAL time_0_U2000TTA4Gc IS 10.44.
LOCAL alt_0_U2000TTA4Gc IS 567.
LOCAL time_0_U2000VeroA4Gc IS 11.80.
LOCAL alt_0_U2000VeroA4Gc IS 626.

LOCAL target_parameter IS 50.
LOCAL calculation_mode IS "Downrange".
LOCAL ship_name IS "U2000VeroA4Gc".
LOCAL K_m IS 1.35.

CLEARSCREEN.
PRINT "Sounding Rocket Guided Ascent Profile".
PRINT " ".
PRINT "------------------------------------------".
PRINT " ".
IF calculation_mode = "Apogee" {
    PRINT "Computing optimal pitch for " + target_parameter + " m apogee".
} ELSE IF calculation_mode = "Downrange" {
    PRINT "Computing optimal pitch for " + target_parameter + " degrees".
}

LOCAL pitch_0 IS 0.
IF ship_name = "A4G" {
    SET pitch_0 TO pitchApogee(time_0_A4G, alt_0_A4G, target_parameter, 100, ship_name, calculation_mode).
} ELSE IF ship_name = "U2000TTA4Gc" {
    SET pitch_0 TO pitchApogee(time_0_U2000TTA4Gc, alt_0_U2000TTA4Gc, target_parameter, 100, ship_name, calculation_mode).
} ELSE IF ship_name = "U2000VeroA4Gc" {
    SET pitch_0 TO pitchApogee(time_0_U2000VeroA4Gc, alt_0_U2000VeroA4Gc, target_parameter, 100, ship_name, calculation_mode).
}

LOCAL target_pitch IS K_m * pitch_0.

launchCountdown().

WAIT UNTIL SHIP:VELOCITY:SURFACE:MAG > 10.

UNTIL SHIP:VELOCITY:SURFACE:MAG > 100 {
    LOCAL u IS (SHIP:VELOCITY:SURFACE:MAG - 10) / 90.
    LOCAL theta IS 90 - u * target_pitch.
    LOCK STEERING TO HEADING(90, theta).
}
WAIT 3.

LOCK STEERING TO SRFPROGRADE.

waitToApo().