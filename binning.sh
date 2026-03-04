

INPUT_DIR="Input"
OUTPUT_DIR="Output"

# 创建输出目录
mkdir -p ${OUTPUT_DIR}

# 运行metawrap


metawrap binning -o ${OUTPUT_DIR} -t 128 -a ${INPUT_DIR}/*.fasta --metabat2 --maxbin2 --concoct ${INPUT_DIR}/*.fastq 
