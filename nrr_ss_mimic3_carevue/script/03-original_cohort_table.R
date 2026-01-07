rm(list = ls())

p_load(strong)

# 起始表名
tbl_num = 0

# 数据准备
load("./load/label_df.Rdata")

# 查看变量数据类型
str(df)

# table1制表所需变量名
vars
# table1制表所需分组变量名
col_name_gp

## 添加tbl名和对应的caption
add_tbl_obj(tbl_num)



# 制作table1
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
  assign(tbl_name, ., envir = .GlobalEnv)
get(tbl_name)

paste0('Supplementary Table ', update_obj(tbl_num), '. Basic demographic characteristics of the ', cohort_attrib, ' cohort') %>% 
  assign(tbl_cap_name, ., envir = .GlobalEnv)

save_tbl_obj(tbl_name, tbl_cap_name)



