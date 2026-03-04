

INPUT_DIR="Input"
OUTPUT_DIR="Output"

# 创建输出目录
mkdir -p ${OUTPUT_DIR}

# 运行metawrap

预测ncRNA
for i in `ls ${INPUT_DIR}`;do

info=$(sed -n '4p' ${OUTPUT_DIR}/$i'.txt')
genome_total=(${info/'Total # residues: '/ })    
CMnumber=`grep "ACC" ${INPUT_DIR}/Rfam.cm|wc -l`
Z=`echo $genome_total*2*$CMnumber/1000000 |bc`
echo $i
echo $Z

cmscan -Z $Z --cut_ga --rfam --nohmmonly  \
  --fmt 2 --cpu 30  --tblout ${OUTPUT_DIR}/$i'_sample.tblout' \
  -o ${OUTPUT_DIR}/$i'_sample.result' \
 --clanin ${INPUT_DIR}/Rfam.clanin \
 ${INPUT_DIR}/Rfam.cm ${INPUT_DIR}/$i

done