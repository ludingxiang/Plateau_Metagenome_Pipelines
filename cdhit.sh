

INPUT_DIR="Input"
OUTPUT_DIR="Output"

# 创建输出目录
mkdir -p ${OUTPUT_DIR}

# 运行cd-hit
for i in `ls ${INPUT_DIR}`;do
  echo $i
cd-hit-est -i ${INPUT_DIR}/$i -o ${OUTPUT_DIR}/$i'_nucleotide.fa' -aS 0.9 -c 0.95 -G 0 -g 0 -T 0 -M 0

done