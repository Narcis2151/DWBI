BEGIN
    pkg_echipe_evenimente.actualizeaza_mai_multe_participari(
        p_id_eveniment => 1,
        p_bonus_puncte => 5
    );
EXCEPTION
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('Exceptie: ' || SQLERRM);
END;
/


BEGIN
    pkg_echipe_evenimente.adauga_raspuns_echipa(
        p_id_echipa => 2,
        p_id_intrebare => 5,
        p_raspuns => 'Constitutia',
        p_puncte => 25
    );
EXCEPTION
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('Exceptie: ' || SQLERRM);
END;
/

BEGIN
    pkg_echipe_evenimente.adauga_raspuns_echipa(
        p_id_echipa => 3,
        p_id_intrebare => 2,
        p_raspuns => '1900',
        p_puncte => 25
    );
EXCEPTION
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('Exceptie: ' || SQLERRM);
END;
/



DECLARE
    v_scor NUMBER;
BEGIN
    v_scor := pkg_echipe_evenimente.calculeaza_scor_ajustat(
        p_id_echipa => 1,
        p_id_eveniment => 1,
        p_aplicare_penalizari => 'Y'
    );
    DBMS_OUTPUT.PUT_LINE('Scor ajustat calculat: ' || v_scor);
EXCEPTION
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('Exceptie capturata: ' || SQLERRM);
END;
/

DECLARE
    v_scor NUMBER;
BEGIN
    v_scor := CALCULEAZA_SCOR_AJUSTAT_V2(
        p_id_echipa => -5,
        p_id_eveniment => 1,
        p_aplicare_penalizari => 'Y'
    );
EXCEPTION
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('>>> EXCEPTIE CAPTURATA: ' || SQLERRM);
END;
/

DECLARE
    v_scor NUMBER;
BEGIN
    v_scor := pkg_echipe_evenimente.calculeaza_scor_ajustat(
        p_id_echipa => 999,
        p_id_eveniment => 1,
        p_aplicare_penalizari => 'Y'
    );
EXCEPTION
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('>>> EXCEPTIE CAPTURATA: ' || SQLERRM);
        DBMS_OUTPUT.PUT_LINE('    (Eroare -20001: Echipa inexistenta)');
END;
/

DECLARE
    v_scor NUMBER;
BEGIN
    v_scor := pkg_echipe_evenimente.calculeaza_scor_ajustat(
        p_id_echipa => 1,
        p_id_eveniment => 999,  -- Eveniment inexistent
        p_aplicare_penalizari => 'Y'
    );
EXCEPTION
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('>>> EXCEPTIE CAPTURATA: ' || SQLERRM);
        DBMS_OUTPUT.PUT_LINE('    (Eroare -20002: Eveniment inexistent)');
END;
/

DECLARE
    v_scor NUMBER;
BEGIN
    v_scor := pkg_echipe_evenimente.calculeaza_scor_ajustat(
        p_id_echipa => 3,
        p_id_eveniment => 4,
        p_aplicare_penalizari => 'Y'
    );
EXCEPTION
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('>>> EXCEPTIE CAPTURATA: ' || SQLERRM);
        DBMS_OUTPUT.PUT_LINE('    (Eroare -20003: Echipa nu participa)');
END;
/

DECLARE
    v_scor NUMBER;
BEGIN
    v_scor := pkg_echipe_evenimente.calculeaza_scor_ajustat(
        p_id_echipa => 1,
        p_id_eveniment => 1,
        p_aplicare_penalizari => 'X'
    );
EXCEPTION
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('>>> EXCEPTIE CAPTURATA: ' || SQLERRM);
        DBMS_OUTPUT.PUT_LINE('    (Eroare -20004: Parametru invalid)');
END;
/


BEGIN
    pkg_echipe_evenimente.analiza_performanta_echipe(
        p_scor_minim => 50,
        p_limita_echipe => 5
    );
EXCEPTION
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('Exceptie: ' || SQLERRM);
END;
/


BEGIN
    pkg_echipe_evenimente.raport_raspunsuri_echipe(
        p_id_eveniment => 1
    );
EXCEPTION
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('Exceptie: ' || SQLERRM);
END;
/


SELECT cod_mesaj, tip_mesaj, SUBSTR(mesaj, 1, 80) AS mesaj,
       TO_CHAR(creat_la, 'DD-MON HH24:MI:SS') AS data_creare
FROM mesaje
WHERE mesaj LIKE '%TRIGGER DDL%'
ORDER BY cod_mesaj DESC
FETCH FIRST 5 ROWS ONLY;
