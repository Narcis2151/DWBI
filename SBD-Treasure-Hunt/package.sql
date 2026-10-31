CREATE OR REPLACE PACKAGE pkg_echipe_evenimente AS
    TYPE typ_echipa_scor IS RECORD (
        nume_echipa VARCHAR2(50),
        scor_total NUMBER,
        numar_evenimente NUMBER
    );

    TYPE tab_echipe_scor IS TABLE OF typ_echipa_scor;

    PROCEDURE analiza_performanta_echipe (
        p_scor_minim IN NUMBER DEFAULT 0,
        p_limita_echipe IN NUMBER DEFAULT 10
    );

    PROCEDURE raport_raspunsuri_echipe (
        p_id_eveniment IN NUMBER DEFAULT NULL
    );

    FUNCTION calculeaza_scor_ajustat (
        p_id_echipa IN NUMBER,
        p_id_eveniment IN NUMBER,
        p_aplicare_penalizari IN VARCHAR2 DEFAULT 'Y'
    ) RETURN NUMBER;


    PROCEDURE adauga_raspuns_echipa (
        p_id_echipa IN NUMBER,
        p_id_intrebare IN NUMBER,
        p_raspuns IN VARCHAR2,
        p_puncte IN NUMBER DEFAULT 0
    );

    PROCEDURE actualizeaza_mai_multe_participari (
        p_id_eveniment IN NUMBER,
        p_bonus_puncte IN NUMBER DEFAULT 10
    );

END pkg_echipe_evenimente;
/

CREATE OR REPLACE PACKAGE BODY pkg_echipe_evenimente AS

    -- Analizeaza performanta echipelor folosind colectii (VARRAY, nested table, index-by table)
    PROCEDURE analiza_performanta_echipe (
        p_scor_minim IN NUMBER DEFAULT 0,
        p_limita_echipe IN NUMBER DEFAULT 10
    ) IS
        TYPE typ_varray_scoruri IS VARRAY(100) OF NUMBER;
        v_top_scoruri typ_varray_scoruri := typ_varray_scoruri();

        TYPE typ_index_statistici IS TABLE OF NUMBER INDEX BY VARCHAR2(50);
        v_statistici_echipe typ_index_statistici;
        v_medie_indicii typ_index_statistici;

        v_rezultate_nested tab_echipe_scor := tab_echipe_scor();

        v_nume_echipa VARCHAR2(50);
        v_count NUMBER := 0;
        v_total_general NUMBER := 0;

        CURSOR c_echipe IS
            SELECT e.nume_echipa,
                   NVL(SUM(p.scor_final), 0) AS scor_total,
                   COUNT(p.id_eveniment) AS numar_evenimente,
                   (SELECT COUNT(*)
                    FROM utilizari_indicii ui
                    INNER JOIN membri_echipa me ON ui.id_echipa = me.id_echipa
                    WHERE me.id_echipa = e.id_echipa) AS indicii_folosite
            FROM echipe e
            LEFT JOIN participari p ON e.id_echipa = p.id_echipa
            GROUP BY e.id_echipa, e.nume_echipa
            HAVING NVL(SUM(p.scor_final), 0) >= p_scor_minim
            ORDER BY scor_total DESC;

    BEGIN
        DBMS_OUTPUT.PUT_LINE('ANALIZA PERFORMANTEI ECHIPELOR');
        DBMS_OUTPUT.PUT_LINE('Scor minim filtru: ' || p_scor_minim);
        DBMS_OUTPUT.PUT_LINE('');

        FOR rec IN c_echipe LOOP
            EXIT WHEN v_count >= p_limita_echipe;

            v_count := v_count + 1;

            v_top_scoruri.EXTEND;
            v_top_scoruri(v_count) := rec.scor_total;
            v_total_general := v_total_general + rec.scor_total;

            v_statistici_echipe(rec.nume_echipa) := rec.scor_total;
            v_medie_indicii(rec.nume_echipa) :=
                CASE WHEN rec.numar_evenimente > 0
                     THEN ROUND(rec.indicii_folosite / rec.numar_evenimente, 2)
                     ELSE 0
                END;

            v_rezultate_nested.EXTEND;
            v_rezultate_nested(v_count) := typ_echipa_scor(
                rec.nume_echipa,
                rec.scor_total,
                rec.numar_evenimente
            );
        END LOOP;

        IF v_top_scoruri.COUNT > 0 THEN
            FOR i IN 1..v_top_scoruri.COUNT LOOP
                DBMS_OUTPUT.PUT_LINE('Poziția ' || i || ': ' ||
                                   v_top_scoruri(i) || ' puncte');
            END LOOP;
            DBMS_OUTPUT.PUT_LINE('Media scorurilor top: ' ||
                               ROUND(v_total_general / v_top_scoruri.COUNT, 2));
        ELSE
            DBMS_OUTPUT.PUT_LINE('Nu există scoruri în interval');
        END IF;

        DBMS_OUTPUT.PUT_LINE('');

        v_nume_echipa := v_statistici_echipe.FIRST;
        WHILE v_nume_echipa IS NOT NULL LOOP
            DBMS_OUTPUT.PUT_LINE('Echipa: ' || v_nume_echipa);
            DBMS_OUTPUT.PUT_LINE('  Scor total: ' ||
                               v_statistici_echipe(v_nume_echipa));
            DBMS_OUTPUT.PUT_LINE('  Medie indicii/eveniment: ' ||
                               v_medie_indicii(v_nume_echipa));
            v_nume_echipa := v_statistici_echipe.NEXT(v_nume_echipa);
        END LOOP;

        DBMS_OUTPUT.PUT_LINE('');

        IF v_rezultate_nested.COUNT > 0 THEN
            FOR i IN 1..v_rezultate_nested.COUNT LOOP
                DBMS_OUTPUT.PUT_LINE('Echipa: ' ||
                                   v_rezultate_nested(i).nume_echipa);
                DBMS_OUTPUT.PUT_LINE('  Scor: ' ||
                                   v_rezultate_nested(i).scor_total ||
                                   ' | Evenimente: ' ||
                                   v_rezultate_nested(i).numar_evenimente);
            END LOOP;
        END IF;

        DBMS_OUTPUT.PUT_LINE('');
        DBMS_OUTPUT.PUT_LINE('Total echipe procesate: ' || v_count);

    EXCEPTION
        WHEN OTHERS THEN
            DBMS_OUTPUT.PUT_LINE('EROARE: ' || SQLERRM);
            RAISE;
    END analiza_performanta_echipe;

    -- Genereaza raport detaliat cu raspunsurile echipelor pe evenimente folosind cursoare imbricate
    PROCEDURE raport_raspunsuri_echipe (
        p_id_eveniment IN NUMBER DEFAULT NULL
    ) IS
        v_id_eveniment evenimente.id_eveniment%TYPE;
        v_nume_eveniment evenimente.nume_eveniment%TYPE;
        v_data_start evenimente.data_start%TYPE;
        v_numar_intrebari NUMBER;

        v_id_echipa echipe.id_echipa%TYPE;
        v_nume_echipa echipe.nume_echipa%TYPE;
        v_total_raspunsuri NUMBER;
        v_raspunsuri_corecte NUMBER;
        v_procent_corectitudine NUMBER;
        v_puncte_totale NUMBER;

        v_count_evenimente NUMBER := 0;
        v_count_echipe NUMBER := 0;

        CURSOR c_evenimente IS
            SELECT e.id_eveniment,
                   e.nume_eveniment,
                   e.data_start,
                   (SELECT COUNT(*)
                    FROM intrebari i
                    WHERE i.id_eveniment = e.id_eveniment) AS numar_intrebari
            FROM evenimente e
            WHERE (p_id_eveniment IS NULL OR e.id_eveniment = p_id_eveniment)
            ORDER BY e.data_start DESC;

        CURSOR c_echipe_eveniment (cp_id_eveniment NUMBER) IS
            SELECT ech.id_echipa,
                   ech.nume_echipa,
                   COUNT(re.id_raspuns) AS total_raspunsuri,
                   SUM(CASE WHEN re.este_corect = 'Y' THEN 1 ELSE 0 END) AS corecte,
                   SUM(re.puncte_acordate) AS puncte_totale
            FROM echipe ech
            INNER JOIN participari p ON ech.id_echipa = p.id_echipa
            LEFT JOIN raspunsuri_echipa re ON ech.id_echipa = re.id_echipa
            LEFT JOIN intrebari i ON re.id_intrebare = i.id_intrebare
                                  AND i.id_eveniment = cp_id_eveniment
            WHERE p.id_eveniment = cp_id_eveniment
            GROUP BY ech.id_echipa, ech.nume_echipa
            ORDER BY SUM(re.puncte_acordate) DESC NULLS LAST;

    BEGIN
        DBMS_OUTPUT.PUT_LINE('RAPORT RĂSPUNSURI ECHIPE PE EVENIMENTE');
        DBMS_OUTPUT.PUT_LINE('');

        OPEN c_evenimente;
        LOOP
            FETCH c_evenimente INTO v_id_eveniment, v_nume_eveniment,
                                    v_data_start, v_numar_intrebari;
            EXIT WHEN c_evenimente%NOTFOUND;

            v_count_evenimente := v_count_evenimente + 1;
            v_count_echipe := 0;

            DBMS_OUTPUT.PUT_LINE('');
            DBMS_OUTPUT.PUT_LINE('>>> EVENIMENT #' || v_count_evenimente ||
                               ': ' || v_nume_eveniment);
            DBMS_OUTPUT.PUT_LINE('    Data: ' ||
                               TO_CHAR(v_data_start, 'DD-MON-YYYY HH24:MI'));
            DBMS_OUTPUT.PUT_LINE('    Întrebări totale: ' || v_numar_intrebari);
            DBMS_OUTPUT.PUT_LINE('    ' || RPAD('-', 60, '-'));

            OPEN c_echipe_eveniment(v_id_eveniment);
            LOOP
                FETCH c_echipe_eveniment INTO v_id_echipa, v_nume_echipa,
                                              v_total_raspunsuri,
                                              v_raspunsuri_corecte,
                                              v_puncte_totale;
                EXIT WHEN c_echipe_eveniment%NOTFOUND;

                v_count_echipe := v_count_echipe + 1;

                IF v_total_raspunsuri > 0 THEN
                    v_procent_corectitudine :=
                        ROUND((v_raspunsuri_corecte * 100.0) / v_total_raspunsuri, 2);
                ELSE
                    v_procent_corectitudine := 0;
                END IF;

                DBMS_OUTPUT.PUT_LINE('    Echipa #' || v_count_echipe ||
                                   ': ' || v_nume_echipa);
                DBMS_OUTPUT.PUT_LINE('      - Răspunsuri: ' || v_total_raspunsuri ||
                                   ' | Corecte: ' || v_raspunsuri_corecte ||
                                   ' (' || v_procent_corectitudine || '%)');
                DBMS_OUTPUT.PUT_LINE('      - Puncte: ' ||
                                   NVL(v_puncte_totale, 0));

                IF v_procent_corectitudine >= 80 THEN
                    DBMS_OUTPUT.PUT_LINE('      - Status: ★★★ EXCELENT');
                ELSIF v_procent_corectitudine >= 60 THEN
                    DBMS_OUTPUT.PUT_LINE('      - Status: ★★ BINE');
                ELSIF v_procent_corectitudine >= 40 THEN
                    DBMS_OUTPUT.PUT_LINE('      - Status: ★ SATISFĂCĂTOR');
                ELSE
                    DBMS_OUTPUT.PUT_LINE('      - Status: ☆ NESATISFĂCĂTOR');
                END IF;

            END LOOP;
            CLOSE c_echipe_eveniment;

            IF v_count_echipe = 0 THEN
                DBMS_OUTPUT.PUT_LINE('    >>> Nu există echipe participante');
            END IF;

            DBMS_OUTPUT.PUT_LINE('    Total echipe: ' || v_count_echipe);

        END LOOP;
        CLOSE c_evenimente;

        DBMS_OUTPUT.PUT_LINE('');
        DBMS_OUTPUT.PUT_LINE('Total evenimente procesate: ' || v_count_evenimente);

    EXCEPTION
        WHEN OTHERS THEN
            IF c_evenimente%ISOPEN THEN
                CLOSE c_evenimente;
            END IF;
            IF c_echipe_eveniment%ISOPEN THEN
                CLOSE c_echipe_eveniment;
            END IF;
            DBMS_OUTPUT.PUT_LINE('EROARE în raport_raspunsuri_echipe: ' || SQLERRM);
            RAISE;
    END raport_raspunsuri_echipe;

    -- Calculeaza scorul ajustat al unei echipe cu penalizari si bonusuri, gestioneaza exceptii
    FUNCTION calculeaza_scor_ajustat (
        p_id_echipa IN NUMBER,
        p_id_eveniment IN NUMBER,
        p_aplicare_penalizari IN VARCHAR2 DEFAULT 'Y'
    ) RETURN NUMBER IS
        v_scor_brut NUMBER := 0;
        v_penalizari_indicii NUMBER := 0;
        v_bonus_viteza NUMBER := 0;
        v_scor_final NUMBER := 0;

        v_numar_intrebari NUMBER;
        v_numar_raspunsuri NUMBER;
        v_numar_corecte NUMBER;
        v_procent_completare NUMBER;

        v_existe_echipa NUMBER;
        v_existe_eveniment NUMBER;
        v_participa NUMBER;

        ex_echipa_inexistenta EXCEPTION;
        ex_eveniment_inexistent EXCEPTION;
        ex_echipa_nu_participa EXCEPTION;
        ex_parametru_invalid EXCEPTION;
        ex_date_inconsistente EXCEPTION;

        PRAGMA EXCEPTION_INIT(ex_echipa_inexistenta, -20001);
        PRAGMA EXCEPTION_INIT(ex_eveniment_inexistent, -20002);
        PRAGMA EXCEPTION_INIT(ex_echipa_nu_participa, -20003);
        PRAGMA EXCEPTION_INIT(ex_parametru_invalid, -20004);
        PRAGMA EXCEPTION_INIT(ex_date_inconsistente, -20005);

    BEGIN
        IF p_id_echipa IS NULL OR p_id_echipa <= 0 THEN
            RAISE_APPLICATION_ERROR(-20004,
                'Parametru invalid: ID echipă trebuie să fie > 0');
        END IF;

        IF p_id_eveniment IS NULL OR p_id_eveniment <= 0 THEN
            RAISE_APPLICATION_ERROR(-20004,
                'Parametru invalid: ID eveniment trebuie să fie > 0');
        END IF;

        IF p_aplicare_penalizari NOT IN ('Y', 'N') THEN
            RAISE_APPLICATION_ERROR(-20004,
                'Parametru invalid: aplicare_penalizari trebuie să fie Y sau N');
        END IF;

        BEGIN
            SELECT COUNT(*) INTO v_existe_echipa
            FROM echipe
            WHERE id_echipa = p_id_echipa;

            IF v_existe_echipa = 0 THEN
                RAISE ex_echipa_inexistenta;
            END IF;
        EXCEPTION
            WHEN NO_DATA_FOUND THEN
                RAISE ex_echipa_inexistenta;
        END;

        BEGIN
            SELECT COUNT(*) INTO v_existe_eveniment
            FROM evenimente
            WHERE id_eveniment = p_id_eveniment;

            IF v_existe_eveniment = 0 THEN
                RAISE ex_eveniment_inexistent;
            END IF;
        EXCEPTION
            WHEN NO_DATA_FOUND THEN
                RAISE ex_eveniment_inexistent;
        END;

        BEGIN
            SELECT COUNT(*) INTO v_participa
            FROM participari p
            INNER JOIN echipe e ON p.id_echipa = e.id_echipa
            INNER JOIN evenimente ev ON p.id_eveniment = ev.id_eveniment
            WHERE p.id_echipa = p_id_echipa
            AND p.id_eveniment = p_id_eveniment;

            IF v_participa = 0 THEN
                RAISE ex_echipa_nu_participa;
            END IF;
        EXCEPTION
            WHEN NO_DATA_FOUND THEN
                RAISE ex_echipa_nu_participa;
        END;

        BEGIN
            SELECT
                COUNT(DISTINCT i.id_intrebare) AS total_intrebari,
                COUNT(re.id_raspuns) AS total_raspunsuri,
                SUM(CASE WHEN re.este_corect = 'Y' THEN 1 ELSE 0 END) AS corecte,
                SUM(CASE WHEN re.este_corect = 'Y'
                         THEN NVL(re.puncte_acordate, 0)
                         ELSE 0 END) AS puncte_brute
            INTO v_numar_intrebari, v_numar_raspunsuri,
                 v_numar_corecte, v_scor_brut
            FROM intrebari i
            LEFT JOIN raspunsuri_echipa re ON i.id_intrebare = re.id_intrebare
                                           AND re.id_echipa = p_id_echipa
            WHERE i.id_eveniment = p_id_eveniment;

            v_scor_brut := NVL(v_scor_brut, 0);

        EXCEPTION
            WHEN NO_DATA_FOUND THEN
                v_scor_brut := 0;
                v_numar_intrebari := 0;
                v_numar_raspunsuri := 0;
                v_numar_corecte := 0;
        END;

        IF p_aplicare_penalizari = 'Y' THEN
            BEGIN
                SELECT NVL(SUM(ui.puncte_deduse), 0)
                INTO v_penalizari_indicii
                FROM utilizari_indicii ui
                WHERE ui.id_echipa = p_id_echipa
                AND EXISTS (
                    SELECT 1
                    FROM indicii ind
                    INNER JOIN intrebari i ON ind.id_intrebare = i.id_intrebare
                    WHERE ind.id_indiciu = ui.id_indiciu
                    AND i.id_eveniment = p_id_eveniment
                );
            EXCEPTION
                WHEN NO_DATA_FOUND THEN
                    v_penalizari_indicii := 0;
            END;
        END IF;

        IF v_numar_intrebari > 0 THEN
            v_procent_completare :=
                ROUND((v_numar_raspunsuri * 100.0) / v_numar_intrebari, 2);

            IF v_procent_completare >= 80 THEN
                v_bonus_viteza := v_scor_brut * 0.1;
            ELSIF v_procent_completare >= 50 THEN
                v_bonus_viteza := v_scor_brut * 0.05;
            END IF;
        END IF;

        v_scor_final := v_scor_brut - v_penalizari_indicii + v_bonus_viteza;

        IF v_scor_final < 0 THEN
            RAISE_APPLICATION_ERROR(-20005,
                'Date inconsistente: scorul final nu poate fi negativ. ' ||
                'Scor brut: ' || v_scor_brut ||
                ', Penalizări: ' || v_penalizari_indicii);
        END IF;

        INSERT INTO mesaje (tip_mesaj, mesaj)
        VALUES ('E',
                'Echipa ' || p_id_echipa || ', Eveniment ' || p_id_eveniment ||
                ': Scor brut=' || v_scor_brut ||
                ', Penalizări=' || v_penalizari_indicii ||
                ', Bonus=' || v_bonus_viteza ||
                ', Final=' || v_scor_final);
        COMMIT;

        RETURN ROUND(v_scor_final, 2);

    EXCEPTION
        WHEN ex_echipa_inexistenta THEN
            INSERT INTO mesaje (tip_mesaj, mesaj)
            VALUES ('E',
                    'Echipa cu ID ' || p_id_echipa || ' nu există');
            COMMIT;
            RAISE_APPLICATION_ERROR(-20001,
                'Echipa cu ID ' || p_id_echipa || ' nu există în sistem');

        WHEN ex_eveniment_inexistent THEN
            INSERT INTO mesaje (tip_mesaj, mesaj)
            VALUES ('E',
                    'Evenimentul cu ID ' || p_id_eveniment || ' nu există');
            COMMIT;
            RAISE_APPLICATION_ERROR(-20002,
                'Evenimentul cu ID ' || p_id_eveniment || ' nu există în sistem');

        WHEN ex_echipa_nu_participa THEN
            INSERT INTO mesaje (tip_mesaj, mesaj)
            VALUES ('E',
                    'Echipa ' || p_id_echipa ||
                    ' nu participă la evenimentul ' || p_id_eveniment);
            COMMIT;
            RAISE_APPLICATION_ERROR(-20003,
                'E ' || p_id_echipa ||
                ' nu participă la evenimentul cu ID ' || p_id_eveniment);

        WHEN OTHERS THEN
            DECLARE
                v_eroare VARCHAR2(500) := SQLERRM;
                v_cod NUMBER := SQLCODE;
            BEGIN
                INSERT INTO mesaje (tip_mesaj, mesaj)
                VALUES ('E', 'Eroare neasteptata: ' || v_eroare || ' - ' || TO_CHAR(v_cod));
                COMMIT;
            END;
            RAISE_APPLICATION_ERROR(-20099,
                'Eroare generala in calculeaza_scor_adjusted: ' || SQLERRM);

    END calculeaza_scor_ajustat;

    -- Adauga raspunsul unei echipe la o intrebare (declanseaza trigger ROW)
    PROCEDURE adauga_raspuns_echipa (
        p_id_echipa IN NUMBER,
        p_id_intrebare IN NUMBER,
        p_raspuns IN VARCHAR2,
        p_puncte IN NUMBER DEFAULT 0
    ) IS
        v_existe_echipa NUMBER;
        v_existe_intrebare NUMBER;
    BEGIN
        SELECT COUNT(*) INTO v_existe_echipa
        FROM echipe WHERE id_echipa = p_id_echipa;
        
        IF v_existe_echipa = 0 THEN
            RAISE_APPLICATION_ERROR(-20201, 
                'Echipa cu ID ' || p_id_echipa || ' nu exista!');
        END IF;
        
        SELECT COUNT(*) INTO v_existe_intrebare
        FROM intrebari WHERE id_intrebare = p_id_intrebare;
        
        IF v_existe_intrebare = 0 THEN
            RAISE_APPLICATION_ERROR(-20202, 
                'Intrebarea cu ID ' || p_id_intrebare || ' nu exista!');
        END IF;
        
        IF p_raspuns IS NULL OR LENGTH(TRIM(p_raspuns)) = 0 THEN
            RAISE_APPLICATION_ERROR(-20203, 
                'Raspunsul nu poate fi gol!');
        END IF;
        
        INSERT INTO raspunsuri_echipa (id_echipa, id_intrebare, raspuns_dat, puncte_acordate)
        VALUES (p_id_echipa, p_id_intrebare, p_raspuns, p_puncte);
        
        DBMS_OUTPUT.PUT_LINE('Raspuns adaugat pentru echipa ' || p_id_echipa || 
                             ' la intrebarea ' || p_id_intrebare);
        COMMIT;
        
    EXCEPTION
        WHEN OTHERS THEN
            ROLLBACK;
            DBMS_OUTPUT.PUT_LINE('Eroare la adaugare raspuns: ' || SQLERRM);
            RAISE;
    END adauga_raspuns_echipa;

    -- Actualizeaza scorurile pentru toate participarile la un eveniment (declanseaza trigger STATEMENT)
    PROCEDURE actualizeaza_mai_multe_participari (
        p_id_eveniment IN NUMBER,
        p_bonus_puncte IN NUMBER DEFAULT 10
    ) IS
        v_existe_eveniment NUMBER;
        v_randuri_afectate NUMBER;
    BEGIN
        SELECT COUNT(*) INTO v_existe_eveniment
        FROM evenimente WHERE id_eveniment = p_id_eveniment;

        IF v_existe_eveniment = 0 THEN
            RAISE_APPLICATION_ERROR(-20301,
                'Evenimentul cu ID ' || p_id_eveniment || ' nu exista!');
        END IF;

        IF p_bonus_puncte < 0 THEN
            RAISE_APPLICATION_ERROR(-20302,
                'Bonus puncte nu poate fi negativ!');
        END IF;

        UPDATE participari
        SET scor_final = scor_final + p_bonus_puncte
        WHERE id_eveniment = p_id_eveniment;

        v_randuri_afectate := SQL%ROWCOUNT;

        DBMS_OUTPUT.PUT_LINE('Actualizate ' || v_randuri_afectate ||
                             ' participari pentru evenimentul ' || p_id_eveniment ||
                             ' cu bonus ' || p_bonus_puncte || ' puncte');
        DBMS_OUTPUT.PUT_LINE('Triggerul STATEMENT s-a declansat O SINGURA DATA!');
        COMMIT;

    EXCEPTION
        WHEN OTHERS THEN
            ROLLBACK;
            DBMS_OUTPUT.PUT_LINE('Eroare la actualizare participari: ' || SQLERRM);
            RAISE;
    END actualizeaza_mai_multe_participari;

END pkg_echipe_evenimente;
/