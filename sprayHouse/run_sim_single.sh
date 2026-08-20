#!/bin/bash

set -e

echo "=== Running Spray Simulation ==="

# Copy sim 1 settings (flow solving)
cp system/controlDict.sim1 system/controlDict
cp system/fvSolution.sim1 system/fvSolution
cp constant/reactingCloud1Properties.sim1 constant/reactingCloud1Properties

./Allrun
rm -r log.*

# echo "=== Running Drying Simulation ==="
# # Copy sim 2 settings (film solving)
# cp system/controlDict.sim2 system/controlDict
# cp system/fvSolution.sim2 system/fvSolution
# cp constant/reactingCloud1Properties.sim2 constant/reactingCloud1Properties
# ./Allrun

# echo "All simulations completed successfully!"
