rm(list = ls())

p_load(strong,tidyverse,flextable,officer)

# MIMIC-IV表单
base_dir = '../nrr_ss_'
db = 'mimic4'
db_cohort = 'MIMIC-IV'

# 加载自定义函数
source(paste0(base_dir, db, '/script/cus_funs.R'))

# 加载tbl对象
load_rdata_obj(paste0(base_dir, db, '/load/tbl/'))

# 加载tbl标题
tbl_cap = ls() %>% 
    str_subset("^tbl_cap_\\d+$") %>% 
    str_sort(., numeric = T)

tbl_name = rdata_name %>% 
    .[grepl("^tbl", .)]


# 表格清单
sup_tbl_ls = data.frame(
    tbl = tbl_name,
    cap = sapply(tbl_cap, function(x)get(x))
) %>% 
    flextable() %>% 
    width(j = c(1,2), width = c(1,12)) %>% 
    set_header_labels(tbl = 'Table',
                      cap = 'Caption')

sup_tbl_ls



# 主表
## 主表1
tbl_res = ls() %>% 
    str_subset("^tbl_res_\\d+$") %>% 
    str_sort(., numeric = T)

tbl_res

mod_res_tbl(tbl_res) %>% 
    assign("main_tbl_2", ., .GlobalEnv)
main_tbl_2
main_tbl_cap_2 = paste0('Table 2. Primary and secondary outcome analyses with different models for ', db_cohort, ' cohort.')

save(list = ls() %>% .[grepl("^main_tbl", .)],
     file = paste0('./load/main_tbl_', db, '.Rdata'))


# 附表
## 重新指派新的附表
rename_tbl_cap(
    # 旧对象索引
    old_idx = c(1, 2:4, 5:13, 14),
    # 新对象索引
    new_idx = c(1, 4:6, 12:20, 36),
    # 旧表对象前缀
    old_tbl_pfx = "tbl_",
    # 新表对象前缀
    new_tbl_pfx = "sup_tbl_",
    # 旧标题对象前缀
    old_cap_pfx = "tbl_cap_",
    # 新标题对象前缀
    new_cap_pfx = "sup_tbl_cap_",
    # 是否从环境变量移除旧对象
    rm_old = T,
    # 新对象保存路径
    save_path = paste0('./load/sup_tbl_', db, '.Rdata')
)


# 加载tbl标题
tbl_cap = ls() %>% 
    str_subset("^sup_tbl_cap_\\d+$") %>% 
    str_sort(., numeric = T)

tbl_name = ls() %>% 
    .[grepl("^sup_tbl_\\d+$", .)] %>% 
    str_sort(., numeric = T)

# 表格清单
sup_tbl_ls = data.frame(
    tbl = tbl_name,
    cap = sapply(tbl_cap, function(x)get(x))
) %>% 
    flextable() %>% 
    width(j = c(1,2), width = c(1,12)) %>% 
    set_header_labels(tbl = 'Table',
                      cap = 'Caption')

sup_tbl_ls

save_as_html(sup_tbl_ls, path = paste0('./docx/sup_tbl_ls_', db, '.html'), title = 'Supplementary Table List')










rm(list = ls())

load('../nrr_ss_mimic4/load/label_df.Rdata')

df_mimic4 = df %>% 
    dplyr::mutate(source = 'MIMIC-IV')
vars_mimic4 = vars


save(df_mimic4, vars_mimic4, file = './load/df_mimic4.Rdata')





