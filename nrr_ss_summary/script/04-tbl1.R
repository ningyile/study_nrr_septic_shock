rm(list = ls())

p_load(strong,tidyverse)

# 加载数据
load('./load/df_mimic4.Rdata')
load('./load/df_mimic3_carevue.Rdata')
load('./load/df_eicu.Rdata')

# 整合的df
df = bind_rows(df_mimic4, df_mimic3_carevue, df_eicu) %>% 
    mutate(source = factor(source, levels = c("MIMIC-IV", "MIMIC-III CareVue", "eICU")))
# 共有的vars
vars = intersect(vars_mimic4, vars_mimic3_carevue) %>% 
    intersect(vars_eicu)
### 添加的header_line名称
header_name = c("Infection (boolean)",
                "Interventions (boolean for 1st 48 h)", 
                "Comorbidities (boolean)", 
                "Vital signs (1st 48 h)", 
                "Laboratory tests (1st 48 h)", 
                "Outcomes (boolean)", 
                "Length of Stay (days)") 
### 添加的header_line位置
header_loc = c(12,17,25,36,41,49,52)

ok_icm_tbl1(vars, 
            col_name_gp = 'source', 
            df,
            overall = T,
            smd = F,
            method = 'auto',
            eps = 0.001,
            tbl_header_col = '#FFFFFF',
            var_header_col = '#FFFFFF',
            even_line_col = '#FFFFFF',
            var_header_name = header_name,
            var_header_loc = header_loc) %>%
    assign('main_tbl_1', ., envir = .GlobalEnv)
main_tbl_1

'Table 1. Basic demographic characteristics of the original cohort' %>% 
    assign('main_tbl_cap_1', ., envir = .GlobalEnv)

save_tbl_obj('main_tbl_1', 'main_tbl_cap_1')




