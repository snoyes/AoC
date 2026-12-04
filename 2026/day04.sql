use aoc;
drop table if exists day04;
create table day04 (
  id serial,
  line int,
  col int,
  c char(1) character set latin1,
  index(c)
);
load data local infile 'day04.txt' into table day04 fields terminated by '' lines terminated by '' (c);

-- For Windows
delete from day04 where c = '\r';

-- Number groups to match the original input line number
update day04 join (select id, sum(c = '\n') over (order by id rows unbounded preceding) as newg from day04) dt using (id) set line = newg;

delete from day04 where c = '\n';

-- Make the ids continguous
update day04 
join (select id, row_number() over (order by id) as newid, row_number() over (partition by line order by id) newcol from day04) dt using (id) 
set id = newid, col = newcol;

-- Every line requires at least one instruction, even straight '?'s.
select count(distinct line) from day04 into @lineCount;

-- Delete extraneous rows
delete from day04 where c = '?';

-- Part 1:
-- Find the smallest divisor N such that x % N != y % N, where x and y are the positions of different characters
with recursive 
    num (instructionLength) as (select 1 union all select instructionLength + 1 from num where instructionLength < 10), 
    countMods as (
        select instructionLength, line, count(distinct c) uniqueChars 
        from num 
        join day04
        group by line, instructionLength, mod(col, instructionLength)
    ), 
    validLengths as (select line, instructionLength from countMods group by line, instructionLength having max(uniqueChars) = 1), 
    minLength as (select line, min(instructionLength) mn from validLengths group by line)
select sum(mn - 1) + @lineCount as part1 from minLength; -- rows with only '?' have been completely eliminated, so add those back in

-- Part 2:
-- Find distance between each pair of different characters.
-- Find the smallest value which is not any of those distances.
with pd as (
	select distinct greatest(a.id, b.id) - least(a.id, b.id) as d
	from day04 a join day04 b on a.c < b.c
)
select a1.d + 1 as part2 
from pd a1 left join pd a2 on a1.d + 1 = a2.d 
where a2.d is null 
order by a1.d limit 1;

-- Part 2:
-- This approach is the same as part 1, just using the global id instead of the per-line column number.
set cte_max_recursion_depth=2000;

-- Assume that the single long instruction is not entirely '?', so no need to adjust the count as in part 1.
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
