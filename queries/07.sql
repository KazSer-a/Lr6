INSERT INTO pigs (tag, breed_id, sex, born_on, origin_litter_id)
SELECT $1, b.id, upper($3), $4::date, l.id
FROM breeds b
LEFT JOIN litters l ON l.id = nullif($5, '')::integer
WHERE b.name = $2
  AND upper($3) IN ('F', 'M')
  AND ($5 = '' OR l.farrowed_on = $4::date)
RETURNING tag AS "Бирка";
