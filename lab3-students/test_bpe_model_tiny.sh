#!/bin/sh
#SBATCH -A uppmax2025-3-5
#SBATCH -p core -n 4
#SBATCH -M snowy
#SBATCH -t 00:20:00
#SBATCH -J bpe_nmt_test
#SBATCH --gres=gpu:1
#SBATCH -o logs/%x-%j.out
#SBATCH -e logs/%x-%j.err
#SBATCH --mail-type=BEGIN,END,FAIL
#SBATCH --mail-user=maoxuan.sha.0613@student.uu.se

source /proj/uppmax2025-3-5/private/maoxuan/conda_envs/miniconda3/bin/activate
conda activate mt25_lab3_2

export CUDA_VISIBLE_DEVICES=0

mkdir -p /home/maoxuan/lab3/lab3-students/logs
mkdir -p /home/maoxuan/lab3/lab3-students/bpe-tiny/results.txt

fairseq-generate /home/maoxuan/lab3/lab3-students/bpe-tiny/data-bin \
  --path /home/maoxuan/lab3/lab3-students/bpe-tiny/checkpoints-bpe/checkpoint_best.pt \
  --gen-subset test --batch-size 128 --beam 5 --remove-bpe \
  --results-path /home/maoxuan/lab3/lab3-students/bpe-tiny/results.txt