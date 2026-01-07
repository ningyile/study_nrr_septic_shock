# 生存曲线
km_mod <- function(mort_fml,
                   mort_title,
                   tbl_num,
                   plot_num) {
  # 参数自动配置
  time = paste0(mort_fml, '_los')
  outcome = paste0(mort_fml, '_outcome')
  outcome_label = paste0(mort_title, ' mortality')
  km_xlim = if (mort_fml == 'day28') {
    c(0, 28)
  } else if (mort_fml == 'day180') {
    c(0, 180)
  } else if (mort_fml == 'year1') {
    c(0, 365)
  } else {
    c(0, 56)
  }
  break_x = if (mort_fml == 'day28') {
    7
  } else if (mort_fml == 'day180') {
    30
  } else if (mort_fml == 'year1') {
    60
  } else {
    7
  }
  y_lim = if (mort_fml == 'year1') {c(0.2, 1)} else {c(0.1, 1)}
  pval.coord = if (mort_fml == 'year1') {c(0, 0.3)} else {c(0, 0.3)}
  
  
  
  # km生存曲线
  add_plot_obj(plot_num)
  p = ok_unadj_km(time = time,
                  outcome = outcome,
                  col_name_gp,
                  df = df,
                  palette = col_plt,
                  xlim = km_xlim,
                  break.x.by = break_x,
                  ylim = y_lim,
                  pval.coord = pval.coord,
                  conf.int = F,
                  # risk.table = "abs_pct", # 添加风险表
                  # risk.table.y.text = F,
                  cumevents = T, # 添加累计事件表
                  cumevents.y.text = F,
                  xlab = "Time(Days)")
  p
  p %>% 
    assign(plot_name, ., envir = .GlobalEnv)
  paste0('Unadjusted Kaplan-Meier survival curve for ', outcome_label, ' of original cohort in ', cohort_attrib) %>% 
    assign(plot_cap_name, ., envir = .GlobalEnv)
  
  save_plot_obj(plot_name, plot_cap_name)
  
  
  
  
  
  
  # KM曲线未出现交叉，使用Log-rank检验计算p值和HR
  res = ok_unadj_log_rank_summary(time, outcome, col_name_gp, df)
  # log_rank模型数据
  add_tbl_obj(tbl_num)
  res$tbl_mod %>%
    assign(tbl_name, ., envir = .GlobalEnv)
  get(tbl_name)

  paste0('Supplementary Table ', update_obj(tbl_num), '. Unadjusted log-rank test for ', outcome_label, ' of ', cohort_attrib, ' cohort') %>%
    assign(tbl_cap_name, ., envir = .GlobalEnv)

  res$tbl_res %>%
    assign(paste0('tbl_res_', update_obj(tbl_num)), ., envir = .GlobalEnv)

  save_tbl_obj(tbl_name, tbl_cap_name, paste0('tbl_res_', update_obj(tbl_num)))
  
  
  
  
  
  
  # # 当KM曲线出现交叉时，Log-rank检验可能不太适合，因为它假设风险比恒定。
  # # 在这种情况下，可以考虑使用tt函数对Cox模型进行时依变量转换。
  # res = ok_uni_cox(
  #   time = time,
  #   outcome = outcome,
  #   univar = col_name_gp,
  #   df = df,
  #   num_covar = num_covar,
  #   op_tdc_tt = F
  # )
  # 
  # ## cox数据
  # add_tbl_obj(tbl_num)
  # res$tbl_mod %>%
  #   assign(tbl_name, ., envir = .GlobalEnv)
  # get(tbl_name)
  # 
  # paste0('Supplementary Table ', update_obj(tbl_num), '. Time Dependent univariable Cox model for ', outcome_label, ' of ', cohort_attrib, ' cohort') %>%
  #   assign(tbl_cap_name, ., envir = .GlobalEnv)
  # 
  # res$tbl_res %>%
  #   assign(paste0('tbl_res_', update_obj(tbl_num)), ., envir = .GlobalEnv)
  # 
  # save_tbl_obj(tbl_name, tbl_cap_name, paste0('tbl_res_', update_obj(tbl_num)))
  
}



cohort_mod <- function(mort_fml,
                       mort_title,
                       op_tdc_tt,
                       tbl_num,
                       plot_num) {
  # 参数自动配置
  time = paste0(mort_fml, '_los')
  outcome = paste0(mort_fml, '_outcome')
  mortality = paste0(mort_title, ' mortality')
  
  
  
  # *cox相关分析
  ## covariates(所有)调整的多元Cox回归
  original_mult_cox = ok_mult_cox(
    time = time,
    outcome = outcome,
    col_name_gp,
    covars = covars,
    df = df,
    num_covar = num_covar,
    op_tdc_tt = op_tdc_tt,
    mod_label = 'all'
  )
  
  ## 添加tbl名和对应的caption
  add_tbl_obj(tbl_num)
  
  original_mult_cox$tbl_mod %>%
    assign(tbl_name, ., envir = .GlobalEnv)
  get(tbl_name)
  
  paste0('Supplementary Table ', update_obj(tbl_num), '. Multivariate Cox model adjusted with all covariates for ', mortality, ' of ', cohort_attrib, ' cohort') %>%
    assign(tbl_cap_name, ., envir = .GlobalEnv)
  
  original_mult_cox$tbl_res %>%
    assign(paste0('tbl_res_', update_obj(tbl_num)), ., envir = .GlobalEnv)
  
  save_tbl_obj(tbl_name, tbl_cap_name, paste0('tbl_res_', update_obj(tbl_num)))
  
  
  
  ## covariates(单变量Cox筛选)调整的多元Cox回归
  original_mult_cox = ok_mult_cox(
    time = time,
    outcome = outcome,
    col_name_gp,
    covars = select_covar_cox,
    df = df,
    num_covar = num_covar[num_covar %in% select_covar_cox],
    op_tdc_tt = op_tdc_tt,
    mod_label = 'uni'
  )
  
  ## 添加tbl名和对应的caption
  add_tbl_obj(tbl_num)
  
  original_mult_cox$tbl_mod %>%
    assign(tbl_name, ., envir = .GlobalEnv)
  get(tbl_name)
  
  paste0('Supplementary Table ', update_obj(tbl_num), '. Multivariate Cox model adjusted with covariates selected by uni-variable analyses for ', mortality, ' of ', cohort_attrib, ' cohort') %>%
    assign(tbl_cap_name, ., envir = .GlobalEnv)
  
  original_mult_cox$tbl_res %>%
    assign(paste0('tbl_res_', update_obj(tbl_num)), ., envir = .GlobalEnv)
  
  save_tbl_obj(tbl_name, tbl_cap_name, paste0('tbl_res_', update_obj(tbl_num)))
  
  
  
  ## covariates(Boruta筛选)调整的多元Cox回归
  original_mult_cox = ok_mult_cox(
    time = time,
    outcome = outcome,
    col_name_gp,
    covars = select_covar_boruta,
    df = df,
    num_covar = num_covar[num_covar %in% select_covar_boruta],
    op_tdc_tt = op_tdc_tt,
    mod_label = 'boruta'
  )
  
  ## 添加tbl名和对应的caption
  add_tbl_obj(tbl_num)
  
  original_mult_cox$tbl_mod %>%
    assign(tbl_name, ., envir = .GlobalEnv)
  get(tbl_name)
  
  paste0('Supplementary Table ', update_obj(tbl_num), '. Multivariate Cox model adjusted with covariates selected by Boruta algorithm for ', mortality, ' of ', cohort_attrib, ' cohort') %>%
    assign(tbl_cap_name, ., envir = .GlobalEnv)
  
  original_mult_cox$tbl_res %>%
    assign(paste0('tbl_res_', update_obj(tbl_num)), ., envir = .GlobalEnv)
  
  save_tbl_obj(tbl_name, tbl_cap_name, paste0('tbl_res_', update_obj(tbl_num)))
  
  
  
  
  
  
  
  
  
  
  # # *glm相关分析
  # ## covariates(所有)调整的多元logistic回归
  # original_mult_glm = ok_mult_glm(
  #   outcome = outcome,
  #   col_name_gp,
  #   covars = covars,
  #   df = df,
  #   mod_label = 'all'
  # )
  # 
  # ## 添加tbl名和对应的caption
  # add_tbl_obj(tbl_num)
  # 
  # original_mult_glm$tbl_mod %>%
  #   assign(tbl_name, ., envir = .GlobalEnv)
  # get(tbl_name)
  # 
  # paste0('Supplementary Table ', update_obj(tbl_num), '. Multivariate logistic model adjusted with all covariates for ', mortality, ' of ', cohort_attrib, ' cohort') %>%
  #   assign(tbl_cap_name, ., envir = .GlobalEnv)
  # 
  # original_mult_glm$tbl_res %>%
  #   assign(paste0('tbl_res_', update_obj(tbl_num)), ., envir = .GlobalEnv)
  # 
  # save_tbl_obj(tbl_name, tbl_cap_name, paste0('tbl_res_', update_obj(tbl_num)))
  # 
  # 
  # 
  # ## covariates(单变量logistic筛选)调整的多元logistic回归
  # original_mult_glm = ok_mult_glm(
  #   outcome = outcome,
  #   col_name_gp,
  #   covars = select_covar_glm,
  #   df = df,
  #   mod_label = 'uni'
  # )
  # 
  # ## 添加tbl名和对应的caption
  # add_tbl_obj(tbl_num)
  # 
  # original_mult_glm$tbl_mod %>%
  #   assign(tbl_name, ., envir = .GlobalEnv)
  # get(tbl_name)
  # 
  # paste0('Supplementary Table ', update_obj(tbl_num), '. Multivariate logistic model adjusted with covariates selected by uni-variable analyses for ', mortality, ' of ', cohort_attrib, ' cohort') %>%
  #   assign(tbl_cap_name, ., envir = .GlobalEnv)
  # 
  # original_mult_glm$tbl_res %>%
  #   assign(paste0('tbl_res_', update_obj(tbl_num)), ., envir = .GlobalEnv)
  # 
  # save_tbl_obj(tbl_name, tbl_cap_name, paste0('tbl_res_', update_obj(tbl_num)))
  # 
  # 
  # 
  # ## covariates(Boruta筛选)调整的多元logistic回归
  # original_mult_glm = ok_mult_glm(
  #   outcome = outcome,
  #   col_name_gp,
  #   covars = select_covar_boruta,
  #   df = df,
  #   mod_label = 'boruta'
  # )
  # 
  # ## 添加tbl名和对应的caption
  # add_tbl_obj(tbl_num)
  # 
  # original_mult_glm$tbl_mod %>%
  #   assign(tbl_name, ., envir = .GlobalEnv)
  # get(tbl_name)
  # 
  # paste0('Supplementary Table ', update_obj(tbl_num), '. Multivariate logistic model adjusted with covariates selected by Boruta algorithm for ', mortality, ' of ', cohort_attrib, ' cohort') %>%
  #   assign(tbl_cap_name, ., envir = .GlobalEnv)
  # 
  # original_mult_glm$tbl_res %>%
  #   assign(paste0('tbl_res_', update_obj(tbl_num)), ., envir = .GlobalEnv)
  # 
  # save_tbl_obj(tbl_name, tbl_cap_name, paste0('tbl_res_', update_obj(tbl_num)))
  
}



mod_res_tbl <- function(tbl_res,
                        header_line_col = "#FFFFFF",
                        tbl_header_col = "#FFFFFF",
                        # header_line_col = "#6F88C5",
                        # tbl_header_col = "#2B6CB7",
                        even_line_col = "#FFFFFF"){
  
  outcomes = c('hos_outcome', 'icu_outcome', 'day28_outcome')
  outcomes_label <- c('In-hospital mortality','ICU mortality','28-day mortality')
  
  
  ## 整合模型结果
  tbl_df_raw = lapply(tbl_res, function(i){get(as.name(i))}) %>% 
    ### \等价于function
    # lapply(\(j)mutate(j, across(where(is.numeric), as.character))) %>% 
    lapply(function(j)mutate(j, across(where(is.numeric), as.character))) %>% 
    bind_rows() %>%
    # dplyr::filter(!is.na(p.value)) %>% 
    dplyr::mutate(p = case_when(p.value == "<0.001" ~ "0.0009",
                                p.value == "<0.01" ~ "0.009",
                                p.value == "<0.05" ~ "0.049",
                                T ~ p.value), 
                  model = case_when(
                    model == "log-rank" ~ "Model 1"
                    , model == "mult cox all" ~ "Model 2"
                    , model == "mult cox uni" ~ "Model 3"
                    , model == "mult cox boruta" ~ "Model 4"
                    # , model == "mult glm all" ~ "Model 5"
                    # , model == "mult glm uni" ~ "Model 6"
                    # , model == "mult glm boruta" ~ "Model 7"
                  ),
                  res = paste0(estimate, ' (', ci, ')')) %>% 
    dplyr::mutate(p = as.numeric(p)) %>% 
    dplyr::mutate(bold = case_when(p < 0.05 ~ NA,
                                   T ~ '')) %>% 
    dplyr::mutate(p = fpv(p, eps = 0.001, equal_sign = F)) %>% 
    arrange(match(outcome, outcomes),outcome)
  
  tbl_df_wide <- tbl_df_raw %>% 
    dplyr::mutate(res = na_if(res, "NA (NA)"),
                  p = na_if(p, "NA")) %>%
    tidyr::pivot_wider(
      id_cols = c(model, label),
      names_from = outcome,
      values_from = c(p, res, bold),
      names_glue = "{.value}_{outcome}"
    ) %>%
    transmute(
      model,
      label,
      bold_hos_outcome,
      p_hos_outcome,
      res_hos_outcome,
      bold_icu_outcome,
      p_icu_outcome,
      res_icu_outcome,
      bold_day28_outcome,
      p_day28_outcome,
      res_day28_outcome
    ) %>% 
    rename_with( ~ paste0("gap", seq_along(.)), starts_with("bold_")) %>% 
    group_by(model) %>%
    mutate(model = ifelse(row_number() == 1, model, "")) %>%
    ungroup()
  
  tbl_df_attrib = tbl_df_wide %>% 
    dplyr::mutate(even_line = 1:nrow(.)) %>% 
    # %/% 是整数除法运算符,它返回商的整数部分，计算每一行所属的三行组的组号。
    # %% 是取模运算符,它返回除法的余，计算每个三行组的组号除以 2 的余数。
    dplyr::mutate(even_line = (even_line - 1) %/% 4 %% 2 == 1) 
  # add_row(p_day28_outcome = "28-day mortality", p_day90_outcome = "90-day mortality", p_icu_outcome = "ICU mortality", .before = 1) %>% 
  
  ## 根据奇偶数区别行间颜色
  even_line_loc = which(tbl_df_attrib$even_line)
  
  
  
  .thin_solid_border <- function() {
    fp_border(color = "black", style = "solid", width = 1)
  }
  
  .bold_solid_border <- function() {
    fp_border(color = "black", style = "solid", width = 2)
  }
  
  .thin_dashed_border <- function() {
    fp_border(color = "black", style = "dashed", width = 1)
  }
  
  .bold_dashed_border <- function() {
    fp_border(color = "black", style = "dashed", width = 2)
  }
  
  res_tbl = tbl_df_attrib %>% 
    dplyr::select(-c("even_line")) %>% 
    flextable %>% 
    autofit() %>% 
    flextable::bold(i = ~ (is.na(gap1)), j = c(4:5)) %>% 
    flextable::bold(i = ~ (is.na(gap2)), j = c(7:8)) %>% 
    flextable::bold(i = ~ (is.na(gap3)), j = c(10:11)) %>% 
    set_header_labels(values = list(model = 'Model',
                                    label = 'Group',
                                    gap1 = '',
                                    res_hos_outcome = 'Result',
                                    p_hos_outcome = 'p-value',
                                    gap2 = '',
                                    res_icu_outcome = 'Result',
                                    p_icu_outcome = 'p-value',
                                    gap3 = '',
                                    res_day28_outcome = 'Result',
                                    p_day28_outcome = 'p-value'
                                    
    )) %>%
    footnote(.,
             value = as_paragraph(
               c("Statistical analyses of different models with p-value < 0.05 were displayed in bold.")),
             ref_symbols = c(" "),
             part = "header",
             inline = F) %>% 
    footnote(., i = c(seq(1, 16, by = 4)), j = 1,
             value = as_paragraph(
               c("OR = Odds Ratio, HR = Hazard Ratio, CI = Confidence Interval.
                 Model 1: Log-rank model [HR (95% CI)];
                 Model 2: Cox model adjusted with all covariates [HR (95% CI)];
                 Model 3: Cox model adjusted with covariates selected by uni-variable analyses [HR (95% CI)];
                 Model 4: Cox model adjusted with covariates selected by selected by random forest algorithm [HR (95% CI)].
                 ")),
             ref_symbols = c("1"),
             part = "body",
             inline = F) %>% 
    flextable::add_header_row(., values = c(rbind("", outcomes_label)), colwidths = c(3,2,1,2,1,2), top = TRUE) %>% 
    flextable::align(align = "center", j = c(3:(ncol(.$body$dataset))), part = "all") %>%
    flextable::bold(bold = T, part = "header") %>% 
    flextable::border_remove() %>%
    flextable::hline(border = .thin_solid_border(), i = 1, j = c(4:5,7:8,10:11), part = "header") %>%
    flextable::hline_top(border = .bold_solid_border(), part = "header") %>%
    flextable::hline_top(border = .bold_solid_border(), part = "body") %>%
    flextable::hline_bottom(border = .bold_solid_border(), part = "body") %>%
    flextable::align(align = "center", j = c(4:(ncol(.$body$dataset))), part = "all") %>%
    flextable::bold(bold = T, part = "header") %>% 
    flextable::bg(i = c(1,2), bg = tbl_header_col, part = "header") %>%
    # flextable::bg(i = header_line_loc, bg = header_line_col, part = "body") %>%
    flextable::bg(i = even_line_loc, bg = even_line_col, part = "body")
}