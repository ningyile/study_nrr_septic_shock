# 一键清空
rm(list = ls())
options(stringsAsFactors = F, scipen = 999)

p_load(strong,tidyverse)

# 加载自定义函数
source("./script/cus_funs.R")

# 数据准备
load('./load/mi_df.Rdata',.GlobalEnv)
load('./load/select_covar.Rdata',.GlobalEnv)

# 起始表名
tbl_num = 4
plot_num = 4

# 设置参数
pars = list(
  mort_fml = c('hos', 'icu', 'day28'),
  mort_title = c('In-hospital', 'ICU', '28-day'),
  op_tdc_tt = F,
  # 起始表名
  tbl_num = tbl_num,
  plot_num = plot_num
)

for (i in c(1:length(pars$mort_title))) {
  starttime = Sys.time()
  cat(sprintf("\n=== 共计%1$s个任务，正在执行第%2$s个任务 ===\n", length(pars$mort_title), i))
  cat(sprintf("\n=== 正在分析Cohort %1$s的%2$s死亡率相关模型的结果 ===\n", pars$cohort_attrib, pars$mort_title[i]))
  cohort_mod(pars$mort_fml[i],
             pars$mort_title[i],
             pars$op_tdc_tt,
             pars$tbl_num,
             pars$plot_num)
  endtime = Sys.time()
  print(endtime-starttime)
  cat(sprintf("\n\n\n"))
  gc()
}







