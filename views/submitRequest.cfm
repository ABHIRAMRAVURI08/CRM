<cfsetting showdebugoutput="false">

<cfset pageTitle = "Submit Request">

<link rel="stylesheet" href="/CRM/css/submitRequest.css">

<div class="crm-form-page">
    <div class="crm-form-card">

        <div class="crm-form-header">
            <h1>Submit Request</h1>
            <p>Create a new request by providing the details below.</p>
        </div>

        <!--- DISPLAY SUBMISSION ERROR --->
        <cfif structKeyExists(session, "requestSubmitError")>

            <div class="edit-error-message">
                <cfoutput>
                    #encodeForHTML(session.requestSubmitError)#
                </cfoutput>
            </div>

            <cfset structDelete(session, "requestSubmitError")>

        </cfif>

        <form
            action="/CRM/views/submitRequestProcess.cfm"
            method="post"
            class="request-form">

            <div class="form-group">
                <label for="title">TITLE</label>
                <input
                    type="text"
                    id="title"
                    name="title"
                    placeholder="Enter request title"
                    maxlength="200"
                    required>
            </div>

            <div class="form-group">
                <label for="department">DEPARTMENT</label>

                <select id="department" name="department" required>
                    <option value="" disabled selected>Select Department</option>
                    <option value="IT Support">IT Support</option>
                    <option value="Human Resources">Human Resources</option>
                    <option value="Finance">Finance</option>
                    <option value="Facilities">Facilities</option>
                </select>
            </div>

            <div class="form-group">
                <label for="description">DESCRIPTION</label>

                <textarea
                    id="description"
                    name="description"
                    rows="5"
                    placeholder="Describe your request in detail..."
                    required></textarea>
            </div>

            <div class="form-actions">
                <button type="submit" class="login-button">
                    Submit Request
                </button>
            </div>

        </form>

    </div>
</div>