#!/bin/sh
#SBATCH -A uppmax2025-3-5
#SBATCH -p core -n 4 
#SBATCH -M snowy
#SBATCH -t 01:00:00  
#SBATCH -J bpe_nmt 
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

WORK_DIR=bpe-tiny
TRAIN_DIR=$WORK_DIR/checkpoints-bpe
mkdir -p $TRAIN_DIR


TEXT=/home/maoxuan/lab3/lab3-data/bpe-data

echo "preparing data"
fairseq-preprocess --source-lang de --target-lang en \
    --trainpref $TEXT/train-tiny --validpref $TEXT/valid --testpref $TEXT/test \
    --destdir $WORK_DIR/data-bin \
    --workers 20

echo "Running training"
fairseq-train $WORK_DIR/data-bin/ \
   --arch transformer_iwslt_de_en --share-decoder-input-output-embed \
   --optimizer adam --adam-betas '(0.9, 0.98)' --clip-norm 0.0 \
   --lr 5e-4 --lr-scheduler inverse_sqrt --warmup-updates 4000 \
    --dropout 0.3 --weight-decay 0.0001 \
   --criterion label_smoothed_cross_entropy --label-smoothing 0.1 \
   --max-tokens 4096 \
   --eval-bleu \
   --eval-bleu-args '{"beam": 5, "max_len_a": 1.2, "max_len_b": 10}' \
   --eval-bleu-detok moses \
   --eval-bleu-remove-bpe \
   --eval-bleu-print-samples \
   --save-dir $TRAIN_DIR \
   --best-checkpoint-metric bleu --maximize-best-checkpoint-metric \
   --max-epoch 2




