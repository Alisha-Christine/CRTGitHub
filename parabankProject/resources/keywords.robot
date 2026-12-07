*** Settings ***
Library                QWeb


*** Variables ***
${url}                 https://parabank.parasoft.com/parabank/index.htm
# Same credentials the register test (register_customer_lookup.robot) creates
${USERNAME}            josphine@mail.com
${PASSWORD}            Test@1234


*** Keywords ***
Login To Parabank
    [Documentation]    Common login module, puts the app in a logged-in state. Uses the credentials registered in register_customer_lookup.robot
    [Arguments]        ${user}=${USERNAME}     ${pass}=${PASSWORD}
    GoTo               ${url}
    ${logged_in}=      IsText             Log Out
    Run Keyword If     ${logged_in}       ClickText          Log Out
    Run Keyword If     ${logged_in}       GoTo               ${url}
    TypeText           username                    ${user}              anchor=Username
    Log                ${user}
    TypeSecret         password                    ${pass}              anchor=Password
    ClickText          Log In
    VerifyText         Accounts Overview

Logout From Parabank
    [Documentation]    Only a logged-in user can log out
    [Tags]             Regression
    VerifyText         Accounts Overview
    ClickText          Log Out
    VerifyText         Customer Login
    VerifyNoText       Accounts Overview

Home
    [Documentation]    Returns to the logged-in home page (Accounts Overview). Logs in only if there is no active session.
    ${logged_in}=      IsText                      Log Out
    Run Keyword If     ${logged_in}                ClickText            Accounts Overview    tag=a
    ...                ELSE                        Login To Parabank
    VerifyText         Accounts Overview           tag=h1

Verify contact form submission
    [Documentation]    Check the contact page submission from header & footer via arguments
    [Arguments]        ${contact_text}             ${anchor}
    ClickText          ${contact_text}             anchor=${anchor}
    VerifyText         Customer Care
    TypeText           name                        Ema
    ${CUSTOMER_NAME}=  GetInputValue               name
    TypeText           email                       testmail003@mail.com
    TypeText           phone                       9898076050
    TypeText           message                     Hi Team, just want to know more about Parabank open account procedure.
    ClickItem          Send to Customer Care
    VerifyText         Thank you ${CUSTOMER_NAME}
    VerifyText         A Customer Care Representative will be contacting you.
