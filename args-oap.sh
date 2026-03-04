

INPUT_DIR="Input"
OUTPUT_DIR="Output"

# 创建输出目录
mkdir -p ${OUTPUT_DIR}

# 运行args_oap_v3.0

args_oap stage_one -i ${INPUT_DIR} -o ${OUTPUT_DIR} -f fq -t 64
args_oap stage_two -i ${OUTPUT_DIR} -t 64
