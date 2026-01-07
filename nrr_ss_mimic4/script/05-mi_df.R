rm(list = ls())

p_load(tidyverse,mice)

# 数据准备
load("./load/label_df.Rdata")

# 插补后数据路径
f='./load/mi_df.Rdata'

# 多重插补
if (!file.exists(f)) {
  # 一键插补数据
  df = ok_mi(df, covars)

  # 查看即将匹配的数据框是否含NA
  check_na = ck_na(df,covars)
  
  
  if (!check_na) {
    save(df, 
         vars, covars, 
         cat_covar, num_covar,
         col_name_gp, gp_name, gp_notes, col_plt, cohort_attrib,
         header_name, header_loc, 
         file = f)
  }
} else {
  load(f)
}




