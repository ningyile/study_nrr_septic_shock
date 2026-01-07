rm(list = ls())

p_load(strong, tidyverse)

# 数据准备
load("./load/mi_df.Rdata")

# 设置图表序号
plot_num = 2
tbl_num = 3

# 设置变量
time = 'icu_los'
outcome = 'icu_outcome'

# 单因素Cox回归筛选变量
select_covar_cox_list <- select_covar_cox(df, covars, 
                                          time = time, outcome = outcome, 
                                          p_threshold = 0.1,
                                          op_tdc_tt = F,
                                          num_covar = num_covar,
                                          tbl_output = T)

select_covar_cox <- select_covar_cox_list[["select_covars"]]
select_covar_cox


# 单因素Logistic回归筛选变量
select_covar_glm_list <- select_covar_glm(df, covars, 
                                          outcome = outcome,  
                                          p_threshold = 0.1,
                                          tbl_output = T)

select_covar_glm <- select_covar_glm_list[["select_covars"]]
select_covar_glm


# 多因素Logistic回归的VIF筛选变量
select_covar_vif_list = select_covar_glm_vif(df, outcome, 
                                             col_name_gp, covars, 
                                             vif_threshold = 5,
                                             tbl_output = T)

select_covar_vif = select_covar_vif_list[["select_covars"]]



# Boruta筛选变量
boruta_obj <- select_covar_boruta(covars = covars, outcome = outcome,
                                  df = df,
                                  maxRuns = 5, seed = 42,
                                  boruta_obj_name = "boruta_obj",
                                  reload = T, keep_Tentative = F,
                                  p_boruta = 0.01, mcAdj_boruta = F)

select_covar_boruta <- boruta_obj$select_covars
select_covar_boruta

p <- boruta_obj$boruta_ridgeline_plot
p

# 添加图对象
add_plot_obj(plot_num)

p %>% assign(plot_name, ., envir = .GlobalEnv)

paste0('Importance of each variable according to the Boruta feature selection in ', cohort_attrib, ' cohort') %>%
  assign(plot_cap_name, ., envir = .GlobalEnv)

save_plot_obj(plot_name, plot_cap_name)



save(select_covar_cox,
     select_covar_glm,
     select_covar_vif,
     select_covar_boruta,
     file = "./load/select_covar.Rdata")






