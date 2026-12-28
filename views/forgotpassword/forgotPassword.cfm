<!DOCTYPE html>
<html lang="en">

<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">

    <title>Forgot Password - CRM</title>

    <link rel="stylesheet" href="/CRM/css/global.css">
    <link rel="stylesheet" href="/CRM/css/forgot-password.css">
</head>

<body>

<div class="login-container">
    <div class="login-card">

        <div class="login-header">
            <h1>CRM</h1>
            <h2>Forgot Password</h2>
            <p>Enter your registered email address.</p>
        </div>

        <form
            action="/CRM/views/forgotpassword/forgotPasswordProcess.cfm"
            method="POST">

            <div class="form-group">
                <label for="email">Email Address</label>

                <input
                    type="email"
                    id="email"
                    name="email"
                    placeholder="Enter your registered email"
                    autocomplete="email"
                    required>
            </div>

            <button type="submit" class="login-button">
                Send OTP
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

</body>
</html>