*** Settings ***
Library                         QWeb
Resource                        ../resources/keywords.robot
Suite Setup                     Open Browser                about:blank                 chrome
Suite Teardown                  Close All Browsers

*** Variables ***
${Transfer_Amount}              1000

*** Test Cases ***
Fund Transfer
    [Documentation]             Test the Transfer Funds workflow end to end.
    Appstate                    Home
    ClickText                   Transfer Funds              tag=a
    VerifyText                  Transfer Funds              tag=div
    VerifyAll                   Amount,From account,to account
    TypeText                    Amount                      ${Transfer_Amount}          anchor=Amount
    ${from_account_options}=    GetDropDownValues           fromAccountId
    ${from_transfer_account}=                               Set Variable                ${from_account_options}[0]
    DropDown                    fromAccountId               ${from_transfer_account}
    VerifySelectedOption        fromAccountId               ${from_transfer_account}

    ${to_account_options}=      GetDropDownValues           toAccountId
    ${to_transfer_account}=     Set Variable                ${to_account_options}[1]
    DropDown                    toAccountId                 ${to_transfer_account}
    VerifySelectedOption        toAccountId                 ${to_transfer_account}
    ClickItem                   Transfer
    VerifyText                  Transfer Complete!
    VerifyText                  \$${Transfer_Amount}.00 has been transferred from account \#${from_transfer_account} to account \#${to_transfer_account}
    VerifyText                  See Account Activity for more details.

    #Alert Handling: no browser alert was observed after the transfer, so this only acts if one appears
    ${alert_present}=           IsAlert                     timeout=3s
    Log                         Browser alert present: ${alert_present}
    #If an alert ever appears, add VerifyAlertText with its message before closing it
    Run Keyword If              ${alert_present}            CloseAlert                  ACCEPT
    Run Keyword If              not ${alert_present}        Log                         No browser alert appeared after the transfer

