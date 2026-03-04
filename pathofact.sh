

INPUT_DIR="Input"
OUTPUT_DIR="Output"

# 创建输出目录
mkdir -p ${OUTPUT_DIR}

# 运行PathoFact

cd ${INPUT_DIR}
snakemake -s Snakefile --use-conda --reason --cores 40 -p
