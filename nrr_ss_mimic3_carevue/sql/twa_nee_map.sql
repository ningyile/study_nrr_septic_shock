with map_48h_raw as (
    select
        *,
        tsrange(time_stamp, lead(time_stamp) over (partition by icustay_id order by time_stamp)) as time_range,
        time_stamp as starttime,
        lead(time_stamp) over (partition by icustay_id order by time_stamp) as endtime
    from
        ts_map_48h_impute
)

, ts_map_48h as (
    select 
        icustay_id,
        dur_h_floor,
        -- time_range,
        map,
        extract(epoch from endtime - starttime)::numeric / 3600 as twa_weight
    from 
        map_48h_raw
    where 
        endtime is not null
)

, twa_map_48h as (
    select
        icustay_id,
        dur_h_floor,
        round((sum(map * twa_weight)/ sum(twa_weight))::numeric, 0) as twa_map
    from
        ts_map_48h
    group by
        icustay_id,
        dur_h_floor
)

select
    n.*,
    m.twa_map,
    twa_nes_2023/twa_map as nm_ratio
from
    twa_map_48h m
full join bdmcc.res_1h_vis_nes_aligned n
	using (icustay_id, dur_h_floor)
order by
    icustay_id,
    dur_h_floor;