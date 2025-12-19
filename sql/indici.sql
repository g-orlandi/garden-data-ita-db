-- Indici
CREATE INDEX parco_tb_idx ON TariffaBiglietto USING btree (parco);
cluster TariffaBiglietto using parco_tb_idx;
CREATE INDEX biglietto_ab_idx ON AcquistoBiglietto USING btree (parco, giornata);
CREATE INDEX acquisto_ab_idx ON AcquistoBiglietto USING btree (acquisto);
CREATE INDEX data_acquisto_idx ON Acquisto USING btree (data);
cluster Acquisto using data_acquisto_idx;


CREATE INDEX botanico_articolo_idx ON Articolo USING btree (botanico);

ANALYZE TariffaBiglietto;
ANALYZE AcquistoBiglietto;
ANALYZE Acquisto;
ANALYZE Articolo;