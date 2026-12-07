*** Settings ***
Library                QWeb
Suite Setup            Open Browser                about:blank      chrome
Suite Teardown         Close All Browsers

*** Variables ***
${url}                 https://parabank.parasoft.com/parabank/index.htm
${FIRST_NAME}          Josphine
${LAST_NAME}           Mate
${STREET}              Robert Blwd
${CITY}                Majestic City
${STATE}               Picadilas
${ZIP}                 W3S0W1
${PHONE}               +17772345340
${SSN}                 400234101
${USERNAME}            qwerty01@mail.com
${PASSWORD}            Test@1234


*** Test Cases ***
Verify register to parabank
    [Documentation]    Do the register in parabank
    GoTo               ${url}
    ClickText          Register
    TypeText           customer.firstName          ${FIRST_NAME}
    TypeText           customer.lastName           ${LAST_NAME}
    TypeText           customer.address.street     ${STREET}
    Typetext           customer.address.city       ${CITY}
    TypeText           customer.address.state      ${STATE}
    TypeText           customer.address.zipCode    ${ZIP}
    TypeText           customer.phoneNumber        ${PHONE}
    TypeText           customer.ssn                ${SSN}
    TypeText           customer.username           ${USERNAME}
    TypeSecret         customer.password           ${PASSWORD}
    TypeSecret         repeatedPassword            ${PASSWORD}
    ClickText          Register                    tag=input
    VerifyText         Welcome ${USERNAME}
    VerifyText         Your account was created successfully. You are now logged in.

Verify customer lookup
    [Documentation]    Verify customer exist in parabank DB via Forget login info link
    ClickText          Forgot login info?
    VerifyText         Customer Lookup
    TypeText           firstName                   ${FIRST_NAME}
    TypeText           lastName                    ${LAST_NAME}
    TypeText           address.street              ${STREET}
    TypeText           address.city                ${CITY}
    TypeText           address.state               ${STATE}
    TypeText           address.zipCode             ${ZIP}
    TypeText           ssn                         ${SSN}
    ClickText          Find My Login Info

*** Keywords ***