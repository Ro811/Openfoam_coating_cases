MASS_INTRODUCED=$(tac log.reactingParcelFoam | grep -m 1 "mass introduced" | awk -F'= ' '{print $2}')
PHASE_CHANGE=$(tac log.reactingParcelFoam | grep -m 1 "Mass transfer phase change" | awk '{print $NF}')

INITIAL_SOLVENT=0.6484

# 3. Perform the calculation using awk
UPDATED_SOLVENT=$(awk -v init="$INITIAL_SOLVENT" -v introduced="$MASS_INTRODUCED" -v pc="$PHASE_CHANGE" '
    BEGIN { 
        if (introduced == 0) {
            print init; 
        } else {
            printf "%.6f\n", ((init * introduced) - pc) / (introduced - pc)
        }
    }
')

# 4. Export the final value for your next case initialization
export UPDATED_SOLVENT

echo "$UPDATED_SOLVENT" > solvent_fraction.txt

sed -i "s/Y_SOLVENT_VALUE/$UPDATED_SOLVENT/" system/wallFilmRegion/setFieldsDict

# Verify the calculated result
echo "Calculated New Solvent Fraction: $UPDATED_SOLVENT"


