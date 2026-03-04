

INPUT_DIR="Input"
OUTPUT_DIR="Output"

# 创建输出目录
mkdir -p ${OUTPUT_DIR}

# 运行diamond

for i in `ls ${INPUT_DIR}`;do
  echo $i

diamond blastx \
      --db /4.SARG_v3.2_20220917_Short_subdatabase_pro.dmnd \
      --query ${INPUT_DIR}/$i  \
      --threads 9 -e 1e-7 --outfmt 6  \
      --query-cover 75 \
      --id 80 \
      --faster \
      --max-target-seqs 1 --quiet \
      --out ${OUTPUT_DIR}


done