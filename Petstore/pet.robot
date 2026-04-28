*** Settings ***
Library      RequestsLibrary
Library     Collections
Library     JSONLibrary

*** Variables ***
${BASE_URL}    https://petstore.swagger.io/v2

*** Test Cases ***
Add Pet
    Create Session    petapi    ${BASE_URL}  verify=True

    ${payload}=    Load Json From File    ${CURDIR}/../data/add_pet.json

    ${response}=    Post On Session    petapi     /pet     json=${payload}
    Should Be Equal As Integers    ${response.status_code}    200
    Log To Console    ${response.json()}

    Set Suite Variable    ${PET_ID}   ${payload}[id]

Update Pet
    Create Session    petapi    ${BASE_URL}  verify=True
    ${payload}=    Load Json From File    ${CURDIR}/../data/update_pet.json

    ${response}=    Put On Session    petapi     /pet     json=${payload}
    Should Be Equal As Integers    ${response.status_code}    200
    Log To Console    ${response.json()}

Get Pet By Id
    Create Session    petapi    ${BASE_URL}  verify=True
    ${response}=    Get On Session    petapi     /pet/${PET_ID}
    Should Be Equal As Integers    ${response.status_code}    200
    Log To Console    ${response.json()}


Get Pet By Status
    Create Session    petapi    ${BASE_URL}  verify=True

    ${qp}=    Create Dictionary    status=available

    ${response}=    Get On Session    petapi     /pet/findByStatus     params=${qp}
    Should Be Equal As Integers    ${response.status_code}    200
    Log To Console    ${response.json()}

Upload Pet Image
    Create Session    petapi    ${BASE_URL}  verify=True

    ${from_data}=    Create Dictionary  additionalMetadata=Flatline image
    ${file_path}=    Set Variable    ${CURDIR}/../data/gettyimages-586890581.avif

    ${file}=    Evaluate    {'file': open($file_path, 'rb')}

    ${response}=    Post On Session    petapi     /pet/${PET_ID}/uploadImage
    ...   data=${from_data}
    ...   files=${file}

    Should Be Equal As Integers    ${response.status_code}    200
    Log To Console    ${response.json()}


Update Pet With Post
    Create Session    petapi    ${BASE_URL}  verify=True
    ${from_data}=    Create Dictionary  name=Flatline  status=sold

    ${response}=    Post On Session    petapi     /pet/${PET_ID}
    ...   data=${from_data}
    Should Be Equal As Integers    ${response.status_code}    200
    Log To Console    ${response.json()}


Delete Pet By Id
    Create Session    petapi    ${BASE_URL}  verify=True
    ${response}=    Delete On Session    petapi     /pet/${PET_ID}
    Should Be Equal As Integers    ${response.status_code}    200
    Log To Console    Pet with ID ${PET_ID} deleted successfully.

