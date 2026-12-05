drop table if exists day05;
create table day05 (
	button varchar(20),
	find varchar(4) default '0',
	repl varchar(4) default '0',
	base int default 10,
	multiplicand int default 1,
	divisor int default 1,
	addend int default 0
);

load data local infile 'day05.txt' into table day05 lines starting by '[' terminated by ']' (button);

delete from day05 where button in ('\r', '\n', '\r\n');

update day05 set base = '8' where button = 'oct';
update day05 set divisor = 10 where button = 'bksp';
update day05 set multiplicand = substring_index(button, '*', -1) where button like '*%';
update day05 set divisor = substring_index(button, '/', -1) where button like '/%';
update day05 set multiplicand = 10, addend = button where button rlike '^[0-9]*$';
update day05 set 
	find = substring_index(button, '->', 1),
	repl = substring_index(button, '->', -1)
where button like '%->%';

with recursive cte (result, presses) as (
	select 0, 0
	union distinct
	select cast( replace( conv(result, 10, base), find, repl) as unsigned) * multiplicand div divisor + addend,
	presses + 1
	from cte join day05
	where presses < 3
)
select sum(distinct result) as part1 from cte;

with recursive cte (result) as (
	select 0
	union distinct
	select cast( replace( conv(result, 10, base), find, repl) as unsigned) * multiplicand div divisor + addend
	from cte join day05
	where cast( replace( conv(result, 10, base), find, repl) as unsigned) * multiplicand div divisor + addend < 10000
)
select sum(result) as part2 from cte;
