-- https://ccforum.biomedcentral.com/articles/10.1186/s13054-023-04587-3
with infection_cat_raw as (
    select
        patientunitstayid as stay_id,
        max(case 
                when icd9_code in ('010','011','012','0310','481','482','485','486') or icd9_code in ('A157','A156','A155','A154','A158','A310','A311','A312','A318','A319','J13','J181','J150','J151','J14','J154','J153','J1520','J15211','J15212','J1529','J158','J155','J156','A481','J180','J189') then 1 
                else 0 end) as lung_infection,
        max(case 
                when icd9_code in ('00845','567','56983') or icd9_code in ('A0471','A0472','K67','K658','K650','K651','K652','K650','K6812','K6819','K689','K653','K654','K658','K631') then 1 
                else 0 end) as peritoneal_infection,
        max(case 
                when icd9_code in ('003','014','540','541','542','56201','56203','56211','56213','566','5695','5720','5721','5750') or icd9_code in ('A020','A0220','A0229','A028','A029','A1831','A1832','A1839','K352','K353','K3580','K3589','K37','K36','K5712','K5713','K5732','K5733','K610','K611','K613','K630','K750','K751','K810') then 1 
                else 0 end) as abdominal_infection,
        max(case 
                when icd9_code in ('016','098','590','597','5990','601','614','615','616') or icd9_code in ('A1811','A1810','A1812','A1813','A1815','A1814','A1817','A1816','A1818','A5400','A5429','A5401','A5422','A5423','A5403','A5424','A5421','A5442','N110','N151','N340','N341','N342','N343','N390','N410','N411','N412','N413','N51','N414','N418','N419','N7001','N7002','N7003','N7011','N7012','N7013','N7091','N7092','N7093','N730','N731','N732','N733','N736','N734','N738','N739','N710','N711','N719','N72','N760','N761','N762','N763','N771','N750','N751','N764','N766','N770','N7681','N759','N765','N7689') then 1 
                else 0 end) as genitourinary_infection
    from
        icd
    group by
        patientunitstayid

        union

    select
        patientunitstayid as stay_id,
        max(case when dx_title ~* 'pneumonia|lung abscess' then 1 else 0 end) as lung_infection,
        max(case when dx_title ~* 'peritonitis|peritoneum|peritoneal abscess' then 1 else 0 end) as peritoneal_infection,
        max(case when dx_title ~* 'appendicitis|Acute cholecystitis|Cholangitis|abdominal abscess|renal abscess|perinephric abscess|pelvic abscess' then 1 else 0 end) as abdominal_infection,
        max(case when dx_title ~* 'acute pyelonephritis|urethritis|renal abscess|perinephric abscess|urinary tract infection|infection of lower genitourinary' then 1 else 0 end) as genitourinary_infection
    from
        dx
    group by
        patientunitstayid
)

-- Infection category
, infection_cat as (
    select 
        bp.stay_id,
        coalesce(max(lung_infection), 0) as lung_infection,
        coalesce(max(peritoneal_infection), 0) as peritoneal_infection,
        coalesce(max(abdominal_infection), 0) as abdominal_infection,
        coalesce(max(genitourinary_infection), 0) as genitourinary_infection
    from 
        bdmcc_population bp
    natural left join infection_cat_raw
    group by
        stay_id
)

-- Glucocorticoids: 氢化可的松Hydrocortisone\甲强龙Methylprednisolon\地米Dexamethasone
, gc_raw as (
    select
        patientunitstayid as stay_id,
        numrange(drugoffset, drugoffset, '[]') as num_range,
        case
            when drugname ~* '^Hydrocortisone' then 'hct'
            when drugname ~* '^Methylprednisolone' then 'mps'
            when drugname ~* '^Dexamethasone' then 'dxm'
            else null
        end as gc_tag
    from
        eicu_icu.admissiondrug
    where
        drugname ~* '^Hydrocortisone|^Methylprednisolone|^Dexamethasone' 
        and writtenineicu = 'True'

        union 

    select
        patientunitstayid as stay_id,
        numrange(infusionoffset, infusionoffset, '[]') as num_range,
        case
            when drugname ~* '^Hydrocortisone' then 'hct'
            when drugname ~* '^Methylprednisolone' then 'mps'
            when drugname ~* '^Dexamethasone' then 'dxm'
            else null
        end as gc_tag
    from
        eicu_icu.infusiondrug
    where
        drugname ~* '^Hydrocortisone|^Methylprednisolone|^Dexamethasone' 
        and drugrate !~* 'Documentation|ERROR|UD|Time Correction|OFF|mcg|br' and drugrate != ''

        union 

    select
        patientunitstayid as stay_id,
        numrange(drugstartoffset, drugstopoffset) as num_range,
        case
            when drugname ~* '^Hydrocortisone' then 'hct'
            when drugname ~* '^Methylprednisolone' then 'mps'
            when drugname ~* '^Dexamethasone' then 'dxm'
            else null
        end as gc_tag
    from
        eicu_icu.medication
    where
        drugname ~* '^Hydrocortisone|^Methylprednisolone|^Dexamethasone' 
        and drugordercancelled = 'No' and drugstartoffset < drugstopoffset
)

, gc as (
    select
        bp.stay_id,
        max(case 
                when g.num_range && numrange(0, 2*60*24) then 1
                else 0
            end) as drug_48h_gc_tag,
        max(case 
                when h.num_range && numrange(0, 2*60*24) then 1
                else 0
            end) as drug_48h_hct_tag,
        max(case 
                when m.num_range && numrange(0, 2*60*24) then 1
                else 0
            end) as drug_48h_mps_tag,
        max(case 
                when d.num_range && numrange(0, 2*60*24) then 1
                else 0
            end) as drug_48h_dxm_tag
    from
        bdmcc.bdmcc_population bp
    left join gc_raw g
        using (stay_id)
    left join (select * from gc_raw where gc_tag = 'hct') h
        using (stay_id)
    left join (select * from gc_raw where gc_tag = 'mps') m
        using (stay_id)
    left join (select * from gc_raw where gc_tag = 'dxm') d
        using (stay_id)
    group by
        bp.stay_id
)

select 
    *
from 
    bdmcc.bdmcc_population_48h bp
natural left join infection_cat
natural left join gc
natural left join nrr;