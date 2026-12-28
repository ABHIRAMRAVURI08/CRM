document.addEventListener("DOMContentLoaded", function () {

    /* =====================================================
       OPEN MODALS
    ===================================================== */

    const modalOpenButtons =
        document.querySelectorAll("[data-modal-target]");

    modalOpenButtons.forEach(function (button) {

        button.addEventListener("click", function () {

            const modalId =
                button.getAttribute("data-modal-target");

            const modal =
                document.getElementById(modalId);

            if (!modal) {
                console.error(
                    "Modal not found:",
                    modalId
                );

                return;
            }

            modal.classList.add("active");

            modal.setAttribute(
                "aria-hidden",
                "false"
            );

            document.body.classList.add(
                "modal-open"
            );

        });

    });


    /* =====================================================
       CLOSE MODALS
    ===================================================== */

    const modalCloseButtons =
        document.querySelectorAll("[data-modal-close]");

    modalCloseButtons.forEach(function (button) {

        button.addEventListener("click", function () {

            const modal =
                button.closest(".profile-modal-overlay");

            if (!modal) {
                return;
            }

            closeModal(modal);

        });

    });


    /* =====================================================
       CLOSE WHEN CLICKING OUTSIDE MODAL
    ===================================================== */

    const modalOverlays =
        document.querySelectorAll(
            ".profile-modal-overlay"
        );

    modalOverlays.forEach(function (overlay) {

        overlay.addEventListener(
            "click",
            function (event) {

                if (event.target === overlay) {

                    closeModal(overlay);

                }

            }
        );

    });


    /* =====================================================
       CLOSE MODAL WITH ESCAPE KEY
    ===================================================== */

    document.addEventListener(
        "keydown",
        function (event) {

            if (event.key !== "Escape") {
                return;
            }

            const activeModal =
                document.querySelector(
                    ".profile-modal-overlay.active"
                );

            if (activeModal) {

                closeModal(activeModal);

            }

        }
    );


    /* =====================================================
       DELETE PROFILE PHOTO CONFIRMATION
    ===================================================== */

    const deleteProfilePhotoForm =
        document.getElementById(
            "deleteProfilePhotoForm"
        );

    if (deleteProfilePhotoForm) {

        deleteProfilePhotoForm.addEventListener(
            "submit",
            function (event) {

                const confirmed = confirm(
                    "Delete your profile picture?"
                );

                if (!confirmed) {

                    event.preventDefault();

                }

            }
        );

    }


    /* =====================================================
       CLOSE MODAL FUNCTION
    ===================================================== */

    function closeModal(modal) {

        modal.classList.remove("active");

        modal.setAttribute(
            "aria-hidden",
            "true"
        );

        document.body.classList.remove(
            "modal-open"
        );

    }

});