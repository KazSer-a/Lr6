INSERT INTO litters (mating_id, farrowed_on, live_born, stillborn)
SELECT m.id, $2::date, $3::smallint, $4::smallint
FROM matings m
WHERE m.id = $1::integer AND $2::date > m.mated_on
RETURNING id AS "Номер помёта";
