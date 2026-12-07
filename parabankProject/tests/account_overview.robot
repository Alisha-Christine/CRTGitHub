*** Settings ***
Library                         QWeb
Resource                        ../resources/keywords.robot
Suite Setup                     Open Browser                about:blank                 chrome
Suite Teardown                  Close All Browsers

*** Variables ***

*** Test Cases ***
Account Overview
    [Documentation]             Verify Account Overview page has all the available account listed
    Appstate                    Home
    ClickText                   Accounts Overview           tag=a
    VerifyText                  Accounts Overview           tag=h1
    VerifyElement               accountTable                tag=table
    VerifyAll                   Account,Balance,Available Amount
    VerifyText                  Account                     tag=th
    VerifyText                  Balance*                    tag=th
    VerifyText                  Available Amount            tag=th

    #Use `VerifyTextCount` to show how many accounts/rows appears in the table.
    ${first_account}=           GetText                     //table[@id\='accountTable']//tbody/tr[1]/td[1]/a
    VerifyTextCount             ${first_account}            1
    ${row_count}=               GetElementCount             //table[@id\='accountTable']//tbody/tr/td[1]/a
    Log                         Account rows in table: ${row_count}
    Should Be True              ${row_count} >= 1
    #Click on an account number and assert that the account detail page loads correctly, showing transaction history labels.
    ClickText                   ${first_account}
    VerifyText                  Account Details             tag=h1
    VerifyText                  Account Activity            tag=h1
    VerifyElement               transactionTable            tag=table
    UseTable                    Date                        anchor=Transaction
    #Use `LogScreenshot` screenshot of the account overview page that will appear in your CRT report.
    LogScreenshot