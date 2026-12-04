*** Settings ***
Library                         QWeb
Resource                        ../resources/keywords.robot
Suite Setup                     Open Browser                about:blank                 chrome
Suite Teardown                  Close All Browsers


*** Test Cases ***
Savings Account Opening
    [Documentation]             Verify Open new Savings Account Opening
    Appstate                    Login To Parabank
    ClickText                   Open New Account            tag=input
    VerifyOption                type                        CHECKING
    VerifyOption                type                        SAVINGS
    DropDown                    type                        SAVINGS
    #DropDown                   fromAccountId               28107
    ${from_account}=            GetSelected                 fromAccountId
    Log                         Using account ${from_account}
    ClickItem                   Open New Account
    VerifyText                  Account Opened!
    VerifyText                  Congratulations, your account is now open.
    ${new_account}=             GetText                     //*[@id\="newAccountId"]    int=True
    VerifyText                  Your new account number: ${new_account}

Checking Account Opening
    [Documentation]             Verify Open new Checking Account Opening
    Appstate                    Home
    ClickText                   Open New Account
    VerifyOption                type                        CHECKING
    VerifyOption                type                        SAVINGS
    DropDown                    type                        CHECKING
    #After each selection, use `VerifySelectedOption` to assert that the correct option was selected.
    VerifySelectedOption        type                        CHECKING
    VerifyText                  A minimum of $100.00 must be deposited into this account at time of opening. Please choose an existing account to transfer funds into the new account.
    #The page also has a dropdown to select the existing account to fund the new one.
    #-Use `VerifyInputStatus` or `VerifyAttribute` to check that the dropdown is not disabled.

    VerifyElement               fromAccountId               tag=select
    VerifyInputStatus           //*[@id\="fromAccountId"]                               enabled
    VerifyAttribute             //*[@id\="fromAccountId"]                               id                          fromAccountId
    ${options}=                 GetDropDownValues           fromAccountId
    Log                         Available accounts: ${options}
    ${last_option}=             Set Variable                ${options}[-1]
    DropDown                    fromAccountId               ${last_option}
    VerifySelectedOption        fromAccountId               ${last_option}

    #Account Creation and Notification: assert the following:"VerifyText" to confirm success message & new account num displayed
    ClickItem                   Open New Account
    VerifyText                  Account Opened!
    VerifyText                  Congratulations, your account is now open.
    #Use "GetText" to capture the new account number into a Robot Framework variable for use in later tests.
    ${new_account}=             GetText                     //*[@id\="newAccountId"]    int=True
    VerifyText                  Your new account number: ${new_account}

Error for insufficient funds
    [Documentation]             Verify error message when funding account has insufficient funds
    Appstate                    Home
    #ideally if the amount is 0 for account then it should stop further funding, here its allowing negative value.