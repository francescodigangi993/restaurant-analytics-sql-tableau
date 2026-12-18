CREATE VIEW analisi AS
WITH pct AS (SELECT piatto_id,
		nome,
        quantita_venduta,	
		(quantita_venduta/SUM(quantita_venduta) OVER ()) AS quota_vendite,
		incasso_lordo,
		margine_piatto,
		(margine_piatto/SUM(margine_piatto) OVER ()) AS quota_margine_totale
FROM incassi)
SELECT  c.piatto_id,
		c.nome,
		c.prezzo,
		c.costo_porzione,
		c.guadagno_netto AS margine_unitario,
		c.food_cost*100 AS food_cost_pct,
		p.quantita_venduta,
		p.quota_vendite*100 AS quota_vendite_pct,
		p.incasso_lordo,
		p.quota_vendite,
		p.margine_piatto,
		p.quota_margine_totale*100 AS quota_margine_tot_pct,
		RANK() OVER (ORDER BY p.quota_vendite DESC) AS rank_vendite,
		RANK() OVER (ORDER BY p.quota_margine_totale DESC) AS rank_margine_totale,
CASE WHEN quota_vendite >= 0.7 * (1.0 / (COUNT(*) OVER ())) THEN 'High'
     ELSE 'Low'
END AS popolarita,
CASE WHEN c.guadagno_netto >= (SUM(margine_piatto) OVER () / SUM(quantita_venduta) OVER ()) THEN 'High'
     ELSE 'Low'
END AS margine_livello,
CASE WHEN c.guadagno_netto >= (SUM(margine_piatto) OVER () / SUM(quantita_venduta) OVER ()) AND
quota_vendite >= 0.7 * (1.0 / (COUNT(*) OVER ())) THEN 'Star'
WHEN c.guadagno_netto >= (SUM(margine_piatto) OVER () / SUM(quantita_venduta) OVER ()) AND
quota_vendite < 0.7 * (1.0 / (COUNT(*) OVER ())) THEN 'Puzzle'
WHEN c.guadagno_netto < (SUM(margine_piatto) OVER () / SUM(quantita_venduta) OVER ()) AND
quota_vendite >= 0.7 * (1.0 / (COUNT(*) OVER ())) THEN 'Plowhorse'
WHEN c.guadagno_netto < (SUM(margine_piatto) OVER () / SUM(quantita_venduta) OVER ()) AND
quota_vendite < 0.7 * (1.0 / (COUNT(*) OVER ())) THEN 'Dog'
END AS categoria
FROM costo_pasto AS c
JOIN pct AS p ON c.piatto_id=p.piatto_id