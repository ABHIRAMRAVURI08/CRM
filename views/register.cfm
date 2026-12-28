
<!DOCTYPE html>
<html lang="en">

<head>
    <meta charset="UTF-8">

    <meta name="viewport"
          content="width=device-width, initial-scale=1.0">

    <title>Register - CRM</title>

    <link rel="stylesheet"
          href="/CRM/css/global.css">

    <link rel="stylesheet"
          href="/CRM/css/register.css">
</head>

<body>

<cfset controller = new CRM.Controller()>
<cfset registrationFeedback = controller.getRegistrationFeedback()>

<div class="login-container">

    <div class="login-card">

        <div class="login-header">

            <h1>CRM</h1>

            <h2>Create Account</h2>

            <p>Register for your CRM account.</p>

        </div>

        <!--- REGISTRATION FEEDBACK --->
        <cfif len(registrationFeedback.message) GT 0>

            <div
                class="registration-message"
                role="alert">

                <cfoutput>
                    #encodeForHTML(registrationFeedback.message)#
                </cfoutput>

                <cfif registrationFeedback.status EQ "email_exists">

                    <p>
                        <a href="/CRM/index.cfm?fuse=login">
                            Go to Login
                        </a>
                    </p>

                </cfif>

            </div>

        </cfif>

        <form
            id="registerForm"
            action="/CRM/views/registerProcess.cfm"
            method="POST">

            <div class="form-group">

                <label for="fullName">Full Name</label>

                <input
                    type="text"
                    id="fullName"
                    name="fullName"
                    placeholder="Enter your full name"
                    required>

            </div>

            <div class="form-group">

                <label for="email">Email</label>

                <input
                    type="email"
                    id="email"
                    name="email"
                    placeholder="Enter your email"
                    autocomplete="email"
                    required>

            </div>

            <div class="form-group">

                <label for="password">Password</label>

                <input
                    type="password"
                    id="password"
                    name="password"
                    placeholder="Enter your password"
                    autocomplete="new-password"
                    required>

            </div>

            <div class="form-group">

                <label for="confirmPassword">Confirm Password</label>

                <input
                    type="password"
                    id="confirmPassword"
                    name="confirmPassword"
                    placeholder="Confirm your password"
                    autocomplete="new-password"
                    required>

            </div>

            <p
                id="passwordMessage"
                class="password-message">
            </p>

            <button
                type="submit"
                class="login-button">

                Register

            </button>

        </form>

        <div class="register-link">

            <p>
                Already have an account?
                <a href="/CRM/views/login.cfm">
                    Login
                </a>
            </p>

        </div>

    </div>

</div>

<script src="/CRM/scripts/register.js"></script>

</body>
</html>
