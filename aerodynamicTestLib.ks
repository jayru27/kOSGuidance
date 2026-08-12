GLOBAL last_t IS 0.
GLOBAL current_t IS 0.

GLOBAL last_v IS V(0,0,0).
GLOBAL current_v IS V(0,0,0).

LOCAL FUNCTION getThrustVector {
    LOCAL totalThrustVector IS V(0, 0, 0).
    LOCAL my_engines IS LIST().
    LIST ENGINES IN my_engines.
    
    FOR eng IN my_engines {
        IF eng:IGNITION {
            SET totalThrustVector TO totalThrustVector + eng:FACING:FOREVECTOR * eng:THRUST.
        }
    }

    RETURN totalThrustVector.
}

LOCAL FUNCTION velocityVectorInfo {
    LOCAL velocityVector IS SHIP:VELOCITY:SURFACE.
    LOCAL velocityMag IS velocityVector:MAG.

    LOCAL alpha IS VANG(SHIP:FACING:FOREVECTOR, velocityVector).
    LOCAL gamma IS VANG(UP:FOREVECTOR, velocityVector).

    LOCAL vtheta_x IS ARCTAN2(velocityVector:Y, velocityVector:X).
    LOCAL vtheta_y IS ARCTAN2(velocityVector:X, velocityVector:Y).
    LOCAL vtheta_z IS 90 - VANG(UP:FOREVECTOR, SHIP:VELOCITY:SURFACE).

    RETURN LEXICON("vector", velocityVector, "magnitude", velocityMag, "vtheta_x", vtheta_x, "vtheta_y", vtheta_y, "vtheta_z", vtheta_z, "alpha", alpha, "gamma", gamma).
}

GLOBAL FUNCTION logDrag {
    LOCK STEERING TO UP.
    WAIT 4.
    
    LOG "Time,Altitude,Speed,AccelMag,Thrust,AoA,Q,Mass" TO "0:/flightData/aerodynamicFlightData.csv".

    LOCAL thrustVector IS V(0,0,0).
    LOCAL veloInfo IS velocityVectorInfo().

    LOCAL dt IS 0.

    LOCAL accelerationVector IS V(0,0,0).

    SET last_v TO veloInfo["vector"].
    SET last_t TO TIME:SECONDS.

    WAIT UNTIL SHIP:VERTICALSPEED > 0.
    UNTIL SHIP:THRUST < 1 {
        WAIT 0.02.

        SET veloInfo TO velocityVectorInfo(). 
        SET current_v TO veloInfo["vector"].
        SET current_t TO TIME:SECONDS.
        SET thrustVector TO getThrustVector().
        
        SET dt TO current_t - last_t.
        
        IF dt > 0 AND (current_v - last_v):MAG > 0.001 {
            SET accelerationVector TO (current_v - last_v) / dt.
        }

        LOG MISSIONTIME + "," 
        + SHIP:ALTITUDE + "," 
        + current_v:MAG + "," 
        + accelerationVector:MAG + "," 
        + thrustVector:MAG + "," 
        + VANG(SHIP:FACING:FOREVECTOR, current_v) + "," 
        + (SHIP:Q * 101325) + "," 
        + (SHIP:MASS * 1000) 
        TO "0:/flightData/aerodynamicFlightData.csv".
            
        SET last_v TO current_v.
        SET last_t TO current_t.
    }
}

GLOBAL FUNCTION initialAscent {
    WAIT UNTIL SHIP:VELOCITY:SURFACE:MAG > 100.
    PRINT "Time at speed = 100 m/s: " + MISSIONTIME + " s".
    PRINT "Altitude at speed = 100 m/s: " + SHIP:ALTITUDE.
}