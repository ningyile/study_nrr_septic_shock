#####################################################################

# Copyright (C)  All rights reserved

# Created by Yi-Le Ning

# Department of Critical Care Medicine, The First Affiliated Hospital, Guangzhou University of Chinese Medicine, Guangzhou 510405, China.

# Email：ningyile@qq.com

# 2021-3-1

#####################################################################


if (T) {
  # 一键清空
  rm(list = ls())
  
  p_load(DBI,tidyverse,RPostgreSQL,dplyr,strong)
  
  # 设置新的模式
  db = "mimic3_carevue"
  new_schema = "study_nrr_ss"
  
  # 使用DBI连接mimic数据库
  con <- DBI::dbConnect(odbc::odbc(),
                        driver   = "PostgreSQL Driver",
                        database = db,
                        uid      = "postgres",
                        pwd      = "0",
                        server   = "localhost",
                        port     = 5432)
  
  # 查看所有的表
  list_table(con)
  # 查看所有schema
  list_schema(con)
  # delete_schema(new_schema, con, pro = T)
  
  # 新建数据库schema
  # create_schema(new_schema, con, pro = T)
  create_schema(new_schema, con, force = F)
  
  # 设置查询的数据库schema
  set_schema(new_schema, con)
}


create_var('ts_map_48h', connection = con)
ts_map_48h_impute = imputeTS::na_locf(ts_map_48h)
DBI::dbWriteTable(con,'ts_map_48h_impute', ts_map_48h_impute, overwrite = T)

# 生成表单
c('twa_nee_map',
  'nrr',
  'flowchart',
  'cohort'
) %>%
  batch_tables(connection = con)

# 生成变量
c(
  'flowchart',
  'cohort'
) %>%
  batch_vars(re_query = F, connection = con)

# 数据类型
unlist(sapply(cohort, function(x){class(x)}))
str(cohort)

# 数据因子标签
factor_vars <- cohort %>%
  names %>%
  grep("tag|icd", ., value = TRUE) %>%
  c("gender","race")
factor_vars

df = cohort %>%
  mutate_at(factor_vars, factor)

str(df %>% dplyr::select(dplyr::all_of(factor_vars)))

save(flowchart, 
     df,
     file = './load/flowchart.Rdata')

save(df,
     file = './load/df.Rdata')


# 关闭数据库连接
DBI::dbDisconnect(con)





