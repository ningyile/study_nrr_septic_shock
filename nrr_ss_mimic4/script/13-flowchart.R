rm(list = ls())

p_load(tidyverse)

if (T) {
  # 加载数据
  load('./load/flowchart.Rdata')
  
  # 流程图
  ## 脓毒性休克标准的患者数量
  fc = flowchart %>% 
    filter(crtr_sepsis3 == 1) %>% 
    nrow
  
  ## 血管活性药物启动大于24小时的患者（非脓毒性休克转入ICU）
  fc = flowchart %>% 
    filter(crtr_sepsis3 == 1) %>% 
    filter(init_nes_tag != 'Y' | is.na(init_nes_tag)) %>% 
    nrow %>% 
    append(fc)
  
  ## 住ICU时间小于24h的患者
  fc = flowchart %>% 
    filter(crtr_sepsis3 == 1) %>% 
    filter(init_nes_tag == 'Y') %>% 
    filter(icu_los <= 24) %>% 
    nrow %>% 
    append(fc)
  
  ## 年龄小于18岁的患者
  fc = flowchart %>% 
    filter(crtr_sepsis3 == 1) %>% 
    filter(init_nes_tag == 'Y') %>% 
    filter(icu_los > 24) %>% 
    filter(age < 18) %>% 
    nrow %>% 
    append(fc)
  
  ## 没有诊断编码信息的患者
  fc = flowchart %>% 
    filter(crtr_sepsis3 == 1) %>% 
    filter(init_nes_tag == 'Y') %>% 
    filter(icu_los > 24) %>% 
    filter(age >= 18) %>% 
    filter(icd_avail_tag != 1) %>%
    nrow %>% 
    append(fc)
  
  ## 入ICU时间、出ICU时间、离院时间为空的患者
  fc = flowchart %>% 
    filter(crtr_sepsis3 == 1) %>% 
    filter(init_nes_tag == 'Y') %>% 
    filter(icu_los > 24) %>% 
    filter(age >= 18) %>% 
    filter(icd_avail_tag == 1) %>%
    filter(is.na(intime)|is.na(outtime)|is.na(dischtime)) %>%
    nrow %>% 
    append(fc)
  
  ## 院外死亡数据显著错误(比入ICU时间还早，导致生存时长surv_h出现负值)
  fc = flowchart %>% 
    filter(crtr_sepsis3 == 1) %>% 
    filter(init_nes_tag == 'Y') %>% 
    filter(icu_los > 24) %>% 
    filter(age >= 18) %>% 
    filter(icd_avail_tag == 1) %>%
    filter(!(is.na(intime) | is.na(outtime) | is.na(dischtime))) %>%
    filter(surv_h <= 0) %>%
    nrow %>% 
    append(fc)
  
  ## 纳入患者总人数
  fc = nrow(df) %>% 
    append(fc)
  
  fc_df = data.frame(step=(length(fc):1),num=fc)  %>% 
    arrange(step)
  
  fc_group = df %>% 
    dplyr::mutate(group = case_when(nrr >= 50 ~ 'RD',
                                    nrr >= 0  ~ 'SD',
                                    nrr >= -50  ~ 'SI',
                                    T ~ 'RI')) %>%
    dplyr::mutate(group = factor(group, levels = c('RD', 'SD', 'SI', 'RI'))) %>% 
    count(group) %>% 
    group_by(group)
  
  fc_group
  
  ## 保存结果
  
  write.csv(fc_df, file = './csv/flowchart.csv')
}






