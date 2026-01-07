with init_h_vaso as (
    select 
        distinct 
        stay_id,
        intime,
        init_h_avp,
        init_h_da,
        init_h_epi,
        init_h_ne,
        init_h_pe,
        init_h_aii
    from 
        bdmcc.rt_vaso_aligned rva 
)

, init_h_nes as (
    select 
        stay_id,
        least(init_h_avp,init_h_da,init_h_epi,init_h_ne,init_h_pe,init_h_aii) as init_h_nes
    from 
        init_h_vaso
)

, init_nes_tag as (
    select
        *,
        'Y' as init_nes_tag
    from
        init_h_nes
    where
        init_h_nes < 24
)

, nes as (
    select
        i.*,
        t.dur_h_floor,
        t.twa_nes_2023,
        t.nm_ratio
    from
        init_nes_tag i
    natural left join twa_nee_map t
)

, nrr as (
    select
        stay_id,
        init_h_nes,
        init_nes_tag,
        max(case when dur_h_floor between 0 and 23 then twa_nes_2023 else null end) as nes_24h,
        max(case when dur_h_floor between 24 and 47 then twa_nes_2023 else null end) as nes_48h,
        max(case when dur_h_floor between 0 and 23 then nm_ratio else null end) as nm_ratio_24h,
        max(case when dur_h_floor between 24 and 47 then nm_ratio else null end) as nm_ratio_48h
    from 
        nes
    group by
        stay_id,
        init_h_nes,
        init_nes_tag
)

select 
    *,
    round((100 * (nes_24h - nes_48h)/nes_24h), 2) as nrr,
    round((100 * (nm_ratio_24h - nm_ratio_48h)/nm_ratio_24h), 2) as nmrr
from 
    nrr;


