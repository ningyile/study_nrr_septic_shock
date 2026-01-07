rm(list = ls())

p_load(strong, tidyverse)

# 插补后table1
load("./load/mi_df.Rdata")

ok_icm_tbl1(vars, col_name_gp, df,
            overall = T,
            smd = F,
            method = 'auto',
            eps = 0.001,
            tbl_header_col = '#FFFFFF',
            var_header_col = '#FFFFFF',
            even_line_col = '#FFFFFF',
            var_header_name = header_name,
            var_header_loc = header_loc) %>%
  assign('af_tbl_mimic4', ., envir = .GlobalEnv)

af_tbl_cap_mimic4 = paste0('Supplementary Table 2. Basic demographic characteristics of the ', cohort_attrib, ' cohort after imputation') 

save(af_tbl_mimic4, af_tbl_cap_mimic4, file = './load/af_tbl_mimic4.Rdata')


