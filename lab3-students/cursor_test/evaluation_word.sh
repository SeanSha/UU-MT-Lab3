#!/bin/sh
#SBATCH -A uppmax2025-3-5
#SBATCH -p core -n 1
#SBATCH -M snowy
#SBATCH -t 00:05:00
#SBATCH -J word_bleu
#SBATCH --gres=gpu:0
#SBATCH -o logs/%x-%j.out
#SBATCH -e logs/%x-%j.err
#SBATCH --mail-type=END,FAIL
#SBATCH --mail-user=maoxuan.sha.0613@student.uu.se

mkdir -p /home/maoxuan/lab3/lab3-students/logs

source /proj/uppmax2025-3-5/private/maoxuan/conda_envs/miniconda3/bin/activate
conda activate mt25_lab3_2

GEN=/home/maoxuan/lab3/lab3-students/word-tinypw/results.txt/generate-test.txt
OUT=/home/maoxuan/lab3/lab3-students/word-tinypw/hyp.word.txt
REF=/home/maoxuan/lab3/lab3-data/word-data/test.en

awk -F'\t' '/^H-/{sid=$1; sub(/^H-/,"",sid); if(NF>=3) print sid "\t" $3}' "$GEN" \
 | sort -n -k1,1 | cut -f2- > "$OUT"

fairseq-score --sys "$OUT" --ref "$REF"