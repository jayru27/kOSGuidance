// Access methods for reporting the state of the ship at time:elapsed_time

RUNPATH("0:/library/shipLib.ks").

// Area parameters
GLOBAL A_A4G IS 2.46865.
GLOBAL A_U2000TTA4Gc IS 2.46865.
GLOBAL A_U2000VeroA4Gc IS 2.46865.

// Returns gravitational acceleration due to the body's SOI in which the ship is located
GLOBAL FUNCTION getGravity {
    PARAMETER pos.
    RETURN SHIP:BODY:MU / pos:MAG^2.
}

// Calculate the acceleration of the ship at a given altitude
GLOBAL FUNCTION getAccel {
    PARAMETER weather.
    PARAMETER elapsed_time.
    PARAMETER pos.
    PARAMETER velo.
    PARAMETER ship_id.

    LOCAL area IS 0.
    IF ship_id = "A4G" {
        SET area TO A_A4G.
    } ELSE IF ship_id = "U2000TTA4Gc" {
        SET area TO A_U2000TTA4Gc.
    } ELSE IF ship_id = "U2000VeroA4Gc" {
        SET area TO A_U2000VeroA4Gc.
    } ELSE {
        SET area TO 0.
    }

    LOCAL thrust IS getThrust(elapsed_time, pos, ship_id).
    LOCAL drag IS 0.5 * weather["density"] * area * getCd(getMach(pos, velo), pos, ship_id) * velo:MAG^2.
    LOCAL gravity IS getGravity(pos) * -pos:NORMALIZED.
    LOCAL m IS getMass(elapsed_time, ship_id).

    RETURN ((thrust - drag)  * velo:NORMALIZED) / m + gravity.
}