#!/bin/bash
#SBATCH --account=e32998                  # Use your Quest project account (check with 'groups')
#SBATCH --partition=long                  # 'short', 'normal', or 'long' partition
#SBATCH --time=18:00:00                    # max run time
#SBATCH --nodes=1                         # 1 node
#SBATCH --ntasks=16                        # n cores
#SBATCH --mem=128G                          # n GB RAM
#SBATCH --job-name=MIL_seed_study         # Job name (no spaces)
#SBATCH --output=/projects/e32998/STAT390_Winter2026/Presentation4/STAT390_Team1/Code9_no_leakage/logs/seed_study_%A_%a.log
#SBATCH --error=/projects/e32998/STAT390_Winter2026/Presentation4/STAT390_Team1/Code9_no_leakage/logs/seed_study_%A_%a.log
#SBATCH --array=0-49%10
#SBATCH --mail-type=ALL                   # Send email on begin, end, and fail
#SBATCH --mail-user=esz6865@u.northwestern.edu  # Your NU email

module purge
module load git  
module load python-anaconda3/2019.10
eval "$(conda shell.bash hook)"
conda activate /projects/e32998/env   # you might want to copy the env and put it in your new project directory, if different from e32998

# Print system info
echo "Job ID: $SLURM_JOB_ID"
echo "Start time: $(date)"

# Run training
python3 -m pip install -r /projects/e32998/STAT390_Winter2026/Presentation4/STAT390_Team1/Code9_no_leakage/requirements.txt
python3 -m pip install --upgrade certifi
export SSL_CERT_FILE="$(python -m certifi)"


cd /projects/e32998/STAT390_Winter2026/Presentation4/STAT390_Team1/Code9_no_leakage/

# Map array task ID (0-49) to split (1-5) and seed (0-9)
SPLIT_INDEX=$(( SLURM_ARRAY_TASK_ID / 10 + 1 ))
SEED_INDEX=$(( SLURM_ARRAY_TASK_ID % 10 ))

SEEDS=(42 123 256 512 1024 2048 4096 8192 16384 32768)
SEED=${SEEDS[$SEED_INDEX]}

SPLIT_FILE="/projects/e32998/STAT390_Winter2026/Presentation4/STAT390_Team1/Code9_no_leakage/no_train_val_leakage_splits/data_splits_new_0${SPLIT_INDEX}.npz"

echo "Running split ${SPLIT_INDEX} with seed ${SEED}"
echo "Split file: ${SPLIT_FILE}"

python3 main.py \
    --seed $SEED \
    --per_slice_cap 500 \
    --max_slices_per_stain 5 \
    --load_splits $SPLIT_FILE \
    --analyze_attention \
    --attention_top_n 8



