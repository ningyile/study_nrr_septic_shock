rm(list = ls())

p_load(strong, tidyverse)

# 设置图表序号
plot_num = 7

load('./load/flowchart.Rdata')
load('./load/label_df.Rdata')

df = flowchart %>% 
  select(stay_id, oasis_prob, sapsii_prob) %>% 
  right_join(df) %>% 
  tidyr::drop_na()

# 基本使用
split_ls <- df_split(df,
                     # strata_cols = "hos_outcome",
                     strata_cols = c("hos_outcome", "icu_outcome", "day28_outcome"),
                     train_prop = 0.7)

# 创建训练集和测试集
train_df <- split_ls$train_df
test_df <- split_ls$test_df



# LASSO特征选择
select_covar_lasso_ls <- select_covar_lasso(
  df = train_df,
  covars = c(covars[-c(5:7,12,13)], 'NRR'),
  cat_covar = cat_covar[-c(7:8)],
  outcome = "hos_outcome",
  n_folds = 10,
  n_breaks = 5,
  cv_ribbon_color = "#66B8FF",
  cv_rp_color = "viridis"
  # , best_lambda_option = "lambda.min"
)

# 保存LASSO结果和数据集划分
select_covar_lasso <- select_covar_lasso_ls$select_covars

select_covar_lasso_ls$cv_plot_ribbon


p <- select_covar_lasso_ls$cv_plot_bar
p

# 添加图对象
add_plot_obj(plot_num)

p %>% assign(plot_name, ., envir = .GlobalEnv)

paste0('Feature selection using the LASSO regression analysis in ', cohort_attrib, ' cohort') %>%
  assign(plot_cap_name, ., envir = .GlobalEnv)

save_plot_obj(plot_name, plot_cap_name)



# 保存数据
save(select_covar_lasso_ls, file = "./load/lasso.Rdata")

save(train_df, test_df, select_covar_lasso, file = "./load/train_test.Rdata")


save(select_covar_lasso, file = "./load/select_covar_lasso.Rdata")
arrow::write_feather(train_df, './load/train_df.feather')
arrow::write_feather(test_df, './load/test_df.feather')





