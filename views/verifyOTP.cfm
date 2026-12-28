<!DOCTYPE html>
<html lang="en">

<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">

    <title>Verify Email - CRM</title>

    <link rel="stylesheet" href="/CRM/css/global.css">
    <link rel="stylesheet" href="/CRM/css/otp.css">
</head>

<body>

    <div class="login-container">
        <div class="login-card">

            <div class="login-header">
                <h1>CRM</h1>
                <h2>Verify Your Email</h2>
                <p>Enter the 6-digit OTP sent to your email.</p>
            </div>

            <form
                action="/CRM/views/verifyOTPProcess.cfm"
                method="POST">

                <div class="form-group">
                    <label for="otp">Verification OTP</label>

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

                <button type="submit" class="login-button">
                    Verify OTP
                </button>

            </form>

            <div class="register-link">
                <p>Didn't receive the OTP?</p>
                <p>The OTP is valid for 10 minutes.</p>
            </div>

        </div>
    </div>

</body>
</html>