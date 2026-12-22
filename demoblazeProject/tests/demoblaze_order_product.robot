*** Settings ***
Library                         QWeb
Resource                        ../resources/common.robot
Suite Setup                     Setup Browser
Suite Teardown                  Close All Browsers
Test Setup                      Open Home Page
Test Teardown                   Empty Cart And Log Out
#Test Template                  Verify Contact Form Submission

*** Variables ***
${url}                          https://www.demoblaze.com/
${order_name}                   Jude Jacob
${order_country}                India
${order_city}                   Chennai
${order_card}                   4111111111111111
${order_month}                  12
${order_year}                   2030


*** Test Cases ***
 Add Product To Cart with a know bug in receipt having a wrong date.
    [Documentation]             Verify adding Products To Cart, remove an item before order placing, Known bug: the receipt shows the month one lower than today (for example 21/11/2026 on 21/12/2026)
    [Tags]                      known-bug
    #Filtering on the tag, for example --exclude known-bug. You can run only the tagged tests with --include known-bug.
    Appstate                    Login To demoblaze
    ClickText                   Phones
    ClickText                   Samsung galaxy s7
    ClickText                   Add to cart
    VerifyAlertText             Product added               timeout=10s
    CloseAlert                  accept
    ClickText                   PRODUCT STORE
    ClickText                   Laptops
    ClickText                   MacBook Pro
    ClickText                   Add to cart
    VerifyAlertText             Product added               timeout=10s
    CloseAlert                  accept
    ClickText                   Cart
    VerifyText                  Samsung galaxy s7           timeout=10s
    VerifyText                  MacBook Pro
    ${price1}=                  GetText                     xpath\=(//tbody[@id\='tbodyid']/tr[td[2][normalize-space()\='Samsung galaxy s7']]/td[3])[1]
    ${price2}=                  GetText                     xpath\=(//tbody[@id\='tbodyid']/tr[td[2][normalize-space()\='MacBook Pro']]/td[3])[1]
    ${expected}=                Evaluate                    int(${price1}) + int(${price2})
    ${total}=                   GetText                     //h3[@id\='totalp']
    Should Be Equal As Integers                             ${total}                    ${expected}

    # Delete the phone, total must drop to the laptop price
    ClickElement                xpath\=//tr[td[2][normalize-space()\='Samsung galaxy s7']]//a[text()\='Delete']
    VerifyNoText                Samsung galaxy s7           timeout=10s
    VerifyText                  MacBook Pro
    VerifyElement               xpath\=//h3[@id\='totalp'][normalize-space()\='${price2}']                  timeout=10s
    ${total}=                   GetText                     //h3[@id\='totalp']
    Should Be Equal As Integers                             ${total}                    ${price2}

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

    ${receipt}=                 GetText                     xpath\=//p[contains(@class,'lead')]
    Log                         ${receipt}
    #Should Contain             ${receipt}                  Amount: ${price2} USD
    Should Contain              ${receipt}                  Name: ${order_name}
    Should Contain              ${receipt}                  Card Number: ${order_card}
    Should Contain              ${receipt}                  Card Number: ${order_card}

    # The wrong value: the receipt date must be today (day/month/year, no zero padding)
    ${today}=                   Evaluate                    '{0.day}/{0.month}/{0.year}'.format(datetime.date.today())                  modules=datetime
    Log                         Expected date ${today}
    #The wrapper catches the failure and writes it to the log as a warning. Should Contain - This keyword being wrapped.
    Run Keyword And Warn On Failure                         Should Contain              ${receipt}          Date: ${today}              msg=Known bug: receipt date is wrong. Expected Date: ${today} but receipt was: ${receipt}
    ClickText                   OK

Order Without Card Number Shows Alert
    [Documentation]             Placing an order with an empty credit card must show an exact alert and not confirm the order
    Appstate                    Login To demoblaze
    ClickText                   Phones
    ClickText                   Samsung galaxy s7
    ClickText                   Add to cart
    VerifyAlertText             Product added               timeout=10s
    CloseAlert                  accept
    ClickText                   Cart
    VerifyText                  Samsung galaxy s7           timeout=10s
    ClickText                   Place Order
    VerifyText                  Place order                 timeout=10s
    TypeText                    xpath\=//input[@id\='name']                             ${order_name}
    TypeText                    xpath\=//input[@id\='country']                          ${order_country}
    TypeText                    xpath\=//input[@id\='city']                             ${order_city}
    TypeText                    xpath\=//input[@id\='month']                            ${order_month}
    TypeText                    xpath\=//input[@id\='year']                             ${order_year}
    ClickText                   Purchase
    ${alert_text}=              GetAlertText                timeout=10s
    Log                         ${alert_text}
    Should Be Equal As Strings                              ${alert_text}               Please fill out Name and Creditcard.
    CloseAlert                  accept
    VerifyNoText                Thank you for your purchase!                            timeout=3s

Order Two Products From Data Table
    [Documentation]             Data driven order: one phone and one laptop per dataset from the OrderProducts data table.
    Appstate                    Login To demoblaze
    ClickText                   Phones
    ClickText                   ${OrderProducts.phone}${OrderProducts.phone}${OrderProducts.phone}${OrderProducts.laptop}
    ClickText                   Add to cart
    VerifyAlertText             Product added               timeout=10s
    CloseAlert                  accept
    ClickText                   PRODUCT STORE
    ClickText                   Laptops
    ClickText                   ${OrderProducts.laptop}
    ClickText                   Add to cart
    VerifyAlertText             Product added               timeout=10s
    CloseAlert                  accept
    ClickText                   Cart
    VerifyText                  ${OrderProducts.phone}      timeout=10s
    VerifyText                  ${OrderProducts.laptop}
    ${price1}=                  GetText                     xpath\=(//tbody[@id\='tbodyid']/tr[td[2][normalize-space()\='${OrderProducts.phone}']]/td[3])[1]
    ${price2}=                  GetText                     xpath\=(//tbody[@id\='tbodyid']/tr[td[2][normalize-space()\='${OrderProducts.laptop}']]/td[3])[1]
    ${expected}=                Evaluate                    int(${price1}) + int(${price2})
    ${total}=                   GetText                     //h3[@id\='totalp']
    Should Be Equal As Integers                             ${total}                    ${expected}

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
    ${receipt}=                 GetText                     xpath\=//p[contains(@class,'lead')]
    Log                         ${receipt}
    Should Contain              ${receipt}                  Amount: ${expected} USD
    Should Contain              ${receipt}                  Name: ${order_name}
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

