# 一键清空
rm(list = ls())
options(stringsAsFactors = F)

# options(device = cairo_pdf)

p_load(strong, ggplot2, survival, survminer, tidyverse, gtsummary, flextable, tools, ggpubr)

# 获取图像数据路径
load_rdata_obj('./load/plot')



# 加载plot标题
plot_cap = ls() %>% 
  str_subset("^plot_cap_\\d+$") %>% 
  str_sort(., numeric = T)

# 表格清单
plot_ls = data.frame(
  tbl = rdata_name,
  cap = sapply(plot_cap, function(x)get(x))
) %>% 
  flextable() %>% 
  width(j = c(1,2), width = c(1,12)) %>% 
  set_header_labels(tbl = 'Plot',
                    cap = 'Caption')

plot_ls

save_as_html(plot_ls, path = './docx/plot_ls.html', title = 'Plot List')










# 主图
main_plot2 = ggarrange(plot_1$plot, 
                       plot_1$cumevents,
                       heights = c(2, 0.8), ncol = 1, nrow = 2, align = "v")
main_plot2
ggsave(main_plot2, filename = './docx/main_img_2.pdf', height = 8, width = 8)

plot_4
ggsave(plot_4, filename = './docx/main_img_3.pdf', height = 10, width = 10)

plot_5
ggsave(plot_5, filename = './docx/main_img_4.pdf', height = 10, width = 10)



# 补充图
p1 = ggarrange(plot_2$plot, 
               plot_2$cumevents,
               heights = c(2, 0.8), ncol = 1, nrow = 2, align = "v")
p2 = ggarrange(plot_3$plot, 
               plot_3$cumevents,
               heights = c(2, 0.8), ncol = 1, nrow = 2, align = "v")

sup_plot1 = ggarrange(p1, 
                      p2, 
                      widths = c(1, 1), ncol = 2, nrow = 1, labels = LETTERS[1:2])
sup_plot1
ggsave(sup_plot1, filename = './docx/sup_img_1.pdf', height = 8, width = 16)



sup_plot2 = ggarrange(plot_6, 
                      plot_7, 
                      widths = c(1, 1), ncol = 2, nrow = 1, labels = LETTERS[1:2])
sup_plot2
ggsave(sup_plot2, filename = './docx/sup_img_2.pdf', height = 10, width = 20)




sup_plot3 = ggarrange(plot_9, 
                      plot_10, 
                      widths = c(1, 1), ncol = 2, nrow = 1, labels = LETTERS[1:2])
sup_plot3
ggsave(sup_plot3, filename = './docx/sup_img_3.pdf', height = 8, width = 16)



