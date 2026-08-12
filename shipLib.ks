// A-4G thrust parameters
GLOBAL cuttoff_time_A4G IS 84.
GLOBAL m_0_A4G IS 14123.
GLOBAL m_dot_A4G IS 121.
GLOBAL dry_mass_A4G IS m_0_A4G - cuttoff_time_A4G * m_dot_A4G.

// U-2000 TT A-4Gc thrust parameters
GLOBAL cuttoff_time_U2000TTA4Gc IS 84.
GLOBAL m_0_U2000TTA4Gc IS 19093.
GLOBAL m_dot_U2000TTA4Gc IS 182.
GLOBAL dry_mass_U2000TTA4Gc IS m_0_U2000TTA4Gc - cuttoff_time_U2000TTA4Gc * m_dot_U2000TTA4Gc.

// U-2000 Veronique A-4Gc parameters
GLOBAL cuttoff_time_U2000VeroA4Gc IS 85.2.
GLOBAL m_0_U2000VeroA4Gc IS 20237.
GLOBAL m_dot_U2000VeroA4Gc IS 182.
GLOBAL dry_mass_U2000VeroA4Gc IS m_0_U2000VeroA4Gc - cuttoff_time_U2000VeroA4Gc * m_dot_U2000VeroA4Gc.

// Universal drag parameters
GLOBAL cd_sub IS 0.03.
GLOBAL cd_max_mach IS 3.
GLOBAL beta IS 21.
GLOBAL gamma IS 0.86.
GLOBAL l_loss IS 4.4.

// A-4G drag parameters
GLOBAL kappa_A4G IS 0.1565.
GLOBAL c_A4G IS cd_sub - kappa_A4G * ARCTAN(beta * -gamma) * CONSTANT:PI / 180.
GLOBAL cd_max_A4G IS 0.57.
GLOBAL d_A4G IS (c_A4G + kappa_A4G * ARCTAN(beta * (1.05 - gamma)) * CONSTANT:PI / 180 - 0.57) / (1.05-3)^2.
GLOBAL w_A4G IS 0.1.

// U-2000 TT A-4Gc drag parameters
GLOBAL kappa_U2000TTA4Gc IS 0.066.
GLOBAL c_U2000TTA4Gc IS cd_sub - kappa_U2000TTA4Gc * ARCTAN(beta * -gamma) * CONSTANT:PI / 180.
GLOBAL cd_max_U2000TTA4Gc IS 0.3.
GLOBAL d_U2000TTA4Gc IS (c_U2000TTA4Gc + kappa_U2000TTA4Gc * ARCTAN(beta * (1.05 - gamma)) * CONSTANT:PI / 180 - 0.57) / (1.05-3)^2.
GLOBAL w_U2000TTA4Gc IS 0.25.

// U-2000 Veronique A-4Gc drag parameters
GLOBAL kappa_U2000VeroA4Gc IS 0.08.
GLOBAL c_U2000VeroA4Gc IS cd_sub - kappa_U2000TTA4Gc * ARCTAN(beta * -gamma) * CONSTANT:PI / 180.
GLOBAL cd_max_U2000VeroA4Gc IS 0.37.
GLOBAL d_U2000VeroA4Gc IS (c_U2000VeroA4Gc + kappa_U2000VeroA4Gc * ARCTAN(beta * (1.05 - gamma)) * CONSTANT:PI / 180 - 0.57) / (1.05-3)^2.
GLOBAL w_U2000VeroA4Gc IS 0.23.

// Fitted thrust formulas for respective rockets
GLOBAL FUNCTION getThrust {
    PARAMETER elapsed_time.
    PARAMETER pos.
    PARAMETER ship_id.
    LOCAL h IS pos:MAG - SHIP:BODY:RADIUS.
    IF ship_id = "A4G" {
        IF elapsed_time < cuttoff_time_A4G {
            RETURN (354 + (4.97E-3 * h) - (2.02E-7 * h^2) + (3.53E-12 * h^3) - (2.23E-17 * h^4)) * 1000.
        }
    } ELSE IF ship_id = "U2000TTA4Gc" OR ship_id = "U2000VeroA4Gc" {
        IF elapsed_time < cuttoff_time_U2000TTA4Gc {
            RETURN (354 + (4.97E-3 * h) - (2.02E-7 * h^2) + (3.53E-12 * h^3) - (2.23E-17 * h^4)) * 1000.
        }
    }
    RETURN 0.
}

// Fitted coefficient of drag piecewise formulas for respective rockets
GLOBAL FUNCTION getCd {
    PARAMETER mach.
    PARAMETER pos.
    PARAMETER ship_id.
    IF pos:MAG - SHIP:BODY:RADIUS > 200000 {
        RETURN 0.
    } ELSE IF mach < 1.05 {
        IF ship_id = "A4G" {
            RETURN c_A4G + kappa_A4G * ARCTAN(beta * (mach - gamma)) * CONSTANT:PI / 180.
        } ELSE IF ship_id = "U2000TTA4Gc" {
            RETURN c_U2000TTA4Gc + kappa_U2000TTA4Gc * ARCTAN(beta * (mach - gamma)) * CONSTANT:PI / 180.
        } ELSE IF ship_id = "U2000VeroA4Gc" {
            RETURN c_U2000VeroA4Gc + kappa_U2000VeroA4Gc * ARCTAN(beta * (mach - gamma)) * CONSTANT:PI / 180.
        } ELSE {
            RETURN 0.
        }
    } ELSE IF mach < cd_max_mach {
        IF ship_id = "A4G" {
            RETURN d_A4G * (mach - cd_max_mach)^2 + cd_max_A4G.
        } ELSE IF ship_id = "U2000TTA4Gc" {
            RETURN d_U2000TTA4Gc * (mach - cd_max_mach)^2 + cd_max_U2000TTA4Gc.
        } ELSE IF ship_id = "U2000VeroA4Gc" {
            RETURN d_U2000VeroA4Gc * (mach - cd_max_mach)^2 + cd_max_U2000VeroA4Gc.
        } ELSE {
            RETURN 0.
        }
    } ELSE IF mach < l_loss {
        IF ship_id = "A4G" {
            RETURN cd_max_A4G.
        } ELSE IF ship_id = "U2000TTA4Gc" {
            RETURN cd_max_U2000TTA4Gc.
        } ELSE IF ship_id = "U2000VeroA4Gc" {
            RETURN cd_max_U2000VeroA4Gc.
        } ELSE {
            RETURN 0.
        }
    } ELSE {
        IF ship_id = "A4G" {
            RETURN MIN(cd_max_A4G * CONSTANT:e^(w_A4G * (mach - l_loss)), 2).
        } ELSE IF ship_id = "U2000TTA4Gc" {
            RETURN MIN(cd_max_U2000TTA4Gc * CONSTANT:e^(w_U2000TTA4Gc * (mach - l_loss)), 2).
        } ELSE IF ship_id = "U2000VeroA4Gc" {
            RETURN MIN(cd_max_U2000VeroA4Gc * CONSTANT:e^(w_U2000VeroA4Gc * (mach - l_loss)), 2).
        } ELSE {
            RETURN 0.
        }
    }
}

// Mass loss formulas for respective rockets
GLOBAL FUNCTION getMass {
    PARAMETER elapsed_time.
    PARAMETER ship_id.
    IF ship_id = "A4G" {
        RETURN MAX(m_0_A4G - m_dot_A4G * elapsed_time, dry_mass_A4G).
    } ELSE IF ship_id = "U2000TTA4Gc" {
        RETURN MAX(m_0_U2000TTA4Gc - m_dot_U2000TTA4Gc * elapsed_time, dry_mass_U2000TTA4Gc).
    } ELSE IF ship_id = "U2000VeroA4Gc" {
        RETURN MAX(m_0_U2000VeroA4Gc - m_dot_U2000VeroA4Gc * elapsed_time, dry_mass_U2000VeroA4Gc).
    } ELSE {
        RETURN 0.
    }
}