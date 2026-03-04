

INPUT_DIR="Input"
OUTPUT_DIR="Output"

# 创建输出目录
mkdir -p ${OUTPUT_DIR}

# 运行plasflow


for i in `ls ${INPUT_DIR}`;do
  echo $i
seqkit seq -g \
           -m 1000 ${INPUT_DIR}/$i 
    seqkit stat ${INPUT_DIR}/$i

python PlasFlow.py --input ${INPUT_DIR}/$i --output  ${OUTPUT_DIR}/$i'_final.tsv' --threshold 0.95


done