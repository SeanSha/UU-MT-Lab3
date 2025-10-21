#!/bin/sh
#SBATCH -A uppmax2025-3-5
#SBATCH -p core -n 4 # resource, 4 cpu cores
#SBATCH -M snowy # cluster name
#SBATCH -t 00:20:00 
#SBATCH -J word_nmt_test 
#SBATCH --gres=gpu:1 
#SBATCH -o logs/%x-%j.out
#SBATCH -e logs/%x-%j.err
#SBATCH --mail-type=BEGIN,END,FAIL
#SBATCH --mail-user=maoxuan.sha.0613@student.uu.se


#  # #SBATCH --qos=gpu  
## add the above line if you're running under project 2002-2-2
## for testing, you can also use "--qos=short", for maximum 15 mins


source /proj/uppmax2025-3-5/private/maoxuan/conda_envs/miniconda3/bin/activate
conda activate mt25_lab3_2


CUDA_VISIBLE_DEVICES=0 



fairseq-generate /home/maoxuan/lab3/lab3-students/word-tinypw/data-words/ --path /home/maoxuan/lab3/lab3-students/word-tinypw/checkpoints-word/checkpoint_best.pt --batch-size 128 --beam 5 --results-path /home/maoxuan/lab3/lab3-students/word-tinypw/results.txt

