-- 生成研究队列筛选所需要的全部标签
with fc as (
    select
        *
    from
        flowchart
)

select
    *
from
    fc
where
    -- 排除非脓毒性休克患者（脓毒症+24小时内启动nes药物）
    -- (crtr_sepsis3 = 1 or icd_ss = 1)
    (crtr_sepsis3 = 1)
    
    and init_nes_tag = 'Y'
    
    -- 入ICU时长大于24h
    and icu_los > 24
    
    -- 年龄大于等于18
    and age >= 18

    -- 剔除没有诊断编码信息的患者
    and icd_avail_tag = 1

    -- 院外死亡数据显著错误(比入ICU时间还早，导致生存时长surv_h出现负值)
    and (surv_h > 0 or surv_h is null)

order by 
    icustay_id;

