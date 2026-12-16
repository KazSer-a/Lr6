SELECT t.id AS "ID", t.full_name AS "Оператор",
       count(m.id) AS "Случек за период"
FROM staff t
LEFT JOIN matings m ON m.technician_id = t.id
                  AND m.mated_on BETWEEN $1::date AND $2::date
WHERE $1::date <= $2::date
GROUP BY t.id, t.full_name
ORDER BY count(m.id) DESC, t.id;
