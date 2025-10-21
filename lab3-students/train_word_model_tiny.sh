#!/bin/sh
#SBATCH -A uppmax2025-3-5
#SBATCH -p core -n 4 # resource, 4 cpu cores
#SBATCH -M snowy # cluster name
#SBATCH -t 01:00:00
#SBATCH --gres=gpu:1 
#SBATCH -J word_nmt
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

WORK_DIR=word-tinypw
TRAIN_DIR=$WORK_DIR/checkpoints-word
mkdir -p $TRAIN_DIR

#TEXT=/proj/uppmax2024-2-13/assignment3-data/word-data
TEXT=/home/maoxuan/lab3/lab3-data/word-data

echo "Preparing data"
fairseq-preprocess --source-lang de --target-lang en \
    --trainpref $TEXT/train-tiny --validpref $TEXT/valid --testpref $TEXT/test \
    --destdir $WORK_DIR/data-words \
    --workers 20

echo "running training"
fairseq-train $WORK_DIR/data-words/ \
    --arch transformer_iwslt_de_en --share-decoder-input-output-embed \
    --optimizer adam --adam-betas '(0.9, 0.98)' --clip-norm 0.0 \
    --lr 5e-4 --lr-scheduler inverse_sqrt --warmup-updates 4000 \
    --dropout 0.3 --weight-decay 0.0001 \
    --criterion label_smoothed_cross_entropy --label-smoothing 0.1 \
    --max-tokens 4096 \
    --eval-bleu \
    --eval-bleu-args '{"beam": 5, "max_len_a": 1.2, "max_len_b": 10}' \
    --eval-bleu-detok moses \
    --eval-bleu-print-samples \
    --save-dir $TRAIN_DIR \
    --best-checkpoint-metric bleu --maximize-best-checkpoint-metric \
    --max-epoch 2




