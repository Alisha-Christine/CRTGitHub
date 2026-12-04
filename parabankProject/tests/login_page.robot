*** Settings ***
Library                         QWeb
Suite Setup                     Setup Browser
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

    # Use `VerifyText` to assert that the following labels and texts are visible on the page:
    #                           - "Customer Login"
    #                           - "Username"
    #                           - "Password"
    #                           - "Forgot login info?"
    #                           - "Register"
    #                           Use `VerifyElement` to confirm that the username input field, the password input field, and the login button are present in the DOM.
    #                           Use `VerifyLinks` to check that all navigation links on the home page return valid HTTP status codes.
verify customer login
    [Documentation]             Verify the customer login section is available
    VerifyText                  Customer Login              tag=h2
    VerifyText                  Username                    anchor=Customer Login
    VerifyText                  Password                    anchor=Username
    VerifyText                  Log In                      tag=input
    VerifyText                  Forgot login info?          tag=a
    VerifyText                  Register                    tag=a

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

*** Keywords ***
Setup Browser
    [Documentation]             open the browser once for whole suite
    Open Browser                about:blank                 chrome
    SetConfig                   DefaultTimeout              20s

Open Home Page
    [Documentation]             every test should start from a known state
    GoTo                        ${url}

Verify contact form submission
    [Documentation]             Check the contact page submission by clicking from top navigation
    [Arguments]                 ${link_text}                ${anchor}
    #ClickText                  contact                     anchor=about
    ClickText                   ${link_text}                anchor=${anchor}
    VerifyText                  Customer Care
    TypeText                    name                        Ema
    ${CUSTOMER_NAME}=           GetInputValue               name
    TypeText                    email                       testmail003@mail.com
    TypeText                    phone                       9898076050
    TypeText                    message                     Hi Team, just want to know more about Parabank open account procedure.
    ClickItem                   Send to Customer Care
    VerifyText                  Thank you ${CUSTOMER_NAME}
    VerifyText                  A Customer Care Representative will be contacting you.