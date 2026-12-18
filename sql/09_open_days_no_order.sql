-- Open days on which a shift has no orders (expected: 3 rows).
WITH open_days AS (SELECT DISTINCT data FROM ordini)
SELECT d.data, s.turno
FROM open_days d
CROSS JOIN (VALUES ('pranzo'), ('cena')) AS s(turno)
LEFT JOIN ordini o ON o.data = d.data AND o.turno = s.turno
WHERE o.ordine_id IS NULL
ORDER BY d.data, s.turno;