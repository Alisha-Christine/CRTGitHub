*** Settings ***
Library                         QWeb


*** Variables ***
${url}                          https://www.demoblaze.com/

*** Keywords ***
Login To demoblaze
    [Documentation]             Common login module.
    [Arguments]                 ${user}=testmail01@mail.com                            ${pass}=Test@1234
    GoTo                        ${url}
    ${logged_in}=               Run Keyword And Return Status                          VerifyText                  Log out       timeout=5s
    Log To Console              logged_in=${logged_in}
    IF                          ${logged_in}
        ClickText               Log out
    END

    ClickText                   Log in
    TypeText                    username                    ${user}                    anchor=Username
    Log                         ${user}
    TypeSecret                  password                    ${pass}                    anchor=Password
    ClickText                   Log in                      anchor=Nokia lumia 1520
    VerifyText                  CATEGORIES


Home
    [Documentation]             Returns to the logged-in home page. Logs in only if there is no active session.
    ${logged_in}=               IsText                      Log out
    Run Keyword If              ${logged_in}                ClickText                  Log out
    ...                         ELSE                        Login To demoblaze
    VerifyText                  CATEGORIES

Empty Cart And Log Out
    [Documentation]             Cleanup for every test: empties the cart (order placed or not), then logs out. Safe when already logged out or the cart is empty.
    Run Keyword And Ignore Error                            CloseAlert                 accept                      timeout=1s
    GoTo                        ${url}
    ${logged_in}=               Run Keyword And Return Status                          VerifyText                  Log out       timeout=5s
    IF                          ${logged_in}
        ClickText               Cart
        VerifyText              Place Order                 timeout=10s
        FOR                     ${i}                        IN RANGE                   20
            ${has_items}=       Run Keyword And Return Status                          VerifyElement               xpath\=//tbody[@id\='tbodyid']/tr//a[text()\='Delete']    timeout=5s
            IF                  not ${has_items}
                BREAK
            END
            ClickElement        xpath\=(//tbody[@id\='tbodyid']/tr//a[text()\='Delete'])[1]
            Sleep               2s
        END
        VerifyNoElement         xpath\=//tbody[@id\='tbodyid']/tr//a[text()\='Delete']                             timeout=10s
        ClickText               Log out
        VerifyText              Log in                      timeout=10s
    END

