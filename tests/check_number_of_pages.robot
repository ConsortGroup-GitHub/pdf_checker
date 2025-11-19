*** Settings ***
Library    PyPDF2
Library    OperatingSystem

*** Variables ***
${PDF_FILE}    pdfs/sample.pdf
${EXPECTED_PAGES}    33

*** Test Cases ***
Valider Le Nombre De Pages Du PDF
    [Documentation]    Vérifie que le PDF contient le nombre de pages attendu
    [Tags]    pdf    validation
    
    ${nb_pages}=    Obtenir Nombre De Pages    ${PDF_FILE}
    Should Be Equal As Integers    ${nb_pages}    ${EXPECTED_PAGES}
    ...    msg=Le PDF devrait contenir ${EXPECTED_PAGES} pages mais en contient ${nb_pages}

*** Keywords ***
Obtenir Nombre De Pages
    [Documentation]    Retourne le nombre de pages d'un fichier PDF
    [Arguments]    ${pdf_path}
    
    # Vérifier que le fichier existe
    File Should Exist    ${pdf_path}
    
    # Ouvrir le PDF et compter les pages
    ${pdf_reader}=    Evaluate    PyPDF2.PdfReader(open('${pdf_path}', 'rb'))    modules=PyPDF2
    ${nb_pages}=    Evaluate    len($pdf_reader.pages)
    
    Log    Le PDF contient ${nb_pages} pages
    RETURN    ${nb_pages}