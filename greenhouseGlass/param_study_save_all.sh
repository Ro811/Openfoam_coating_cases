#!/bin/bash

# Define parameter arrays
velocities=(0.001 3.3)
temperatures=(288.15 303.15)
humidities=(0.3 0.9)
radiations=(0.0 1000.0)

# Create a master results directory outside the simulation loop (-p ensures that the directory is created if it doesn't exist)
mkdir -p master_results
run_count=1
for r in "${radiations[@]}"; do
    for u in "${velocities[@]}"; do
        for t in "${temperatures[@]}"; do
            for h in "${humidities[@]}"; do
                
                echo "Running Run $run_count: U=$u, T=$t, H=$h, R =$r"
                
                # 1. Export variables for OpenFOAM
                export SWEEP_UX=$u
                export SWEEP_T=$t
                export SWEEP_RH=$h
                export SWEEP_RAD=$r
                export SWEEP_UWALL=$(awk -v u="$u" 'BEGIN {printf "%.4f", 0.9 * u}')

                FRACTIONS=($(python3 mass_fracs.py))

                echo $FRACTIONS

                export SWEEP_YH2O=${FRACTIONS[0]}
                export SWEEP_YN2=${FRACTIONS[1]}
                export SWEEP_YO2=${FRACTIONS[2]}
                
                # 2. Run the solver
                ./run_sim.sh
                
                # Save all results from 3.5 s onward
                START_TIME=3.5

                DEST_DIR="master_results/run_${run_count}_U_${u}_T_${t}_H_${h}_R_${r}"
                mkdir -p "$DEST_DIR"

                TIMES=$(foamListTimes -noZero)

                SAVED_ANY=false

                for TIME in $TIMES; do
                    if awk "BEGIN {exit !($TIME >= $START_TIME)}"; then
                        echo "Saving time $TIME"
                        cp -r "$TIME" "$DEST_DIR/"
                        SAVED_ANY=true
                    fi
                done

                cp -r system constant "$DEST_DIR/" 2>/dev/null

                if [ "$SAVED_ANY" = true ]; then
                    echo "Saved results from ${START_TIME}s onward."
                else
                    echo "Warning: No output at or after ${START_TIME}s."
                fi

                ./Allclean
                
                ((run_count++))
            done
        done
    done
done

echo "Sweep complete. All final data folders are safely stored in 'master_results/'!"
