

INPUT_DIR="Input"
OUTPUT_DIR="Output"

# 创建输出目录
mkdir -p ${OUTPUT_DIR}

# 运行dRep dereplicate

dRep compare -p 128 ${OUTPUT_DIR}/drep_compare_output/ -g ${INPUT_DIR}/*.fa

dRep dereplicate ${OUTPUT_DIR}/drep_dereplicate_output \
    -g ${INPUT_DIR}/*.fa \
    -sa 0.95 -nc 0.30 -comp 50 -con 10 -p 128