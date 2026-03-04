

INPUT_DIR="Input"
OUTPUT_DIR="Output"

# 创建输出目录
mkdir -p ${OUTPUT_DIR}

# 运行plasme

python -W ignore \
       PLASMe.py ${INPUT_DIR}/*.fasta \
       ${OUTPUT_DIR}/*.fna \
       -c 0.9 -i 0.9 -p 0.5 -t 64

