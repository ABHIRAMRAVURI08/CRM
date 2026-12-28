
<cfsetting showdebugoutput="false">

<!--- GET PROFILE DATA FROM CONTROLLER --->
<cfset controller = new CRM.Controller()>
<cfset profileData = controller.getProfilePageData()>

<cfset getUser = profileData.user>
<cfset profileInitial = profileData.profileInitial>
<cfset currentProfilePic = profileData.currentProfilePic>

<!--- PAGE SETTINGS --->
<cfset pageTitle = "My Profile">

<link rel="stylesheet" href="/CRM/css/profile.css">


<!--- =====================================================
     MAIN PROFILE PAGE
====================================================== --->

<div class="profile-page">

    <!--- PROFILE UPDATED MESSAGE --->
    <cfif structKeyExists(url, "updated") AND url.updated EQ "1">
        <div class="profile-success-alert" role="alert">
            <div class="profile-alert-content">
                <i class="bi bi-check-circle-fill"></i>
                <span>
                    <strong>Profile updated!</strong>
                    Your personal information was updated.
                </span>
            </div>
            <button type="button" class="profile-alert-close" aria-label="Close">
                <i class="bi bi-x-lg"></i>
            </button>
        </div>
    </cfif>

    <!--- PHOTO UPDATED MESSAGE --->
    <cfif structKeyExists(url, "photoUpdated") AND url.photoUpdated EQ "1">
        <div class="profile-success-alert" role="alert">
            <div class="profile-alert-content">
                <i class="bi bi-check-circle-fill"></i>
                <span>
                    <strong>Photo updated!</strong>
                    Your profile picture has been updated.
                </span>
            </div>
            <button type="button" class="profile-alert-close" aria-label="Close">
                <i class="bi bi-x-lg"></i>
            </button>
        </div>
    </cfif>

    <!--- PHOTO DELETED MESSAGE --->
    <cfif structKeyExists(url, "photoDeleted") AND url.photoDeleted EQ "1">
        <div class="profile-success-alert" role="alert">
            <div class="profile-alert-content">
                <i class="bi bi-check-circle-fill"></i>
                <span>
                    <strong>Photo deleted!</strong>
                    Your initial is now used as your avatar.
                </span>
            </div>
            <button type="button" class="profile-alert-close" aria-label="Close">
                <i class="bi bi-x-lg"></i>
            </button>
        </div>
    </cfif>

    <!--- PROFILE ERROR MESSAGE --->
    <cfif structKeyExists(url, "profileError") AND url.profileError EQ "1">
        <div class="profile-error-alert" role="alert">
            <div class="profile-alert-content">
                <i class="bi bi-exclamation-circle-fill"></i>
                <span>
                    <strong>Unable to update profile.</strong>
                    Please check your details or image file and try again.
                </span>
            </div>
            <button type="button" class="profile-alert-close" aria-label="Close">
                <i class="bi bi-x-lg"></i>
            </button>
        </div>
    </cfif>


    <!--- PAGE HEADING --->
    <div class="profile-page-heading">
        <div class="profile-page-label">Personal Overview</div>
        <h1 class="profile-page-title">My Profile</h1>
        <p class="profile-page-subtitle">
            View and update your personal details and account settings.
        </p>
    </div>


    <!--- PROFILE CARD --->
    <div class="profile-main-card">

        <!--- CARD HEADER --->
        <div class="profile-card-header">

            <div class="profile-header-content">

                <!--- PROFILE AVATAR --->
                <div class="profile-avatar-large">

                    <cfif len(currentProfilePic) GT 0>
                        <cfoutput>
                            <img
                                src="/CRM/uploads/profiles/#encodeForHTMLAttribute(currentProfilePic)#"
                                alt="Profile Picture">
                        </cfoutput>
                    <cfelse>
                        <cfoutput>#encodeForHTML(profileInitial)#</cfoutput>
                    </cfif>

                </div>

                <!--- PROFILE INFORMATION --->
                <div class="profile-header-info">

                    <h2>
                        <cfoutput>#encodeForHTML(getUser.full_name)#</cfoutput>
                    </h2>

                    <p>
                        <i class="bi bi-envelope-fill"></i>
                        <cfoutput>#encodeForHTML(getUser.email)#</cfoutput>
                    </p>

                    <span class="profile-personal-badge">
                        <i class="bi bi-person-badge-fill"></i>
                        Personal Profile
                    </span>

                </div>
            </div>


            <!--- PROFILE PHOTO ACTIONS --->
            <div class="profile-picture-actions">

                <button
                    type="button"
                    class="profile-edit-photo-btn"
                    data-modal-target="updatePhotoModal">
                    <i class="bi bi-camera-fill"></i>
                    Edit Photo
                </button>

                <cfif len(currentProfilePic) GT 0>
                    <form
                        id="deleteProfilePhotoForm"
                        action="/CRM/views/profileProcess.cfm"
                        method="post">

                        <input
                            type="hidden"
                            name="action"
                            value="deleteProfilePic">

                        <button
                            type="submit"
                            class="delete-btn"
                            title="Delete profile photo"
                            aria-label="Delete profile photo">
                            <i class="bi bi-trash"></i>
                        </button>
                    </form>
                </cfif>

            </div>
        </div>


        <!--- CARD BODY --->
        <div class="profile-card-body">

            <!--- SECTION HEADING --->
            <div class="profile-section-heading">

                <div class="profile-section-icon">
                    <i class="bi bi-shield-lock-fill"></i>
                </div>

                <div>
                    <h3>Personal Details</h3>
                    <p>Your verified account credentials and contact details.</p>
                </div>

            </div>


            <!--- PERSONAL INFORMATION GRID --->
            <div class="personal-info-grid">

                <!--- FULL NAME --->
                <div class="personal-info-item">

                    <div class="personal-info-icon">
                        <i class="bi bi-person"></i>
                    </div>

                    <div class="personal-info-data">
                        <label>Full Name</label>

                        <cfoutput>
                            <span class="personal-info-value">
                                #encodeForHTML(getUser.full_name)#
                            </span>
                        </cfoutput>
                    </div>

                </div>


                <!--- EMAIL --->
                <div class="personal-info-item">

                    <div class="personal-info-icon">
                        <i class="bi bi-envelope"></i>
                    </div>

                    <div class="personal-info-data">

                        <label>Email Address</label>

                        <cfoutput>
                            <span class="personal-info-value">
                                #encodeForHTML(getUser.email)#
                            </span>
                        </cfoutput>

                        <small>
                            <i class="bi bi-lock-fill"></i>
                            System managed address
                        </small>

                    </div>
                </div>


                <!--- PHONE --->
                <div class="personal-info-item">

                    <div class="personal-info-icon">
                        <i class="bi bi-telephone"></i>
                    </div>

                    <div class="personal-info-data">

                        <label>Phone Number</label>

                        <cfoutput>
                            <span class="personal-info-value">
                                <cfif
                                    NOT isNull(getUser.phone[1])
                                    AND len(trim(getUser.phone[1])) GT 0
                                >
                                    #encodeForHTML(getUser.phone[1])#
                                <cfelse>
                                    Not provided
                                </cfif>
                            </span>
                        </cfoutput>

                    </div>
                </div>

            </div>


            <!--- EDIT DETAILS BUTTON --->
            <div class="profile-form-actions">
                <button
                    type="button"
                    class="profile-save-btn"
                    data-modal-target="updateProfileModal">
                    <i class="bi bi-pencil-square"></i>
                    Edit Details
                </button>
            </div>

        </div>
    </div>
</div>


<!--- =====================================================
     UPDATE PHOTO MODAL
====================================================== --->

<div
    class="profile-modal-overlay"
    id="updatePhotoModal"
    aria-hidden="true">

    <div
        class="profile-modal"
        role="dialog"
        aria-modal="true"
        aria-labelledby="updatePhotoModalLabel">

        <form
            action="/CRM/views/profileProcess.cfm"
            method="post"
            enctype="multipart/form-data">

            <input type="hidden" name="action" value="updateProfilePic">

            <!--- MODAL HEADER --->
            <div class="profile-modal-header">

                <h5
                    class="profile-modal-title"
                    id="updatePhotoModalLabel">
                    <i class="bi bi-camera-fill"></i>
                    Update Profile Picture
                </h5>

                <button
                    type="button"
                    class="profile-modal-close"
                    data-modal-close
                    aria-label="Close">
                    <i class="bi bi-x-lg"></i>
                </button>

            </div>


            <!--- MODAL BODY --->
            <div class="profile-modal-body">

                <!--- CURRENT PROFILE IMAGE --->
                <div class="current-profile-preview-container">

                    <cfif len(currentProfilePic) GT 0>
                        <cfoutput>
                            <img
                                src="/CRM/uploads/profiles/#encodeForHTMLAttribute(currentProfilePic)#"
                                alt="Current profile picture"
                                class="current-profile-preview">
                        </cfoutput>
                    <cfelse>
                        <div class="current-profile-initial">
                            <cfoutput>#encodeForHTML(profileInitial)#</cfoutput>
                        </div>
                    </cfif>

                </div>


                <!--- FILE INPUT --->
                <div class="profile-form-group">

                    <label
                        for="newProfilePic"
                        class="profile-form-label">
                        Choose Image File
                    </label>

                    <input
                        type="file"
                        class="profile-form-control"
                        id="newProfilePic"
                        name="profilePic"
                        accept=".jpg,.jpeg,.png,.webp"
                        required>

                    <div class="profile-form-help">
                        Formats: JPG, JPEG, PNG, WEBP (Max 2 MB).
                    </div>

                </div>

            </div>


            <!--- MODAL FOOTER --->
            <div class="profile-modal-footer">

                <button
                    type="button"
                    class="profile-secondary-btn"
                    data-modal-close>
                    Cancel
                </button>

                <button
                    type="submit"
                    class="profile-primary-btn">
                    <i class="bi bi-check-circle"></i>
                    Upload
                </button>

            </div>

        </form>
    </div>
</div>


<!--- =====================================================
     UPDATE PERSONAL INFORMATION MODAL
====================================================== --->

<div
    class="profile-modal-overlay"
    id="updateProfileModal"
    aria-hidden="true">

    <div
        class="profile-modal"
        role="dialog"
        aria-modal="true"
        aria-labelledby="updateProfileModalLabel">

        <form
            action="/CRM/views/profileProcess.cfm"
            method="post">

            <input type="hidden" name="action" value="updateProfile">

            <!--- MODAL HEADER --->
            <div class="profile-modal-header">

                <h5
                    class="profile-modal-title"
                    id="updateProfileModalLabel">
                    <i class="bi bi-person-gear"></i>
                    Edit Personal Info
                </h5>

                <button
                    type="button"
                    class="profile-modal-close"
                    data-modal-close
                    aria-label="Close">
                    <i class="bi bi-x-lg"></i>
                </button>

            </div>


            <!--- MODAL BODY --->
            <div class="profile-modal-body">

                <!--- FULL NAME --->
                <div class="profile-form-group">

                    <label
                        for="editFullName"
                        class="profile-form-label">
                        Full Name
                    </label>

                    <cfoutput>
                        <input
                            type="text"
                            class="profile-form-control"
                            id="editFullName"
                            name="fullName"
                            value="#encodeForHTMLAttribute(getUser.full_name)#"
                            maxlength="100"
                            required>
                    </cfoutput>

                </div>


                <!--- EMAIL --->
                <div class="profile-form-group">

                    <label
                        for="editEmail"
                        class="profile-form-label">
                        Email Address
                    </label>

                    <cfoutput>
                        <input
                            type="email"
                            class="profile-form-control"
                            id="editEmail"
                            value="#encodeForHTMLAttribute(getUser.email)#"
                            readonly>
                    </cfoutput>

                    <div class="profile-form-help">
                        Email address is read-only.
                    </div>

                </div>


                <!--- PHONE --->
                <div class="profile-form-group">

                    <label
                        for="editPhone"
                        class="profile-form-label">
                        Phone Number
                    </label>

                    <cfoutput>
                        <input
                            type="tel"
                            class="profile-form-control"
                            id="editPhone"
                            name="phone"
                            value="#encodeForHTMLAttribute(
                                isNull(getUser.phone[1])
                                    ? ''
                                    : getUser.phone[1]
                            )#"
                            maxlength="10">
                    </cfoutput>

                </div>

            </div>


            <!--- MODAL FOOTER --->
            <div class="profile-modal-footer">

                <button
                    type="button"
                    class="profile-secondary-btn"
                    data-modal-close>
                    Cancel
                </button>

                <button
                    type="submit"
                    class="profile-primary-btn">
                    <i class="bi bi-check2-circle"></i>
                    Save Changes
                </button>

            </div>

        </form>
    </div>
</div>


<!--- PROFILE JAVASCRIPT --->
<script src="/CRM/scripts/profile.js"></script>
