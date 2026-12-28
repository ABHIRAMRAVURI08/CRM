
<cfsetting showdebugoutput="false">

<!--- Delegate all password reset processing to Controller.cfc --->
<cfset controller = new CRM.Controller()>

<cfset controller.handlePasswordResetRequest(
    requestMethod = cgi.request_method,
    formData = form
)>

<!--- DISPLAY SUCCESS PAGE --->
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">

    <title>Password Reset Successful - CRM</title>

    <link rel="stylesheet" href="/CRM/css/global.css">
    <link rel="stylesheet" href="/CRM/css/reset-password.css">
</head>

<body>
<div class="login-container">
    <div class="login-card">

        <div class="login-header">
            <h1>CRM</h1>
            <h2>Password Reset Successful</h2>
            <p>Your password has been changed successfully.</p>
        </div>

        <div class="success-message">
            <p>You can now log in using your new password.</p>
            <p>
                <a href="/CRM/index.cfm?fuse=login">
                    Go to Login
                </a>
            </p>
        </div>

    </div>
</div>
</body>
</html>
