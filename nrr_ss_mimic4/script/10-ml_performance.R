rm(list = ls())

p_load(strong, tidyverse, arrow, pROC, ggplot2, viridis, ggpubr)

load('./load/label_df.Rdata')

digits = 2

# 起始表名
tbl_num = 13
plot_num = 8

## 添加tbl名和对应的caption
add_tbl_obj(tbl_num)

read_feather('./ml_res/load/model_performance.feather') %>% 
  mutate(across(where(is.numeric), ~ as.numeric(.x))) %>%
  dplyr::arrange(dplyr::desc(AUC), dplyr::desc(Accuracy)) %>%
  mutate(across(where(is.numeric), ~ round(.x, digits))) %>% 
  flextable::flextable() %>% 
  flextable::bold(part = 'header') %>% 
  assign(tbl_name, ., envir = .GlobalEnv)
get(tbl_name)

paste0('Supplementary Table ', update_obj(tbl_num), '. Machine learning model performance in the ', cohort_attrib, ' cohort') %>% 
  assign(tbl_cap_name, ., envir = .GlobalEnv)

save_tbl_obj(tbl_name, tbl_cap_name)




# 读取feather格式的预测数据
predictions <- read_feather("./ml_res/load/predictions_data.feather")

# 颜色方案选项 - 你可以选择任意一种
color_schemes <- list(
  # 选项1：viridis渐变方案 - 科学可视化中广泛使用的无障碍友好配色
  viridis = viridis::viridis_pal(option = "viridis")(12),
  
  # 选项2：magma渐变方案 - viridis系列中的另一种渐变色
  magma = viridis::viridis_pal(option = "magma")(12), 
  
  # 选项3：经典的RColorBrewer方案 - 具有辨识度的分类色
  set1 = RColorBrewer::brewer.pal(9, "Set1"),
  
  # 选项4：blue-green-orange方案 - 类似于你示例中的两种颜色
  blue_green = c("#2C728EFF", "#35B779FF", "#75D054FF", "#91D143FF", "#31688EFF", "#440154FF",
                 "#FDE725FF", "#95D840FF", "#29AF7FFF", "#482878FF", "#FFA500FF", "#8FD744FF"),
  
  # 选项5：Science期刊风格方案
  science = c("#3B4992FF", "#EE0000FF", "#008B45FF", "#631879FF", "#BB0021FF", "#5F559BFF",
              "#A20056FF", "#808180FF", "#1B1919FF", "#DC3220FF", "#1A8A12FF", "#05B9E2FF"),
  
  # 选项6：Nature风格方案
  nature = c("#E64B35FF", "#4DBBD5FF", "#00A087FF", "#3C5488FF", "#F39B7FFF", "#8491B4FF",
             "#91D1C2FF", "#DC0000FF", "#7E6148FF", "#B09C85FF", "#5D69B1FF", "#CC79A7FF"),
  
  # 选项7：Lancet风格方案
  lancet = c("#00468BFF", "#ED0000FF", "#42B540FF", "#0099B4FF", "#925E9FFF", "#FDAF91FF", 
             "#AD002AFF", "#ADB6B6FF", "#1B1919FF", "#FFD700FF", "#4B0082FF", "#008B8BFF"),
  
  # 选项8：ggplot2默认风格方案
  ggplot2 = scales::hue_pal()(12)
)

# 选择你喜欢的配色方案
selected_scheme <- "lancet"  # 可以替换成上面列表中的任意方案名称
color_palette <- color_schemes[[selected_scheme]]

# 获取所有可用模型
all_models <- unique(predictions$Model)
n_models <- length(all_models)

# 创建roc对象列表
roc_list <- list()
for (model in all_models) {
  model_data <- predictions %>% filter(Model == model)
  if (nrow(model_data) > 0) {  # 确保有数据
    roc_obj <- roc(model_data$True_Label, model_data$Predicted_Prob)
    roc_list[[model]] <- roc_obj
  }
}

# 按AUC值排序模型名称 (从高到低)
model_aucs <- sapply(roc_list, auc)
sorted_models <- names(sort(model_aucs, decreasing = TRUE))

# 确保颜色足够
if (length(color_palette) < n_models) {
  # 如果需要更多颜色，循环使用现有颜色
  color_palette <- rep(color_palette, ceiling(n_models / length(color_palette)))[1:n_models]
}

# 将颜色分配给排序后的模型
model_colors <- setNames(color_palette[1:n_models], sorted_models)

# 准备模型标签，包含AUROC值
model_labels <- sapply(sorted_models, function(model) {
  auc_value <- auc(roc_list[[model]])
  ci_auc <- ci(roc_list[[model]])
  paste0(model, " (AUC: ", round(auc_value, digits), 
         ", 95% CI: ", round(ci_auc[1], digits), "-", round(ci_auc[3], digits), ")")
})

# 使用ggroc创建ROC曲线
roc_plot <- ggroc(roc_list[sorted_models], 
                  alpha = 0.9,  # 稍微透明以便重叠部分可见 
                  linetype = 1, 
                  size = 1.2,
                  legacy.axes = TRUE)  # 使用FPR/TPR而不是特异性/敏感性

# 添加ggplot2参数美化图形
p <- roc_plot + 
  xlab("False Positive Rate (1 - Specificity)") + 
  ylab("True Positive Rate (Sensitivity)") + 
  # ggtitle("ROC Curves") + 
  # 对角线应该从左下角(0,0)到右上角(1,1)
  geom_segment(aes(x = 0, xend = 1, y = 0, yend = 1), color="gray", linetype=2) +
  # 使用选定的颜色方案
  scale_colour_manual(
    values = model_colors,
    name = "Models",
    breaks = sorted_models,
    labels = model_labels
  ) +
  # 添加网格并美化主题
  theme_minimal() +
  theme(
    panel.grid.minor = element_blank(),
    panel.border = element_rect(colour = "black", fill=NA, size=1),
    plot.title = element_text(size=16, face="bold", hjust = 0.5),
    plot.subtitle = element_text(size=12, hjust = 0.5),
    axis.text = element_text(size=10, face = "bold"),
    axis.title = element_text(size=12, face = "bold"),
    legend.text = element_text(size=9),
    legend.title = element_text(size=10, face="bold"),
    legend.background = element_rect(fill = "white", color = "black", linewidth = 0.5),
    legend.key = element_rect(fill = "white"),
    legend.spacing.y = unit(0.05, "cm"),
    legend.margin = margin(6, 6, 6, 6)
  )

# 根据模型数量决定图例位置
# if (n_models <= 4) {
#   # 少量模型时将图例放在图内右下角
#   p <- p + theme(legend.position = c(0.99, 0.01), 
#                  legend.justification = c(1, 0), 
#                  legend.box.just = "right")
# } else {
#   # 较多模型时将图例放在右侧
#   p <- p + theme(legend.position = "right")
# }
# 调整图例 - 始终放在图内右下角



# 根据模型数量调整图例大小和位置
p_roc <- p + theme(
  legend.position = c(0.99, 0.01),
  legend.justification = c(1, 0),
  legend.background = element_rect(fill = "white", color = "black", linewidth = 0.5),
  legend.key = element_rect(fill = "white", color = NA),
  legend.key.size = unit(0.8, "lines"),
  legend.text = element_text(size = 10),
  legend.title = element_text(size = 11, face = "bold"),
  legend.spacing.y = unit(0.1, "cm"),
  legend.margin = margin(6, 6, 6, 6)
)



# 显示ROC曲线图
p_roc

# 新增图形对象
add_plot_obj(plot_num)

p_roc %>% 
  assign(plot_name, ., envir = .GlobalEnv)

paste0('ROC curves of multiple machine learning models for in-hospital mortality compare with classic severity scores in the ', cohort_attrib, ' cohort') %>% 
  assign(plot_cap_name, ., envir = .GlobalEnv)

save_plot_obj(plot_name, plot_cap_name)


# 创建一个热力图来可视化模型间的AUC比较
# 仅当有多个模型时才执行
if (n_models > 1) {
  # 准备比较矩阵
  comparison_matrix <- matrix(NA, nrow = n_models, ncol = n_models)
  p_value_matrix <- matrix(NA, nrow = n_models, ncol = n_models)
  
  rownames(comparison_matrix) <- sorted_models
  colnames(comparison_matrix) <- sorted_models
  rownames(p_value_matrix) <- sorted_models
  colnames(p_value_matrix) <- sorted_models
  
  # 填充矩阵
  for (i in 1:n_models) {
    for (j in 1:n_models) {
      if (i != j) {
        model_i <- sorted_models[i]
        model_j <- sorted_models[j]
        
        # 使用DeLong方法比较ROC曲线
        test_result <- roc.test(roc_list[[model_i]], roc_list[[model_j]], method = "delong")
        
        # 记录AUC差异和p值
        comparison_matrix[i, j] <- auc(roc_list[[model_i]]) - auc(roc_list[[model_j]])
        p_value_matrix[i, j] <- test_result$p.value
      } else {
        comparison_matrix[i, j] <- 0  # 对角线为0
        p_value_matrix[i, j] <- 1     # 同一模型比较p值为1
      }
    }
  }
  
  # 将矩阵转换为长格式用于ggplot2
  comparison_df <- data.frame(
    Model1 = rep(rownames(comparison_matrix), each = ncol(comparison_matrix)),
    Model2 = rep(colnames(comparison_matrix), times = nrow(comparison_matrix)),
    AUC_Diff = as.vector(comparison_matrix),
    P_Value = as.vector(p_value_matrix)
  )
  
  # 添加显著性标记
  comparison_df$Significance <- ifelse(comparison_df$P_Value < 0.05, "*", "")
  comparison_df$Significance[comparison_df$P_Value < 0.01] <- "**"
  comparison_df$Significance[comparison_df$P_Value < 0.001] <- "***"
  
  # 对因子进行重新排序以保持顺序
  comparison_df$Model1 <- factor(comparison_df$Model1, levels = sorted_models)
  comparison_df$Model2 <- factor(comparison_df$Model2, levels = rev(sorted_models))
  
  # 创建热力图
  p_heatmap <- ggplot(comparison_df, aes(x = Model1, y = Model2, fill = AUC_Diff)) +
    geom_tile(color = "white") +
    geom_text(aes(label = ifelse(Model1 != Model2, 
                                 paste0(round(AUC_Diff, 3), Significance), "")), 
              size = 3) +
    scale_fill_gradient2(low = "#4575B4", mid = "white", high = "#D73027", 
                         midpoint = 0, limits = c(-max(abs(comparison_matrix), na.rm=TRUE), 
                                                  max(abs(comparison_matrix), na.rm=TRUE)),
                         # 使用breaks自动计算断点
                         breaks = seq(-max(abs(comparison_matrix), na.rm=TRUE), 
                                      max(abs(comparison_matrix), na.rm=TRUE), length.out = 5),
                         # 关键修改：格式化为小数点后三位
                         labels = function(x) sprintf("%.3f", x)
    ) +
    labs(subtitle = "* P < 0.05, ** P < 0.01, *** P < 0.001",
         title = "AUC differences between models",
         x = "", y = "", fill = "AUC difference") +
    theme_minimal() +
    theme(
      axis.text.x = element_text(angle = 45, hjust = 1, size = 9),
      axis.text.y = element_text(size = 9),
      plot.title = element_text(hjust = 0.5, face = "bold"),
      plot.subtitle = element_text(hjust = 0.5, size = 9),
      legend.position = "bottom",
      legend.key.width = unit(5, "cm"),
      # 关键修改：减小图例与主图之间的距离
      legend.margin = margin(t = -10, b = 5),  # 调整上边距为负值，减小空白
      legend.box.spacing = unit(0, "pt"),  # 减小图例框与其他元素的间距
      # 调整整体图表的边距
      plot.margin = margin(t = 10, r = 10, b = 10, l = 10, unit = "pt")
    ) +
    # 使用guides函数进一步自定义图例
    guides(fill = guide_colorbar(
      barwidth = unit(5, "cm"),  # 设置颜色条非常长
      barheight = unit(1, "cm"),
      title.position = "top",
      title.hjust = 0.5
    ))
  
  # 显示热力图
  p_heatmap
  
  # 新增图形对象
  add_plot_obj(plot_num)
  
  p_heatmap %>% 
    assign(plot_name, ., envir = .GlobalEnv)
  
  paste0('Model performance heatmap of multiple machine learning models for in-hospital mortality compare with classic severity scores in the ', cohort_attrib, ' cohort') %>%
    assign(plot_cap_name, ., envir = .GlobalEnv)
  
  save_plot_obj(plot_name, plot_cap_name)
  
  
  
  # 汇总模型性能表格
  model_summary <- data.frame(
    Model = sorted_models,
    AUC = sapply(roc_list[sorted_models], auc),
    CI_Lower = sapply(roc_list[sorted_models], function(x) ci(x)[1]),
    CI_Upper = sapply(roc_list[sorted_models], function(x) ci(x)[3])
  )
  
  # 添加格式化输出的列
  model_summary$AUC_CI <- sprintf("%.3f (%.3f-%.3f)", 
                                  model_summary$AUC,
                                  model_summary$CI_Lower,
                                  model_summary$CI_Upper)
  
  # 输出性能表格
  write.csv(model_summary, "./docx/model_auc_summary.csv", row.names = FALSE)
  
  # 在控制台显示摘要表
  cat("\n模型性能摘要：\n")
  print(model_summary[, c("Model", "AUC_CI")], row.names = FALSE)
}

# 输出所选颜色方案的详细信息
cat("\n所选颜色方案:", selected_scheme, "\n")
cat("颜色代码:\n")
model_color_mapping <- data.frame(
  Model = sorted_models,
  Color_Code = model_colors,
  stringsAsFactors = FALSE
)
print(model_color_mapping)

# 保存颜色方案信息为CSV
write.csv(model_color_mapping, "./docx/roc_color_scheme.csv", row.names = FALSE)





