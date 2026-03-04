

INPUT_DIR="Input"
OUTPUT_DIR="Output"

# 创建输出目录
mkdir -p ${OUTPUT_DIR}

# 运行mlst

mlst ${INPUT_DIR}/*.fasta > ${OUTPUT_DIR}/mlst_results.tsv
