SELECT b.name AS "Порода", count(p.id) AS "Всего",
       count(*) FILTER (WHERE p.sex = 'F') AS "Самок",
       count(*) FILTER (WHERE p.sex = 'M') AS "Самцов"
FROM pigs p
RIGHT JOIN breeds b ON b.id = p.breed_id
GROUP BY b.id, b.name
ORDER BY b.name;
