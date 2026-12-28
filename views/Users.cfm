<cfsetting showdebugoutput="false">

<!--- INITIALIZE CONTROLLER --->
<cfset controller = new CRM.Controller()>

<!--- PREPARE REGISTERED USERS PAGE DATA --->
<cfset pageData = controller.getRegisteredUsersPageData(
    urlScope = url,
    ipAddress = cgi.remote_addr
)>

<!--- DATA REQUIRED BY THE VIEW --->
<cfset searchText = pageData.searchText>
<cfset selectedRole = pageData.selectedRole>

<cfset pageSize = pageData.pageSize>
<cfset currentPage = pageData.currentPage>
<cfset offset = pageData.offset>
<cfset totalPages = pageData.totalPages>
<cfset totalUsers = pageData.totalUsers>

<cfset totalUsersStat = pageData.totalUsersStat>
<cfset activeUsersStat = pageData.activeUsersStat>
<cfset inactiveUsersStat = pageData.inactiveUsersStat>
<cfset adminUsersStat = pageData.adminUsersStat>

<cfset qUsers = pageData.qUsers>

<!--- PAGE TITLE AND STYLES --->
<cfset pageTitle = "Manage Users">
<cfset pageCSS = "Users.css">
<link rel="stylesheet" href="/CRM/css/users.css">

<!--- =====================================================
     MAIN PAGE
===================================================== --->

<div class="users-page">

    <!--- PAGE HEADING --->
    <div class="users-page-header">
        <div>
            <h1>Registered Users</h1>
            <p>View and manage the users registered in your CRM.</p>
        </div>
    </div>


    <!--- =================================================
         STATISTICS CARDS
    ================================================== --->

    <div class="users-stats">

        <div class="users-stat-card">
            <div class="users-stat-icon total-icon">
                <i class="bi bi-people-fill"></i>
            </div>
            <div class="users-stat-info">
                <span class="users-stat-label">Total Users</span>
                <h2>
                    <cfoutput>#totalUsersStat#</cfoutput>
                </h2>
            </div>
        </div>

        <div class="users-stat-card">
            <div class="users-stat-icon active-icon">
                <i class="bi bi-person-check-fill"></i>
            </div>
            <div class="users-stat-info">
                <span class="users-stat-label">Active Users</span>
                <h2>
                    <cfoutput>#activeUsersStat#</cfoutput>
                </h2>
            </div>
        </div>

        <div class="users-stat-card">
            <div class="users-stat-icon admin-icon">
                <i class="bi bi-shield-lock-fill"></i>
            </div>
            <div class="users-stat-info">
                <span class="users-stat-label">Administrators</span>
                <h2>
                    <cfoutput>#adminUsersStat#</cfoutput>
                </h2>
            </div>
        </div>

        <div class="users-stat-card">
            <div class="users-stat-icon inactive-icon">
                <i class="bi bi-person-x-fill"></i>
            </div>
            <div class="users-stat-info">
                <span class="users-stat-label">Inactive Users</span>
                <h2>
                    <cfoutput>#inactiveUsersStat#</cfoutput>
                </h2>
            </div>
        </div>

    </div>


    <!--- =================================================
         SEARCH AND FILTER SECTION
    ================================================== --->

    <div class="users-content-card">

        <div class="users-content-header">
            <div>
                <h2>User Directory</h2>
                <p>Search users by name, email, or user ID.</p>
            </div>
        </div>

        <form
            method="get"
            action="/CRM/index.cfm"
            class="users-filter-form">

            <input type="hidden" name="fuse" value="users">

            <div class="users-search-box">
                <i class="bi bi-search"></i>

                <input
                    type="text"
                    name="search"
                    placeholder="Search name, email, or ID..."
                    value="<cfoutput>#encodeForHTMLAttribute(searchText)#</cfoutput>">
            </div>

            <div class="users-role-filter">
                <select name="role">
                    <option value="all"
                        <cfif selectedRole EQ "all">selected</cfif>>
                        All Roles
                    </option>

                    <option value="admin"
                        <cfif selectedRole EQ "admin">selected</cfif>>
                        Admin
                    </option>

                    <option value="user"
                        <cfif selectedRole EQ "user">selected</cfif>>
                        User
                    </option>
                </select>
            </div>

            <button type="submit" class="users-filter-btn">
                <i class="bi bi-funnel"></i>
                Search
            </button>

            <a
                href="/CRM/index.cfm?fuse=users"
                class="users-reset-btn">
                <i class="bi bi-arrow-counterclockwise"></i>
                Reset
            </a>

        </form>


        <!--- =================================================
             USERS TABLE
        ================================================== --->

        <div class="users-table-wrapper">

            <table class="users-table">

                <thead>
                    <tr>
                        <th>User</th>
                        <th>User ID</th>
                        <th>Email Address</th>
                        <th>Role</th>
                        <th>Registered On</th>
                    </tr>
                </thead>

                <tbody>

                    <cfif qUsers.recordCount GT 0>

                        <cfoutput query="qUsers">

                            <tr>
                                <!--- USER NAME --->
                                <td>
                                    <div class="users-user-cell">

                                        <div class="users-avatar">
                                            <i class="bi bi-person-fill"></i>
                                        </div>

                                        <div class="users-user-details">
                                            <span class="users-user-name">
                                                #encodeForHTML(
                                                    len(trim(full_name ?: ""))
                                                    ? full_name
                                                    : "Unknown User"
                                                )#
                                            </span>
                                        </div>

                                    </div>
                                </td>

                                <!--- USER ID --->
                                <td>
                                    <span class="users-id">
                                        ###id#
                                    </span>
                                </td>

                                <!--- EMAIL --->
                                <td>
                                    <span class="users-email">
                                        #encodeForHTML(email ?: "")#
                                    </span>
                                </td>

                                <!--- ROLE --->
                                <td>
                                    <cfif lcase(trim(role)) EQ "admin">
                                        <span class="users-role-badge admin-badge">
                                            <i class="bi bi-shield-fill-check"></i>
                                            Admin
                                        </span>
                                    <cfelse>
                                        <span class="users-role-badge user-badge">
                                            <i class="bi bi-person"></i>
                                            User
                                        </span>
                                    </cfif>
                                </td>

                                <!--- REGISTRATION DATE --->
                                <td>
                                    <cfif isDate(created_at)>
                                        #dateFormat(created_at, "dd MMM yyyy")#
                                    <cfelse>
                                        —
                                    </cfif>
                                </td>

                            </tr>

                        </cfoutput>

                    <cfelse>

                        <tr>
                            <td colspan="5" class="users-empty-cell">
                                <div class="users-empty-state">
                                    <i class="bi bi-people"></i>
                                    <h3>No users found</h3>
                                    <p>
                                        Try changing your search term or role filter.
                                    </p>
                                </div>
                            </td>
                        </tr>

                    </cfif>

                </tbody>

            </table>

        </div>


        <!--- =================================================
             TABLE FOOTER AND PAGINATION
        ================================================== --->

        <div class="users-table-footer">

            <div class="users-results-info">

                <cfoutput>
                    <cfif totalUsers GT 0>
                        Showing
                        #offset + 1#
                        to
                        #min(offset + qUsers.recordCount, totalUsers)#
                        of
                        #totalUsers#
                        users
                    <cfelse>
                        Showing 0 users
                    </cfif>
                </cfoutput>

            </div>


            <cfif totalPages GT 1>

                <div class="users-pagination">

                    <!--- PREVIOUS PAGE --->
                    <cfif currentPage GT 1>

                        <cfoutput>
                            <a
                                class="users-page-link"
                                href="/CRM/index.cfm?fuse=users&search=#urlEncodedFormat(searchText)#&role=#urlEncodedFormat(selectedRole)#&pageNum=#currentPage - 1#"
                                aria-label="Previous page">
                                <i class="bi bi-chevron-left"></i>
                            </a>
                        </cfoutput>

                    <cfelse>

                        <span class="users-page-link disabled">
                            <i class="bi bi-chevron-left"></i>
                        </span>

                    </cfif>


                    <!--- PAGE NUMBERS --->
                    <cfloop from="1" to="#totalPages#" index="pageNumber">

                        <cfoutput>
                            <cfif pageNumber EQ currentPage>

                                <span class="users-page-link active">
                                    #pageNumber#
                                </span>

                            <cfelse>

                                <a
                                    class="users-page-link"
                                    href="/CRM/index.cfm?fuse=users&search=#urlEncodedFormat(searchText)#&role=#urlEncodedFormat(selectedRole)#&pageNum=#pageNumber#">
                                    #pageNumber#
                                </a>

                            </cfif>
                        </cfoutput>

                    </cfloop>


                    <!--- NEXT PAGE --->
                    <cfif currentPage LT totalPages>

                        <cfoutput>
                            <a
                                class="users-page-link"
                                href="/CRM/index.cfm?fuse=users&search=#urlEncodedFormat(searchText)#&role=#urlEncodedFormat(selectedRole)#&pageNum=#currentPage + 1#"
                                aria-label="Next page">
                                <i class="bi bi-chevron-right"></i>
                            </a>
                        </cfoutput>

                    <cfelse>

                        <span class="users-page-link disabled">
                            <i class="bi bi-chevron-right"></i>
                        </span>

                    </cfif>

                </div>

            </cfif>

        </div>

    </div>

</div>


