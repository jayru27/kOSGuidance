// Assorted guidance methods for advanced targeting parameters

RUNPATH("0:/library/weatherLib.ks").
RUNPATH("0:/library/telemetryLib.ks").
RUNPATH("0:/library/helperLib.ks").

// Hardcoded constants -> may be fine-tuned
GLOBAL max_pitch IS 30.
GLOBAL step_apo IS .5.
GLOBAL lim IS max_pitch / step_apo. // Limit to iterations -> prevents divergence

GLOBAL burnout_t0 IS 85.2.

// Allowed error (iterator is not continuous)
GLOBAL epsilon_apo IS 3000.
GLOBAL epsilon_downrange IS 2.

// Iterates through pitch angles for a set speed to hit an apogee
GLOBAL FUNCTION pitchApogee {
    PARAMETER time_0.
    PARAMETER h_0.
    PARAMETER target_parameter.
    PARAMETER init_speed.
    PARAMETER ship_id.
    PARAMETER calculation_mode.

    LOCAL iterations IS 0. // Iteration # counter
    LOCAL coords IS localCoordinateSystem(). // Initial coordinate system
    LOCAL pos_0 IS (SHIP:BODY:RADIUS + h_0) * coords["radial"]. // Position at which desired pitch should be reached
    LOCAL velo_0 IS init_speed * coords["radial"]. // Velocity at 100m/s speed with tangential adjustment
    LOCAL converged IS FALSE.
    LOCAL pitch IS 0.

    // Iterate until desired apogee is hit
    UNTIL converged {
        LOCAL final_state IS eulerIntegrate(pos_0, velo_0, time_0, ship_id, burnout_t0).
        IF (ABS(final_state["pos_last"]:MAG - target_parameter -SHIP:BODY:RADIUS) < epsilon_apo AND calculation_mode = "Apogee") OR 
        (ABS(final_state["pitch_burnout"] - target_parameter) < epsilon_downrange AND calculation_mode = "Downrange") { // If calculated pitch results in a close apogee
            SET converged TO TRUE.
            RETURN pitch.
        } ELSE IF iterations >= lim { // Avoids divergence
            PRINT "NO CONVERGENCE".
            RETURN 0.
        } ELSE {
            SET pitch TO pitch + step_apo.
            SET velo_0 TO init_speed * (COS(pitch) * coords["radial"] + SIN(pitch) * coords["east"]).
            SET iterations TO iterations + 1.
            CLEARSCREEN.
            PRINT "Iterations: " + iterations.
            PRINT "Calculated Apogee: " + (final_state["pos_last"]:MAG - SHIP:BODY:RADIUS) + " m".
            PRINT "Calculated Burnout Pitch: " + final_state["pitch_burnout"].
        }
    }
}