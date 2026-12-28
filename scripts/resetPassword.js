document.addEventListener("DOMContentLoaded", function () {

    const resetPasswordForm =
        document.getElementById("resetPasswordForm");

    if (!resetPasswordForm) {
        return;
    }

    resetPasswordForm.addEventListener(
        "submit",
        function (event) {

            const password =
                document.getElementById("password").value;

            const confirmPassword =
                document.getElementById("confirmPassword").value;

            if (password.length < 8) {

                event.preventDefault();

                alert(
                    "Password must contain at least 8 characters."
                );

                return;
            }

            if (password !== confirmPassword) {

                event.preventDefault();

                alert(
                    "Passwords do not match."
                );

            }

        }
    );

});