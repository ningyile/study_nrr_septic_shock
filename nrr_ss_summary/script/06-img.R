# 一键清空
rm(list = ls())

p_load(strong, survival, survminer, tidyverse, gtsummary, flextable, tools, ggpubr)

# 生存曲线重新绘制就不会出现斜线的Bug
source("../nrr_ss_eicu/script/cus_funs.R")

# 数据准备
load("../nrr_ss_eicu/load/label_df.Rdata")

# 起始表名
tbl_num = 1
plot_num = 0

# 原始cohort数据分析
pars = list(
    # 设置参数
    mort_fml = c('hos', 'icu'),
    mort_title = c('In-hospital', 'ICU'),
    # 起始表名
    tbl_num = tbl_num,
    plot_num = plot_num
)

for (i in c(1:length(pars$mort_title))) {
    starttime = Sys.time()
    cat(sprintf("\n-- 共计%1$s个任务，正在执行第%2$s个任务 --\n", length(pars$mort_title), i))
    cat(sprintf("\n-- 正在分析Original Cohort的%1$s死亡率相关模型的结果 --\n", (unlist(pars$mort_title[i]))))
    km_mod(pars$mort_fml[i],
           pars$mort_title[i],
           pars$tbl_num,
           pars$plot_num)
    endtime = Sys.time()
    print(endtime-starttime)
    cat(sprintf("\n\n\n"))
    # free unused memory
    gc()
}






rm(list = ls())

#####################################
# MIMIC-IV
#####################################
# 获取MIMIC-IV图像数据路径
load_rdata_obj('../nrr_ss_mimic4/load/plot')

# 加载plot标题
plot_cap = ls() %>% 
    str_subset("^plot_cap_\\d+$") %>% 
    str_sort(., numeric = T)

# 表格清单
plot_ls = data.frame(
    tbl = rdata_name[grep("^plot", rdata_name)],
    cap = sapply(plot_cap, function(x)get(x))
) %>% 
    flextable() %>% 
    width(j = c(1,2), width = c(1,12)) %>% 
    set_header_labels(tbl = 'Plot',
                      cap = 'Caption')

plot_ls

save_as_html(plot_ls, path = './docx/plot_ls_mimic4.html', title = 'Plot List')



# MIMIC4图像重新赋值给新对象
p1 = plot_1
p2 = plot_2
p3 = plot_3
p4 = plot_4
p5 = plot_5
p6 = plot_6
p7 = plot_7
p8 = plot_8
p9 = plot_9
p10 = plot_10
p_cap_1 = plot_cap_1
p_cap_2 = plot_cap_2
p_cap_3 = plot_cap_3
p_cap_4 = plot_cap_4
p_cap_5 = plot_cap_5
p_cap_6 = plot_cap_6
p_cap_7 = plot_cap_7
p_cap_8 = plot_cap_8
p_cap_9 = plot_cap_9
p_cap_10 = plot_cap_10






#####################################
# MIMIC-III CareVue
#####################################
# 移除原有对象
rm(list = ls() %>% .[grepl('^plot_', .)])

# 获取MIMIC-III CareVue图像数据路径
load_rdata_obj('../nrr_ss_mimic3_carevue/load/plot')

# 加载plot标题
plot_cap = ls() %>% 
    str_subset("^plot_cap_\\d+$") %>% 
    str_sort(., numeric = T)

# 表格清单
plot_ls = data.frame(
    tbl = rdata_name[grep("^plot", rdata_name)],
    cap = sapply(plot_cap, function(x)get(x))
) %>% 
    flextable() %>% 
    width(j = c(1,2), width = c(1,12)) %>% 
    set_header_labels(tbl = 'Plot',
                      cap = 'Caption')

plot_ls

# save_as_html(plot_ls, path = './docx/plot_ls_eicu.html', title = 'Plot List')

# MIMIC3 CareVue图像重新赋值给新对象
i1 = plot_1
i2 = plot_2
i3 = plot_3
i4 = plot_4
i5 = plot_5
i6 = plot_6
i7 = plot_7
i9 = plot_9
i10 = plot_10
i_cap_1 = plot_cap_1
i_cap_2 = plot_cap_2
i_cap_3 = plot_cap_3
i_cap_4 = plot_cap_4
i_cap_5 = plot_cap_5
i_cap_6 = plot_cap_6
i_cap_7 = plot_cap_7
i_cap_9 = plot_cap_9
i_cap_10 = plot_cap_10






#####################################
# eICU
#####################################
# 移除原有对象
rm(list = ls() %>% .[grepl('^plot_', .)])

# 获取eICU图像数据路径
load_rdata_obj('../nrr_ss_eicu/load/plot')

# 加载plot标题
plot_cap = ls() %>% 
    str_subset("^plot_cap_\\d+$") %>% 
    str_sort(., numeric = T)

# 表格清单
plot_ls = data.frame(
    tbl = rdata_name[grep("^plot", rdata_name)],
    cap = sapply(plot_cap, function(x)get(x))
) %>% 
    flextable() %>% 
    width(j = c(1,2), width = c(1,12)) %>% 
    set_header_labels(tbl = 'Plot',
                      cap = 'Caption')

plot_ls









# 院内死亡率
mp2_p1 = ggarrange(p1$plot, p1$cumevents, heights = c(2, 0.8), ncol = 1, nrow = 2, align = "v")
mp2_p2 = ggarrange(i1$plot, i1$cumevents, heights = c(2, 0.8), ncol = 1, nrow = 2, align = "v")
mp2_p3 = ggarrange(plot_1$plot, plot_1$cumevents, heights = c(2, 0.8), ncol = 1, nrow = 2, align = "v")

# ICU死亡率
sp1_p1 = ggarrange(p2$plot, p2$cumevents, heights = c(2, 0.8), ncol = 1, nrow = 2, align = "v")
sp1_p2 = ggarrange(i2$plot, i2$cumevents, heights = c(2, 0.8), ncol = 1, nrow = 2, align = "v")
sp1_p3 = ggarrange(plot_2$plot, plot_2$cumevents, heights = c(2, 0.8), ncol = 1, nrow = 2, align = "v")

# 28天死亡率
sp2_p1 = ggarrange(p3$plot, p3$cumevents, heights = c(2, 0.8), ncol = 1, nrow = 2, align = "v")
sp2_p2 = ggarrange(i3$plot, i3$cumevents, heights = c(2, 0.8), ncol = 1, nrow = 2, align = "v")

main_plot2 = ggarrange(mp2_p1, mp2_p2, mp2_p3,
                       widths = c(1,1,1),
                       ncol = 3, nrow = 1,
                       labels = LETTERS[1:3])
main_plot2
ggsave(main_plot2, filename = './docx/main_img_2.pdf', height = 7, width = 21)

sup_plot1 = ggarrange(sp1_p1, sp1_p2, sp1_p3,
                      widths = c(1,1,1),
                      ncol = 3, nrow = 1,
                      labels = LETTERS[1:3])
ggsave(sup_plot1, filename = './docx/sup_img_1.pdf', height = 7, width = 21)

sup_plot2 = ggarrange(sp2_p1, sp2_p2,
                      widths = c(1,1),
                      ncol = 2, nrow = 1,
                      labels = LETTERS[1:2])
ggsave(sup_plot2, filename = './docx/sup_img_2.pdf', height = 7, width = 14)



# 特征选择
sup_plot3 = ggarrange(p4, i4, plot_3,
                      widths = c(1,1,1),
                      ncol = 3, nrow = 1,
                      labels = LETTERS[1:3])
sup_plot3
ggsave(sup_plot3, filename = './docx/sup_img_3.pdf', height = 7, width = 21)






# 森林图
main_plot3 = ggarrange(p5, i5, plot_4,
                       widths = c(1,1,1),
                       ncol = 3, nrow = 1,
                       labels = LETTERS[1:3])
main_plot3
ggsave(main_plot3, filename = './docx/main_img_3.pdf', height = 10, width = 30)



sup_plot_4 = ggarrange(p6, i6, plot_5,
                       widths = c(1,1,1),
                       ncol = 3, nrow = 1,
                       labels = LETTERS[1:3])
sup_plot_4
ggsave(sup_plot_4, filename = './docx/sup_img_4.pdf', height = 10, width = 30)

sup_plot_5 = ggarrange(p7, i7,
                       widths = c(1,1),
                       ncol = 2, nrow = 1,
                       labels = LETTERS[1:2])
sup_plot_5
ggsave(sup_plot_5, filename = './docx/sup_img_5.pdf',height = 10, width = 20)



main_plot4 = ggarrange(p9, i9, plot_7,
                       p10, i10, plot_8,
                       widths = c(1,1,1),
                       ncol = 3, nrow = 2,
                       labels = LETTERS[1:6])
main_plot4
ggsave(main_plot4, filename = './docx/main_img_4.pdf', height = 20, width = 30)





