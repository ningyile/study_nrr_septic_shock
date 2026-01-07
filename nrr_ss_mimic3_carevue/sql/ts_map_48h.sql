with map_48h_raw as (
    select
        m.*,
        floor((extract(epoch from (time_stamp - intime))/3600)) as dur_h_floor
    from
        bdmcc.ts_map_na m
    left join bdmcc.bdmcc_population bp 
        using (icustay_id)
    where time_stamp <= (bp.intime + interval '2 day')
)

select * from map_48h_raw;