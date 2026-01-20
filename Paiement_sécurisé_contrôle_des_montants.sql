BEGIN;

CREATE TABLE paiement (
    id_paiement SERIAL PRIMARY KEY,
    id_facture INT NOT NULL REFERENCES facture(id_facture),
    montant NUMERIC(12,2) NOT NULL CHECK (montant > 0),
    mode_paiement VARCHAR(30) NOT NULL,
    reference VARCHAR(100),
    date_paiement TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    statut VARCHAR(20) DEFAULT 'INITIE'
);

CREATE OR REPLACE FUNCTION fn_controle_paiement()
RETURNS TRIGGER AS $$
DECLARE
    total_paye NUMERIC(12,2);
    total_facture NUMERIC(12,2);
BEGIN
    SELECT COALESCE(SUM(montant),0)
    INTO total_paye
    FROM paiement
    WHERE id_facture = NEW.id_facture
      AND statut = 'CONFIRME';

    SELECT montant_ttc
    INTO total_facture
    FROM facture
    WHERE id_facture = NEW.id_facture;

    IF total_paye + NEW.montant > total_facture THEN
        RAISE EXCEPTION 'Paiement supérieur au montant de la facture';
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_controle_paiement
BEFORE INSERT ON paiement
FOR EACH ROW
EXECUTE FUNCTION fn_controle_paiement();

COMMIT;

