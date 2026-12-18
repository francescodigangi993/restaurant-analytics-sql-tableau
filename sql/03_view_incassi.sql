CREATE OR REPLACE VIEW incassi AS
WITH vendite AS (
SELECT  c.piatto_id,
		c.nome,
		c.prezzo,
		c.guadagno_netto,
		COALESCE(SUM(r.quantita),0) AS quantita_venduta
FROM costo_pasto AS c
LEFT JOIN righe_ordine AS r ON c.piatto_id=r.piatto_id
GROUP BY c.piatto_id,
		c.nome,
        c.prezzo,
		c.guadagno_netto)
SELECT  piatto_id,
		nome,
		quantita_venduta,
		quantita_venduta*prezzo AS incasso_lordo,
		quantita_venduta*guadagno_netto AS margine_piatto
FROM vendite 