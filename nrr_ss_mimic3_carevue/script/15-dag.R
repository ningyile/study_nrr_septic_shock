rm(list = ls())
p_load(dagitty, ggdag, tidyverse)
load('./load/mi_df.Rdata')
load('./load/select_covar.Rdata')

# 定义暴露和结局变量
exposure <- "Group"
outcome <- "hos_outcome"

# 为每个协变量生成影响暴露和结局的路径
edges <- unlist(lapply(covars, function(var) {
  c(
    paste0(var, " -> ", exposure),
    paste0(var, " -> ", outcome)
  )
}))

# 添加暴露对结局的路径
edges <- c(edges, paste0(exposure, " -> ", outcome))

# 合并成 DAGitty 格式的字符串
dag_string <- paste0("dag {\n  ", paste(edges, collapse = "\n  "), "\n}")

cat(dag_string)

# 创建 dagitty 对象
dag <- dagitty(dag_string)


tidy_dag <- tidy_dagitty(dag)

p <- tidy_dag %>% 
  ggplot(aes(x = x, y = y, xend = xend, yend = yend)) +
  geom_dag_edges(edge_width = 0.5, 
                 arrow_directed = grid::arrow(length = grid::unit(8, "pt"), 
                                              type = "closed")) +
  geom_dag_point(aes(color = name == exposure | name == outcome), 
                 size = 8, alpha = 0.8) +
  geom_dag_text(size = 3, color = "black", fontface = "bold") +
  scale_color_manual(values = c("TRUE" = "#E74C3C", "FALSE" = "#3498DB"),
                     labels = c("Covariates", "Exposure/Outcome"),
                     name = "Node Type") +
  theme_dag_blank() +
  # labs(title = "DAG Visualization") +
  theme(legend.position = "bottom",
        plot.title = element_text(hjust = 0.5, face = "bold"))

p

# Covariates selected by DAG
mod <- adjustmentSets(dag, exposure = exposure, outcome = outcome) %>%
  .[[1]] %>%
  { 
    if (length(.) > 0) {
      as.formula(paste0(outcome, " ~ ", exposure, " + ", paste(., collapse = " + ")))
    } else {
      as.formula(paste0(outcome, " ~ ", exposure))
    }
  } %>% 
  glm(., data = df, family = binomial())

tbl_dag_mimic3_carevue <- gtsummary::tbl_regression(mod, exponentiate = TRUE) %>%
  gtsummary::as_flex_table() 
tbl_dag_mimic3_carevue
tbl_dag_cap_mimic3_carevue = paste0('Supplementary Table 41. Logistic regression model adjusted with covariates selected by DAG for in-hospital mortality of the ', cohort_attrib, ' cohort') 

# Covariates selected by VIF
mod <- select_covar_vif %>% 
  { 
    if (length(.) > 0) {
      as.formula(paste0(outcome, " ~ ", exposure, " + ", paste(., collapse = " + ")))
    } else {
      as.formula(paste0(outcome, " ~ ", exposure))
    }
  } %>% 
  glm(., data = df, family = binomial())

tbl_vif_mimic3_carevue <- gtsummary::tbl_regression(mod, exponentiate = TRUE) %>%
  gtsummary::as_flex_table() 
tbl_vif_mimic3_carevue
tbl_vif_cap_mimic3_carevue = paste0('Supplementary Table 42. Logistic regression model adjusted with covariates selected by VIF for in-hospital mortality of the ', cohort_attrib, ' cohort') 

p_dag_mimic3_carevue <- p

save(tbl_dag_mimic3_carevue, tbl_dag_cap_mimic3_carevue,
     tbl_vif_mimic3_carevue, tbl_vif_cap_mimic3_carevue,
     p_dag_mimic3_carevue, 
     file = './load/sensitivity_analysis_tbl_mimic3_carevue.Rdata')


