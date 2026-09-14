#!/bin/sh
cd "${0%/*}" || exit                                # Run from this directory
. ${WM_PROJECT_DIR:?}/bin/tools/RunFunctions        # Tutorial run functions

set -e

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
# # rm log.setFields
# # runParallel setFields -parallel -region wallFilmRegion

echo "=== Running Drying Simulation ==="
./Allrun-parallel-dry

echo "All simulations completed successfully!"
