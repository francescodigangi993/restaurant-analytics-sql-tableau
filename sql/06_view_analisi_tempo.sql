CREATE OR REPLACE VIEW analisi_tempo AS (
SELECT g.giorno::date,
		SUM(o.coperti) AS coperti,
		EXTRACT(ISODOW FROM g.giorno) AS giorno_settimana,
		DATE_TRUNC('month', g.giorno)::date AS mese
FROM generate_series('2026-04-01'::date, '2026-10-31'::date, '1 day'::interval) AS g(giorno)
LEFT JOIN ordini AS o ON g.giorno=o.data
GROUP BY g.giorno
)
