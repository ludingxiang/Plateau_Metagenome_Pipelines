

INPUT_DIR="Input"
OUTPUT_DIR="Output"

# 创建输出目录
mkdir -p ${OUTPUT_DIR}

# 运行salmon

salmon index \
      -t ${INPUT_DIR}/*.fasta \
      -p 64 \
      -i  ${INPUT_DIR}/index
     
      for i in `ls ${INPUT_DIR}`;do
      salmon quant \
        --minAssignedFrags 1 \
        -i ${INPUT_DIR}/index -l A -p 64 --meta \
        -r ${INPUT_DIR}/$i \
        -o ${OUTPUT_DIR}/$i'.quant' 
      done
     
        # 合并
   
    salmon quantmerge --quants ${OUTPUT_DIR}/$i'.quant' \
        -o ${OUTPUT_DIR}/gene.TPM
    salmon quantmerge --quants ${OUTPUT_DIR}/$i'.quant' \
        --column NumReads -o ${OUTPUT_DIR}/gene.count
    sed -i '1 s/.quant//g' ${OUTPUT_DIR}/gene.*
    