rm(list = ls())

p_load(strong,tidyverse,flextable,officer)

# 加载tbl对象
load_rdata_obj('./load/')
load_rdata_obj('./load/tbl/')

main_tbl_name = ls() %>% .[grepl("^main_tbl_\\d+$", .)]
main_tbl_cap = ls() %>% .[grepl("^main_tbl_cap_\\d+$", .)]





# 补充表名称
tbl_cap = ls() %>% 
    str_subset("^sup_tbl_cap_\\d+$") %>% 
    str_sort(., numeric = T)
# 补充表标题名称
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
save_as_html(sup_tbl_ls, path = './docx/sup_tbl_ls.html', title = 'Supplementary Table List')



# 一键写入主表
write_tbl_to_docx(write_path = './docx/main_tbl.docx',
                  tbl_name = main_tbl_name,
                  cap_name = main_tbl_cap)

# 一键写入补充材料
write_tbl_to_docx(write_path = './docx/sup_tbl.docx',
                  tbl_name = tbl_name,
                  cap_name = tbl_cap)

