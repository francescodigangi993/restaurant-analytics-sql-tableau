CREATE VIEW costo_pasto AS
	WITH costi AS (
	SELECT  r.piatto_id,
	   SUM(r.quantita_per_porzione*i.costo_unitario) AS costo_porzione
	   FROM ricette AS r
	   JOIN ingredienti AS i ON i.ingrediente_id=r.ingrediente_id
	   GROUP BY r.piatto_id)
SELECT  p.piatto_id,
		p.nome,
		p.prezzo,
		ROUND(c.costo_porzione,2) AS costo_porzione,
		ROUND(p.prezzo-costo_porzione,2) AS guadagno_netto,
	    ROUND((p.prezzo-costo_porzione)/costo_porzione,2) AS guadagno_relativo,
	    ROUND((costo_porzione/p.prezzo),2) AS food_cost
FROM costi AS c
JOIN piatti AS p ON c.piatto_id=p.piatto_id
		