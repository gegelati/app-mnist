#!/bin/bash

# Submit to SLURM one job per seed (from 0 to NbSeed included) of one configuration.
# To launch many configurations at once, see launchExperiments.py.

# Check the number of arguments
if [ "$#" -lt 3 ]; then
    echo "Usage: $0 <NbSeed> <mode> <nbRegs>"
    exit 1
fi

NB_SEED=$1
MODE=$2
NB_REGS=$3


MEMORY="10G"
NTASKS=1
CPUS_PER_TASK=4
TIME="10080"
OUTPUT_DIR_BASE="/data/lab_ietr/qvacher/GECCO2027-linearized_evolution/gegelati-apps/mnist/logs/"
OUTPUT_DIR="$OUTPUT_DIR_BASE/MODE_${MODE}_REGS${NB_REGS}"
JOB_NAME_BASE="mnist"


# Create the folders if needed
mkdir -p "$OUTPUT_DIR_BASE/out"
mkdir -p "$OUTPUT_DIR_BASE/err"


seeds=$(seq 0 $NB_SEED)


for i in ${seeds[*]}; do
    echo "Seed used $i"

    # Temporary file for the SLURM submission
    job_file=$(mktemp /tmp/job_XXXX.sh)

    # Write the SLURM job in the temporary file
    cat <<EOF > $job_file
#!/bin/bash
#SBATCH --mem=${MEMORY}
#SBATCH --ntasks=${NTASKS}
#SBATCH --job-name=${JOB_NAME_BASE}_${MODE}_${NB_REGS}_${i}
#SBATCH --cpus-per-task=${CPUS_PER_TASK}
#SBATCH --time=${TIME}
#SBATCH --exclude=crn13
#SBATCH --output=${OUTPUT_DIR_BASE}/out/cout_%j.txt
#SBATCH --error=${OUTPUT_DIR_BASE}/err/cerr_%j.txt

# Run the program with the parameters
./bin/Release/mnist ${OUTPUT_DIR}_S${i} ${MODE} ${NB_REGS} ${CPUS_PER_TASK} ${i}

EOF

    # Submit the SLURM job
    sbatch $job_file

    # Clean the temporary file after the submission
    rm -f $job_file

done

echo "All jobs submitted."
