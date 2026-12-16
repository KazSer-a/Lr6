SELECT p.tag AS "Бирка", b.name AS "Порода",
       CASE p.sex WHEN 'F' THEN 'Самка' ELSE 'Самец' END AS "Пол",
       p.born_on AS "Дата рождения"
FROM pigs p
JOIN breeds b ON b.id = p.breed_id
ORDER BY p.tag;
