#!/usr/bin/env Rscript
#
# multi_group_boxplot.R
# 用于多组间差异比较的箱线图绘制脚本（支持 Kruskal-Wallis 检验和 Dunn 事后检验）
#
# 功能：
#   1. 读取 CSV 文件，进行多组比较
#   2. 自动进行 Kruskal-Wallis 检验
#   3. 若显著，则进行 Dunn 事后检验（FSA::dunnTest）并生成显著性字母
#   4. 绘制箱线图 + 抖动点 + 显著性字母 + 检验统计量标注
#   5. 保存为 PDF 和 PNG 格式
#
# 使用方法：
#   Rscript multi_group_boxplot.R -i data.csv -o output_prefix -g group -v value [-c "#C43D31,#4BB2C6,..."]
#
# 参数说明：
#   -i, --input       输入 CSV 文件路径（必需）
#   -o, --output      输出文件前缀（例如 "ARG_8"，将生成 ARG_8.pdf 和 ARG_8.png，默认 "output"）
#   -g, --group-col   分组列名（默认 "group"）
#   -v, --value-col   数值列名（默认 "value"）
#   -c, --colors      颜色向量（十六进制，用逗号分隔，顺序与组别因子顺序一致）
#                      例如 "#C43D31,#4BB2C6,#519C8D,#364B70"
#                     若不提供，则使用预设的 8 种颜色（循环使用）
#   -h, --help        显示帮助信息
#
# 示例：
#   Rscript multi_group_boxplot.R -i ARG_8.csv -o ARG_8 -g group -v value
#   Rscript multi_group_boxplot.R -i CRG_4.csv -o CRG_4 -c "#4BB2C6,#519C8D,#364B70,#FF2B2B"
#
# 依赖包：ggplot2, dplyr, FSA, multcompView, optparse (可选)
# 如果缺少包，脚本会自动尝试安装（需联网）
#

# ---------------------------- 环境准备 ---------------------------------
# 检查并安装必要包
required_packages <- c("ggplot2", "dplyr", "FSA", "multcompView")
for (pkg in required_packages) {
  if (!require(pkg, character.only = TRUE)) {
    install.packages(pkg, dependencies = TRUE)
    library(pkg, character.only = TRUE)
  }
}

# 可选包：用于命令行参数解析
if (!require(optparse, quietly = TRUE)) {
  install.packages("optparse")
  library(optparse)
}

# ---------------------------- 函数定义 ---------------------------------

#' 多组比较箱线图绘制函数
#'
#' @param data         数据框，包含分组列和数值列
#' @param group_col    分组列名（字符）
#' @param value_col    数值列名（字符）
#' @param colors       颜色向量（长度等于组数，或可循环）
#' @param output_prefix 输出文件前缀（不含扩展名），若为 NULL 则仅返回图形对象
#' @param width        输出图形宽度（英寸）
#' @param height       输出图形高度（英寸）
#' @param dpi          输出 PNG 的分辨率
#'
#' @return 返回 ggplot 对象（不可见）
plot_group_comparison <- function(data, group_col = "group", value_col = "value",
                                  colors = NULL, output_prefix = NULL,
                                  width = 7, height = 8, dpi = 300) {
  
  # 检查列是否存在
  if (!group_col %in% colnames(data)) stop("列 '", group_col, "' 不存在")
  if (!value_col %in% colnames(data)) stop("列 '", value_col, "' 不存在")
  
  # 转换分组为因子（按数据中出现顺序）
  data[[group_col]] <- factor(data[[group_col]], levels = unique(data[[group_col]]))
  groups <- levels(data[[group_col]])
  n_groups <- length(groups)
  cat("检测到", n_groups, "个组：", paste(groups, collapse = ", "), "\n")
  
  # 设置颜色
  if (is.null(colors)) {
    # 默认 8 色（您提供的配色）
    default_colors <- c("#C43D31", "#4BB2C6", "#519C8D", "#364B70",
                        "#D07E6B", "#7D8AAB", "#83C8BB", "#FF2B2B")
    if (n_groups <= length(default_colors)) {
      colors <- default_colors[1:n_groups]
    } else {
      # 若组数超过 8，则使用 rainbow 调色板
      colors <- rainbow(n_groups)
    }
  } else {
    # 确保颜色长度与组数一致（循环或截断）
    colors <- rep(colors, length.out = n_groups)
  }
  names(colors) <- groups
  
  # ---------- 1. Kruskal-Wallis 检验 ----------
  cat("正在进行 Kruskal-Wallis 检验...\n")
  formula <- as.formula(paste(value_col, "~", group_col))
  kw_test <- kruskal.test(formula, data = data)
  p_value <- kw_test$p.value
  stat_val <- kw_test$statistic
  cat(sprintf("  Kruskal-Wallis chi-squared = %.2f, df = %d, p-value = %.4f\n",
              stat_val, kw_test$parameter, p_value))
  
  # ---------- 2. 事后检验（Dunn 检验）和显著性字母 ----------
  if (p_value < 0.05) {
    cat("  Kruskal-Wallis 显著，进行 Dunn 事后检验（BH 校正）...\n")
    dunn_res <- FSA::dunnTest(formula, data = data, method = "bh")
    
    # 提取调整后 P 值矩阵
    comp <- dunn_res$res$Comparison
    p_adj <- dunn_res$res$P.adj
    
    # 构建对称矩阵
    p_mat <- matrix(1, nrow = n_groups, ncol = n_groups,
                    dimnames = list(groups, groups))
    for (i in seq_along(comp)) {
      grps <- strsplit(comp[i], " - ")[[1]]
      p_mat[grps[1], grps[2]] <- p_mat[grps[2], grps[1]] <- p_adj[i]
    }
    
    # 生成字母
    letters_vec <- multcompView::multcompLetters(p_mat, threshold = 0.05)$Letters
    cat("  显著性字母：\n")
    for (nm in names(letters_vec)) cat("    ", nm, ":", letters_vec[nm], "\n")
  } else {
    cat("  Kruskal-Wallis 不显著，所有组分配相同字母 'A'\n")
    letters_vec <- setNames(rep("A", n_groups), groups)
  }
  
  # ---------- 3. 计算每组最大值（用于字母位置） ----------
  group_max <- data %>%
    dplyr::group_by(!!sym(group_col)) %>%
    dplyr::summarise(max_val = max(!!sym(value_col), na.rm = TRUE),
                     .groups = "drop")
  
  # 合并字母和最大值
  letter_df <- data.frame(group = names(letters_vec), letter = letters_vec,
                          stringsAsFactors = FALSE)
  letter_df <- merge(letter_df, group_max, by.x = "group", by.y = group_col)
  # 按因子顺序排序
  letter_df$group <- factor(letter_df$group, levels = groups)
  letter_df <- letter_df[order(letter_df$group), ]
  
  # ---------- 4. 绘图 ----------
  # 计算 y 轴上限（留出字母和标注空间）
  data_max <- max(data[[value_col]], na.rm = TRUE)
  y_max <- data_max * 1.3   # 比最大值高 30%，给字母和 P 值留空间
  
  p <- ggplot(data, aes(x = !!sym(group_col), y = !!sym(value_col))) +
    # 箱线图（不填充，仅边框）
    geom_boxplot(aes(color = !!sym(group_col)),
                 fill = NA, outlier.shape = NA,  # 不用异常值点，用抖动点代替
                 size = 0.8, width = 0.6) +
    # 抖动点
    geom_jitter(aes(color = !!sym(group_col)),
                size = 1.5, alpha = 0.5,
                width = 0.18, height = 0, stroke = 0.1) +
    # 自定义颜色
    scale_color_manual(values = colors) +
    # 显著性字母
    geom_text(data = letter_df,
              aes(x = group, y = max_val * 1.15, label = toupper(letter)),
              size = 5, fontface = "bold", color = "black") +
    # 添加 Kruskal-Wallis 检验标注
    annotate("text",
             x = (n_groups + 1) / 2,
             y = y_max * 0.95,
             label = ifelse(p_value < 0.001,
                            sprintf("Kruskal-Wallis χ² = %.2f, P < 0.001", stat_val),
                            ifelse(p_value < 0.01,
                                   sprintf("Kruskal-Wallis χ² = %.2f, P < 0.01", stat_val),
                                   ifelse(p_value < 0.05,
                                          sprintf("Kruskal-Wallis χ² = %.2f, P < 0.05", stat_val),
                                          sprintf("Kruskal-Wallis χ² = %.2f, P = %.4f", stat_val, p_value)))),
             size = 4, fontface = "bold", hjust = 0.5, color = "black") +
    # 主题设置
    theme_bw() +
    labs(x = NULL, y = value_col) +
    theme(
      axis.text.x = element_text(size = 11, angle = 45, hjust = 1,
                                 face = "bold", color = "black"),
      axis.text.y = element_text(size = 11, color = "black"),
      axis.title.y = element_text(size = 12, face = "bold", color = "black"),
      panel.border = element_rect(color = "black", size = 1),
      panel.grid.major = element_blank(),
      panel.grid.minor = element_blank(),
      panel.background = element_rect(fill = "white"),
      plot.background = element_rect(fill = "white"),
      legend.position = "none",
      plot.margin = margin(70, 10, 10, 10)
    ) +
    scale_y_continuous(limits = c(0, y_max), expand = c(0, 0)) +
    scale_x_discrete(expand = expansion(mult = c(0.1, 0.1)))
  
  # ---------- 5. 保存或返回 ----------
  if (!is.null(output_prefix)) {
    # 保存 PDF
    pdf(paste0(output_prefix, ".pdf"), width = width, height = height)
    print(p)
    dev.off()
    cat("PDF 已保存：", paste0(output_prefix, ".pdf"), "\n")
    # 保存 PNG
    ggsave(paste0(output_prefix, ".png"), p, width = width, height = height, dpi = dpi)
    cat("PNG 已保存：", paste0(output_prefix, ".png"), "\n")
  }
  
  invisible(p)
}

# ---------------------------- 命令行接口 ---------------------------------
if (sys.nframe() == 0) {  # 表示脚本被直接运行（而非 source）
  # 定义选项
  option_list <- list(
    make_option(c("-i", "--input"), type = "character", default = NULL,
                help = "输入 CSV 文件路径", metavar = "file"),
    make_option(c("-o", "--output"), type = "character", default = "output",
                help = "输出文件前缀 [default = %default]", metavar = "prefix"),
    make_option(c("-g", "--group-col"), type = "character", default = "group",
                help = "分组列名 [default = %default]", metavar = "col"),
    make_option(c("-v", "--value-col"), type = "character", default = "value",
                help = "数值列名 [default = %default]", metavar = "col"),
    make_option(c("-c", "--colors"), type = "character", default = NULL,
                help = "颜色向量（十六进制，逗号分隔），顺序与组别一致", metavar = "colors")
  )
  
  opt_parser <- OptionParser(option_list = option_list,
                             description = "多组差异比较箱线图绘制脚本")
  opt <- parse_args(opt_parser)
  
  # 检查必要参数
  if (is.null(opt$input)) {
    print_help(opt_parser)
    stop("错误：必须提供输入文件 -i")
  }
  
  # 读取数据
  if (!file.exists(opt$input)) stop("文件不存在：", opt$input)
  dat <- read.csv(opt$input, header = TRUE)
  cat("成功读取数据：", nrow(dat), "行，", ncol(dat), "列\n")
  
  # 处理颜色参数
  colors_vec <- NULL
  if (!is.null(opt$colors)) {
    colors_vec <- unlist(strsplit(opt$colors, ","))
  }
  
  # 调用绘图函数
  plot_group_comparison(
    data = dat,
    group_col = opt$`group-col`,
    value_col = opt$`value-col`,
    colors = colors_vec,
    output_prefix = opt$output
  )
}