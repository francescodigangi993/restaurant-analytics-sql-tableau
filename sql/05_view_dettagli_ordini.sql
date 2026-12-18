CREATE OR REPLACE VIEW dettagli_ordini AS
	WITH tot_ordine AS(
		SELECT  r.ordine_id,
				SUM(r.quantita) AS porzioni,
				SUM(r.quantita*p.prezzo) AS conto
		FROM righe_ordine AS r
		JOIN piatti AS p ON p.piatto_id=r.piatto_id
		GROUP BY r.ordine_id)
SELECT  c.ordine_id,
		c.porzioni,
		c.conto,
		o.data,
		o.turno,
		o.coperti
FROM tot_ordine AS c
JOIN ordini AS o ON c.ordine_id=o.ordine_id