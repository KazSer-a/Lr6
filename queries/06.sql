SELECT s.tag AS "Свиноматка", count(*) AS "Опоросов",
       sum(l.live_born) AS "Живых всего",
       round(avg(l.live_born), 2) AS "В среднем"
FROM litters l
JOIN matings m ON m.id = l.mating_id
JOIN pigs s ON s.id = m.sow_id
GROUP BY s.id, s.tag
HAVING count(*) >= $1::integer
ORDER BY sum(l.live_born) DESC, s.tag;
