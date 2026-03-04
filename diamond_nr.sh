

INPUT_DIR="Input"
OUTPUT_DIR="Output"

# 创建输出目录
mkdir -p ${OUTPUT_DIR}

# 运行diamond

for i in `ls ${INPUT_DIR}`;do
  echo $i
diamond blastx \
      --db NR_db/nr.dmnd \
      --query ${INPUT_DIR}/$i \
      --threads 64 -e 1e-5 --outfmt 6  \
      --query-cover 70 \
      --id 80 \
      --faster \
      --max-target-seqs 1 --quiet \
      --out ${OUTPUT_DIR}/$i'_diamond.f6'
done
