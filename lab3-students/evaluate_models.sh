#!/bin/sh
#SBATCH -A uppmax2025-3-5
#SBATCH -p core -n 4
#SBATCH -M snowy
#SBATCH -t 00:30:00
#SBATCH -J evaluate_models
#SBATCH --gres=gpu:1
#SBATCH -o logs/%x-%j.out
#SBATCH -e logs/%x-%j.err
#SBATCH --mail-type=BEGIN,END,FAIL
#SBATCH --mail-user=maoxuan.sha.0613@student.uu.se

# 激活环境
source /proj/uppmax2025-3-5/private/maoxuan/conda_envs/miniconda3/bin/activate
conda activate mt25_lab3_2

export CUDA_VISIBLE_DEVICES=0

echo "=== 开始模型评估 ==="

# 1. 生成翻译结果（如果还没有的话）
echo "1. 生成Word模型翻译结果..."
fairseq-generate /home/maoxuan/lab3/lab3-students/word-tinypw/data-words/ \
  --path /home/maoxuan/lab3/lab3-students/word-tinypw/checkpoints-word/checkpoint_best.pt \
  --batch-size 128 --beam 5 \
  --results-path /home/maoxuan/lab3/lab3-students/word-tinypw/results.txt

echo "2. 生成BPE模型翻译结果..."
fairseq-generate /home/maoxuan/lab3/lab3-students/bpe-tiny/data-bin \
  --path /home/maoxuan/lab3/lab3-students/bpe-tiny/checkpoints-bpe/checkpoint_best.pt \
  --batch-size 128 --beam 5 --remove-bpe \
  --results-path /home/maoxuan/lab3/lab3-students/bpe-tiny/results.txt

# 2. 提取假设翻译
echo "3. 提取Word模型假设翻译..."
awk -F'\t' '/^H-/{sid=$1; sub(/^H-/,"",sid); if(NF>=3) print sid "\t" $3}' \
  /home/maoxuan/lab3/lab3-students/word-tinypw/results.txt/generate-test.txt | \
  sort -n -k1,1 | cut -f2- > /home/maoxuan/lab3/lab3-students/word-tinypw/hyp.word.txt

echo "4. 提取BPE模型假设翻译..."
awk -F'\t' '/^H-/{sid=$1; sub(/^H-/,"",sid); if(NF>=3) print sid "\t" $3}' \
  /home/maoxuan/lab3/lab3-students/bpe-tiny/results.txt/generate-test.txt | \
  sort -n -k1,1 | cut -f2- > /home/maoxuan/lab3/lab3-students/bpe-tiny/hyp.bpe.txt

# 3. 评估模型
echo "5. 评估Word模型..."
echo "=== Word模型BLEU分数 ==="
fairseq-score --sys /home/maoxuan/lab3/lab3-students/word-tinypw/hyp.word.txt \
  --ref /home/maoxuan/lab3/lab3-data/word-data/test.en

echo "6. 评估BPE模型..."
echo "=== BPE模型BLEU分数 ==="
fairseq-score --sys /home/maoxuan/lab3/lab3-students/bpe-tiny/hyp.bpe.txt \
  --ref /home/maoxuan/lab3/lab3-data/word-data/test.en

echo "=== 评估完成 ==="

# 4. 显示一些统计信息
echo "7. 统计信息..."
echo "Word模型假设翻译行数: $(wc -l < /home/maoxuan/lab3/lab3-students/word-tinypw/hyp.word.txt)"
echo "BPE模型假设翻译行数: $(wc -l < /home/maoxuan/lab3/lab3-students/bpe-tiny/hyp.bpe.txt)"
echo "参考翻译行数: $(wc -l < /home/maoxuan/lab3/lab3-data/word-data/test.en)"
