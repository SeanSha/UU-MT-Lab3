#!/bin/bash
set -euo pipefail

# 简单诊断脚本：
# 1) 从 generate-test.txt 提取 H-/D- 两种假设，按 id 排序对齐
# 2) 统计行数、token 总数、重复 token 占比（top-1 词频/总词数）
# 3) 计算与参考的长度比，调用 fairseq-score 得到 BLEU

extract_and_score() {
  local GEN="$1"    # path to generate-test.txt
  local REF="$2"    # path to reference .en
  local OUTDIR="$3" # output dir
  mkdir -p "$OUTDIR"

  echo "[INFO] GEN=$GEN" | tee "$OUTDIR/info.log"
  echo "[INFO] REF=$REF" | tee -a "$OUTDIR/info.log"

  # 提取 H-/D- 两种
  for TAG in H D; do
    local OUT="$OUTDIR/hyp.${TAG}.txt"
    awk -F'\t' -v tag="^"$TAG"-" '$0 ~ tag { sid=$1; sub("^"$TAG"-","",sid); if(NF>=3) print sid "\t" $3 }' "$GEN" \
      | sort -n -k1,1 | cut -f2- \
      > "$OUT"

    # 行数与 token 统计
    local LINES=$(wc -l < "$OUT" | tr -d ' ')
    local TOKENS=$(tr -s ' ' '\n' < "$OUT" | sed '/^$/d' | wc -l | tr -d ' ')
    echo "[${TAG}] lines=$LINES tokens=$TOKENS" | tee -a "$OUTDIR/info.log"

    # top-1 词频占比：粗略重复率指标
    if [ "$TOKENS" -gt 0 ]; then
      local TOP=$(tr -s ' ' '\n' < "$OUT" | sed '/^$/d' | sort | uniq -c | sort -nr | head -1 | awk '{print $1}')
      local REP=$(python - <<PY
top=$TOP; tok=$TOKENS
print(f"{top/tok:.4f}")
PY
)
    else
      local TOP=0
      local REP=0
    fi
    echo "[${TAG}] top1_freq=$TOP rep_ratio=$REP" | tee -a "$OUTDIR/info.log"

    # 长度比
    local REFL=$(wc -l < "$REF" | tr -d ' ')
    local RLEN=$(tr -s ' ' '\n' < "$REF" | sed '/^$/d' | wc -l | tr -d ' ')
    echo "[${TAG}] ref_lines=$REFL ref_tokens=$RLEN" | tee -a "$OUTDIR/info.log"

    if command -v fairseq-score >/dev/null 2>&1; then
      echo "[${TAG}] scoring with fairseq-score..." | tee -a "$OUTDIR/info.log"
      fairseq-score --sys "$OUT" --ref "$REF" | tee "$OUTDIR/bleu.${TAG}.log"
    else
      echo "[WARN] fairseq-score not found in PATH" | tee -a "$OUTDIR/info.log"
    fi
  done
}

# word
extract_and_score \
  "/home/maoxuan/lab3/lab3-students/word-tinypw/results.txt/generate-test.txt" \
  "/home/maoxuan/lab3/lab3-data/word-data/test.en" \
  "/home/maoxuan/lab3/lab3-students/diagnose/word"

# bpe
extract_and_score \
  "/home/maoxuan/lab3/lab3-students/bpe-tiny/results.txt/generate-test.txt" \
  "/home/maoxuan/lab3/lab3-data/word-data/test.en" \
  "/home/maoxuan/lab3/lab3-students/diagnose/bpe"

echo "[DONE] Reports under /home/maoxuan/lab3/lab3-students/diagnose"



