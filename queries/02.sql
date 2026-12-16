SELECT p.tag AS "Бирка", breed.name AS "Порода", p.born_on AS "Рождение",
       mother.tag AS "Мать", father.tag AS "Отец"
FROM pigs p
JOIN breeds breed ON breed.id = p.breed_id
LEFT JOIN litters l ON l.id = p.origin_litter_id
LEFT JOIN matings m ON m.id = l.mating_id
LEFT JOIN pigs mother ON mother.id = m.sow_id
LEFT JOIN pigs father ON father.id = m.boar_id
WHERE p.tag = $1;
