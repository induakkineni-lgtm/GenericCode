## create table 
CREATE TABLE ticketsystem (
    id BIGSERIAL,
    ticket_id UUID not null default uuid_generate_v4(),
    count int,
    travel_dt timestamptz NOT NULL,
    created_at timestamptz NOT NULL
);


## create index
create index ticsys_tradt_idx on ticketsystem(travel_dt);

## generate insert data

Save the following code as timesys.sql

do
$$
declare
  i record;
  query text ;
  v_created_at timestamptz;
  v_travel_dt timestamptz;
  v_count integer;
  dt record;
begin
	FOR dt IN SELECT generate_series('2021-01-01 0:00'::timestamptz, '2021-01-03 23:59:50'::timestamptz, '5 seconds'::interval) LOOP
query := 'insert into ticketsystem(created_at, travel_dt, count) values ';
select dt.generate_series as crdt, dt.generate_series + (random() * '30 days'::interval) as trdt, floor(random() * 10 +1)::int as cnt  into v_created_at, v_travel_dt, v_count;
query:= query ||format('(''%s'', ''%s'', ''%s'');',v_created_at,v_travel_dt,v_count);
--RAISE NOTICE 'Processing date: % , %, %, %', dt, v_created_at, v_travel_dt, v_count;
RAISE NOTICE '%',query;
end loop;
end;
$$;


$ export PGPASSWORD=<userpassword>
$ psql -h 10.3.3.3 -U postgres -d testdb -f timesys.sql 2>timesysins.sql

## to insert the rows into the table in the DBTM primary instance 

$ psql -h 10.3.3.3 -U postgres -d testdb -f timesysins.sql


## remove additional characters from the file
$ sed -i 's/^.*\(insert)/)\1/' timesysins.sql 

/mnt/disks/data/workloadcapture$ sed -i 's/^.*insert/\1/' timesysins.sql 

sed -i 's/^.*insert/\1/' timesysins.sql 

## at this point the data will be in the order of id 

select id, travel_dt from ticketsystem;

## cluster the table based on the travel date

cluster ticketsystem using ticsys_tradt_idx;

## select the data, and the data will be ordered by travel date
select id, travel_dt from ticketsystem;

