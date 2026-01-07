rm(list = ls())

p_load(strong, tidyverse)

load('./load/df.Rdata')

# 参数自动配置
cohort_attrib = 'MIMIC-III CareVue'
n=4
col_name_gp = 'Group'
# gp_name = paste('Subphenotype', 1:5)[1:n]
gp_name = c('RD', 'SD', 'SI', 'RI')
gp_notes = c('Remarkably decrease', 'Slightly decrease', 'Slightly increase', 'Remarkably increase')
col_plt = c("#2C728EFF", "#75D054FF", "#FB75D3", "#FB5D0F")[1:n]
## 制表table1所需信息
### 添加的header_line名称
header_name = c("Infection (boolean)",
                "Interventions (boolean for 1st 48 h)", 
                "Comorbidities (boolean)", 
                "Vital signs (1st 48 h)", 
                "Laboratory tests (1st 48 h)", 
                "Outcomes (boolean)", 
                "Length of Stay (days)") 
### 添加的header_line位置
header_loc = c(12,17,25,36,41,49,53)



# 数据预处理
df = df %>% 
  mutate(stay_id = icustay_id) %>% 
  dplyr::select(
    stay_id, intime, outtime, dischtime, 
    ### 结局指标
    day28_los, day28_outcome, icu_los, icu_outcome, hos_los, hos_outcome,
    ### 基本信息
    age, gender, race, weight, 
    ### 危重评分
    sapsii, sofa, charlson,
    ### 感染部位
    lung_infection, peritoneal_infection,
    abdominal_infection, genitourinary_infection,
    # cns_infection, soft_tissue_infection,
    ### 干预措施
    # itvtn_48h_picco_tag, 
    itvtn_48h_rrt_tag, itvtn_48h_vent_tag, 
    drug_48h_sedative_tag, drug_48h_albumin_tag, 
    ### 氢化可的松Hydrocortisone\甲强龙Methylprednisolon\地米Dexamethasone
    drug_48h_hct_tag, drug_48h_mps_tag, drug_48h_dxm_tag, 
    ### 合并症
    icd_hf, icd_hypertension, icd_afib, icd_diabetes, icd_renal, icd_liver, icd_copd, icd_cad, icd_stroke, icd_malignancy,
    ### 生命体征
    vs_48h_map_first, vs_48h_temp_first, vs_48h_heart_rate_first, 
    ### 实验室检查
    lab_48h_wbc_first, lab_48h_hemoglobin_first, 
    lab_48h_platelet_first, lab_48h_ph_first, 
    lab_48h_po2_first, lab_48h_pco2_first, 
    lab_48h_lactate_first, lab_48h_creatinine_first,
    nes_24h, nes_48h, nm_ratio_24h, nm_ratio_48h, nrr, nmrr)  %>% 
  ## 住ICU时间及住院时间转换为天数
  mutate(across(ends_with("los"), ~ . / 24)) %>% 
  ## 增加结局指标(做表用)
  mutate(icu_mortality = icu_outcome,
         hos_mortality = hos_outcome,
         day28_mortality = day28_outcome,
         icu_los_tbl = icu_los,
         hos_los_tbl = hos_los
         ) %>% 
  ## 分组信息
  mutate(group = case_when(nrr >= 50 ~ 'RD',
                           nrr >= 0  ~ 'SD',
                           nrr >= -50  ~ 'SI',
                           T ~ 'RI')) %>%
  ## 更改因子
  within(., {
    ### 协变量
    group    = factor(group, levels = c('RD', 'SD', 'SI', 'RI'), labels = gp_name)
    gender   = factor(gender, levels=c('F', 'M'), labels=c("Female", "Male"))
    race   = factor(race, levels=c('Asian', 'Black', 'White', 'Other'))
    ### 感染部位
    lung_infection = factor(lung_infection, levels=c(1, 0), labels=c("YES", "NO"))
    peritoneal_infection = factor(peritoneal_infection, levels=c(1, 0), labels=c("YES", "NO"))
    abdominal_infection = factor(abdominal_infection, levels=c(1, 0), labels=c("YES", "NO"))
    genitourinary_infection = factor(genitourinary_infection, levels=c(1, 0), labels=c("YES", "NO"))
    # cns_infection = factor(cns_infection, levels=c(1, 0), labels=c("YES", "NO"))
    # soft_tissue_infection = factor(soft_tissue_infection, levels=c(1, 0), labels=c("YES", "NO"))
    ### 治疗
    # itvtn_48h_picco_tag = factor(itvtn_48h_picco_tag, levels=c(1, 0), labels=c("YES", "NO"))
    itvtn_48h_rrt_tag = factor(itvtn_48h_rrt_tag, levels=c(1, 0), labels=c("YES", "NO"))
    itvtn_48h_vent_tag    = factor(itvtn_48h_vent_tag, levels=c(1, 0), labels=c("YES", "NO"))
    drug_48h_sedative_tag = factor(drug_48h_sedative_tag, levels=c(1, 0), labels=c("YES", "NO"))
    drug_48h_albumin_tag = factor(drug_48h_albumin_tag, levels=c(1, 0), labels=c("YES", "NO"))
    drug_48h_hct_tag = factor(drug_48h_hct_tag, levels=c(1, 0), labels=c("YES", "NO"))
    drug_48h_mps_tag = factor(drug_48h_mps_tag, levels=c(1, 0), labels=c("YES", "NO"))
    drug_48h_dxm_tag = factor(drug_48h_dxm_tag, levels=c(1, 0), labels=c("YES", "NO"))
    ### 并发症
    icd_hf              = factor(icd_hf, levels=c(1, 0), labels=c("YES", "NO"))
    icd_hypertension    = factor(icd_hypertension, levels=c(1, 0), labels=c("YES", "NO"))
    icd_afib            = factor(icd_afib, levels=c(1, 0), labels=c("YES", "NO"))
    icd_diabetes        = factor(icd_diabetes, levels=c(1, 0), labels=c("YES", "NO"))
    icd_renal           = factor(icd_renal, levels=c(1, 0), labels=c("YES", "NO"))
    icd_liver           = factor(icd_liver, levels=c(1, 0), labels=c("YES", "NO"))
    icd_copd            = factor(icd_copd, levels=c(1, 0), labels=c("YES", "NO"))
    icd_cad             = factor(icd_cad, levels=c(1, 0), labels=c("YES", "NO"))
    icd_stroke          = factor(icd_stroke, levels=c(1, 0), labels=c("YES", "NO"))
    icd_malignancy      = factor(icd_malignancy, levels=c(1, 0), labels=c("YES", "NO"))
    ## 结局指标
    day28_mortality     = factor(day28_mortality, levels=c(1, 0), labels=c("Death", "Alive"))
    icu_mortality       = factor(icu_mortality, levels=c(1, 0), labels=c("Death", "Alive"))
    hos_mortality       = factor(hos_mortality, levels=c(1, 0), labels=c("Death", "Alive"))
  }) %>% 
  ## 更改标签
  rename(., 
         Group = group,
         ### 基本信息
         Age = age,
         Gender = gender,
         Race = race,
         Weight = weight,
         ### 评分
         `SAPS_II` = sapsii,
         `SOFA_score` = sofa,
         `Charlson_comorbidity_index` = charlson,
         ### 感染部位
         Lung_infection = lung_infection, 
         Peritoneal_infection = peritoneal_infection,
         Abdominal_infection = abdominal_infection, 
         Genitourinary_infection = genitourinary_infection,
         # CNS_infection = cns_infection, 
         # Soft_tissue_infection = soft_tissue_infection,
         ### 干预措施
         # PiCCO = itvtn_48h_picco_tag,
         RRT = itvtn_48h_rrt_tag,
         `Mechanical_ventilation` = itvtn_48h_vent_tag,
         `Sedative_therapy` = drug_48h_sedative_tag,
         Albumin = drug_48h_albumin_tag,
         Hydrocortisone = drug_48h_hct_tag,
         Methylprednisolon = drug_48h_mps_tag,
         Dexamethasone = drug_48h_dxm_tag,
         ### 并发症
         HF = icd_hf,
         Hypertension = icd_hypertension,
         AFIB = icd_afib,
         T2DM = icd_diabetes,
         CAD = icd_cad,
         COPD = icd_copd,
         Liver = icd_liver,
         Malignancy = icd_malignancy,
         Renal = icd_renal,
         Stroke = icd_stroke,
         ### 生命体征
         Heart_rate = vs_48h_heart_rate_first,
         MAP = vs_48h_map_first,
         Temperature = vs_48h_temp_first,
         ### 实验室检查
         `WBC_count` = lab_48h_wbc_first, 
         Hemoglobin = lab_48h_hemoglobin_first, 
         Platelet = lab_48h_platelet_first,
         pH = lab_48h_ph_first,
         PO2 = lab_48h_po2_first,
         PCO2 = lab_48h_pco2_first,
         Lactate = lab_48h_lactate_first,
         Creatinine = lab_48h_creatinine_first,
         ### 结局指标
         `28-day_mortality` = day28_mortality,
         `ICU_mortality` = icu_mortality,
         `In-hospital_mortality` = hos_mortality,
         `ICU_LOS` = icu_los_tbl,
         `Hospital_LOS` = hos_los_tbl,
         NES_24h = nes_24h,
         NES_48h = nes_48h,
         NM_ratio_24h = nm_ratio_24h,
         NM_ratio_48h = nm_ratio_48h,
         NRR = nrr,
         NMRR = nmrr
         )

# 协变量
covars = df %>%
  names %>%
  purrr::keep(1:length(.) %in% c(11:49)) 

covars



# 连续性变量与分类变量，后续时依函数建模会用到
str(df)
covars[c(2:3,8:28)] %>% assign('cat_covar', ., .GlobalEnv)
covars[c(1,4:7,29:39)] %>% assign('num_covar', ., .GlobalEnv)

# 核对数值变量、因子变量与协变量是否对应
ck_num_aligned(df, covars, num_covar)
ck_factor_aligned(df, covars, cat_covar)



# 变量名(包含协变量和结局变量)
vars = df %>%
  names %>%
  purrr::keep(1:length(.) %in% c(11:49, 56:60))
vars



save(df, 
     vars, covars, 
     cat_covar, num_covar,
     col_name_gp, gp_name, gp_notes, col_plt, cohort_attrib,
     header_name, header_loc,
     file = "./load/label_df.Rdata")



