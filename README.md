# UU-MT-Lab3: Neural Machine Translation with BPE

这是乌普萨拉大学机器翻译课程 Lab 3 的项目，专注于使用 BPE (Byte Pair Encoding) 进行神经机器翻译。

## 项目概述

本项目实现了基于 Transformer 架构的德语到英语神经机器翻译系统，使用 Fairseq 框架和 BPE 子词分割技术。

## 项目结构

```
lab3/
├── lab3-students/           # 主要代码和脚本
│   ├── train_bpe_model_*.sh # BPE 模型训练脚本
│   ├── train_word_model_*.sh # 词级模型训练脚本
│   ├── evaluate_*.sh        # 评估脚本
│   └── prepare-bpe-iwslt14.sh # 数据预处理脚本
├── lab3-data/              # 数据集（已排除在 Git 中）
│   ├── bpe-data/           # BPE 处理后的数据
│   └── word-data/          # 词级数据
├── logs/                   # 训练日志
└── Lab3.pdf               # 实验报告
```

## 环境设置

### Conda 环境
项目使用 `mt25_lab3_2` conda 环境：

```bash
# 激活环境
source /proj/uppmax2025-3-5/private/maoxuan/conda_envs/miniconda3/bin/activate
conda activate mt25_lab3_2
```

### 依赖包
- Fairseq
- PyTorch
- CUDA (用于 GPU 训练)

## 模型架构

### Transformer 配置
- **架构**: `transformer_iwslt_de_en`
- **编码器层数**: 6
- **解码器层数**: 6
- **注意力头数**: 4
- **嵌入维度**: 512
- **前馈网络维度**: 1024

### 训练参数
- **优化器**: Adam (β1=0.9, β2=0.98)
- **学习率**: 3e-4 (BPE) / 5e-4 (Large)
- **学习率调度**: inverse_sqrt
- **预热步数**: 4000
- **dropout**: 0.3
- **权重衰减**: 0.0001
- **标签平滑**: 0.1
- **最大 tokens**: 4096

## 使用方法

### 1. 数据预处理

```bash
# 准备 BPE 数据
cd lab3-students
bash prepare-bpe-iwslt14.sh
```

### 2. 模型训练

#### BPE 模型训练
```bash
# 改进版 BPE 模型
sbatch train_bpe_model_improved.sh

# 大型 BPE 模型
sbatch train_bpe_model_large.sh

# 小型测试模型
sbatch train_bpe_model_tiny.sh
```

#### 词级模型训练
```bash
# 小型词级模型
sbatch train_word_model_tiny.sh
```

### 3. 模型评估

```bash
# 评估所有模型
sbatch evaluate_models.sh

# 评估基线模型
sbatch evaluate_baseline.sh
```

### 4. 测试模型

```bash
# 测试 BPE 模型
bash test_bpe_model_tiny.sh

# 测试词级模型
bash test_word_model_tiny.sh
```

## SLURM 作业配置

所有训练脚本都配置了 SLURM 作业参数：

```bash
#SBATCH -A uppmax2025-3-5
#SBATCH -p node
#SBATCH -M snowy
#SBATCH --gres=gpu:1
#SBATCH --time=20:00:00
#SBATCH -J bpe_nmt_improved
```

## 实验结果

### BPE 模型性能
- **改进版 BPE**: 在验证集上达到 21.43 BLEU
- **大型 BPE**: 在验证集上达到 17.11 BLEU

### 训练时间
- **改进版 BPE**: 约 5 小时 (5 epochs)
- **大型 BPE**: 约 5 小时 (5 epochs)

## 文件说明

### 训练脚本
- `train_bpe_model_improved.sh`: 改进版 BPE 模型训练
- `train_bpe_model_large.sh`: 大型 BPE 模型训练
- `train_bpe_model_tiny.sh`: 小型 BPE 模型测试
- `train_word_model_tiny.sh`: 小型词级模型测试

### 评估脚本
- `evaluate_models.sh`: 评估所有训练好的模型
- `evaluate_baseline.sh`: 评估基线模型
- `test_*_model_tiny.sh`: 测试小型模型

## 注意事项

1. **GPU 使用**: 所有训练脚本都配置为使用单 GPU
2. **内存管理**: 使用 `--max-tokens 4096` 控制内存使用
3. **检查点**: 模型会自动保存最佳检查点
4. **日志**: 训练日志保存在 `logs/` 目录

## 作者

- **学生**: Mao Xuan Sha
- **邮箱**: maoxuan.sha.0613@student.uu.se
- **课程**: Machine Translation (MT25) - Lab 3

## 许可证

本项目仅用于学术研究目的。
