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
  assign('af_tbl_mimic3_carevue', ., envir = .GlobalEnv)

af_tbl_cap_mimic3_carevue = paste0('Supplementary Table 4. Basic demographic characteristics of the ', cohort_attrib, ' cohort after imputation') 

save(af_tbl_mimic3_carevue, af_tbl_cap_mimic3_carevue, file = './load/af_tbl_mimic3_carevue.Rdata')


