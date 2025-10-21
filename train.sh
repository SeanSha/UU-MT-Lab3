#!/bin/sh
#SBATCH -A uppmax2025-3-5
#SBATCH -p node
#SBATCH -M snowy
#SBATCH --gres=gpu:1   
#SBATCH --time=03:0:00 
#SBATCH -J lab2_seq2seq 
#SBATCH --mail-type=BEGIN,END,FAIL
#SBATCH --mail-user=maoxuan.sha.0613@student.uu.se

export CUDA_VISIBLE_DEVICES=0 


# Activate your conda environment
source /proj/uppmax2025-3-5/private/maoxuan/conda_envs/miniconda3/bin/activate   # adjust if conda is installed elsewhere, use find ~/ -name "conda.sh"  
conda activate mt25                        # replace with your env name

# Path to your Python file
PYTHON_SCRIPT="seq2seq.py"

# Run your Python script with arguments if needed
WORKDIR=/home/maoxuan/lab2      # 工作目录（代码与数据所在位置）
cd "$WORKDIR"
python $PYTHON_SCRIPT 



