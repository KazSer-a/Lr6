SELECT m.id AS "Случка", p.tag AS "Свиноматка",
       m.mated_on AS "Дата случки"
FROM matings m
JOIN pigs p ON p.id = m.sow_id
WHERE NOT EXISTS (SELECT 1 FROM litters l WHERE l.mating_id = m.id)
ORDER BY m.mated_on, m.id;
