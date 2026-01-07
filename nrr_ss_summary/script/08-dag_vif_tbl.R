rm(list = ls())

p_load(strong,tidyverse,ggpubr)

load('../nrr_ss_mimic4/load/sensitivity_analysis_tbl_mimic4.Rdata')
load('../nrr_ss_mimic3_carevue/load/sensitivity_analysis_tbl_mimic3_carevue.Rdata')
load('../nrr_ss_eicu/load/sensitivity_analysis_tbl_eicu.Rdata')

# 补充表名称
tbl_name = ls() %>% 
    str_subset("^tbl_") %>% 
    discard(~ str_detect(., "_cap")) %>% 
    rev.default()

# 补充表标题名称
tbl_cap = ls() %>% 
    .[grepl("^tbl_.*_cap", .)] %>% 
    rev.default()


# 一键写入补充材料
write_tbl_to_docx(write_path = './docx/dag_vif_tbl.docx',
                  tbl_name = tbl_name,
                  cap_name = tbl_cap)


exposure='Group'
outcome='hos_outcome'
p <- ggarrange(p_dag_mimic4,
               p_dag_mimic3_carevue,
               p_dag_eicu,
               widths = c(1,1,1),
               ncol = 3, nrow = 1,
               labels = LETTERS[1:3])
p
ggsave(p, file = './docx/sup_img_7.pdf', , height = 10, width = 30)


