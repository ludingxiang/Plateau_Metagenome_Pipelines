

INPUT_DIR="Input"
OUTPUT_DIR="Output"

# 创建输出目录
mkdir -p ${OUTPUT_DIR}

# 运行checkm

checkm lineage_wf -t 128 -x fa --nt --tab_table -f /${OUTPUT_DIR}/bins_qa_checkm.txt 
${INPUT_DIR} ${OUTPUT_DIR}
