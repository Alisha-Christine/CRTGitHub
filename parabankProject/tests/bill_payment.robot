*** Settings ***
Library                         QWeb
Resource                        ../resources/keywords.robot
Suite Setup                     Open Browser                about:blank                 chrome
Suite Teardown                  Close All Browsers


*** Variables ***
${Payee_Name}                   Nila Messi
${Payee_Address}                Mather villa
${Payee_City}                   Manglore
${Payee_State}                  Karnataka
${Payee_Zip}                    560010
${Payee_Phone}                  +916622334411
${Payee_Account}                ACT0001234
${Payee_Verify_Account}         ACT0001234
${Payee_Amount}                 3500


*** Test Cases ***
Bill Payment
    [Documentation]             Data driven: account, verify account and amount come from the BillPayData data table, one run per dataset.
    Appstate                    Home
    ClickText                   Bill Pay
    VerifyAll                   Payee Name,Address,City,State,Zip Code,Phone,Account,Verify Account,Amount,From account
    VerifyInputStatus           payee.name                  enabled
    VerifyInputStatus           amount                      enabled
    TypeText                    Payee Name                  ${Payee_Name}
    TypeText                    Address                     ${Payee_Address}
    TypeText                    City                        ${Payee_City}
    TypeText                    State                       ${Payee_State}
    TypeText                    Zip Code                    ${Payee_Zip}
    TypeText                    Phone                       ${Payee_Phone}

    #Values come from the BillPayData data table in a job run. A live session has no data table, so it falls back to the fixed variables
    ${has_table}=               Run Keyword And Return Status                           Variable Should Exist       ${BillPayData}
    ${bp_account}=              Run Keyword If              ${has_table}                Set Variable                ${BillPayData.account}      ELSE    Set Variable    ${Payee_Account}
    ${bp_verify}=               Run Keyword If              ${has_table}                Set Variable                ${BillPayData.verify_account}       ELSE            Set Variable               ${Payee_Verify_Account}
    ${bp_amount}=               Run Keyword If              ${has_table}                Set Variable                ${BillPayData.amount}       ELSE    Set Variable    ${Payee_Amount}
    Log                         Bill Pay values: account=${bp_account}, verify=${bp_verify}, amount=${bp_amount}, from data table=${has_table}

    #Empty values are skipped so the empty field validations can fire
    Run Keyword If              '${bp_account}' != ''       TypeText                    payee.accountNumber         ${bp_account}
    Run Keyword If              '${bp_verify}' != ''        TypeText                    verifyAccount               ${bp_verify}
    Run Keyword If              '${bp_amount}' != ''        TypeText                    amount                      ${bp_amount}
    ${Payers_Accounts_List}=    GetDropDownValues           fromAccountId
    ${Payment_Account}=         Set Variable                ${Payers_Accounts_List}[0]
    DropDown                    fromAccountId               ${Payment_Account}
    VerifySelectedOption        fromAccountId               ${Payment_Account}
    VerifyInputValue            payee.name                  ${Payee_Name}
    VerifyInputValue            payee.address.zipCode       ${Payee_Zip}

    Run Keyword If              '${bp_amount}' != ''        VerifyInputValue            amount                      ${bp_amount}
    Run Keyword If              '${bp_verify}' != ''        VerifyInputValue            verifyAccount               ${bp_verify}
    ClickItem                   Send Payment
    #Checks whichever validations these values should trigger. Valid values must reach the confirmation page
    Verify Bill Pay Validations                             ${bp_account}               ${bp_verify}                ${bp_amount}

    LogScreenshot



*** Keywords ***
Submit Bill Pay With Values
    [Documentation]             Opens a fresh Bill Pay form, types the given account values and amount, clicks Send Payment and verifies the result.
    [Arguments]                 ${account}                  ${verify_account}           ${amount}
    ClickText                   Bill Pay
    VerifyAll                   Payee Name,Address,City,State,Zip Code,Phone,Account,Verify Account,Amount,From account
    TypeText                    Payee Name                  ${Payee_Name}
    TypeText                    Address                     ${Payee_Address}
    TypeText                    City                        ${Payee_City}
    TypeText                    State                       ${Payee_State}
    TypeText                    Zip Code                    ${Payee_Zip}
    TypeText                    Phone                       ${Payee_Phone}
    Run Keyword If              '${account}' != ''          TypeText                    payee.accountNumber         ${account}
    Run Keyword If              '${verify_account}' != ''                               TypeText                    verifyAccount               ${verify_account}
    Run Keyword If              '${amount}' != ''           TypeText                    amount                      ${amount}
    ${accounts}=                GetDropDownValues           fromAccountId
    DropDown                    fromAccountId               ${accounts}[0]
    ClickItem                   Send Payment
    Verify Bill Pay Validations                             ${account}                  ${verify_account}           ${amount}

Verify Bill Pay Validations
    [Documentation]             Works out which messages Bill Pay should show for the given values and verifies them. Valid values must reach the success page.
    [Arguments]                 ${account}                  ${verify_account}           ${amount}
    ${account_empty}=           Evaluate                    $account.strip() == ''
    ${account_number}=          Evaluate                    $account.strip().isdigit()
    ${verify_empty}=            Evaluate                    $verify_account.strip() == ''
    ${verify_number}=           Evaluate                    $verify_account.strip().isdigit()
    ${verify_match}=            Evaluate                    $verify_account.strip() == $account.strip()
    ${amount_empty}=            Evaluate                    $amount.strip() == ''
    ${amount_number}=           Evaluate                    re.match(r'^\\d+(\\.\\d{1,2})?$', $amount.strip()) is not None                      modules=re

    #Account field
    Run Keyword If              ${account_empty}            VerifyText                  Account number is required.
    Run Keyword If              not ${account_empty} and not ${account_number}          VerifyText                  Please enter a valid number.

    #Verify Account field: empty, then format, then match
    Run Keyword If              ${verify_empty}             VerifyText                  Account number is required.
    Run Keyword If              not ${verify_empty} and not ${verify_number}            VerifyText                  Please enter a valid number.
    Run Keyword If              not ${verify_empty} and ${verify_number} and not ${verify_match}                    VerifyText                  The account numbers do not match.

    #Amount field
    Run Keyword If              ${amount_empty}             VerifyText                  The amount cannot be empty.
    Run Keyword If              not ${amount_empty} and not ${amount_number}            VerifyText                  Please enter a valid amount.

    #No validation should fire when all values are valid, the payment must complete
    ${all_valid}=               Evaluate                    not ${account_empty} and ${account_number} and not ${verify_empty} and ${verify_number} and ${verify_match} and not ${amount_empty} and ${amount_number}
    Run Keyword If              ${all_valid}                VerifyText                  Bill Payment Complete
    Run Keyword If              ${all_valid}                VerifyText                  See Account Activity for more details.
    Log                         Values account=${account}, verify=${verify_account}, amount=${amount}, expected success=${all_valid}
