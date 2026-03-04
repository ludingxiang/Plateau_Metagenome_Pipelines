

INPUT_DIR="Input"
OUTPUT_DIR="Output"

# 创建输出目录
mkdir -p ${OUTPUT_DIR}

# 运行metawrap

metawrap bin_refinement -o ${OUTPUT_DIR} -t 8 -A ${INPUT_DIR}/metabat2/ -B ${INPUT_DIR}/maxbin2/ -C ${INPUT_DIR}/concoct/ -c 50 -x 10
