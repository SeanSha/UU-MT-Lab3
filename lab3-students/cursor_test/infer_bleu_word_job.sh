#!/bin/sh
#SBATCH -A uppmax2025-3-5
#SBATCH -p core -n 1
#SBATCH -M snowy
#SBATCH -t 00:15:00
#SBATCH -J word_infer_bleu
#SBATCH --gres=gpu:1
#SBATCH -o logs/%x-%j.out
#SBATCH -e logs/%x-%j.err
#SBATCH --mail-type=END,FAIL
#SBATCH --mail-user=maoxuan.sha.0613@student.uu.se

mkdir -p /home/maoxuan/lab3/lab3-students/logs
mkdir -p /home/maoxuan/lab3/lab3-students/word-tinypw/results.limited

source /proj/uppmax2025-3-5/private/maoxuan/conda_envs/miniconda3/bin/activate
conda activate mt25_lab3_2

fairseq-generate /home/maoxuan/lab3/lab3-students/word-tinypw/data-words \
  --path /home/maoxuan/lab3/lab3-students/word-tinypw/checkpoints-word/checkpoint_best.pt \
  --gen-subset test --batch-size 128 --beam 5 \
  --max-len-a 1.2 --max-len-b 10 --no-repeat-ngram-size 3 --lenpen 1.0 \
  --results-path /home/maoxuan/lab3/lab3-students/word-tinypw/results.limited

GEN=/home/maoxuan/lab3/lab3-students/word-tinypw/results.limited/generate-test.txt
OUT=/home/maoxuan/lab3/lab3-students/word-tinypw/hyp.word.limited.txt
REF=/home/maoxuan/lab3/lab3-data/word-data/test.en

awk -F'\t' '/^H-/{sid=$1; sub(/^H-/,"",sid); if(NF>=3) print sid "\t" $3}' "$GEN" \
 | sort -n -k1,1 | cut -f2- > "$OUT"

fairseq-score --sys "$OUT" --ref "$REF"


