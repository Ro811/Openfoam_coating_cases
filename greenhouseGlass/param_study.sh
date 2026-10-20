#!/bin/bash

# Define parameter arrays
velocities=(0.001 3.3)
temperatures=(288.15 303.15)
humidities=(0.2 0.9)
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

                FRACTIONS=($(python3 mass_fracs.py))

                echo $FRACTIONS

                export SWEEP_YH2O=${FRACTIONS[0]}
                export SWEEP_YN2=${FRACTIONS[1]}
                export SWEEP_YO2=${FRACTIONS[2]}
                
                # 2. Run the solver
                ./run_sim.sh
                
                # 3. IDENTIFY THE LAST DATA FOLDER
                # foamListTimes -latestTime returns just the name of the final folder (e.g., "100")
                LAST_TIME=$(foamListTimes -latestTime)
                
                # 4. ISOLATE AND SAVE THE LAST DATA FOLDER
                if [ -n "$LAST_TIME" ] && [ "$LAST_TIME" != "0" ]; then
                    # Create a specific results folder for this simulation
                    DEST_DIR="master_results/run_${run_count}_U_${u}_T_${t}_H_${h}_R_${r}"
                    mkdir -p "$DEST_DIR"
                    
                    # Copy the last time step folder and the constant/system rules for post-processing context
                    cp -r "$LAST_TIME" "$DEST_DIR/"
                    cp -r system constant "$DEST_DIR/" 2>/dev/null
                    
                    echo "Saved final time step ($LAST_TIME) to $DEST_DIR"
                else
                    echo "Warning: No valid solver output found for run $run_count"
                fi
                
                # 5. CLEAN UP THE CASE FOR THE NEXT ITERATION
    
                ./Allclean
                
                ((run_count++))
            done
        done
    done
done

echo "Sweep complete. All final data folders are safely stored in 'master_results/'!"
