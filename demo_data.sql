BEGIN;

INSERT INTO breeds (name) VALUES
    ('Крупная белая'), ('Ландрас'), ('Дюрок'), ('Пьетрен');

INSERT INTO staff (full_name) VALUES
    ('Иванова Анна Викторовна'), ('Петров Олег Игоревич'),
    ('Соколова Мария Павловна');

INSERT INTO pigs (tag, breed_id, sex, born_on)
SELECT v.tag, b.id, v.sex, v.born_on::date
FROM (VALUES
    ('S-101', 'Крупная белая', 'F', '2023-02-13'),
    ('S-102', 'Крупная белая', 'F', '2023-05-22'),
    ('S-103', 'Ландрас', 'F', '2023-07-14'),
    ('S-104', 'Дюрок', 'F', '2024-01-17'),
    ('B-201', 'Крупная белая', 'M', '2022-10-04'),
    ('B-202', 'Ландрас', 'M', '2022-11-18'),
    ('B-203', 'Дюрок', 'M', '2023-04-06')
) AS v(tag, breed, sex, born_on)
JOIN breeds b ON b.name = v.breed;

INSERT INTO matings (sow_id, boar_id, technician_id, mated_on)
SELECT s.id, b.id, t.id, v.mated_on::date
FROM (VALUES
    ('S-101', 'B-201', 'Иванова Анна Викторовна', '2025-01-10'),
    ('S-102', 'B-201', 'Петров Олег Игоревич', '2025-01-12'),
    ('S-103', 'B-202', 'Иванова Анна Викторовна', '2025-02-01'),
    ('S-101', 'B-201', 'Иванова Анна Викторовна', '2025-07-03'),
    ('S-104', 'B-203', 'Петров Олег Игоревич', '2025-09-10')
) AS v(sow, boar, technician, mated_on)
JOIN pigs s ON s.tag = v.sow
JOIN pigs b ON b.tag = v.boar
JOIN staff t ON t.full_name = v.technician
ORDER BY v.mated_on;

INSERT INTO litters (mating_id, farrowed_on, live_born, stillborn)
SELECT m.id, v.farrowed_on::date, v.live_born, v.stillborn
FROM (VALUES
    ('S-101', '2025-01-10', '2025-05-04', 14, 1),
    ('S-102', '2025-01-12', '2025-05-06', 9, 0),
    ('S-103', '2025-02-01', '2025-05-26', 12, 1),
    ('S-101', '2025-07-03', '2025-10-25', 13, 0)
) AS v(sow, mated_on, farrowed_on, live_born, stillborn)
JOIN pigs s ON s.tag = v.sow
JOIN matings m ON m.sow_id = s.id AND m.mated_on = v.mated_on::date
ORDER BY v.farrowed_on;

INSERT INTO pigs (tag, breed_id, sex, born_on, origin_litter_id)
SELECT 'P-301', s.breed_id, 'F', l.farrowed_on, l.id
FROM litters l
JOIN matings m ON m.id = l.mating_id
JOIN pigs s ON s.id = m.sow_id
WHERE s.tag = 'S-101' AND m.mated_on = DATE '2025-01-10';

COMMIT;
