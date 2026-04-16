USE banca;

/*
===================================================
SEZIONE 1: RIMOZIONE OGGETTI DA EVENTUALI ESECUZIONI PRECEDENTI NELLA STESSA SESSIONE
===================================================
*/

DROP TABLE IF EXISTS banca.feature_clienti;

DROP TEMPORARY TABLE IF EXISTS temp_transazioni_arricchite;
DROP TEMPORARY TABLE IF EXISTS temp_feature_blocco_1;
DROP TEMPORARY TABLE IF EXISTS temp_feature_blocco_2;
DROP TEMPORARY TABLE IF EXISTS temp_feature_blocco_3;
DROP TEMPORARY TABLE IF EXISTS temp_feature_blocco_4;


/*
==================================================
SEZIONE 2: CREAZIONE TABELLE TEMPORANEE D'APPOGGIO
==================================================
*/

-- Tabella temporanea 1: transazioni arricchite con cliente, tipo conto e segno
CREATE TEMPORARY TABLE temp_transazioni_arricchite AS
SELECT
    co.id_cliente,
    co.id_conto,
    co.id_tipo_conto,
    tr.importo,
    tt.segno
FROM banca.transazioni AS tr
INNER JOIN banca.tipo_transazione AS tt
    ON tr.id_tipo_trans = tt.id_tipo_transazione
INNER JOIN banca.conto AS co
    ON tr.id_conto = co.id_conto;


/* 
============================================================
SEZIONE 3 - COSTRUZIONE DEI SINGOLI BLOCCHI DI FEATURE
============================================================ 
*/

-- Blocco 1: anagrafica cliente
-- Feature incluse:
-- - età del cliente
CREATE TEMPORARY TABLE temp_feature_blocco_1 AS
SELECT
    cl.id_cliente,
    TIMESTAMPDIFF(YEAR, cl.data_nascita, CURRENT_DATE()) AS eta
FROM banca.cliente AS cl;


-- Blocco 2: transazioni globali per cliente
-- Feature incluse:
-- - numero di transazioni in entrata
-- - numero di transazioni in uscita
-- - importo totale delle transazioni in entrata
-- - importo totale delle transazioni in uscita
CREATE TEMPORARY TABLE temp_feature_blocco_2 AS
SELECT
    ta.id_cliente,
    SUM(CASE WHEN ta.segno = '+' THEN 1 ELSE 0 END) AS numero_transazioni_entrata,
    SUM(CASE WHEN ta.segno = '-' THEN 1 ELSE 0 END) AS numero_transazioni_uscita,
    SUM(CASE WHEN ta.segno = '+' THEN ta.importo ELSE 0 END) AS importo_transazioni_entrata,
    SUM(CASE WHEN ta.segno = '-' THEN ta.importo ELSE 0 END) AS importo_transazioni_uscita
FROM temp_transazioni_arricchite AS ta
GROUP BY ta.id_cliente;


-- Blocco 3: aggregati sui conti per cliente
-- Feature incluse:
-- - numero totale di conti posseduti
-- - numero di conti base
-- - numero di conti business
-- - numero di conti privati
-- - numero di conti famiglie
CREATE TEMPORARY TABLE temp_feature_blocco_3 AS
SELECT
    co.id_cliente,
    COUNT(*) AS numero_conti_totali,
    SUM(CASE WHEN co.id_tipo_conto = 0 THEN 1 ELSE 0 END) AS conto_base,
    SUM(CASE WHEN co.id_tipo_conto = 1 THEN 1 ELSE 0 END) AS conto_business,
    SUM(CASE WHEN co.id_tipo_conto = 2 THEN 1 ELSE 0 END) AS conto_privati,
    SUM(CASE WHEN co.id_tipo_conto = 3 THEN 1 ELSE 0 END) AS conto_famiglie
FROM banca.conto AS co
GROUP BY co.id_cliente;


-- Blocco 4: aggregati transazionali per tipologia di conto e per cliente
-- Feature incluse:
-- - numero di transazioni in entrata per tipologia di conto
-- - importo totale delle transazioni in entrata per tipologia di conto
-- - numero di transazioni in uscita per tipologia di conto
-- - importo totale delle transazioni in uscita per tipologia di conto
CREATE TEMPORARY TABLE temp_feature_blocco_4 AS
SELECT
    ta.id_cliente,

    -- Conto Base
    SUM(CASE WHEN ta.id_tipo_conto = 0 AND ta.segno = '+' THEN 1 ELSE 0 END) AS numero_transazioni_entrata_conto_base,
    SUM(CASE WHEN ta.id_tipo_conto = 0 AND ta.segno = '+' THEN ta.importo ELSE 0 END) AS importo_transazioni_entrata_conto_base,
    SUM(CASE WHEN ta.id_tipo_conto = 0 AND ta.segno = '-' THEN 1 ELSE 0 END) AS numero_transazioni_uscita_conto_base,
    SUM(CASE WHEN ta.id_tipo_conto = 0 AND ta.segno = '-' THEN ta.importo ELSE 0 END) AS importo_transazioni_uscita_conto_base,

    -- Conto Business
    SUM(CASE WHEN ta.id_tipo_conto = 1 AND ta.segno = '+' THEN 1 ELSE 0 END) AS numero_transazioni_entrata_conto_business,
    SUM(CASE WHEN ta.id_tipo_conto = 1 AND ta.segno = '+' THEN ta.importo ELSE 0 END) AS importo_transazioni_entrata_conto_business,
    SUM(CASE WHEN ta.id_tipo_conto = 1 AND ta.segno = '-' THEN 1 ELSE 0 END) AS numero_transazioni_uscita_conto_business,
    SUM(CASE WHEN ta.id_tipo_conto = 1 AND ta.segno = '-' THEN ta.importo ELSE 0 END) AS importo_transazioni_uscita_conto_business,

    -- Conto Privati
    SUM(CASE WHEN ta.id_tipo_conto = 2 AND ta.segno = '+' THEN 1 ELSE 0 END) AS numero_transazioni_entrata_conto_privati,
    SUM(CASE WHEN ta.id_tipo_conto = 2 AND ta.segno = '+' THEN ta.importo ELSE 0 END) AS importo_transazioni_entrata_conto_privati,
    SUM(CASE WHEN ta.id_tipo_conto = 2 AND ta.segno = '-' THEN 1 ELSE 0 END) AS numero_transazioni_uscita_conto_privati,
    SUM(CASE WHEN ta.id_tipo_conto = 2 AND ta.segno = '-' THEN ta.importo ELSE 0 END) AS importo_transazioni_uscita_conto_privati,

    -- Conto Famiglie
    SUM(CASE WHEN ta.id_tipo_conto = 3 AND ta.segno = '+' THEN 1 ELSE 0 END) AS numero_transazioni_entrata_conto_famiglie,
    SUM(CASE WHEN ta.id_tipo_conto = 3 AND ta.segno = '+' THEN ta.importo ELSE 0 END) AS importo_transazioni_entrata_conto_famiglie,
    SUM(CASE WHEN ta.id_tipo_conto = 3 AND ta.segno = '-' THEN 1 ELSE 0 END) AS numero_transazioni_uscita_conto_famiglie,
    SUM(CASE WHEN ta.id_tipo_conto = 3 AND ta.segno = '-' THEN ta.importo ELSE 0 END) AS importo_transazioni_uscita_conto_famiglie
FROM temp_transazioni_arricchite AS ta
GROUP BY ta.id_cliente;


/* 
============================================================
SEZIONE 4 - CREAZIONE TABELLA FINALE DENORMALIZZATA
La tabella è creata unendo i 4 blocchi precedentemente creati.
============================================================ 
*/

CREATE TABLE banca.feature_clienti (
    id_cliente INT PRIMARY KEY,
    eta INT,

    numero_transazioni_entrata INT,
    numero_transazioni_uscita INT,
    importo_transazioni_entrata DECIMAL(15,2),
    importo_transazioni_uscita DECIMAL(15,2),

    numero_conti_totali INT,
    conto_base INT,
    conto_business INT,
    conto_privati INT,
    conto_famiglie INT,

    numero_transazioni_entrata_conto_base INT,
    importo_transazioni_entrata_conto_base DECIMAL(15,2),
    numero_transazioni_uscita_conto_base INT,
    importo_transazioni_uscita_conto_base DECIMAL(15,2),

    numero_transazioni_entrata_conto_business INT,
    importo_transazioni_entrata_conto_business DECIMAL(15,2),
    numero_transazioni_uscita_conto_business INT,
    importo_transazioni_uscita_conto_business DECIMAL(15,2),

    numero_transazioni_entrata_conto_privati INT,
    importo_transazioni_entrata_conto_privati DECIMAL(15,2),
    numero_transazioni_uscita_conto_privati INT,
    importo_transazioni_uscita_conto_privati DECIMAL(15,2),

    numero_transazioni_entrata_conto_famiglie INT,
    importo_transazioni_entrata_conto_famiglie DECIMAL(15,2),
    numero_transazioni_uscita_conto_famiglie INT,
    importo_transazioni_uscita_conto_famiglie DECIMAL(15,2)
);

INSERT INTO banca.feature_clienti (
    id_cliente,
    eta,

    numero_transazioni_entrata,
    numero_transazioni_uscita,
    importo_transazioni_entrata,
    importo_transazioni_uscita,

    numero_conti_totali,
    conto_base,
    conto_business,
    conto_privati,
    conto_famiglie,

    numero_transazioni_entrata_conto_base,
    importo_transazioni_entrata_conto_base,
    numero_transazioni_uscita_conto_base,
    importo_transazioni_uscita_conto_base,

    numero_transazioni_entrata_conto_business,
    importo_transazioni_entrata_conto_business,
    numero_transazioni_uscita_conto_business,
    importo_transazioni_uscita_conto_business,

    numero_transazioni_entrata_conto_privati,
    importo_transazioni_entrata_conto_privati,
    numero_transazioni_uscita_conto_privati,
    importo_transazioni_uscita_conto_privati,

    numero_transazioni_entrata_conto_famiglie,
    importo_transazioni_entrata_conto_famiglie,
    numero_transazioni_uscita_conto_famiglie,
    importo_transazioni_uscita_conto_famiglie
)
SELECT
    b1.id_cliente,
    b1.eta,

    COALESCE(b2.numero_transazioni_entrata, 0) AS numero_transazioni_entrata,
    COALESCE(b2.numero_transazioni_uscita, 0) AS numero_transazioni_uscita,
    ROUND(COALESCE(b2.importo_transazioni_entrata, 0), 2) AS importo_transazioni_entrata,
    ROUND(COALESCE(b2.importo_transazioni_uscita, 0), 2) AS importo_transazioni_uscita,

    COALESCE(b3.numero_conti_totali, 0) AS numero_conti_totali,
    COALESCE(b3.conto_base, 0) AS conto_base,
    COALESCE(b3.conto_business, 0) AS conto_business,
    COALESCE(b3.conto_privati, 0) AS conto_privati,
    COALESCE(b3.conto_famiglie, 0) AS conto_famiglie,

    COALESCE(b4.numero_transazioni_entrata_conto_base, 0) AS numero_transazioni_entrata_conto_base,
    ROUND(COALESCE(b4.importo_transazioni_entrata_conto_base, 0), 2) AS importo_transazioni_entrata_conto_base,
    COALESCE(b4.numero_transazioni_uscita_conto_base, 0) AS numero_transazioni_uscita_conto_base,
    ROUND(COALESCE(b4.importo_transazioni_uscita_conto_base, 0), 2) AS importo_transazioni_uscita_conto_base,

    COALESCE(b4.numero_transazioni_entrata_conto_business, 0) AS numero_transazioni_entrata_conto_business,
    ROUND(COALESCE(b4.importo_transazioni_entrata_conto_business, 0), 2) AS importo_transazioni_entrata_conto_business,
    COALESCE(b4.numero_transazioni_uscita_conto_business, 0) AS numero_transazioni_uscita_conto_business,
    ROUND(COALESCE(b4.importo_transazioni_uscita_conto_business, 0), 2) AS importo_transazioni_uscita_conto_business,

    COALESCE(b4.numero_transazioni_entrata_conto_privati, 0) AS numero_transazioni_entrata_conto_privati,
    ROUND(COALESCE(b4.importo_transazioni_entrata_conto_privati, 0), 2) AS importo_transazioni_entrata_conto_privati,
    COALESCE(b4.numero_transazioni_uscita_conto_privati, 0) AS numero_transazioni_uscita_conto_privati,
    ROUND(COALESCE(b4.importo_transazioni_uscita_conto_privati, 0), 2) AS importo_transazioni_uscita_conto_privati,

    COALESCE(b4.numero_transazioni_entrata_conto_famiglie, 0) AS numero_transazioni_entrata_conto_famiglie,
    ROUND(COALESCE(b4.importo_transazioni_entrata_conto_famiglie, 0), 2) AS importo_transazioni_entrata_conto_famiglie,
    COALESCE(b4.numero_transazioni_uscita_conto_famiglie, 0) AS numero_transazioni_uscita_conto_famiglie,
    ROUND(COALESCE(b4.importo_transazioni_uscita_conto_famiglie, 0), 2) AS importo_transazioni_uscita_conto_famiglie
FROM temp_feature_blocco_1 AS b1
LEFT JOIN temp_feature_blocco_2 AS b2
    ON b1.id_cliente = b2.id_cliente
LEFT JOIN temp_feature_blocco_3 AS b3
    ON b1.id_cliente = b3.id_cliente
LEFT JOIN temp_feature_blocco_4 AS b4
    ON b1.id_cliente = b4.id_cliente;