
<!DOCTYPE html>
<html lang="en">

<head>
    <meta charset="UTF-8">

    <meta name="viewport" content="width=device-width, initial-scale=1.0">

    <title>CRM  new Login page</title>

    <!-- Global CSS -->
    <link rel="stylesheet" href="/CRM/css/global.css">

    <!-- Login CSS -->
    <link rel="stylesheet" href="/CRM/css/login.css">
</head>

<body>

<div class="login-container">

    <div class="login-card">

        <!-- LOGIN HEADER -->
        <div class="login-header">
            <h1>CRM</h1>
            <h2>Welcome Back</h2>
            <p>Sign in to your CRM account</p>
        </div>

        <!-- LOGIN FORM -->
        <form action="/CRM/views/loginProcess.cfm" method="POST">

            <!-- EMAIL -->
            <div class="form-group">
                <label for="email">Email Address</label>

                <input
                    type="email"
                    id="email"
                    name="email"
                    placeholder="Enter your email"
                    autocomplete="email"
                    required>
            </div>

            <!-- PASSWORD -->
            <div class="form-group">
                <label for="password">Password</label>

                <input
                    type="password"
                    id="password"
                    name="password"
                    placeholder="Enter your password"
                    autocomplete="current-password"
                    required>
            </div>

            <!-- FORGOT PASSWORD -->
<div class="forgot-password">
    <a href="/CRM/index.cfm?fuse=forgotpassword">
        Forgot Password?
    </a>
</div>

            <!-- SIGN IN -->
            <button type="submit" class="login-button">
                Sign In
            </button>

        </form>

        <!-- REGISTRATION LINK -->
        <div class="register-link">
            <p>Don't have an account?</p>

            <a href="/CRM/index.cfm?fuse=register">
                Register Now
            </a>
        </div>

    </div>

</div>

</body>
</html>