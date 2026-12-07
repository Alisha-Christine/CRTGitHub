*** Settings ***
Library                         QWeb
Resource                        ../resources/keywords.robot
Suite Setup                     Open Browser                about:blank                 chrome
Suite Teardown                  Close All Browsers


*** Variables ***
${Loan_Amount}                  2500
${Down_Payment_Amount}          20


*** Test Cases ***
Loan Request
    [Documentation]             Test the Request Loan form and assert conditional responses.
    Appstate                    Home
    ClickText                   Request Loan
    VerifyAll                   Loan Amount,Down Payment,From account
    TypeText                    Amount                      ${Loan_Amount}
    TypeText                    downPayment                 ${Down_Payment_Amount}
    ${Loan_From_Accounts}=      GetDropDownValues           fromAccountId
    ${Loan_Account}             Set Variable                ${Loan_From_Accounts}[0]
    DropDown                    fromAccountId               ${Loan_Account}
    VerifySelectedOption        fromAccountId               ${Loan_Account}
    ClickItem                   Apply Now
    VerifyText                  Loan Request Processed

    #IsText checks whether the approval message is present, without failing the test
    ${approved}=                IsText                      your loan has been approved
    #VerifyAny passes when either the approval or the denial message is shown
    VerifyAny                   your loan has been approved,We cannot grant a loan
    #Assert the outcome that matches what the page showed
    #Run Keyword If             ${approved}                 VerifyText                  your loan has been approved
    Run Keyword If              ${approved}                 VerifyNoText                Status:                     Denied
    Run Keyword If              not ${approved}             VerifyText                  Status:                     Denied
    #Run Keyword If             not ${approved}             VerifyNoText                your loan has been approved
    Log                         Loan approved: ${approved}