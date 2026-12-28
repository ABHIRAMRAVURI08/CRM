<cfsetting showdebugoutput="false">

<!--- =====================================================
     ADMIN-ONLY ACCESS CHECK
===================================================== --->

<cfif
    NOT structKeyExists(session, "isLoggedIn")
    OR session.isLoggedIn NEQ true
    OR NOT structKeyExists(session, "userRole")
    OR lcase(trim(session.userRole)) NEQ "admin"
>
    <cflocation url="/CRM/index.cfm?fuse=home" addtoken="false">
    <cfabort>
</cfif>


<!--- =====================================================
     LOG CUSTOMER MANAGEMENT PAGE VIEW
===================================================== --->

<cfset currentUserID = 0>
<cfset customersPageIP = "">

<cfif
    structKeyExists(session, "userID")
    AND isNumeric(session.userID)
    AND val(session.userID) GT 0
>
    <cfset currentUserID = val(session.userID)>
</cfif>

<cfif structKeyExists(cgi, "remote_addr")>
    <cfset customersPageIP = cgi.remote_addr>
</cfif>

<!--- Only log when a valid authenticated user ID exists.
      Controller.cfc handles database and text-file logging. --->
<cfif currentUserID GT 0>
    <cftry>
        <cfset controller = new CRM.Controller()>

        <cfset customersPageLogged = controller.logActivity(
            userID = currentUserID,
            action = "VIEW_CUSTOMERS",
            description = "Administrator viewed the customer management page.",
            ipAddress = customersPageIP
        )>

        <cfcatch type="any">
            <cflog
                file="CRM_Customers"
                type="error"
                text="Failed to log customer management page view for user ID #currentUserID#. Error: #cfcatch.message#"
            >
        </cfcatch>
    </cftry>
</cfif>


<!--- =====================================================
     PAGE SETTINGS
===================================================== --->

<cfset pageTitle = "Customer Management">
<cfset pageCSS = "customers.css">
<link rel="stylesheet" href="/CRM/css/customers.css">
<cfset currentFuse = "customers">





<div class="customers-page">

    <!--- Page heading and PDF button --->
    <div class="customers-heading">
        <div>
            <h1>Customer Management</h1>
            <p>Manage customer details, contact information, and records.</p>
        </div>

        <a
            href="/CRM/views/customerpdf.cfm"
            class="customer-btn customer-btn-pdf"
            target="_blank"
            rel="noopener"
        >
            View PDF
        </a>
    </div>


    <!--- Statistics --->
    <div class="customer-stats">
        <div class="customer-stat-card">
            <span>Total Customers</span>
            <strong id="customerTotal">0</strong>
        </div>

        <div class="customer-stat-card">
            <span>Matching Results</span>
            <strong id="customerMatches">0</strong>
        </div>
    </div>


    <!--- Add customer form --->
    <section class="customer-panel" id="customerFormPanel">

        <div class="customer-panel-heading">
            <h2>Add Customer</h2>
            <p>Enter the customer's information below.</p>
        </div>

        <form id="customerForm">

            <div class="customer-form-grid">

                <div class="customer-field">
                    <label for="customerName">Customer Name</label>

                    <input
                        type="text"
                        id="customerName"
                        name="name"
                        maxlength="100"
                        required
                        placeholder="Enter customer name"
                    >
                </div>

                <div class="customer-field">
                    <label for="customerEmail">Email Address</label>

                    <input
                        type="email"
                        id="customerEmail"
                        name="email"
                        maxlength="150"
                        required
                        placeholder="Enter email address"
                    >
                </div>

                <div class="customer-field">
                    <label for="customerPhone">Phone Number</label>

                    <input
                        type="tel"
                        id="customerPhone"
                        name="phone"
                        maxlength="20"
                        placeholder="Enter phone number"
                    >
                </div>

            </div>

            <div
                id="customerFormMessage"
                class="customer-message"
                role="status"
            ></div>

            <div class="customer-form-actions">

                <button
                    type="submit"
                    id="saveBtn"
                    class="customer-btn customer-btn-primary"
                >
                    Save Customer
                </button>

                <button
                    type="reset"
                    id="resetCustomerForm"
                    class="customer-btn customer-btn-secondary"
                >
                    Clear
                </button>

            </div>

        </form>

    </section>


    <!--- Customer records --->
    <section class="customer-panel">

        <div class="customer-list-heading">

            <div>
                <h2>Customer Records</h2>
                <p>Search and manage registered customers.</p>
            </div>

            <div class="customer-search">

                <input
                    type="search"
                    id="customerSearch"
                    placeholder="Search name or email..."
                    aria-label="Search customers"
                >

                <button
                    type="button"
                    id="clearSearch"
                    class="customer-btn customer-btn-secondary"
                >
                    Clear Search
                </button>

            </div>

        </div>

        <div
            id="customerListMessage"
            class="customer-message"
            role="status"
        ></div>

        <div class="customer-table-wrapper">

            <table class="customer-table">

                <thead>
                    <tr>
                        <th>ID</th>
                        <th>Username</th>
                        <th>Customer Name</th>
                        <th>Email</th>
                        <th>Phone</th>
                        <th>Actions</th>
                    </tr>
                </thead>

                <tbody id="customerTable">
                    <tr>
                        <td colspan="6">Loading customers...</td>
                    </tr>
                </tbody>

            </table>

        </div>

        <div class="customer-pagination">
            <span id="customerPageInfo">Page 1 of 1</span>
            <div id="pagination"></div>
        </div>

    </section>

</div>


<!--- =====================================================
     EDIT CUSTOMER MODAL
===================================================== --->

<div id="editModal" class="customer-modal" hidden>

    <div
        class="customer-modal-backdrop"
        id="closeEditModal"
    ></div>

    <div
        class="customer-modal-content"
        role="dialog"
        aria-modal="true"
        aria-labelledby="editModalTitle"
    >

        <div class="customer-modal-heading">

            <h2 id="editModalTitle">Edit Customer</h2>

            <button
                type="button"
                id="cancelEdit"
                class="customer-modal-close"
                aria-label="Close"
            >
                &times;
            </button>

        </div>

        <form id="editCustomerForm">

            <input type="hidden" name="id" id="edit_id">

            <div class="customer-field">
                <label for="edit_name">Customer Name</label>

                <input
                    type="text"
                    id="edit_name"
                    name="name"
                    maxlength="100"
                    required
                >
            </div>

            <div class="customer-field">
                <label for="edit_email">Email Address</label>

                <input
                    type="email"
                    id="edit_email"
                    name="email"
                    maxlength="150"
                    required
                >
            </div>

            <div class="customer-field">
                <label for="edit_phone">Phone Number</label>

                <input
                    type="tel"
                    id="edit_phone"
                    name="phone"
                    maxlength="20"
                >
            </div>

            <div
                id="editFormMessage"
                class="customer-message"
                role="status"
            ></div>

            <div class="customer-form-actions">

                <button
                    type="submit"
                    id="updateBtn"
                    class="customer-btn customer-btn-primary"
                >
                    Update Customer
                </button>

                <button
                    type="button"
                    id="cancelEditForm"
                    class="customer-btn customer-btn-secondary"
                >
                    Cancel
                </button>

            </div>

        </form>

    </div>

</div>


<!--- =====================================================
     DUPLICATE EMAIL MODAL
===================================================== --->

<div id="emailExistsModal" class="customer-modal" hidden>

    <div class="customer-modal-backdrop"></div>

    <div
        class="customer-modal-content customer-modal-small"
        role="alertdialog"
        aria-modal="true"
    >

        <div class="customer-modal-heading">

            <h2>Email Already Exists</h2>

            <button
                type="button"
                id="closeEmailPopup"
                class="customer-modal-close"
                aria-label="Close"
            >
                &times;
            </button>

        </div>

        <p>
            This email address is already registered to another customer.
            Please use a different email.
        </p>

        <div class="customer-form-actions">

            <button
                type="button"
                id="closeEmailPopupButton"
                class="customer-btn customer-btn-primary"
            >
                OK
            </button>

        </div>

    </div>

</div>


<!--- =====================================================
     CUSTOMER JAVASCRIPT
===================================================== --->

<script src="/CRM/scripts/customers.js"></script>


