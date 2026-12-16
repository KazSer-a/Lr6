BEGIN;

CREATE TABLE breeds (
    id integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    name varchar(80) NOT NULL UNIQUE CHECK (btrim(name) <> '')
);

CREATE TABLE staff (
    id integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    full_name varchar(120) NOT NULL CHECK (btrim(full_name) <> '')
);

CREATE TABLE pigs (
    id integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    tag varchar(20) NOT NULL UNIQUE CHECK (btrim(tag) <> ''),
    breed_id integer NOT NULL REFERENCES breeds(id),
    sex char(1) NOT NULL CHECK (sex IN ('F', 'M')),
    born_on date NOT NULL,
    origin_litter_id integer
);

CREATE TABLE matings (
    id integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    sow_id integer NOT NULL REFERENCES pigs(id),
    boar_id integer NOT NULL REFERENCES pigs(id),
    technician_id integer NOT NULL REFERENCES staff(id),
    mated_on date NOT NULL,
    CHECK (sow_id <> boar_id),
    UNIQUE (sow_id, mated_on)
);

CREATE TABLE litters (
    id integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    mating_id integer NOT NULL UNIQUE REFERENCES matings(id),
    farrowed_on date NOT NULL,
    live_born smallint NOT NULL CHECK (live_born BETWEEN 0 AND 100),
    stillborn smallint NOT NULL CHECK (stillborn BETWEEN 0 AND 100),
    CHECK (live_born + stillborn BETWEEN 1 AND 100)
);

ALTER TABLE pigs ADD CONSTRAINT pigs_origin_litter_fk
    FOREIGN KEY (origin_litter_id) REFERENCES litters(id);

COMMIT;
