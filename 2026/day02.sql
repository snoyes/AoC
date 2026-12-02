drop table if exists day02;
create table `day02` (`c` char(1) character set latin1);
insert into day02 values ('r');
load data local infile 'day02.txt' into table day02 fields terminated by '' lines terminated by '';
delete from day02 where c = '\n';

with recursive
	num (n) as (select 1 union all select n + 1 from num where n < 6),
  src as (select n, mid('roygbv', n, 1) c from num),
  pairs as (select c, lag(c, 1) over () d from day02) 
select sum((src1.n - src2.n + 5) % 6 + 1) part1
from pairs 
join src src1 on pairs.c = src1.c 
join src src2 on pairs.d = src2.c;

with recursive
	num (n) as (select 1 union all select n + 1 from num where n < 6),
  src as (select n, mid('roygbv', n, 1) c from num),
  src_sorted as (select n, mid('rvbgyo', n, 1) c from num),
  pairs as (select c, lag(c, 1) over (order by src_sorted.n) d from day02 join src_sorted using (c) order by src_sorted.n) 
select sum((src1.n - src2.n + 5) % 6 + 1) part2
from pairs 
join src src1 on pairs.c = src1.c 
join src src2 on pairs.d = src2.c;
