BEGIN;

CREATE OR REPLACE FUNCTION fn_confirmation_paiement()
RETURNS TRIGGER AS $$
DECLARE
    total_paye NUMERIC(12,2);
    total_facture NUMERIC(12,2);
BEGIN
    IF NEW.statut = 'CONFIRME' THEN
        SELECT COALESCE(SUM(montant),0)
        INTO total_paye
        FROM paiement
        WHERE id_facture = NEW.id_facture
          AND statut = 'CONFIRME';

        SELECT montant_ttc
        INTO total_facture
        FROM facture
        WHERE id_facture = NEW.id_facture;

        IF total_paye >= total_facture THEN
            UPDATE facture
            SET statut = 'PAYEE'
            WHERE id_facture = NEW.id_facture;
        END IF;
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_confirmation_paiement
AFTER UPDATE ON paiement
FOR EACH ROW
EXECUTE FUNCTION fn_confirmation_paiement();

COMMIT;

