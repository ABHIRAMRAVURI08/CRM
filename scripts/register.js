document.addEventListener("DOMContentLoaded", function () {

    const registerForm =
        document.getElementById("registerForm");

    if (!registerForm) {
        return;
    }

    registerForm.addEventListener("submit", function (event) {

        const password =
            document.getElementById("password").value;

        const confirmPassword =
            document.getElementById("confirmPassword").value;

        const message =
            document.getElementById("passwordMessage");

        if (password.length < 8) {

            event.preventDefault();

            message.innerHTML =
                "Password must contain at least 8 characters.";

            message.style.color = "red";

            return;
        }

        if (password !== confirmPassword) {

            event.preventDefault();

            message.innerHTML =
                "Passwords do not match.";

            message.style.color = "red";

            return;
        }

        message.innerHTML =
            "Password looks good.";

        message.style.color = "green";

    });

});