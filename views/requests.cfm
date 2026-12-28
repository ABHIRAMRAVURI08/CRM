<cfsetting showdebugoutput="false">

<!--- =====================================================
     CONTROLLER
===================================================== --->
<cfset controller = new CRM.Controller()>

<!--- =====================================================
     HANDLE DELETE REQUEST
===================================================== --->
<cfset remoteAddress = "">

<cfif structKeyExists(cgi, "remote_addr")>
    <cfset remoteAddress = cgi.remote_addr>
</cfif>

<cfset controller.handleRequestDeletion(
    requestMethod = cgi.request_method,
    formData = form,
    remoteAddress = remoteAddress
)>

<!--- =====================================================
     GET REQUESTS CENTER DATA
===================================================== --->
<cfset requestPageData = controller.getRequestsPageData(
    department = structKeyExists(url, "department")
        ? url.department
        : "",
    page = structKeyExists(url, "p")
        ? url.p
        : "1"
)>

<!--- =====================================================
     PRESENTATION VARIABLES
===================================================== --->
<cfset selectedDepartment = requestPageData.selectedDepartment>
<cfset currentPage = requestPageData.currentPage>
<cfset pageSize = requestPageData.pageSize>
<cfset totalRecords = requestPageData.totalRecords>
<cfset totalPages = requestPageData.totalPages>
<cfset firstSerialNumber = requestPageData.firstSerialNumber>
<cfset isAdmin = requestPageData.isAdmin>
<cfset getRequests = requestPageData.getRequests>

<!--- =====================================================
     PAGE SETTINGS
===================================================== --->
<cfset pageTitle = "Requests Center">
<cfset pageCSS = "requests.css">
<link rel="stylesheet" href="/CRM/css/requests.css">



<!--- =====================================================
     PAGE HEADER
===================================================== --->
<section class="dashboard-welcome mb-4">
    <div class="welcome-text">
        <span class="welcome-label">REQUEST MANAGEMENT</span>
        <h1>Requests Center</h1>
        <p>View, edit, and track your submitted service requests.</p>
    </div>
</section>


<!--- =====================================================
     DEPARTMENT FILTER
===================================================== --->
<section class="dashboard-card request-filter-card compact-filter-card">

    <form
        action="/CRM/index.cfm"
        method="get"
        class="compact-filter-form">

        <input type="hidden" name="fuse" value="requests">

        <div class="compact-filter-left">

            <div class="compact-filter-group">
                <label for="department">Department</label>

                <select id="department" name="department">

                    <option value=""
                        <cfif selectedDepartment EQ "">selected</cfif>>
                        All Departments
                    </option>

                    <option value="IT Support"
                        <cfif selectedDepartment EQ "IT Support">selected</cfif>>
                        IT Support
                    </option>

                    <option value="Human Resources"
                        <cfif selectedDepartment EQ "Human Resources">selected</cfif>>
                        Human Resources
                    </option>

                    <option value="Finance"
                        <cfif selectedDepartment EQ "Finance">selected</cfif>>
                        Finance
                    </option>

                    <option value="Facilities"
                        <cfif selectedDepartment EQ "Facilities">selected</cfif>>
                        Facilities
                    </option>

                </select>
            </div>

            <button type="submit" class="filter-submit-btn">
                <i class="bi bi-funnel-fill"></i>
                Apply Filter
            </button>

            <cfif len(selectedDepartment)>
                <a
                    href="/CRM/index.cfm?fuse=requests"
                    class="filter-reset-btn">
                    <i class="bi bi-x-lg"></i>
                    Clear
                </a>
            </cfif>

        </div>

        <div class="compact-filter-right">
            <cfoutput>
                <a
                    href="/CRM/views/requestPDF.cfm?department=#urlEncodedFormat(selectedDepartment)#"
                    class="dashboard-secondary-btn"
                    target="_blank"
                    title="View PDF Report">
                    <i class="bi bi-file-earmark-pdf-fill"></i>
                    View PDF
                </a>
            </cfoutput>
        </div>

    </form>
</section>


<!--- =====================================================
     REQUEST TABLE CARD
===================================================== --->
<section class="dashboard-card request-table-card">

    <div class="dashboard-card-header">

        <div class="header-title-group">
            <h2>
                <i class="bi bi-folder-fill text-indigo me-2"></i>
                My Requests
            </h2>
        </div>

        <span class="request-count-badge">
            <cfoutput>#totalRecords#</cfoutput>
            Request<cfif totalRecords NEQ 1>s</cfif>
        </span>

    </div>


    <!--- SUCCESS / ERROR MESSAGES --->
    <cfif structKeyExists(url, "deleted") AND url.deleted EQ "1">

        <div class="active-filter-message">
            <i class="bi bi-check-circle-fill"></i>
            Request deleted successfully.
        </div>

    <cfelseif structKeyExists(url, "msg") AND url.msg EQ "updated">

        <div class="active-filter-message">
            <i class="bi bi-check-circle-fill"></i>
            Request updated successfully.
        </div>

    <cfelseif structKeyExists(url, "error")>

        <div class="edit-error-message">

            <cfif url.error EQ "unauthorized">
                You do not have permission to access that request.
            <cfelseif url.error EQ "invalid">
                Invalid request ID.
            <cfelseif url.error EQ "deletefailed">
                The request could not be deleted. Please try again.
            <cfelse>
                The requested action could not be completed.
            </cfif>

        </div>

    </cfif>


    <!--- ACTIVE FILTER MESSAGE --->
    <cfif len(selectedDepartment)>

        <div class="active-filter-message">
            <i class="bi bi-funnel-fill"></i>
            Showing your requests from:
            <strong>
                <cfoutput>#encodeForHTML(selectedDepartment)#</cfoutput>
            </strong>
        </div>

    </cfif>


    <!--- =================================================
         EMPTY STATE
    ================================================== --->
    <cfif totalRecords EQ 0>

        <div class="empty-request-state">

            <div class="empty-request-icon">
                <i class="bi bi-inbox-fill"></i>
            </div>

            <h3>No Requests Found</h3>

            <p>
                <cfif len(selectedDepartment)>
                    No requests were found for
                    <strong>
                        <cfoutput>#encodeForHTML(selectedDepartment)#</cfoutput>
                    </strong>.
                <cfelse>
                    You haven't submitted any service requests yet.
                </cfif>
            </p>

            <cfif len(selectedDepartment)>

                <a
                    href="/CRM/index.cfm?fuse=requests"
                    class="dashboard-primary-btn mt-3">
                    <i class="bi bi-arrow-counterclockwise"></i>
                    View All Requests
                </a>

            <cfelse>

                <a
                    href="/CRM/index.cfm?fuse=submitrequest"
                    class="dashboard-primary-btn mt-3">
                    <i class="bi bi-plus-lg"></i>
                    Submit Request
                </a>

            </cfif>

        </div>

    <cfelse>

        <!--- =============================================
             REQUEST TABLE
        ============================================== --->
        <div class="table-responsive">

            <table class="request-table">

                <thead>
                    <tr>
                        <th style="width: 70px;">No.</th>
                        <th style="width: 200px;">Title</th>
                        <th style="width: 130px;">Department</th>
                        <th>Description</th>
                        <th style="width: 160px;">Date</th>
                        <th style="width: 180px; text-align: right;">Action</th>
                    </tr>
                </thead>

                <tbody>

                    <cfoutput query="getRequests">

                        <tr>

                            <td>
                                <span class="id-badge">#firstSerialNumber#</span>
                            </td>

                            <td>
                                <div class="request-title">
                                    #encodeForHTML(subject)#
                                </div>
                            </td>

                            <td>
                                <span class="department-badge">
                                    #encodeForHTML(department)#
                                </span>
                            </td>

                            <td>
                                <div
                                    class="description-cell"
                                    title="#encodeForHTMLAttribute(description)#">

                                    <cfif len(description) GT 60>
                                        #encodeForHTML(left(description, 60))#...
                                    <cfelse>
                                        #encodeForHTML(description)#
                                    </cfif>

                                </div>
                            </td>

                            <td>
                                <div class="request-date">
                                    <span>#dateFormat(created_at, "dd mmm yyyy")#</span>
                                    <small class="request-time">
                                        #timeFormat(created_at, "hh:mm tt")#
                                    </small>
                                </div>
                            </td>

                            <td style="text-align: right;">

                                <div class="action-buttons">

                                    <a
                                        href="/CRM/index.cfm?fuse=editrequest&id=#id#"
                                        class="btn-action edit-btn"
                                        title="Edit Request">
                                        <i class="bi bi-pencil-square"></i>
                                        Edit
                                    </a>

                                    <form
                                        action="/CRM/index.cfm?fuse=requests"
                                        method="post"
                                        class="delete-request-form"
                                        onsubmit="return confirm('Are you sure you want to delete this request?');">

                                        <input
                                            type="hidden"
                                            name="deleteID"
                                            value="#id#">

                                        <input
                                            type="hidden"
                                            name="deleteRequest"
                                            value="1">

                                        <button
                                            type="submit"
                                            class="btn-action delete-btn delete-request"
                                            title="Delete Request">
                                            <i class="bi bi-trash"></i>
                                            Delete
                                        </button>

                                    </form>

                                </div>

                            </td>

                        </tr>

                        <cfset firstSerialNumber = firstSerialNumber - 1>

                    </cfoutput>

                </tbody>

            </table>

        </div>


        <!--- =============================================
             PAGINATION
        ============================================== --->
        <cfif totalPages GT 1>

            <div class="pagination-container">

                <cfoutput>

                    <span class="pagination-info">
                        Page <strong>#currentPage#</strong>
                        of <strong>#totalPages#</strong>
                    </span>

                    <div class="pagination-controls">

                        <!--- PREVIOUS PAGE --->
                        <cfif currentPage GT 1>

                            <a
                                href="/CRM/index.cfm?fuse=requests&p=#currentPage - 1#&department=#urlEncodedFormat(selectedDepartment)#"
                                class="pagination-btn">
                                <i class="bi bi-chevron-left"></i>
                                Prev
                            </a>

                        <cfelse>

                            <span class="pagination-btn disabled">
                                <i class="bi bi-chevron-left"></i>
                                Prev
                            </span>

                        </cfif>


                        <!--- PAGE NUMBERS --->
                        <cfloop from="1" to="#totalPages#" index="p">

                            <a
                                href="/CRM/index.cfm?fuse=requests&p=#p#&department=#urlEncodedFormat(selectedDepartment)#"
                                class="pagination-number <cfif p EQ currentPage>active</cfif>">
                                #p#
                            </a>

                        </cfloop>


                        <!--- NEXT PAGE --->
                        <cfif currentPage LT totalPages>

                            <a
                                href="/CRM/index.cfm?fuse=requests&p=#currentPage + 1#&department=#urlEncodedFormat(selectedDepartment)#"
                                class="pagination-btn">
                                Next
                                <i class="bi bi-chevron-right"></i>
                            </a>

                        <cfelse>

                            <span class="pagination-btn disabled">
                                Next
                                <i class="bi bi-chevron-right"></i>
                            </span>

                        </cfif>

                    </div>

                </cfoutput>

            </div>

        </cfif>

    </cfif>

</section>


<!--- =====================================================
     JAVASCRIPT
===================================================== --->
<script src="/CRM/scripts/requests.js"></script>


