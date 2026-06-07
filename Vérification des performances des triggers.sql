/* ============================================================
   STRESS TEST POSTGRESQL - 10 000 VENTES SIMULÉES
   Vérification des performances des triggers
   Stock / Vente / Historisation
============================================================ */

DO $$
DECLARE
    v_id_article      INTEGER;
    v_nb_ventes       INTEGER := 10000;
    v_stock_initial   INTEGER := 20000;
    v_stock_final     INTEGER;
    v_total_ventes    INTEGER;
    v_total_historique INTEGER;
    v_date_debut      TIMESTAMP;
    v_date_fin        TIMESTAMP;
    v_duree           INTERVAL;
    i                 INTEGER;
BEGIN

    RAISE NOTICE '';
    RAISE NOTICE '======================================';
    RAISE NOTICE 'DEBUT DU STRESS TEST';
    RAISE NOTICE '======================================';

    ------------------------------------------------------------
    -- NETTOYAGE
    ------------------------------------------------------------
    DELETE FROM stock_historique;
    DELETE FROM vente;
    DELETE FROM entree_stock;
    DELETE FROM article;

    ------------------------------------------------------------
    -- CREATION ARTICLE TEST
    ------------------------------------------------------------
    INSERT INTO article
    (
        nom,
        prix,
        stock
    )
    VALUES
    (
        'ARTICLE_STRESS_TEST',
        100,
        v_stock_initial
    )
    RETURNING id_article
    INTO v_id_article;

    ------------------------------------------------------------
    -- HORODATAGE DE DEBUT
    ------------------------------------------------------------
    v_date_debut := clock_timestamp();

    ------------------------------------------------------------
    -- INSERTION DE 10 000 VENTES
    ------------------------------------------------------------
    FOR i IN 1..v_nb_ventes LOOP

        INSERT INTO vente
        (
            id_article,
            quantite
        )
        VALUES
        (
            v_id_article,
            1
        );

        --------------------------------------------------------
        -- AFFICHAGE TOUS LES 1000 ENREGISTREMENTS
        --------------------------------------------------------
        IF i % 1000 = 0 THEN
            RAISE NOTICE '% ventes traitées...', i;
        END IF;

    END LOOP;

    ------------------------------------------------------------
    -- HORODATAGE FIN
    ------------------------------------------------------------
    v_date_fin := clock_timestamp();

    v_duree := v_date_fin - v_date_debut;

    ------------------------------------------------------------
    -- VERIFICATIONS
    ------------------------------------------------------------
    SELECT stock
    INTO v_stock_final
    FROM article
    WHERE id_article = v_id_article;

    SELECT COUNT(*)
    INTO v_total_ventes
    FROM vente;

    SELECT COUNT(*)
    INTO v_total_historique
    FROM stock_historique;

    ------------------------------------------------------------
    -- RAPPORT
    ------------------------------------------------------------
    RAISE NOTICE '';
    RAISE NOTICE '======================================';
    RAISE NOTICE 'RAPPORT DU STRESS TEST';
    RAISE NOTICE '======================================';

    RAISE NOTICE 'Article testé          : %', v_id_article;
    RAISE NOTICE 'Stock initial          : %', v_stock_initial;
    RAISE NOTICE 'Nombre ventes          : %', v_total_ventes;
    RAISE NOTICE 'Historique généré      : %', v_total_historique;
    RAISE NOTICE 'Stock final            : %', v_stock_final;
    RAISE NOTICE 'Durée totale           : %', v_duree;

    ------------------------------------------------------------
    -- ASSERTIONS
    ------------------------------------------------------------
    IF v_total_ventes <> v_nb_ventes THEN
        RAISE EXCEPTION
        'ERREUR : ventes attendues %, obtenues %',
        v_nb_ventes,
        v_total_ventes;
    END IF;

    IF v_stock_final <> (v_stock_initial - v_nb_ventes) THEN
        RAISE EXCEPTION
        'ERREUR : stock final incorrect';
    END IF;

    IF v_total_historique = 0 THEN
        RAISE EXCEPTION
        'ERREUR : historique non généré';
    END IF;

    RAISE NOTICE '';
    RAISE NOTICE 'SUCCESS : TEST VALIDÉ';
    RAISE NOTICE 'Aucune incohérence détectée';
    RAISE NOTICE '======================================';

END $$;