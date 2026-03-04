

INPUT_DIR="Input"
OUTPUT_DIR="Output"

# 创建输出目录
mkdir -p ${OUTPUT_DIR}

# 运行activate gtdbtk2.3
   
gtdbtk classify_wf \
        --genome_dir ${INPUT_DIR} \
        --out_dir ${OUTPUT_DIR} \
        --extension fa \
        --prefix tax \
        --mash_db db_gtdbtk \
        --cpus 80