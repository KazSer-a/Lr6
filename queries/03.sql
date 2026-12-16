SELECT m.id AS "Случка", m.mated_on AS "Дата случки",
       b.tag AS "Хряк", t.full_name AS "Оператор",
       l.farrowed_on AS "Дата опороса", l.live_born AS "Живых"
FROM matings m
JOIN pigs s ON s.id = m.sow_id
JOIN pigs b ON b.id = m.boar_id
JOIN staff t ON t.id = m.technician_id
LEFT JOIN litters l ON l.mating_id = m.id
WHERE s.tag = $1
ORDER BY m.mated_on DESC;
