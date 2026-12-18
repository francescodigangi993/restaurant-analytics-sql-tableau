-- 08_checks.sql: run after scripts 01-07 and the CSV import.
-- Each row is one check; status = OK when |actual - expected| <= tolerance.

WITH checks (n, check_name, actual, expected, tolerance) AS (
    VALUES
    -- base tables
    (1,  'orders',                       (SELECT COUNT(*) FROM ordini)::numeric, 4548, 0),
    (2,  'orders with order lines',      (SELECT COUNT(DISTINCT ordine_id) FROM righe_ordine)::numeric, 4548, 0),
    (3,  'total covers',                 (SELECT SUM(coperti) FROM ordini)::numeric, 15733, 0),
    (4,  'total portions',               (SELECT SUM(quantita) FROM righe_ordine)::numeric, 33144, 0),
    (5,  'revenue at list price (EUR)',  (SELECT ROUND(SUM(ro.quantita * p.prezzo), 2)
                                          FROM righe_ordine ro
                                          JOIN piatti p ON p.piatto_id = ro.piatto_id)::numeric, 435750.50, 0),
    (6,  'days with orders',             (SELECT COUNT(DISTINCT data) FROM ordini)::numeric, 206, 0),
    (7,  'days in period',               (SELECT MAX(data) - MIN(data) + 1 FROM ordini)::numeric, 214, 0),
    -- views reconcile with base tables
    (8,  'incassi: portions',            (SELECT SUM(quantita_venduta) FROM incassi)::numeric, 33144, 0),
    (9,  'incassi: revenue (EUR)',       (SELECT ROUND(SUM(incasso_lordo), 2) FROM incassi)::numeric, 435750.50, 0),
    (10, 'analisi_tempo: rows',          (SELECT COUNT(*) FROM analisi_tempo)::numeric, 214, 0),
    (11, 'analisi_tempo: closed days',   (SELECT COUNT(*) FROM analisi_tempo WHERE coperti IS NULL)::numeric, 8, 0),
    (12, 'closed days that are not Mondays',
                                         (SELECT COUNT(*) FROM analisi_tempo
                                          WHERE coperti IS NULL AND giorno_settimana <> 1)::numeric, 0, 0),
    (13, 'analisi_tempo: covers',        (SELECT SUM(coperti) FROM analisi_tempo)::numeric, 15733, 0),
    (14, 'analisi_tempo: covers excl. Mondays',
                                         (SELECT SUM(coperti) FROM analisi_tempo WHERE giorno_settimana <> 1)::numeric, 14191, 0),
    (15, 'analisi_turni: rows',          (SELECT COUNT(*) FROM analisi_turni)::numeric, 409, 0),
    (16, 'analisi_turni: covers',        (SELECT SUM(coperti) FROM analisi_turni)::numeric, 15733, 0),
    (17, 'analisi_turni: portions',      (SELECT SUM(porz_vendute) FROM analisi_turni)::numeric, 33144, 0),
    (18, 'analisi_turni: revenue (EUR)', (SELECT ROUND(SUM(totale), 2) FROM analisi_turni)::numeric, 435750.50, 0),
    -- menu engineering
    (19, 'dishes: Star',      (SELECT COUNT(*) FROM analisi WHERE categoria = 'Star')::numeric, 8, 0),
    (20, 'dishes: Plowhorse', (SELECT COUNT(*) FROM analisi WHERE categoria = 'Plowhorse')::numeric, 6, 0),
    (21, 'dishes: Puzzle',    (SELECT COUNT(*) FROM analisi WHERE categoria = 'Puzzle')::numeric, 1, 0),
    (22, 'dishes: Dog',       (SELECT COUNT(*) FROM analisi WHERE categoria = 'Dog')::numeric, 0, 0),
    (23, 'correlation margin vs sales',
                                         (SELECT CORR(margine_unitario, quantita_venduta) FROM analisi)::numeric, -0.132, 0.005)
)
SELECT n, check_name, actual, expected,
       CASE WHEN ABS(actual - expected) <= tolerance THEN 'OK' ELSE 'FAIL' END AS status
FROM checks
ORDER BY n;