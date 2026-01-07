with map_48h_raw as (
    select
        m.*,
        floor(time_stamp/60) as dur_h_floor
    from
        bdmcc.ts_map_na m
    left join bdmcc.bdmcc_population bp 
        using (stay_id)
    where time_stamp <= (bp.icu_los + (2 * 24 * 60))
)

select * from map_48h_raw;
