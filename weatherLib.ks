// Weather
GLOBAL t_0 IS 288.15.
GLOBAL L_0 IS -0.0065.
GLOBAL L_1 IS 0.001.
GLOBAL L_2 IS 0.0028.
GLOBAL L_3 IS -0.0028.
GLOBAL L_4 IS -0.002.
GLOBAL L_5 IS 0.004.
GLOBAL R_atmo IS 287.053.
LOCAL k IS 1.4.

GLOBAL FUNCTION getWeather {
    PARAMETER pos.

    LOCAL t IS 0.
    LOCAL rho IS 0.
    LOCAL h IS pos:MAG - SHIP:BODY:RADIUS.

    IF h < 0 {
        SET t TO t_0.
    } ELSE IF h < 11000 {
        SET t TO t_0 + L_0 * (h).
    } ELSE IF h < 20000 {
        SET t TO t_0 + L_0 * 11000.
    } ELSE  IF h < 32000 {
        SET t TO t_0 + L_0 * 11000 + L_1 * (h - 20000).
    } ELSE IF h < 47000 {
        SET t TO t_0 + L_0 * 11000 + L_1 * 12000 + L_2 * (h - 32000).
    } ELSE IF h < 71000 {
        SET t TO t_0 + L_0 * 11000 + L_1 * 12000 + L_2 * 39000 + L_3 * (h - 47000).
    } ELSE IF h < 86000 {
        SET t TO t_0 + L_0 * 11000 + L_1 * 12000 + L_2 * 39000 + L_3 * 39000 + L_4 * (h - 71000).
    } ELSE {
        SET t TO t_0 + L_0 * 11000 + L_1 * 12000 + L_2 * 39000 + L_3 * 39000 + L_4 * 129000 + L_5 * (h - 86000).
    }
    IF t < 0 {
        SET t TO 0.1.
    }

    IF h < 0 {
        SET rho TO 0.
    } ELSE {
        SET rho TO 1.22 * CONSTANT:e^(-1.2E-4 * h).
    }

    RETURN LEXICON("temperature", t, "density", rho).
}

GLOBAL FUNCTION getMach {
    PARAMETER pos.
    PARAMETER velo.
    LOCAL weather IS getWeather(pos).
    RETURN velo:MAG / SQRT(k * R_atmo * weather["temperature"]).
}