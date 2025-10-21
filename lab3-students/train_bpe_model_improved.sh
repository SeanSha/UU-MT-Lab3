#!/bin/sh
#SBATCH -A uppmax2025-3-5
#SBATCH -p node
#SBATCH -M snowy
#SBATCH --gres=gpu:1   
#SBATCH --time=20:00:00 
#SBATCH -J bpe_nmt_improved 
#SBATCH --mail-type=BEGIN,END,FAIL
#SBATCH --mail-user=maoxuan.sha.0613@student.uu.se

export CUDA_VISIBLE_DEVICES=0 

# Activate your conda environment
source /proj/uppmax2025-3-5/private/maoxuan/conda_envs/miniconda3/bin/activate
conda activate mt25_lab3_2

### change the name of your working directory for your own run, so that you don't overwrite the output directory of your other model!
DATA_DIR=data-bin-improved-v6
WORK_DIR=bpe-improved-v6  
TRAIN_DIR=$WORK_DIR/checkpoints-bpe
mkdir -p $TRAIN_DIR
mkdir -p $DATA_DIR

TEXT=/home/maoxuan/lab3/lab3-data/bpe-data

echo "preparing data"
fairseq-preprocess --source-lang de --target-lang en \
    --trainpref $TEXT/train --validpref $TEXT/valid --testpref $TEXT/test \
    --destdir $DATA_DIR \
    --workers 20

echo "Running training"
fairseq-train $DATA_DIR/ \
   --arch transformer_iwslt_de_en --share-decoder-input-output-embed \
   --optimizer adam --adam-betas '(0.9, 0.98)' --clip-norm 0.0 \
   --lr 3e-4 --lr-scheduler inverse_sqrt --warmup-updates 4000 \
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
   --max-epoch 5

echo "Training completed. Starting test set evaluation..."

# 创建结果目录
mkdir -p $WORK_DIR/results

# 生成测试集翻译
echo "Generating translations on test set..."
fairseq-generate $DATA_DIR/ \
  --path $TRAIN_DIR/checkpoint_best.pt \
  --gen-subset test --batch-size 128 --beam 8 --lenpen 1.0 --remove-bpe \
  --results-path $WORK_DIR/results/generate-test.txt

# 提取假设翻译
echo "Extracting hypothesis translations..."
awk -F'\t' '/^H-/{sid=$1; sub(/^H-/,"",sid); if(NF>=3) print sid "\t" $3}' \
  $WORK_DIR/results/generate-test.txt | \
  sort -n -k1,1 | cut -f2- > $WORK_DIR/hyp.bpe.txt

# 计算BLEU分数
echo "Computing BLEU score..."
fairseq-score --sys $WORK_DIR/hyp.bpe.txt \
  --ref $TEXT/test.en

echo "Evaluation completed!"
