*** Settings ***
Library                QWeb
Resource               ../resources/common.robot
Suite Setup            Setup Browser
Suite Teardown         Close All Browsers
Test Setup             Open Home Page
Test Teardown          Empty Cart And Log Out
#Test Template         Verify Contact Form Submission

*** Variables ***
${contact_email}       testcontact@email.com
${contact_name}        Test User
${contact_message}     we are interested in bulk orders for laptops. what is the formalities to do the order need to know the discounts in 100 laptop purchases.


*** Test Cases ***
contact us form submission
    [Documentation]    prelogin tesc
    Appstate           Open Home Page
    ClickText          Contact                     Home
    VerifyText         New message
    VerifyText         Contact Email:
    TypeText           recipient-email             ${contact_email}
    VerifyText         Contact Name:
    TypeText           recipient-name              ${contact_name}
    VerifyText         Message:
    TypeText           message-text                ${contact_message}
    ClickText          Send message
    VerifyText         Thanks for the message!!
    ClickText          ok
    VerifyNoText       New message





*** Keywords ***
Setup Browser
    [Documentation]    open the browser once for whole suite
    Open Browser       about:blank                 chrome
    SetConfig          DefaultTimeout              20s

Open Home Page
    [Documentation]    every test should start from a known state
    GoTo               ${url}
