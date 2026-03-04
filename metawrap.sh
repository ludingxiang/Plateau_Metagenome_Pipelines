

INPUT_DIR="Input"
OUTPUT_DIR="Output"

# 创建输出目录
mkdir -p ${OUTPUT_DIR}

# 运行metawrap


metawrap assembly -1 ${INPUT_DIR}/*.fastq -2 ${INPUT_DIR}/*.fastq -m 500 -t 128 --megahit -o ${OUTPUT_DIR}
