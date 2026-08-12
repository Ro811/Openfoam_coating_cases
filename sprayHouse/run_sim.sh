#!/bin/sh
cd "${0%/*}" || exit                                # Run from this directory
. ${WM_PROJECT_DIR:?}/bin/tools/RunFunctions        # Tutorial run functions

set -e

echo "=== Running Spray Simulation ==="

# Copy sim 1 settings (flow solving)
cp system/controlDict.sim1 system/controlDict
cp system/fvSolution.sim1 system/fvSolution
cp constant/reactingCloud1Properties.sim1 constant/reactingCloud1Properties

./Allrun-parallel
rm -r log.*

runParallel setFields -parallel

echo "=== Running Drying Simulation ==="
./Allrun-parallel-dry

echo "All simulations completed successfully!"
