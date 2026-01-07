rm(list = ls())

p_load(strong,tidyverse)

load('../nrr_ss_mimic4/load/af_tbl_mimic4.Rdata')
load('../nrr_ss_mimic3_carevue/load/af_tbl_mimic3_carevue.Rdata')
load('../nrr_ss_eicu/load/af_tbl_eicu.Rdata')

# 补充表名称
tbl_name = ls() %>% 
    str_subset("^af_") %>% 
    discard(~ str_detect(., "_cap")) %>% 
    rev.default()
# 补充表标题名称
tbl_cap = ls() %>% 
    .[grepl("^af_.*_cap", .)] %>% 
    rev.default()


# 一键写入补充材料
write_tbl_to_docx(write_path = './docx/extra_tbl.docx',
                  tbl_name = tbl_name,
                  cap_name = tbl_cap)

