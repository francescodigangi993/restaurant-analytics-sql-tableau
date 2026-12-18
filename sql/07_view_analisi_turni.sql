CREATE OR REPLACE VIEW analisi_turni AS 
SELECT data,
		turno,
		SUM(coperti) AS coperti,
		SUM(conto) AS totale,
		SUM(porzioni) AS porz_vendute,
		EXTRACT(ISODOW FROM data) AS giorno_settimana,
		DATE_TRUNC('month', data)::date AS mese
FROM dettagli_ordini AS d
GROUP BY data,
		turno


