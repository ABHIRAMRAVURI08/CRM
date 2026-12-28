<!DOCTYPE html>
<html lang="en">

<head>
    <meta charset="UTF-8">

    <meta name="viewport"
          content="width=device-width, initial-scale=1.0">

    <title>Reset Password - CRM</title>

    <!-- Global CSS -->
    <link rel="stylesheet" href="/CRM/css/global.css">

    <!-- Reset Password CSS -->
    <link rel="stylesheet" href="/CRM/css/reset-password.css">
</head>

<body>

<div class="login-container">

    <div class="login-card">

        <!-- PAGE HEADER -->
        <div class="login-header">

            <h1>CRM</h1>

            <h2>Verify OTP</h2>

            <p>
                Enter the 6-digit OTP sent to your email.
            </p>

        </div>


<cfoutput>
    <cfif structKeyExists(session, "passwordResetOTPMessage")>
        <p class="error-message">
            #encodeForHTML(session.passwordResetOTPMessage)#
        </p>
    </cfif>
</cfoutput>

        <!-- OTP VERIFICATION FORM -->
        <form
            action="/CRM/views/resetpassword/resetPasswordOTPProcess.cfm"
            method="POST">

            <div class="form-group">

                <label for="otp">
                    Verification OTP
                </label>

                <input
                    type="text"
                    id="otp"
                    name="otp"
                    placeholder="Enter 6-digit OTP"
                    maxlength="6"
                    pattern="[0-9]{6}"
                    inputmode="numeric"
                    autocomplete="one-time-code"
                    required>

            </div>

            <!-- VERIFY OTP -->
            <button
                type="submit"
                class="login-button">

                Verify OTP

            </button>

        </form>

        <!-- BACK TO LOGIN -->
        <div class="register-link">

            <p>
                OTP is valid for 10 minutes.
            </p>

            <p>
                <a href="/CRM/index.cfm?fuse=login">
                    Back to Login
                </a>
            </p>

        </div>

    </div>

</div>

</body>
</html>