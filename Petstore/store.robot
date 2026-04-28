*** Settings ***
Library      RequestsLibrary
Library     Collections

*** Variables ***
${BASE_URL}    https://petstore.swagger.io/v2

*** Test Cases ***
Pet Inventories
   [Documentation]    Get pet inventories by status
   Create Session    petapi    ${BASE_URL}  verify=True
   ${response}=    Get On Session    petapi     /store/inventory
   Should Be Equal As Integers    ${response.status_code}    200
   ${body}=    Set Variable    ${response.json()}
   Log To Console    ${body}
   Log To Console    ${response.status_code}


Place Order
   [Documentation]    Place an order for a pet
   Create Session    petapi    ${BASE_URL}  verify=True
   ${payload}=    Create Dictionary
   ...  id=12395
   ...  petId=54321
   ...  quantity=1
   ...  shipDate=2024-06-01T12:00:00.000Z
   ...  status=placed
   ...  complete=true
   ${response}=    Post On Session    petapi     /store/order     json=${payload}

   Should Be Equal As Integers    ${response.status_code}    200
   ${body}=    Set Variable    ${response.json()}

   Should Be Equal As Integers    ${body}[id]    12395
   Should Be Equal As Strings    ${body}[status]    placed

   Log To Console    ${body}
   Log To Console    ${response.status_code}

   Set Suite Variable    ${ORDER_ID}    ${body}[id]


Get Order By Id
   [Documentation]    Get order details by order ID
   Create Session    petapi    ${BASE_URL}  verify=True
   ${response}=    Get On Session    petapi     /store/order/${ORDER_ID}

   Should Be Equal As Integers    ${response.status_code}    200
   ${body}=    Set Variable    ${response.json()}

   Log To Console    ${body}
   Log To Console    ${response.status_code}


Delete Order By Id
    [Documentation]    Delete an order by order ID
    Create Session    petapi    ${BASE_URL}  verify=True
    ${response}=    Delete On Session    petapi     /store/order/${ORDER_ID}
    Should Be Equal As Integers    ${response.status_code}    200
    Log To Console    Order with ID ${ORDER_ID} deleted successfully.

E2E
    [Documentation]    End-to-end test for placing, retrieving, and deleting an order
    Create Session    e2eapi    ${BASE_URL}  verify=True
    ${payload}=    Create Dictionary
    ...  id=12396
    ...  petId=54322
    ...  quantity=1
    ...  shipDate=2024-06-01T12:00:00.000Z
    ...  status=placed
    ...  complete=true
    ${res1}=    Post On Session    e2eapi     /store/order     json=${payload}
    Should Be Equal As Integers    ${res1.status_code}    200
    ${body}=    Set Variable    ${res1.json()}
    Set Suite Variable    ${ORDER_ID}     ${body}[id]
    Log To Console    Created an order

    ${res2}=    Get On Session    e2eapi     /store/order/${ORDER_ID}
    Should Be Equal As Integers    ${res2.status_code}    200
    Log To Console    Got the order by id

    ${res3}=    Delete On Session    e2eapi     /store/order/${ORDER_ID}
    Should Be Equal As Integers    ${res3.status_code}    200

    Log To Console    e2e successfull