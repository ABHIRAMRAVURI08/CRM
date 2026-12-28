
<cfsetting showdebugoutput="false">

<!--- GET PAGE DATA FROM CONTROLLER --->
<cfset controller = new CRM.Controller()>

<cfset editData = controller.handleEditRequestPage(
    requestMethod = cgi.request_method,
    urlData = url,
    formData = form,
    remoteAddress = structKeyExists(cgi, "remote_addr")
        ? cgi.remote_addr
        : ""
)>

<cfset getRequestDetails = editData.requestDetails>
<cfset formValues = editData.formValues>
<cfset errorMessage = editData.errorMessage>

<!--- PAGE SETTINGS --->
<cfset pageTitle = "Edit Request">
<cfset pageCSS = "editRequest.css">

<link rel="stylesheet" href="/CRM/css/editRequest.css">

<!--- EDIT REQUEST PAGE --->
<div class="crm-form-page">

    <div class="crm-form-card">

        <div class="crm-form-header">

            <div class="edit-request-label">
                REQUEST MANAGEMENT
            </div>

            <cfoutput>
                <h1>Edit Request #getRequestDetails.id#</h1>
            </cfoutput>

            <p>
                Update the information and details for your
                service request.
            </p>

        </div>

        <!--- ERROR MESSAGE --->
        <cfif len(errorMessage) GT 0>
            <div class="edit-error-message">
                <i class="bi bi-exclamation-triangle-fill"></i>

                <cfoutput>
                    #encodeForHTML(errorMessage)#
                </cfoutput>
            </div>
        </cfif>

        <!--- EDIT FORM --->
        <cfoutput>
            <form
                action="/CRM/index.cfm?fuse=editrequest&id=#getRequestDetails.id#"
                method="post"
                class="request-form">
        </cfoutput>

            <!--- SUBJECT --->
            <div class="form-group">

                <label for="subject">TITLE</label>

                <cfoutput>
                    <input
                        type="text"
                        id="subject"
                        name="subject"
                        value="#encodeForHTMLAttribute(formValues.subject)#"
                        placeholder="Enter request title"
                        required>
                </cfoutput>

            </div>

            <!--- DEPARTMENT --->
            <div class="form-group">

                <label for="department">DEPARTMENT</label>

                <select id="department" name="department" required>

                    <cfoutput>
                        <option value="" disabled
                            <cfif NOT len(trim(formValues.department))>
                                selected
                            </cfif>>
                            Select Department
                        </option>

                        <option value="IT Support"
                            <cfif formValues.department EQ "IT Support"
                                OR formValues.department EQ "IT">
                                selected
                            </cfif>>
                            IT Support
                        </option>

                        <option value="Human Resources"
                            <cfif formValues.department EQ "Human Resources">
                                selected
                            </cfif>>
                            Human Resources
                        </option>

                        <option value="Finance"
                            <cfif formValues.department EQ "Finance">
                                selected
                            </cfif>>
                            Finance
                        </option>

                        <option value="Facilities"
                            <cfif formValues.department EQ "Facilities">
                                selected
                            </cfif>>
                            Facilities
                        </option>

                        <option value="Sales"
                            <cfif formValues.department EQ "Sales">
                                selected
                            </cfif>>
                            Sales
                        </option>

                        <option value="Marketing"
                            <cfif formValues.department EQ "Marketing">
                                selected
                            </cfif>>
                            Marketing
                        </option>

                        <option value="Customer Support"
                            <cfif formValues.department EQ "Customer Support">
                                selected
                            </cfif>>
                            Customer Support
                        </option>

                        <option value="Operations"
                            <cfif formValues.department EQ "Operations">
                                selected
                            </cfif>>
                            Operations
                        </option>
                    </cfoutput>

                </select>

            </div>

            <!--- DESCRIPTION --->
            <div class="form-group">

                <label for="description">DESCRIPTION</label>

                <cfoutput>
                    <textarea
                        id="description"
                        name="description"
                        rows="6"
                        placeholder="Describe your request in detail..."
                        required>#encodeForHTML(formValues.description)#</textarea>
                </cfoutput>

            </div>

            <!--- ACTION BUTTONS --->
            <div class="form-actions">

                <a
                    href="/CRM/index.cfm?fuse=requests"
                    class="edit-button edit-back-button">

                    <i class="bi bi-arrow-left"></i>
                    <span>Back to Requests</span>

                </a>

                <button
                    type="submit"
                    name="btnUpdate"
                    value="1"
                    class="edit-button edit-save-button">

                    <i class="bi bi-check-lg"></i>
                    <span>Save Changes</span>

                </button>

            </div>

        </form>

    </div>

</div>
