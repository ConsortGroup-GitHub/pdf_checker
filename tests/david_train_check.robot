*** Settings ***
Library           SeleniumLibrary
Library           OperatingSystem
Library           Collections
Library           RequestsLibrary
Library           ../resources/PDFKeywords.py

*** Variables ***
${BROWSER}        Chrome
${PDF_URL}        https://monbillet.sncf/e-billet?KEY2=DCTEII2KGFFCJAZAAF4NPZ3HR2TDG5JLGHWI73G2D5IEASMPCXO3YW6G37TY5SCLMLTPURLT2MXLZP24LYUHYWYOPJGYIX5OA6XHZCTYZ6ABMKMLJC6K7G7ZNPS75WJ4&LANG=FR&TYPE=CONF
${DOWNLOAD_DIR}   ${CURDIR}${/}downloads
${PDF_FILE}       ${DOWNLOAD_DIR}${/}document.pdf

@{TEXTS_AND_PAGES}
...    RSWLQ4    1
...    LILLE FLANDRES    1
...    PARIS NORD    1
...    Voiture 13 Bas - Place 21    1
...    RSWLQ4    2

*** Test Cases ***
Télécharger et Vérifier Plusieurs Textes sur Plusieurs Pages
    [Documentation]    Télécharge un PDF depuis une URL et vérifie que chaque texte attendu est présent à la page indiquée
    [Setup]    Préparer Dossier Téléchargement
    
    # Télécharger le PDF
    Télécharger PDF    ${PDF_URL}    ${PDF_FILE}
    
    # Vérifier que le fichier existe
    File Should Exist    ${PDF_FILE}
    
    # Effectuer les contrôles
    @{failures}=    Create List
    FOR    ${text}    ${page}    IN    @{TEXTS_AND_PAGES}
        Log    Vérification du texte "${text}" à la page ${page}
        ${status}=    Run Keyword And Return Status    Text Should Be On Page    ${PDF_FILE}    ${page}    ${text}
        IF    not ${status}
            ${error_msg}=    Set Variable    ❌ Le texte '${text}' n'a pas été trouvé à la page ${page}
            Log    ${error_msg}    level=WARN
            Append To List    ${failures}    ${error_msg}
        ELSE
            Log    ✅ Le texte '${text}' a été trouvé à la page ${page}
        END
    END
    
    ${nb_failures}=    Get Length    ${failures}
    IF    ${nb_failures} > 0
        ${failure_summary}=    Catenate    SEPARATOR=\n    @{failures}
        Fail    ${nb_failures} contrôle(s) en échec:\n${failure_summary}
    END
    
    [Teardown]    Nettoyer Téléchargement


Télécharger et Vérifier Texte Simple
    [Documentation]    Exemple simple de vérification d'un seul texte sur une page donnée
    [Setup]    Préparer Dossier Téléchargement
    
    # Télécharger le PDF
    Télécharger PDF    ${PDF_URL}    ${PDF_FILE}
    File Should Exist    ${PDF_FILE}
    
    # Vérifier un texte spécifique à une page précise
    Text Should Be On Page    ${PDF_FILE}    1    RSWLQ4
    Text Should Be On Page    ${PDF_FILE}    2    RSWLQ4
    
    [Teardown]    Nettoyer Téléchargement


*** Keywords ***
Préparer Dossier Téléchargement
    Create Directory    ${DOWNLOAD_DIR}

Télécharger PDF
    [Arguments]    ${url}    ${destination}
    Create Session    pdf_session    ${url}    verify=True
    ${response}=    GET On Session    pdf_session    url=${EMPTY}    expected_status=200
    Create Binary File    ${destination}    ${response.content}
    Log    PDF téléchargé: ${destination}

Nettoyer Téléchargement
    Run Keyword And Ignore Error    Remove File    ${PDF_FILE}
    Run Keyword And Ignore Error    Remove Directory    ${DOWNLOAD_DIR}