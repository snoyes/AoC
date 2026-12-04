use aoc;
drop table if exists day04;
create table `day04` (
  id serial,
  line int,
  col int,
  `c` char(1) character set latin1,
  index(c)
);
load data local infile 'day04.txt' into table day04 fields terminated by '' lines terminated by '' (c);

-- For Windows
delete from day04 where c = '\r';

-- Number groups to match the original input line number
update day04 join (select id, sum(c = '\n') over (order by id rows unbounded preceding) as newg from day04) dt using (id) set line = newg;

delete from day04 where c = '\n';

-- Make the ids continguous
update day04 join (select id, row_number() over (order by id) as newid, row_number() over (partition by line order by id) newcol from day04) dt using (id) set id = newid, col = newcol;

with recursive 
    num (instructionLength) as (select 1 union all select instructionLength + 1 from num where instructionLength < 10), 
    countMods as (
        select instructionLength, line, count(distinct c) uniqueChars 
        from num 
        join day04
        where c != '?'
        group by line, instructionLength, mod(col, instructionLength)
    ), 
    validLengths as (select line, instructionLength from countMods group by line, instructionLength having max(uniqueChars) = 1), 
    minLength as (select line, min(instructionLength) mn from validLengths group by line)
select sum(mn - 1) + (select count(distinct line) from day04) as part1 from minLength;


set cte_max_recursion_depth=2000;

-- Assume that the single long instruction is not entirely '?'
with recursive 
    num (instructionLength) as (select 1 union all select instructionLength + 1 from num where instructionLength < 2000), 
    countMods as (
        select instructionLength, count(distinct c) uniqueChars
        from num
        join day04
        where c != '?'
        group by instructionLength, mod(id, instructionLength)
    )
select instructionLength as part2 from countMods group by instructionLength having max(uniqueChars) = 1 limit 1;
