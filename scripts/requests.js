document.addEventListener("DOMContentLoaded", function () {

    const deleteButtons =
        document.querySelectorAll(".delete-request");

    deleteButtons.forEach(function (button) {

        button.addEventListener(
            "click",
            function (event) {

                const confirmed = confirm(
                    "Are you sure you want to delete this request?"
                );

                if (!confirmed) {
                    event.preventDefault();
                }

            }
        );

    });

});