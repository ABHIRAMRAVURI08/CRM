<cfsetting showdebugoutput="false">

<!--- CHECK PASSWORD RESET VERIFICATION --->
<cfif
    NOT structKeyExists(session, "passwordResetVerified")
    OR session.passwordResetVerified NEQ true
>
    <cflocation
        url="/CRM/views/resetpassword/resetPasswordOTP.cfm"
        addtoken="false">
    <cfabort>
</cfif>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">

    <title>Reset Password - CRM</title>

    <link rel="stylesheet" href="/CRM/css/global.css">
    <link rel="stylesheet" href="/CRM/css/reset-password.css">
</head>

<body>
<div class="login-container">
    <div class="login-card">

        <div class="login-header">
            <h1>CRM</h1>
            <h2>Reset Password</h2>
            <p>Enter your new password below.</p>
        </div>

<cfoutput>
    <cfif structKeyExists(session, "resetPasswordMessage")>
        <p class="error-message">
            #encodeForHTML(session.resetPasswordMessage)#
        </p>
    </cfif>
</cfoutput>

        <form
            id="resetPasswordForm"
            action="/CRM/views/resetpassword/resetPasswordProcess.cfm"
            method="POST">

            <div class="form-group">
                <label for="password">New Password</label>
                <input
                    type="password"
                    id="password"
                    name="password"
                    minlength="8"
                    autocomplete="new-password"
                    placeholder="Enter new password"
                    required>
            </div>

            <div class="form-group">
                <label for="confirmPassword">Confirm Password</label>
                <input
                    type="password"
                    id="confirmPassword"
                    name="confirmPassword"
                    minlength="8"
                    autocomplete="new-password"
                    placeholder="Confirm new password"
                    required>
            </div>

            <div class="password-requirements">
                Password must contain at least 8 characters.
            </div>

            <button type="submit" class="login-button">
                Reset Password
            </button>
        </form>

        <div class="register-link">
            <p>
                Remember your password?
                <a href="/CRM/index.cfm?fuse=login">Login</a>
            </p>
        </div>

    </div>
</div>

<script src="/CRM/scripts/resetPassword.js"></script>
</body>
</html>