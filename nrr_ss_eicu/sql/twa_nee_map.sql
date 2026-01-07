with map_48h_raw as (
    select
        *,
        numrange(time_stamp::numeric, lead(time_stamp) over (partition by stay_id order by time_stamp)::numeric) as time_range,
        time_stamp as starttime,
        lead(time_stamp) over (partition by stay_id order by time_stamp) as endtime
    from
        ts_map_48h_impute
)

, ts_map_48h as (
    select 
        stay_id,
        dur_h_floor,
        -- time_range,
        map,
        (endtime - starttime)::numeric / 60 as twa_weight
    from 
        map_48h_raw
    where 
        endtime is not null
)

, twa_map_48h as (
    select
        stay_id,
        dur_h_floor,
        round((sum(map * twa_weight)/ sum(twa_weight))::numeric, 0) as twa_map
    from
        ts_map_48h
    group by
        stay_id,
        dur_h_floor
)

select
    n.*,
    m.twa_map,
    twa_nes_2023/twa_map as nm_ratio
from
    twa_map_48h m
full join bdmcc.res_1h_vis_nes_aligned n
    using (stay_id, dur_h_floor)
order by
    stay_id,
    dur_h_floor;