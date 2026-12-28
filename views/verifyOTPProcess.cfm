<cfsetting showdebugoutput="false">

<!--- INITIALIZE CONTROLLER --->
<cfset controller = new CRM.Controller()>

<!--- PROCESS OTP VERIFICATION --->
<cfset verificationResult = controller.handleRegistrationOTPVerification(
    requestMethod = cgi.request_method,
    formData = form
)>

<!--- DISPLAY RESULT --->
<!DOCTYPE html>
<html lang="en">

<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">

    <title>
        <cfoutput>#encodeForHTML(verificationResult.title)#</cfoutput>
    </title>

    <link rel="stylesheet" href="/CRM/css/global.css">
    <link rel="stylesheet" href="/CRM/css/otp.css">
</head>

<body>

    <div class="login-container">
        <div class="login-card">

            <div class="login-header">
                <h1>CRM</h1>

                <h2>
                    <cfoutput>
                        #encodeForHTML(verificationResult.title)#
                    </cfoutput>
                </h2>

                <p>
                    <cfoutput>
                        #encodeForHTML(verificationResult.message)#
                    </cfoutput>
                </p>
            </div>

            <div class="success-message">
                <cfoutput>
                    <a href="#encodeForHTMLAttribute(verificationResult.linkUrl)#">
                        #encodeForHTML(verificationResult.linkText)#
                    </a>
                </cfoutput>
            </div>

        </div>
    </div>

</body>
</html>