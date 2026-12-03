DROP TABLE IF EXISTS day03;
CREATE TABLE day03 (id serial, tree char(1) charset latin1, r int, c int, index(r, c), index(c, r));

-- Read and parse the input
LOAD DATA LOCAL INFILE 'day03.txt' INTO TABLE day03 FIELDS TERMINATED BY '' LINES TERMINATED BY '' (tree);
SELECT id INTO @width FROM day03 WHERE tree = '\n' ORDER BY id LIMIT 1;
DELETE FROM day03 WHERE tree != '#';
UPDATE day03 SET r = FLOOR(id / @width), c = MOD(id, @width);

-- aligned squares
select count(*) as part1
from day03 as tl
join day03 as tr ON tr.r = tl.r AND tr.c < tl.c
join day03 as bl ON bl.c = tl.c AND bl.r = tl.r + tr.c - tl.c
join day03 as br ON br.c = tr.c AND br.r = bl.r;

-- nonaligned squares
select count(*) as part2
from day03 as tl
join day03 as tr ON tr.r >= tl.r AND tr.c > tl.c
join day03 as bl ON bl.c = tl.c - (tr.r - tl.r) AND bl.r = tl.r + (tr.c - tl.c)
join day03 as br on br.r = bl.r + (tr.r - tl.r) and br.c = tr.c - (tr.r - tl.r);
