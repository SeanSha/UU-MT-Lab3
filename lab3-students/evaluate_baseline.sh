#!/bin/sh
#SBATCH -A uppmax2025-3-5
#SBATCH -p node
#SBATCH -M snowy
#SBATCH --gres=gpu:1   
#SBATCH --time=01:00:00 
#SBATCH -J evaluate_baseline 
#SBATCH --mail-type=BEGIN,END,FAIL
#SBATCH --mail-user=maoxuan.sha.0613@student.uu.se

export CUDA_VISIBLE_DEVICES=0 

# Activate your conda environment
source /proj/uppmax2025-3-5/private/maoxuan/conda_envs/miniconda3/bin/activate
conda activate mt25_lab3_2

# Define paths
DATA_BIN="/home/maoxuan/lab3/data-bin-large"
CHECKPOINT="/home/maoxuan/lab3/bpe-large/checkpoints-bpe/checkpoint_best.pt"
WORK_DIR="/home/maoxuan/lab3/bpe-large"
REF_FILE="/home/maoxuan/lab3/lab3-data/word-data/test.en"

# Create results directory
mkdir -p $WORK_DIR/results

echo "Generating translations on test set for baseline model..."

# Generate test set translations
fairseq-generate $DATA_BIN \
  --path $CHECKPOINT \
  --gen-subset test --batch-size 128 --beam 5 --remove-bpe \
  --results-path $WORK_DIR/results/generate-test.txt

echo "Extracting hypothesis translations..."

# Extract hypothesis translations
awk -F'\t' '/^H-/{sid=$1; sub(/^H-/,"",sid); if(NF>=3) print sid "\t" $3}' \
  $WORK_DIR/results/generate-test.txt | \
  sort -n -k1,1 | cut -f2- > $WORK_DIR/hyp.baseline.txt

echo "Computing BLEU score..."

# Compute BLEU score
fairseq-score --sys $WORK_DIR/hyp.baseline.txt \
  --ref $REF_FILE

echo "Baseline model evaluation completed!"
echo "Results saved in: $WORK_DIR/results/"
echo "Hypothesis file: $WORK_DIR/hyp.baseline.txt"
