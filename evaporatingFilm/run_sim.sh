#!/bin/bash

set -e

echo "=== Running Spray Simulation ==="
./Allclean

# Copy sim 1 settings (flow solving)
cp system/controlDict.sim1 system/controlDict
cp system/fvSolution.sim1 system/fvSolution
cp constant/reactingCloud1Properties.sim1 constant/reactingCloud1Properties

./Allrun-parallel
rm -r log.*

echo "=== Swapping files for Second Simulation ==="

# Copy sim 2 settings (film solving)
cp system/controlDict.sim2 system/controlDict
cp system/fvSolution.sim2 system/fvSolution
cp constant/reactingCloud1Properties.sim2 constant/reactingCloud1Properties


echo "=== Running Drying Simulation ==="
./Allrun-parallel-dry

echo "All simulations completed successfully!"
