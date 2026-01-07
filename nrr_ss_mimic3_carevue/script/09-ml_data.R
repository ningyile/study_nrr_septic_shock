rm(list = ls())

p_load(strong, tidyverse)

load('./load/flowchart.Rdata')
load('./load/label_df.Rdata')

test_df = flowchart %>% 
  select(stay_id, oasis_prob, sapsii_prob) %>% 
  right_join(df) %>% 
  tidyr::drop_na()

arrow::write_feather(test_df, './load/test_df.feather')





