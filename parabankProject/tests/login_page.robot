*** Settings ***
Library                         QWeb
Resource                        ../resources/keywords.robot
Suite Setup                     Open Browser                about:blank                 chrome
Suite Teardown                  Close All Browsers
Test Setup                      Open Home Page

*** Variables ***
${url}                          https://parabank.parasoft.com/parabank/index.htm

*** Test Cases ***
Verify parabank left navigation menu items
    [Documentation]             This test verify parabank link and left navigation menu items
    [Tags]                      Regression
    Appstate                    Open Home Page
    VerifyText                  Solutions
    VerifyText                  About Us                    anchor=Experience the difference
    VerifyText                  Services                    anchor=Experience the difference
    VerifyText                  Products                    anchor=Experience the difference
    VerifyText                  Locations                   anchor=Experience the difference
    VerifyText                  Admin Page                  anchor=Locations


Verify clicking the icons on the header
    [Documentation]             Verify the right menu icons can be clicked
    Appstate                    Open Home Page
    ClickText                   home                        anchor=about                tag=a
    VerifyText                  Customer Login              timeout=5
    ClickText                   about                       anchor=home                 tag=a
    VerifyText                  ParaSoft Demo Website       timeout=5
    ClickText                   contact                     anchor=about                tag=a
    VerifyText                  Customer Care               timeout=5

    #Use `VerifyElement`- username input field, the password input field, login button are present in the DOM.

Verify home page navigation links return valid status codes
    [Documentation]             Check every link on the home page returns a valid HTTP status code
    Appstate                    Open Home Page
    VerifyLinks                 log_all=True                header_only=False           timeout=30

Verify the footer elements clicks
    [Documentation]             Check the footer elements clicks
    VerifyText                  Home                        anchor=Parasoft
    VerifyText                  About Us                    anchor=Parasoft
    VerifyText                  Services                    anchor=Parasoft
    VerifyText                  Products                    anchor=Parasoft
    VerifyText                  Locations                   anchor=Parasoft
    VerifyText                  Site Map                    anchor=Parasoft
    VerifyText                  Contact Us                  anchor=Site Map

Verify filling Contact form from top navigation
    [Documentation]             Submit the contact form using the top navigation link
    Verify contact form submission                          contact                     about

Verify filling Contact form from footer link
    [Documentation]             Submit the contact form using the footer Contact Us link
    ScrollTo                    Contact Us
    Verify contact form submission                          Contact Us                  Site Map

verify login fields
    [Documentation]             Verify the customer login section is available
    VerifyText                  Customer Login              tag=h2
    VerifyText                  Username                    anchor=Customer Login
    VerifyText                  Password                    anchor=Username
    VerifyText                  Log In                      tag=input
    VerifyText                  Forgot login info?          tag=a
    VerifyText                  Register                    tag=a
    VerifyElement               username                    tag=input
    VerifyElement               password                    tag=input
    VerifyElement               Log In                      tag=input

Verify invalid login attempt gives error
    [Documentation]             Verify log in with incorrect credentials
    Appstate                    Open Home Page
    TypeText                    username                    Qwerty@testmail.co
    TypeSecret                  password                    Test@00
    ClickText                   Log In                      anchor=Password
    VerifyText                  Error!                      tag=h1
    VerifyText                  The username and password could not be verified.
    VerifyNoText                Accounts Overview

Verify valid Login
    [Documentation]             Log in with valid credentials using the common login keyword
    Login To Parabank


*** Keywords ***
    #Setup Browser
    #                           [Documentation]             open the browser once for whole suite
    #                           Open Browser                about:blank                 chrome
    #                           SetConfig                   DefaultTimeout              20s

Open Home Page
    [Documentation]             every test should start from a known state
    GoTo                        ${url}

Verify contact form submission
    [Documentation]             Check the contact page submission from header & footer via arguments
    [Arguments]                 ${contact_text}             ${anchor}
    ClickText                   ${contact_text}             anchor=${anchor}
    VerifyText                  Customer Care
    TypeText                    name                        Ema
    ${CUSTOMER_NAME}=           GetInputValue               name
    TypeText                    email                       testmail003@mail.com
    TypeText                    phone                       9898076050
    TypeText                    message                     Hi Team, just want to know more about Parabank open account procedure.
    ClickItem                   Send to Customer Care
    VerifyText                  Thank you ${CUSTOMER_NAME}
    VerifyText                  A Customer Care Representative will be contacting you.