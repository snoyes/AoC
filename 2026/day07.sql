use aoc;
drop table if exists matrix, symbols, day07;
create table if not exists symbols (id int unsigned auto_increment key, symbol varchar(20), unique(symbol));
create table if not exists matrix (r int unsigned, c int unsigned, value double, unique(r, c), index(c));
create table day07 (
	id serial, 
	data text, 
	symbol varchar(20), 
	position_x int, 
	position_y int, 
	offset_x int, 
	offset_y int, 
	offsetsymbol varchar(20), 
	betweenA varchar(20), 
	betweenB varchar(20)
);
-- load data local infile 'day07_example.txt' into table day07 (data);
load data local infile 'day07.txt' into table day07 (data);
update day07 set symbol = concat(substring_index(data, ' is ', 1));
update day07 set 
	offset_x = substring_index(substring_index(data, ' is ', -1), ',', 1),
	offset_y = substring_index(substring_index(substring_index(data, ' is ', -1), ',', -1), ' ', 1),
	offsetsymbol = substring_index(data, ' from ', -1)
where locate(' from ', data) > 0;
update day07 set
	betweenA = substring_index(substring_index(data, ' between ', -1), ' and ', 1),
	betweenB = substring_index(substring_index(data, ' between ', -1), ' and ', -1)
where locate(' between ', data) > 0;
update day07 set
	position_x = substring_index(substring_index(data, ' is at ', -1), ',', 1),
	position_y = substring_index(substring_index(data, ' is at ', -1), ',', -1)
where locate(' from ', data) = 0 and locate (' between ', data) = 0;

insert into symbols (symbol)
	select symbol from day07 
	union select offsetsymbol from day07 
	union select betweenA from day07 
	union select betweenB from day07 
	union select 'ANSWER'
;

insert into matrix select day07.id, symbols.id, 1 from day07 join symbols on day07.symbol = symbols.symbol;
insert into matrix select day07.id, symbols.id, position_x from day07 join symbols on symbols.symbol = 'ANSWER' where position_x is not null;
insert into matrix select day07.id, symbols.id, offset_x from day07 join symbols on symbols.symbol = 'ANSWER' where offsetsymbol is not null;
insert into matrix select day07.id, symbols.id, -1 from day07 join symbols on day07.offsetsymbol = symbols.symbol where offsetsymbol is not null;
insert into matrix select day07.id, symbols.id, -0.5 from day07 join symbols on day07.betweenA = symbols.symbol where betweenA is not null;
insert into matrix select day07.id, symbols.id, -0.5 from day07 join symbols on day07.betweenB = symbols.symbol where betweenA is not null;
insert ignore into matrix select distinct r, id, 0 from matrix join symbols where symbol = 'ANSWER';


drop procedure if exists gauss;
delimiter //
create procedure gauss ()
begin
	create temporary table solved (id int unsigned);
	set @n := 1;
	while @n < (select max(c) from matrix)
		do
			-- if this row/column is 0, try to swap rows
			set @zeroinrow = 1;
			select value = 0 into @zeroinrow from matrix where r = @n and c = @n;
			select min(r) into @availablerow from matrix where r not in (select id from solved) and c = @n and value != 0;
			update matrix set r = null where @zeroinrow and @availablerow is not null and r = @n;
			update matrix set r = @n where @zeroinrow and @availablerow is not null and r = @availablerow;
			update matrix set r = @availablerow where @zeroinrow and @availablerow is not null and r is null;

			-- if this row/column is not 0, divide to make it 1, then subtract from other rows to make them 0 in this column.
			set @zeroinrow = 1;
			select value = 0 into @zeroinrow from matrix where r = @n and c = @n;
			insert into solved select @n from dual where not @zeroinrow;
			update matrix m join matrix m2 on m.r = @n and m.r = m2.r and m2.c = @n and m2.value != 0 
				set m.value = m.value / m2.value where not @zeroinrow;
			insert into matrix select findrow.r, origin.c, 0 - (origin.value * findrow.value)
				from matrix origin 
				join matrix findrow on findrow.r != @n and findrow.c = @n and findrow.value != 0
				where not @zeroinrow and origin.r = @n and origin.value != 0 
				on duplicate key update value = matrix.value + values(value);
			set @n := @n + 1;
	end while; 
end//
delimiter ;

call gauss();

select value as part1 from matrix join symbols on matrix.r = symbols.id where symbol = 'SHOVEL' and value not in (0, 1);
select value as part2 from matrix join symbols on matrix.r = symbols.id where symbol = 'X' and value not in (0, 1);
