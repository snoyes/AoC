USE aoc;
drop table if exists matrix, symbols;
create table if not exists symbols (id int unsigned auto_increment, symbol varchar(10), unique(id), unique(symbol));
create table if not exists matrix (r int unsigned, c int unsigned, value double, unique(r, c), index(r, value));

insert into symbols (symbol) values ('ANSWER');

drop table if exists data;
create table data (data varchar(100));
delimiter //
create trigger d_ai after insert on data for each row
begin
	SELECT COALESCE(MAX(r), 0) + 1 INTO @row FROM matrix;
	SET @symbol = TRIM('\r' FROM SUBSTRING_INDEX(NEW.data, ' is ', 1));
	INSERT INTO symbols (symbol) VALUES (@symbol) ON DUPLICATE KEY UPDATE id = LAST_INSERT_ID(id);
	INSERT INTO matrix VALUES (@row, LAST_INSERT_ID(), 1);
	IF LOCATE(' between ', NEW.data) > 0 THEN 
		SET @symbol = TRIM('\r' FROM SUBSTRING_INDEX(SUBSTRING_INDEX(NEW.data, ' between ', -1), ' and ', 1));
		INSERT INTO symbols (symbol) VALUES (@symbol) ON DUPLICATE KEY UPDATE id = LAST_INSERT_ID(id);
		INSERT INTO matrix VALUES (@row, LAST_INSERT_ID(), -0.5);

		SET @symbol = TRIM('\r' FROM SUBSTRING_INDEX(SUBSTRING_INDEX(NEW.data, ' between ', -1), ' and ', -1));
		INSERT INTO symbols (symbol) VALUES (@symbol) ON DUPLICATE KEY UPDATE id = LAST_INSERT_ID(id);
		INSERT INTO matrix VALUES (@row, LAST_INSERT_ID(), -0.5);
	ELSEIF LOCATE(' from ', NEW.data) > 0 THEN
		SET @symbol = TRIM('\r' FROM SUBSTRING_INDEX(NEW.data, ' from ', -1));
		INSERT INTO symbols (symbol) VALUES (@symbol) ON DUPLICATE KEY UPDATE id = LAST_INSERT_ID(id);
		INSERT INTO matrix VALUES (@row, LAST_INSERT_ID(), -1);
		-- for x
		SET @value = SUBSTRING_INDEX(SUBSTRING_INDEX(NEW.data, ' is ', -1), ',', 1);
		-- for y
		-- SET @value = SUBSTRING_INDEX(SUBSTRING_INDEX(SUBSTRING_INDEX(NEW.data, ' is ', -1), ',', -1), ' ', 1);
		INSERT INTO matrix VALUES (@row, 1, @value);
	ELSE
		-- for x
		SET @value = SUBSTRING_INDEX(SUBSTRING_INDEX(NEW.data, ' is at ', -1), ',', 1);
		-- for y
		-- SET @value = SUBSTRING_INDEX(SUBSTRING_INDEX(NEW.data, ' is at ', -1), ',', -1);
		INSERT INTO matrix VALUES (@row, 1, @value);
END IF;
end//
delimiter ;
-- load data local infile 'day07_example.txt' into table data lines terminated by '\r\n';
load data local infile 'day07.txt' into table data lines terminated by '\n';
update matrix join symbols on matrix.c = symbols.id set c = 2000 where symbol = 'ANSWER';
update symbols set id = 2000 where symbol = 'ANSWER';
alter table symbols modify id int unsigned;
alter table symbols add column m int unsigned auto_increment first, add index(m);
alter table matrix add foreign key (c) references symbols (id) on update cascade on delete cascade;
update symbols set id = m order by m;
alter table symbols drop column m;

insert ignore into matrix select distinct r, id, 0 from matrix join symbols where symbol = 'ANSWER';

-- select r, c, symbol, value from matrix join symbols on matrix.c = symbols.id order by r, c;

drop procedure if exists gauss;
delimiter //
create procedure gauss ()
begin
	create temporary table solved (id int unsigned);
	set @n := 1;
	-- while @n < (select max(r) from matrix) and exists (select * from matrix where r = 1 and c > 1 and c < (select max(c) from matrix) and value != 0)
	while @n < (select max(c) from matrix)
		do
			set @zeroInRow = 1;
			-- SELECT @n;
			-- select r, c, symbol, value from matrix join symbols on matrix.c = symbols.id where r = @n order by r, c;

			SELECT value = 0 INTO @zeroInRow FROM matrix WHERE r = @n AND c = @n;
			SELECT MIN(r) INTO @availableRow FROM matrix WHERE r not in (select id from solved) AND c = @n AND value != 0;
			-- select @zeroInRow, @availableRow;
			if coalesce(@zeroInRow, 1) = 1 and @availableRow is not null then 
				update matrix set r = null where r = @n;
				update matrix set r = @n where r = @availableRow;
				update matrix set r = @availableRow where r IS NULL;
				-- select 'switched rows' as msg;
				-- select r, c, symbol, value from matrix join symbols on matrix.c = symbols.id order by r, c;
			end if;
			set @zeroInRow = 1;
			SELECT value = 0 INTO @zeroInRow FROM matrix WHERE r = @n AND c = @n;
			if @zeroInRow != 1 then
				-- select concat('solving for row, ', @n) as msg;
				insert into solved values (@n);
				-- set this row to 1 by dividing this whole row by this column's value
				update matrix m join matrix m2 on m.r = @n and m.r = m2.r and m2.c = @n and m2.value != 0 set m.value = m.value / m2.value;
				-- select 'after division' as msg;
				-- select r, c, symbol, value from matrix join symbols on matrix.c = symbols.id order by r, c;

				insert into matrix select findrow.r, origin.c, 0 - (origin.value * findrow.value)
				from matrix origin 
				join matrix findrow on
				findrow.r != @n
				and findrow.c = @n
				and findrow.value != 0
				where
				origin.r = @n
				and origin.value != 0 
				on duplicate key update value = matrix.value - origin.value * findrow.value;
				-- select 'after subtraction' as msg;
				-- select r, c, symbol, value from matrix join symbols on matrix.c = symbols.id order by r, c;
				-- update matrix m join matrix m2 on m2.r = m.r and m2.c = @n join matrix o on o.r = @n and m.r != o.r and m.c = o.c and o.value != 0 set m.value = m.value - m2.value * o.value;
			elseif @n in (select c from matrix where r = 1 and value != 0) then
				select concat('a problem, ', @n, ' does not seem solvable');
			end if;
			set @n := @n + 1;
end while; 
-- select * From solved;
end//
delimiter ;
call gauss();
-- select r, c, symbol, value from matrix join symbols on matrix.c = symbols.id order by r, c;
-- select * from symbols where symbol = 'SHOVEL';
select 1 as part;
select * from matrix where r = (select id from symbols where symbol = 'SHOVEL') and value not in (0, 1) order by c;
-- select * from matrix where r = (select id from symbols where symbol = 'SHOVEL') order by c;
select 'part 2';
select * from matrix where r = (select id from symbols where symbol = 'X') and value not in (0, 1) order by c;
