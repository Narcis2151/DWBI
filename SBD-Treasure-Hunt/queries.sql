-- Să se afișeze pentru fiecare eveniment numele, luna și anul organizării, numărul de echipe participante, scorul mediu și maxim, dar doar pentru evenimentele cu mai mult de 2 echipe participante, ordonate descrescător după scorul mediu.
SELECT e.nume_eveniment,
       UPPER(TO_CHAR(e.data_start, 'Month')) AS luna_organizare,
       TO_CHAR(e.data_start, 'YYYY')         AS an,
       COUNT(p.id_echipa)                    AS numar_echipe,
       ROUND(AVG(p.scor_final), 2)           AS scor_mediu,
       MAX(p.scor_final)                     AS scor_maxim
FROM evenimente e
         INNER JOIN participari p ON e.id_eveniment = p.id_eveniment
GROUP BY e.id_eveniment,
         e.nume_eveniment,
         e.data_start
HAVING COUNT(p.id_echipa) > 2
ORDER BY scor_mediu DESC;

-- Să se afișeze ierarhia întrebărilor pentru un eveniment (întrebări părinte și copii), incluzând nivelul în ierarhie, path-ul complet și textul întrebării trunchiat la 50 caractere.
SELECT LEVEL                                                       AS nivel_ierarhie,
       LPAD(' ', (LEVEL - 1) * 2) || SUBSTR(text_intrebare, 1, 50) AS intrebare_trunchiata,
       SYS_CONNECT_BY_PATH(id_intrebare, ' -> ')                   AS path_ierarhie,
       NVL(nd.nume_nivel, 'Fara nivel')                            AS dificultate
FROM intrebari i
         LEFT JOIN niveluri_dificultate nd ON i.id_dificultate = nd.id_dificultate
WHERE id_eveniment = 1
START WITH id_parinte IS NULL
CONNECT BY PRIOR
               id_intrebare = id_parinte
ORDER SIBLINGS BY id_intrebare;

-- Să se afișeze toți utilizatorii și toate echipele, arătând relația membru-echipă (dacă există), vechimea în echipă în luni și clasificarea vechimii.
SELECT
    NVL(u.nume_utilizator, 'Fara utilizator') AS utilizator,
    NVL(ech.nume_echipa, 'Fara echipa') AS echipa,
    CASE
        WHEN me.data_alaturare IS NOT NULL THEN
            MONTHS_BETWEEN(SYSDATE, me.data_alaturare)
        ELSE NULL
    END AS vechime_luni,
    DECODE(
        SIGN(MONTHS_BETWEEN(SYSDATE, NVL(me.data_alaturare, SYSDATE)) - 12),
        1, 'Veteran',
        0, 'Veteran',
        'Nou'
    ) AS clasificare
FROM utilizatori u
FULL OUTER JOIN membri_echipa me ON u.id_utilizator = me.id_utilizator
FULL OUTER JOIN echipe ech ON me.id_echipa = ech.id_echipa
ORDER BY vechime_luni DESC NULLS LAST;

-- Să se afișeze utilizatorii care sunt fie administratori, fie membri ai echipelor cu scor > 100, evidențiind sursa (rol sau scor echipă)
SELECT u.nume_utilizator, 'Administrator' AS categorie, r.denumire
FROM utilizatori u
INNER JOIN roluri r ON u.id_rol = r.id_rol
WHERE LOWER(r.denumire) LIKE '%admin%'
UNION
SELECT DISTINCT u.nume_utilizator, 'Membru echipă top', e.nume_echipa
FROM utilizatori u
INNER JOIN membri_echipa me ON u.id_utilizator = me.id_utilizator
INNER JOIN echipe e ON me.id_echipa = e.id_echipa
INNER JOIN participari p ON e.id_echipa = p.id_echipa
WHERE p.scor_final > 100
ORDER BY categorie, nume_utilizator;

-- Să se calculeze pentru fiecare nivel de dificultate statistici despre întrebări (număr, procent din total, răspunsuri corecte medii) folosind o subinterogare în FROM.
SELECT
    nivel,
    numar_intrebari,
    ROUND(numar_intrebari * 100.0 / SUM(numar_intrebari) OVER(), 2) AS procent_din_total,
    NVL(raspunsuri_corecte_medii, 0) AS avg_corecte
FROM (
    SELECT
        NVL(nd.nume_nivel, 'Nedefinit') AS nivel,
        COUNT(i.id_intrebare) AS numar_intrebari,
        AVG(
            (SELECT COUNT(*)
             FROM raspunsuri_echipa re
             WHERE re.id_intrebare = i.id_intrebare
             AND re.este_corect = 'Y')
        ) AS raspunsuri_corecte_medii
    FROM intrebari i
    LEFT JOIN niveluri_dificultate nd ON i.id_dificultate = nd.id_dificultate
    GROUP BY nd.id_dificultate, nd.nume_nivel
)
ORDER BY numar_intrebari DESC;

-- Să se afișeze echipele care au un scor mediu mai mare decât scorul mediu general al tuturor echipelor, incluzând numărul de indicii folosite.
SELECT
    e.nume_echipa,
    ROUND(AVG(p.scor_final), 2) AS scor_mediu_echipa,
    (SELECT ROUND(AVG(scor_final), 2) FROM participari) AS scor_mediu_general,
    (SELECT COUNT(*)
     FROM utilizari_indicii ui
     WHERE ui.id_echipa = e.id_echipa) AS indicii_folosite
FROM echipe e
INNER JOIN participari p ON e.id_echipa = p.id_echipa
GROUP BY e.id_echipa, e.nume_echipa
HAVING AVG(p.scor_final) > (SELECT AVG(scor_final) FROM participari)
ORDER BY scor_mediu_echipa DESC;

-- Să se clasifice evenimentele în funcție de perioada desfășurării (trecut, curent, viitor) și durata lor în ore, afișând și prima zi a lunii de start.
SELECT NUME_EVENIMENT,
       TO_CHAR(data_start, 'DD.MM.YYYY HH24:MI')      AS inceput,
       TO_CHAR(data_sfarsit, 'DD.MM.YYYY HH24:MI')    AS sfarsit,
       TRUNC(data_sfarsit - DATA_START)               AS durata_zile,
       CASE
           WHEN data_sfarsit < SYSDATE THEN 'Finalizat'
           WHEN data_start > SYSDATE THEN 'Viitor'
           ELSE 'In desfasurare'
           END                                        AS status,
       CASE
           WHEN TRUNC(CAST(data_sfarsit AS DATE) - CAST(data_start AS DATE)) < 1 THEN 'Scurt'
           WHEN TRUNC(CAST(data_sfarsit AS DATE) - CAST(data_start AS DATE)) <= 7 THEN 'Mediu'
           ELSE 'Lung'
           END                                        AS clasificare_durata,
       TO_CHAR(TRUNC(data_start, 'MM'), 'DD.MM.YYYY') AS prima_zi_luna
FROM evenimente e
ORDER BY data_start;

-- Să se găsească echipele care au răspuns la TOATE întrebările din evenimentul cu id = 5
SELECT e.nume_echipa
FROM echipe e
WHERE NOT EXISTS (
    SELECT i.id_intrebare
    FROM intrebari i
    WHERE i.id_eveniment = 5
    MINUS
    SELECT re.id_intrebare
    FROM raspunsuri_echipa re
    WHERE re.id_echipa = e.id_echipa
);

--Să se afișeze toate locațiile cu numărul de întrebări asociate, latitudine/longitudine formatate, dar doar pentru locațiile cu mai mult de 1 întrebare sau fără întrebări deloc.
SELECT
    l.nume_locatie,
    SUBSTR(l.adresa, 1, 30) AS adresa_scurta,
    NVL(TO_CHAR(l.latitudine, '90.999999'), 'N/A') AS lat,
    NVL(TO_CHAR(l.longitudine, '990.999999'), 'N/A') AS lon,
    COUNT(i.id_intrebare) AS numar_intrebari,
    CASE
        WHEN COUNT(i.id_intrebare) = 0 THEN 'Nefolosita'
        WHEN COUNT(i.id_intrebare) > 3 THEN 'Populara'
        ELSE 'Normala'
    END AS popularitate
FROM locatii l
LEFT JOIN intrebari i ON l.id_locatie = i.id_locatie
GROUP BY l.id_locatie, l.nume_locatie, l.adresa, l.latitudine, l.longitudine
HAVING COUNT(i.id_intrebare) != 1
ORDER BY numar_intrebari DESC;

--Să se afișeze utilizatorii care au răspuns corect la mai multe întrebări decât media răspunsurilor corecte per utilizator, incluzând și procentul de penalizare din indicii.
SELECT
    u.nume_utilizator,
    LOWER(u.email) AS email_lower,
    COUNT(re.id_raspuns) AS total_raspunsuri,
    SUM(CASE WHEN re.este_corect = 'Y' THEN 1 ELSE 0 END) AS raspunsuri_corecte,
    NVL(ROUND(AVG(ui.puncte_deduse), 2), 0) AS medie_penalizari
FROM utilizatori u
INNER JOIN membri_echipa me ON u.id_utilizator = me.id_utilizator
INNER JOIN raspunsuri_echipa re ON me.id_echipa = re.id_echipa
LEFT JOIN utilizari_indicii ui ON me.id_echipa = ui.id_echipa
GROUP BY u.id_utilizator, u.nume_utilizator, u.email
HAVING SUM(CASE WHEN re.este_corect = 'Y' THEN 1 ELSE 0 END) > (
    SELECT AVG(corecte)
    FROM (
        SELECT COUNT(*) AS corecte
        FROM raspunsuri_echipa
        WHERE este_corect = 'Y'
        GROUP BY id_echipa
    )
)
ORDER BY raspunsuri_corecte DESC;

--Să se găsească utilizatorii care sunt în echipe dar nu au niciodată folosit indicii (MINUS), și apoi utilizatorii care sunt atât în echipe cu scor mare cât și au răspuns corect (INTERSECT).
SELECT u.nume_utilizator, 'Fără indicii' AS categorie
FROM utilizatori u
INNER JOIN membri_echipa me ON u.id_utilizator = me.id_utilizator
MINUS
SELECT DISTINCT u.nume_utilizator, 'Fără indicii'
FROM utilizatori u
INNER JOIN membri_echipa me ON u.id_utilizator = me.id_utilizator
INNER JOIN utilizari_indicii ui ON me.id_echipa = ui.id_echipa

UNION ALL

SELECT DISTINCT nume_utilizator, 'Performant' AS categorie
FROM (
    SELECT u.nume_utilizator
    FROM utilizatori u
    INNER JOIN membri_echipa me ON u.id_utilizator = me.id_utilizator
    INNER JOIN participari p ON me.id_echipa = p.id_echipa
    WHERE p.scor_final > 50

    INTERSECT

    SELECT u.nume_utilizator
    FROM utilizatori u
    INNER JOIN membri_echipa me ON u.id_utilizator = me.id_utilizator
    INNER JOIN raspunsuri_echipa re ON me.id_echipa = re.id_echipa
    WHERE re.este_corect = 'Y'
)
ORDER BY categorie, nume_utilizator;

-- Să se afișeze toate întrebările și răspunsurile echipelor (dacă există), cu calculul punctajului efectiv și clasificarea performanței.
SELECT
    i.id_intrebare,
    SUBSTR(i.text_intrebare, 1, 40) || '...' AS intrebare,
    NVL(e.nume_echipa, 'Fara raspuns') AS echipa,
    NVL(re.raspuns_dat, 'N/A') AS raspuns,
    DECODE(re.este_corect, 'Y', 'Corect', 'N', 'Gresit', 'Nerezolvat') AS status,
    NULLIF(re.puncte_acordate, 0) AS puncte,
    CASE
        WHEN re.puncte_acordate IS NULL THEN 'Nesolvat'
        WHEN re.puncte_acordate >= nd.puncte_baza THEN 'Excelent'
        WHEN re.puncte_acordate >= nd.puncte_baza * 0.5 THEN 'Bun'
        ELSE 'Slab'
    END AS performanta
FROM intrebari i
LEFT JOIN niveluri_dificultate nd ON i.id_dificultate = nd.id_dificultate
RIGHT JOIN raspunsuri_echipa re ON i.id_intrebare = re.id_intrebare
LEFT JOIN echipe e ON re.id_echipa = e.id_echipa
ORDER BY i.id_intrebare, performanta DESC;

--Să se afișeze evenimentele cu data estimată de reluare (peste 6 luni), durata în luni între start și sfârșit, și clasificarea în trimestre.
SELECT
    nume_eveniment,
    TO_CHAR(data_start, 'DD-MON-YYYY') AS data_start_fmt,
    TO_CHAR(ADD_MONTHS(data_sfarsit, 6), 'DD-MON-YYYY') AS estimare_reluare,
    ROUND(MONTHS_BETWEEN(data_sfarsit, data_start), 2) AS durata_luni,
    CASE
        WHEN TO_CHAR(data_start, 'Q') = '1' THEN 'T1 - Ianuarie-Martie'
        WHEN TO_CHAR(data_start, 'Q') = '2' THEN 'T2 - Aprilie-Iunie'
        WHEN TO_CHAR(data_start, 'Q') = '3' THEN 'T3 - Iulie-Septembrie'
        ELSE 'T4 - Octombrie-Decembrie'
    END AS trimestru,
    INSTR(LOWER(nume_eveniment), 'hunt') AS pozitie_hunt,
    (SELECT COUNT(*)
     FROM participari p
     WHERE p.id_eveniment = e.id_eveniment) AS numar_participanti
FROM evenimente e
WHERE MONTHS_BETWEEN(data_sfarsit, data_start) >= 0
ORDER BY data_start DESC;

-- Să se afișeze pentru fiecare echipă numele (în litere mari), numărul de membri, numărul de participări și procentul de răspunsuri corecte, incluzând echipele care nu au dat niciun răspuns.
SELECT UPPER(e.nume_echipa) AS echipa,
       (SELECT COUNT(*) FROM membri_echipa me WHERE me.id_echipa = e.id_echipa) AS numar_membri,
       (SELECT COUNT(*) FROM participari p WHERE p.id_echipa = e.id_echipa) AS numar_participari,
       tot.total_answers as total_raspunsuri,
       tot.correct_answers as raspunsuri_corecte,
       CASE
         WHEN COALESCE(tot.total_answers, 0) = 0 THEN 'Fara Raspunsuri'
         ELSE TO_CHAR(ROUND(100.0 * tot.correct_answers / tot.total_answers, 2)) || '%'
       END AS procent_corecte
FROM echipe e
LEFT JOIN (
    SELECT re.id_echipa,
           COUNT(*) AS total_answers,
           SUM(CASE WHEN re.este_corect = 'Y' THEN 1 ELSE 0 END) AS correct_answers
    FROM raspunsuri_echipa re
    GROUP BY re.id_echipa
) tot ON tot.id_echipa = e.id_echipa
ORDER BY numar_participari DESC;

-- Să se genereze un raport complet cu echipele, performanța lor pe evenimente, si procentul întrebărilor rezolvate
WITH statistici_echipe AS (
    SELECT
        e.id_echipa,
        UPPER(e.nume_echipa) AS nume_echipa,
        COUNT(DISTINCT me.id_utilizator) AS membri,
        NVL(AVG(p.scor_final), 0) AS scor_mediu,
        (SELECT COUNT(*)
         FROM utilizari_indicii ui
         WHERE ui.id_echipa = e.id_echipa) AS total_indicii
    FROM echipe e
    LEFT JOIN membri_echipa me ON e.id_echipa = me.id_echipa
    LEFT JOIN participari p ON e.id_echipa = p.id_echipa
    GROUP BY e.id_echipa, e.nume_echipa
)
SELECT
    se.nume_echipa,
    se.membri,
    ROUND(se.scor_mediu, 2) AS scor_mediu,
    se.total_indicii,
    DECODE(
        SIGN(se.scor_mediu - 100),
        1, 'TOP',
        0, 'MEDIU',
        -1, 'INCEPĂTOR',
        'NECUNOSCUT'
    ) AS categorie,
    CASE
        WHEN NULLIF(rasp.total_raspunsuri, 0) IS NOT NULL
        THEN ROUND(rasp.corecte * 100.0 / rasp.total_raspunsuri, 2)
        ELSE 0
    END AS procent_corectitudine
FROM statistici_echipe se
LEFT JOIN (
    SELECT
        id_echipa,
        COUNT(*) AS total_raspunsuri,
        SUM(CASE WHEN este_corect = 'Y' THEN 1 ELSE 0 END) AS corecte
    FROM raspunsuri_echipa
    GROUP BY id_echipa
) rasp ON se.id_echipa = rasp.id_echipa
WHERE se.membri > 0
ORDER BY categorie, scor_mediu DESC, procent_corectitudine DESC;