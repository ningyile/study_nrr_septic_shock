# 一键清空
rm(list = ls())

p_load(tidyverse,survminer,survival,flextable,officer)

source("./script/cus_funs.R")

# 数据准备
load("./load/label_df.Rdata")

# 起始表名
tbl_num = 1
plot_num = 0

# 原始cohort数据分析
pars = list(
  # 设置参数
  mort_fml = c('hos', 'icu', 'day28'),
  mort_title = c('In-hospital', 'ICU', '28-day'),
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






