rm(list = ls())

p_load(tidyr, dplyr, strong, 
       tidyverse, survival, jstable,
       forestploter, ggpubr)

# 添加图像序号
plot_num = 4

load('./load/label_df.Rdata')

df = df %>% 
  dplyr::mutate(Age = case_when(Age >= 65 ~ '>= 65',
                                T ~ '< 65')) %>% 
  # https://doi.org/10.1186/s12873-021-00547-8
  # dplyr::mutate(SAPS_II = case_when(SAPS_II >= 49 ~ '>= 49', 
  #                                   T ~ '< 49')) %>% 
  # https://doi.org/10.1001/jama.286.14.1754
  # https://doi.org/10.1161/JAHA.117.008169
  dplyr::mutate(SOFA_score = case_when(SOFA_score >= 5 ~ '>= 5', 
                                       T ~ '< 5')) %>% 
  dplyr::mutate(Age = factor(Age),
                SOFA_score = factor(SOFA_score))

# 根据审稿意见，使用jstable包，含交互效应结果
# 对每个亚组变量进行交互分析
subgroup_vars <- c('Age', 'Gender', 'SOFA_score', 'Mechanical_ventilation', 'RRT')
# 设置参数
mort_fml = c('hos','icu','day28')



# strong内置方法
for (i in mort_fml) {
  time = paste0(i, "_los")
  outcome = paste0(i, "_outcome")
  
  subgroup_res = ok_subgroup_uni_cox(time = time,
                                     outcome = outcome,
                                     univar = 'Group',
                                     subgroup_vars = subgroup_vars,
                                     df = df,
                                     num_covar = num_covar[!(num_covar %in% c('Age', 'SOFA_score'))],
                                     op_tdc_tt = F)
  
  # subgroup_res = ok_subgroup_uni_glm(outcome = outcome, 
  #                                    univar = 'Group_cutoff', 
  #                                    subgroup_vars = subgroup_vars, 
  #                                    df = df)
  
  
  # 亚组分析森林图
  add_plot_obj(plot_num)
  fp <- ok_subgroup_forest_plot(subgroup_res, xlim = c(0, 5))
  p <- fp$forest_plot
  
  p %>% 
    assign(plot_name, ., envir = .GlobalEnv)
  
  paste0('Forest plot of subgroup analysis for ', if(i == 'day28'){
    '28-day mortality'
  } else if(i == 'icu') {
    'ICU mortality'
  } else {
    'In-hospiatl mortality'
  }) %>%
    assign(plot_cap_name, ., envir = .GlobalEnv)
  
  save_plot_obj(plot_name, plot_cap_name)
}









