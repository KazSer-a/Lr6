INSERT INTO matings (sow_id, boar_id, technician_id, mated_on)
SELECT s.id, b.id, t.id, $4::date
FROM pigs s
CROSS JOIN pigs b
CROSS JOIN staff t
WHERE s.tag = $1 AND s.sex = 'F'
  AND b.tag = $2 AND b.sex = 'M'
  AND t.id = $3::integer
  AND $4::date > greatest(s.born_on, b.born_on)
RETURNING id AS "Номер случки";
