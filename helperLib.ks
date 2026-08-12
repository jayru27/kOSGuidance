// Methods to help calculate values for guidance systems

RUNPATH("0:/library/weatherLib.ks").
RUNPATH("0:/library/telemetryLib.ks").

// Takes an initial state and iterates through future states until a condition is met
GLOBAL FUNCTION eulerIntegrate {
    PARAMETER pos_0.
    PARAMETER velo_0.
    PARAMETER time_0.
    PARAMETER ship_id.
    PARAMETER burnout_time.
    
    LOCAL pos_last IS pos_0.
    LOCAL pos_current IS V(0,0,0).
    LOCAL velo_last IS velo_0.
    LOCAL velo_current IS V(0,0,0).
    LOCAL elapsed_time IS time_0.
    LOCAL dt IS 3.

    LOCAL burnout IS FALSE.
    LOCAL pitch_burnout IS 0.

    // Euler's method
    UNTIL VDOT(velo_last, pos_last) < 0 {
        LOCAL accel IS getAccel(getWeather(pos_last), elapsed_time, pos_last, velo_last, ship_id).
        SET velo_current TO velo_last + accel * dt.
        SET pos_current TO pos_last + ((velo_current + velo_last) / 2) * dt.
        SET velo_last TO velo_current.
        SET pos_last TO pos_current.
        SET elapsed_time TO elapsed_time + dt.

        IF elapsed_time > burnout_time AND burnout = FALSE {
            SET pitch_burnout TO 90 - VANG(pos_last, velo_last).
            SET burnout TO TRUE.
        }
    }

    RETURN LEXICON("pos_last", pos_last, "pitch_burnout", pitch_burnout).
}

// Constructs a coordinate system at the launch site of the ship
GLOBAL FUNCTION localCoordinateSystem {
    LOCAL r_hat IS -SHIP:BODY:POSITION:NORMALIZED.
    LOCAL e_hat IS VCRS(SHIP:BODY:UP:VECTOR, r_hat):NORMALIZED.
    LOCAL n_hat IS VCRS(r_hat, e_hat).
    RETURN LEXICON("radial", r_hat, "east", e_hat, "north", n_hat).
}

// Returns inherent tangential velocity of objects attached to Earth at a given radius
GLOBAL FUNCTION tangentialVelocity {
    PARAMETER pos.
    RETURN VCRS(7.292E-5 * SHIP:BODY:UP:VECTOR:NORMALIZED, pos).
}