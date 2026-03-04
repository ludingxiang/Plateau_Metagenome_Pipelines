

INPUT_DIR="Input"
OUTPUT_DIR="Output"

# 创建输出目录
mkdir -p ${OUTPUT_DIR}

# 运行snippy

snippy-multi ${INPUT_DIR} \
  --ref /reference.fna \
  --cpus 16 > ${OUTPUT_DIR}/core_snps.sh
 # 执行分析
bash core_snps.sh
# 清洗对齐文件
snippy-clean_full_aln core.full.aln > clean.full.aln

# 提取核心 SNP 位点
snp-sites -c clean.full.aln > clean.core.aln
cat run1/core.aln run2/core.aln > combined.aln
# 构建系统发育树
FastTree -gtr -nt clean.core.aln > clean.core.tree.newick
