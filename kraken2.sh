

INPUT_DIR="Input"
OUTPUT_DIR="Output"

# 创建输出目录
mkdir -p ${OUTPUT_DIR}

# 运行Kraken2
memusg -t kraken2 --paired ${INPUT_DIR} --db /kraken2/db_k2/  --threads 8 --use-names --report-zero-counts   \
      --report ${OUTPUT_DIR}/*.kreport \
      --output ${OUTPUT_DIR}/*.kraken \
#使用krakentools转换report为mpa格式  
   
      kreport2mpa.py -r ${OUTPUT_DIR}/*.kreport \
        --display-header \
        -o ${OUTPUT_DIR}/*.mpa
#Bracken估计丰度

bracken-build -d /kraken2/db_k2/ -t 8 -k 35 -l 100
bracken -d /kraken2/db_k2/ \
          -i ${OUTPUT_DIR}/*.kreport \
          -r 100 -l S -t 0 \
          -o ${OUTPUT_DIR}