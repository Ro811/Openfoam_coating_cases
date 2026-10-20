import numpy as np
import sys 
import os


M_air_dry = 28.97  # g/mol
M_water = 18.015  # g/mol
y_N2_dry = 0.76
y_o2_dry = 0.24

# Source : https://www.omnicalculator.com/chemistry/vapour-pressure-of-water

def water_vapour_pressure(T):
    '''Returns vapor pressure of water in Pa at temperature T in Celsius.'''
    P = 10 ** (8.07131 - (1730.63 / (T + 233.426))) * 133.322 # Antoine equation
    return P


def water_mass_fraction(T, P, humidity=1.0):
    '''Returns the solid fraction of water at temperature T in Celsius and pressure P in Pa.'''
    P_vapour = water_vapour_pressure(T)
    if P < P_vapour:
        raise ValueError("Pressure is below the vapor pressure of water at this temperature.")
    x_frac = P_vapour * humidity / P
    y_frac_h2o = (x_frac * M_water) / (x_frac * M_water + (1 - x_frac) * M_air_dry)
    y_frac_dry_air = 1 - y_frac_h2o
    y_frac_N2 = y_frac_dry_air * y_N2_dry
    y_frac_O2 = y_frac_dry_air * y_o2_dry
    return y_frac_h2o, y_frac_N2, y_frac_O2


if __name__ == "__main__":
    # Read environment variables set by the Bash script
    # OpenFOAM usually operates with Temperature in Kelvin, so we convert K to C here
    T_celsius = float(os.environ.get("SWEEP_T", 298.15)) - 273.15
    P_ambient = float(os.environ.get("SWEEP_P", 101325.0))
    RH = float(os.environ.get("SWEEP_RH", 0.5)) # Relative humidity (0.0 to 1.0)
    
    try:
        yh2o, yn2, yo2 = water_mass_fraction(T_celsius, P_ambient, RH)
        # Print space-separated values for Bash to read into an array
        print(f"{yh2o:.6f} {yn2:.6f} {yo2:.6f}")
    except ValueError as e:
        print(f"ERROR: {e}", file=sys.stderr)
        sys.exit(1)


