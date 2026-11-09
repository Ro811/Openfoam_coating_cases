#!/bin/bash
cd "${0%/*}" || exit                                # Run from this directory
. ${WM_PROJECT_DIR:?}/bin/tools/RunFunctions        # Tutorial run functions

set -e

export SWEEP_T=298.15
export SWEEP_RH=0.10

FRACTIONS=($(python3 mass_fracs.py))

echo $FRACTIONS

export SWEEP_YH2O=${FRACTIONS[0]}
export SWEEP_YN2=${FRACTIONS[1]}
export SWEEP_YO2=${FRACTIONS[2]}

echo "Calculated Mass Fractions -> H2O: $SWEEP_YH2O, N2: $SWEEP_YN2, O2: $SWEEP_YO2"

echo "=== Running Spray Simulation ==="

# Copy sim 1 settings (flow solving)
cp system/controlDict.sim1 system/controlDict
cp system/fvSolution.sim1 system/fvSolution
cp constant/reactingCloud1Properties.sim1 constant/reactingCloud1Properties
cp constant/surfaceFilmProperties.sim1 constant/surfaceFilmProperties

./Allrun-parallel
# ./calc_sol.sh
rm -r log.*

runParallel setFields -parallel
rm log.setFields
runParallel setFields -parallel -region wallFilmRegion

echo "=== Running Drying Simulation ==="
./Allrun-parallel-dry

echo "All simulations completed successfully!"
