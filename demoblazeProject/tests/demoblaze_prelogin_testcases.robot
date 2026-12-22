*** Settings ***
Library                         QWeb
Resource                        ../resources/common.robot
Suite Setup                     Setup Browser
Suite Teardown                  Close All Browsers
Test Setup                      Open Home Page
Test Teardown                   Open Home Page
#Test Template                  Verify Contact Form Submission

*** Variables ***
${url}                          https://www.demoblaze.com/
${contact_email}                testcontact@email.com
${contact_name}                 Test User
${contact_message}              we are interested in bulk orders for laptops. what is the formalities to do the order need to know the discounts in 100 laptop purchases.

${order_name}                   Mona Lisa
${order_country}                India
${order_city}                   Goa
${order_card}                   1010 1100 1100 1001
${order_month}                  Jan
${order_year}                   2026

*** Test Cases ***
contact us form submission
    [Documentation]             Submit contact us form for queries
    Appstate                    Open Home Page
    ClickText                   Contact                     Home
    VerifyText                  New message
    VerifyText                  Contact Email:
    TypeText                    recipient-email             ${contact_email}
    VerifyText                  Contact Name:
    TypeText                    recipient-name              ${contact_name}
    VerifyText                  Message:
    TypeText                    message-text                ${contact_message}
    ClickText                   Send message
    VerifyAlertText             Thanks for the message!!
    ClickText                   ok
    VerifyNoText                New message


About us opens a video with controls
    [Documentation]             About us opens a video and check the control options in video
    Appstate                    Open Home Page
    ClickText                   About us                    Contact
    VerifyText                  About us
    ClickText                   Play Video
    ClickText                   Mute
    ClickText                   Pause
    ClickText                   Play
    ClickText                   Picture-in-Picture
    ClickText                   Exit Picture-in-Picture
    ClickText                   Fullscreen
    ClickText                   Non-Fullscreen
    ClickText                   Close

Add a product and checkout as a guest
    [Documentation]             Add a product as a guest (pre-login stage) and checkout the product.
    ClickText                   Monitors
    ClickText                   Apple monitor 24
    VerifyText                  Apple monitor 24
    VerifyText                  $400
    VerifyText                  Product description
    VerifyText                  LED Cinema Display features a 27-inch glossy LED-backlit TFT

    ClickText                   Add to cart
    VerifyAlertText             Product added               timeout=10s
    CloseAlert                  accept
    ClickText                   Cart

    #verify the product in cart
    VerifyText                  Apple monitor 24            timeout=10s
    ${price}=                  GetText                     xpath\=(//tbody[@id\='tbodyid']/tr[td[2][normalize-space()\='Apple monitor 24']]/td[3])[1]
    ${total}=                   GetText                     //h3[@id\='totalp']
    Should Be Equal As Integers                             ${total}                    ${price}
    # Place the order
    ClickText                   Place Order
    VerifyText                  Place order                 timeout=10s
    TypeText                    xpath\=//input[@id\='name']                             ${order_name}
    TypeText                    xpath\=//input[@id\='country']                          ${order_country}
    TypeText                    xpath\=//input[@id\='city']                             ${order_city}
    TypeText                    xpath\=//input[@id\='card']                             ${order_card}
    TypeText                    xpath\=//input[@id\='month']                            ${order_month}
    TypeText                    xpath\=//input[@id\='year']                             ${order_year}
    ClickText                   Purchase
    VerifyText                  Thank you for your purchase!                            timeout=10s

    #check the receipt and confirm the details
    ${receipt}=                 GetText                     xpath\=//p[contains(@class,'lead')]
    Log                         ${receipt}
    Should Contain              ${receipt}                  Amount: ${price} USD
    Should Contain              ${receipt}                  Name: ${order_name}
    Should Contain              ${receipt}                  Card Number: ${order_card}
    Should Contain              ${receipt}                  Card Number: ${order_card}      
    ClickText                   OK

*** Keywords ***
Setup Browser
    [Documentation]             open the browser once for whole suite
    Open Browser                about:blank                 chrome
    SetConfig                   DefaultTimeout              20s

Open Home Page
    [Documentation]             every test should start from a known state
    GoTo                        ${url}
