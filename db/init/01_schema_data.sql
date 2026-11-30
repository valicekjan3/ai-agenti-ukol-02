-- Ukázková databáze "dilna" pro AI agenta (úkol 2).
-- Vlastnosti materiálů jsou orientační tabulkové hodnoty pro demonstraci, ne návrhová data.
-- Zakázky jsou fiktivní.

CREATE TABLE materialy (
    id               SERIAL PRIMARY KEY,
    nazev            TEXT NOT NULL UNIQUE,
    kategorie        TEXT NOT NULL CHECK (kategorie IN ('kov', 'polymer', 'keramika', 'kompozit', 'kámen')),
    hustota_g_cm3    NUMERIC(5, 2) NOT NULL,
    recyklovatelny   BOOLEAN NOT NULL,
    poznamka         TEXT
);

INSERT INTO materialy (nazev, kategorie, hustota_g_cm3, recyklovatelny, poznamka) VALUES
    ('Ocel S355',             'kov',      7.85, TRUE,  'konstrukční ocel'),
    ('Nerez AISI 304',        'kov',      7.90, TRUE,  'austenitická korozivzdorná ocel'),
    ('Hliník EN AW-6082',     'kov',      2.70, TRUE,  'slitina Al-Mg-Si'),
    ('Titan Grade 5',         'kov',      4.43, TRUE,  'Ti-6Al-4V'),
    ('PE-HD',                 'polymer',  0.95, TRUE,  'polyethylen vysoké hustoty'),
    ('PP',                    'polymer',  0.90, TRUE,  'polypropylen'),
    ('PET',                   'polymer',  1.38, TRUE,  'polyethylentereftalát'),
    ('CFRP',                  'kompozit', 1.55, FALSE, 'uhlíkový kompozit, recyklace omezená'),
    ('Sklo float',            'keramika', 2.50, TRUE,  'sodnovápenaté sklo'),
    ('Žula',                  'kámen',    2.70, FALSE, 'přírodní kámen');

CREATE TABLE zakazky_awj (
    id                  SERIAL PRIMARY KEY,
    cislo               TEXT NOT NULL UNIQUE,
    material_id         INTEGER NOT NULL REFERENCES materialy(id),
    tloustka_mm         NUMERIC(6, 1) NOT NULL CHECK (tloustka_mm > 0),
    delka_rezu_m        NUMERIC(8, 2) NOT NULL CHECK (delka_rezu_m > 0),
    posuv_mm_min        NUMERIC(7, 1) NOT NULL CHECK (posuv_mm_min > 0),
    tlak_mpa            NUMERIC(5, 1) NOT NULL,
    abrazivo_g_min      NUMERIC(6, 1) NOT NULL,
    stav                TEXT NOT NULL CHECK (stav IN ('nová', 've výrobě', 'hotová', 'reklamace')),
    datum               DATE NOT NULL
);

INSERT INTO zakazky_awj (cislo, material_id, tloustka_mm, delka_rezu_m, posuv_mm_min, tlak_mpa, abrazivo_g_min, stav, datum) VALUES
    ('Z-2026-001', 1, 10.0, 12.40, 180.0, 380.0, 350.0, 'hotová',     '2026-10-02'),
    ('Z-2026-002', 3, 20.0,  6.80, 160.0, 380.0, 350.0, 'hotová',     '2026-10-05'),
    ('Z-2026-003', 4,  8.0,  3.20, 120.0, 400.0, 400.0, 've výrobě',  '2026-11-12'),
    ('Z-2026-004', 9, 12.0,  4.50, 450.0, 300.0, 250.0, 'hotová',     '2026-11-03'),
    ('Z-2026-005', 2, 15.0,  9.10, 110.0, 400.0, 400.0, 'reklamace',  '2026-10-21'),
    ('Z-2026-006', 10, 30.0, 2.60,  60.0, 380.0, 450.0, 'nová',       '2026-11-25'),
    ('Z-2026-007', 8,  6.0,  7.75, 300.0, 350.0, 300.0, 've výrobě',  '2026-11-20'),
    ('Z-2026-008', 1, 25.0,  5.00,  70.0, 400.0, 450.0, 'nová',       '2026-11-28');
