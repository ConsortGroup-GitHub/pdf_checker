*** Settings ***
Library           OperatingSystem
Library           Collections
Library           ../resources/PDFKeywords.py

*** Variables ***
${PDF_PATH}       pdfs/SampleSophie.pdf

@{TEXTS_AND_PAGES}
...    Données administratives    1
...    POELYMUSXRQX    1
...    Flyer Espace Client    4


*** Test Cases ***
Vérifier Plusieurs Textes sur Plusieurs Pages
    [Documentation]    Vérifie que chaque texte attendu est présent à la page indiquée du PDF
    @{failures}=    Create List
    FOR    ${text}    ${page}    IN    @{TEXTS_AND_PAGES}
        Log    Vérification du texte "${text}" à la page ${page}
        ${status}=    Run Keyword And Return Status    Text Should Be On Page    ${PDF_PATH}    ${page}    ${text}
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