*** Settings ***
Library           OperatingSystem
Library           Collections
Library           ../resources/PDFKeywords.py

*** Variables ***
${PDF_PATH}       pdfs/sample.pdf

@{TEXTS_AND_PAGES}
...    VariaInvest - Assurance vie épargne à primes périodiques    1
...    Prévoyance libre (3b)    1
...    Description de l'assurance principale    1
...    Conditions d'assurances    1
...    CGA 12002 - Edition 01.05.2023    1
...    CPA 10507 - Edition 01.05.2023    1
...    Prestations assurées    2
...    Financement de l'assurance    2
...    218.15    2
...    2'617.80    2
...    Répartition de la prime d'épargne    3
...    Participation aux excédents    3
...    Evolution des valeurs de l'assurance épargne selon 3 scénarios de    4
...    Informations complémentaires    8
...    Renseignements médicaux    8
...    Conformité fiscale    11
...    Compte-rendu de l'entretien de conseil dans le domaine de l'assurance vie    12
...    Déclaration de contribuable (auto-certification EAR)    13
...    Proposition pour une assurance sur la vie    14
...    Personnes participant au contrat    14
...    Prestations et Primes    15
...    Bénéficiaires    16
...    Déclarations de Fanny Calabro    17
...    Activités sportives et relations avec l'étranger    17
...    Généralités    18
...    Renseignements médicaux    19
...    Origine/Provenance des fonds    21  
...    Identification du proposant et déclaration de l'ayant droit économique    22
...    Observations / remarques    23
...    Protection des données et dispositions finales    24
...    Conditions d'assurances    25
...    Signatures    25
...    Déclaration et signature de l'agent    25
...    Choix du plan d'investissement    26
...    Principales caractéristiques et principaux risques de placement collectifs de capitaux    30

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