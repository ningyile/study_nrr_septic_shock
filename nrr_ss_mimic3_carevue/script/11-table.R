rm(list = ls())

p_load(strong, flextable, officer, tidyverse, tools)

# 加载自定义函数
source("./script/cus_funs.R")

# 加载tbl对象
load_rdata_obj('./load/tbl/')

# 加载tbl标题
rdata_name = rdata_name %>% 
  str_subset("^tbl_\\d+$") %>% 
  str_sort(., numeric = T)

tbl_cap = ls() %>% 
  str_subset("^tbl_cap_\\d+$") %>% 
  str_sort(., numeric = T)

# 表格清单
tbl_ls = data.frame(
  tbl = rdata_name,
  cap = sapply(tbl_cap, function(x)get(x))
) %>% 
  flextable() %>% 
  width(j = c(1,2), width = c(1,12)) %>% 
  set_header_labels(tbl = 'Table',
                    cap = 'Caption')

tbl_ls

save_as_html(tbl_ls, path = './docx/tbl_ls.html', title = 'Supplementary Table List')



# 整合主表
## 加载模型结果的标题
tbl_res = ls() %>%
  str_subset("^tbl_res_\\d+$") %>%
  str_sort(., numeric = T)

tbl_res

mod_res_tbl(tbl_res) %>%
  assign("main_tbl_1", ., .GlobalEnv)
main_tbl_1
main_tbl_cap_1 = 'Table 1. Primary and secondary outcome analyses with different models for MIMIC-III CareVue cohort.'

main_tbl_name = paste0('main_tbl_', 1)
main_tbl_cap = paste0('main_tbl_cap_', 1)

# 一键写入主要表格
write_tbl_to_docx(write_path = './docx/main_tbl.docx',
                  tbl_name = main_tbl_name,
                  cap_name = main_tbl_cap)

# 一键写入补充表格
write_tbl_to_docx(write_path = './docx/sup_tbl.docx',
                  tbl_name = rdata_name,
                  cap_name = tbl_cap)





