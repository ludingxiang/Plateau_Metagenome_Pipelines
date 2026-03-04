

INPUT_DIR="Input"
OUTPUT_DIR="Output"

# 创建输出目录
mkdir -p ${OUTPUT_DIR}

# 运行prodigal

for i in `ls ${INPUT_DIR}`;do
  echo $i
prodigal -i ${INPUT_DIR}/$i \
        -d ${INPUT_DIR}/'gene_'$i \
        -o ${OUTPUT_DIR}/'gene_'$i'.gff' \
        -p meta -f gff

done
