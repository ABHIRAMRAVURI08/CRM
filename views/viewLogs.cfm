<cfsetting showdebugoutput="false">

<!--- =====================================================
     LOGIN CHECK
===================================================== --->
<cfif
    NOT structKeyExists(session, "isLoggedIn")
    OR session.isLoggedIn NEQ true
>
    <cflocation
        url="/CRM/index.cfm?fuse=home"
        addtoken="false">
    <cfabort>
</cfif>


<!--- =====================================================
     ADMIN CHECK
===================================================== --->
<cfif
    NOT structKeyExists(session, "userRole")
    OR lcase(trim(session.userRole)) NEQ "admin"
>
    <cflocation
        url="/CRM/index.cfm?fuse=home"
        addtoken="false">
    <cfabort>
</cfif>


<!--- =====================================================
     VALIDATE USER ID
===================================================== --->
<cfif
    NOT structKeyExists(session, "userID")
    OR NOT isNumeric(session.userID)
    OR val(session.userID) LTE 0
>
    <cflocation
        url="/CRM/index.cfm?fuse=logout"
        addtoken="false">
    <cfabort>
</cfif>

<cfset currentUserID = val(session.userID)>


<!--- =====================================================
     PAGE SETTINGS
===================================================== --->
<cfset pageTitle = "View Logs">
<cfset pageCSS = "viewLogs.css">
<link rel="stylesheet" href="/CRM/css/viewLogs.css">

<!--- =====================================================
     PAGINATION AND FILTER PARAMETERS
===================================================== --->
<cfparam name="url.p" default="1">
<cfparam name="url.search" default="">
<cfparam name="url.actionFilter" default="">

<cfif NOT isNumeric(url.p) OR val(url.p) LT 1>
    <cfset currentPage = 1>
<cfelse>
    <cfset currentPage = int(val(url.p))>
</cfif>

<cfset recordsPerPage = 15>
<cfset searchText = trim(url.search)>
<cfset selectedAction = trim(url.actionFilter)>


<!--- =====================================================
     CREATE CONTROLLER
===================================================== --->
<cfset controller = new CRM.Controller()>


<!--- =====================================================
     GET TOTAL LOG COUNT THROUGH CONTROLLER
===================================================== --->
<cfset getTotalLogs = controller.getActivityLogCount(
    searchText = searchText,
    selectedAction = selectedAction
)>

<cfset totalRecords = val(getTotalLogs.totalRecords[1])>

<cfset totalPages = max(
    1,
    ceiling(totalRecords / recordsPerPage)
)>

<!--- KEEP CURRENT PAGE WITHIN VALID RANGE --->
<cfif currentPage GT totalPages>
    <cfset currentPage = totalPages>
</cfif>

<cfset offset = (currentPage - 1) * recordsPerPage>


<!--- =====================================================
     GET ACTIVITY LOGS THROUGH CONTROLLER
===================================================== --->
<cfset getLogs = controller.getActivityLogs(
    searchText = searchText,
    selectedAction = selectedAction,
    recordsPerPage = recordsPerPage,
    offset = offset
)>


<!--- =====================================================
     GET AVAILABLE ACTION TYPES THROUGH CONTROLLER
===================================================== --->
<cfset getActions = controller.getActivityLogActions()>


<!--- =====================================================
     LOG ADMIN VIEWING ACTIVITY LOGS
===================================================== --->
<cfset viewLogsIP = "">

<cfif structKeyExists(cgi, "remote_addr")>
    <cfset viewLogsIP = cgi.remote_addr>
</cfif>

<cftry>

    <cfset viewLogsLogged = controller.logActivity(
        userID = currentUserID,
        action = "VIEW_LOGS",
        description = "Administrator viewed the Activity Logs page.",
        ipAddress = viewLogsIP
    )>

    <cfcatch type="any">

        <cflog
            file="CRM_View_Logs"
            type="error"
            text="Failed to log VIEW_LOGS activity for user ID #currentUserID#. Error: #cfcatch.message#">

    </cfcatch>

</cftry>




<!--- =====================================================
     MAIN CONTAINER
===================================================== --->
<div class="logs-container">

    <!--- PAGE HEADER --->
    <div class="logs-page-header">
        <div>
            <h1>Activity Logs</h1>
            <p>Track user activity and system actions.</p>
        </div>
    </div>


    <!--- =================================================
         FILTER CARD
    ================================================== --->
    <div class="logs-filter-card">

        <form
            method="get"
            action="/CRM/index.cfm"
            class="logs-filter-form">

            <input
                type="hidden"
                name="fuse"
                value="viewlogs">

            <!--- SEARCH --->
            <div class="logs-search-group">

                <label for="logSearch">Search</label>

                <input
                    type="text"
                    id="logSearch"
                    name="search"
                    value="<cfoutput>#encodeForHTMLAttribute(searchText)#</cfoutput>"
                    placeholder="Search user, action or description">

            </div>


            <!--- ACTION FILTER --->
            <div class="logs-action-group">

                <label for="actionFilter">Action</label>

                <select
                    id="actionFilter"
                    name="actionFilter">

                    <option value="">All Actions</option>

                    <cfoutput query="getActions">
                        <option
                            value="#encodeForHTMLAttribute(action)#"
                            <cfif selectedAction EQ action>selected</cfif>>
                            #encodeForHTML(action)#
                        </option>
                    </cfoutput>

                </select>

            </div>


            <!--- FILTER BUTTONS --->
            <div class="logs-filter-buttons">

                <button
                    type="submit"
                    class="logs-filter-btn">
                    Filter
                </button>

                <a
                    href="/CRM/index.cfm?fuse=viewlogs"
                    class="logs-reset-btn">
                    Reset
                </a>

            </div>

        </form>

    </div>


    <!--- =================================================
         ACTIVITY LIST CARD
    ================================================== --->
    <div class="logs-card">

        <div class="logs-card-header">

            <div>
                <h2>Activity List</h2>
                <p>Recent CRM activity</p>
            </div>

            <span class="logs-count">
                <cfoutput>#totalRecords#</cfoutput>
                Records
            </span>

        </div>


        <!--- ACTIVITY TABLE --->
        <div class="logs-table-wrapper">

            <table class="logs-table">

                <thead>
                    <tr>
                        <th>ID</th>
                        <th>User</th>
                        <th>Action</th>
                        <th>Description</th>
                        <th>Date / Time</th>
                    </tr>
                </thead>

                <tbody>

                    <cfif getLogs.recordCount EQ 0>

                        <tr>
                            <td colspan="5" class="logs-empty">
                                No activity logs found.
                            </td>
                        </tr>

                    <cfelse>

                        <cfoutput query="getLogs">

                            <tr>

                                <!--- LOG ID --->
                                <td>
                                    <span class="log-id">
                                        ###encodeForHTML(id)#
                                    </span>
                                </td>


                                <!--- USER INFORMATION --->
                                <td>

                                    <div class="log-user">

                                        <div class="log-user-avatar">
                                            #ucase(
                                                left(
                                                    len(trim(full_name ?: "")) GT 0
                                                        ? trim(full_name)
                                                        : "U",
                                                    1
                                                )
                                            )#
                                        </div>

                                        <div>

                                            <strong>
                                                #encodeForHTML(
                                                    len(trim(full_name ?: "")) GT 0
                                                        ? full_name
                                                        : "Unknown User"
                                                )#
                                            </strong>

                                            <span>
                                                #encodeForHTML(email ?: "")#
                                            </span>

                                        </div>

                                    </div>

                                </td>


                                <!--- ACTION --->
                                <td>

                                    <span class="log-action <cfif action EQ 'LOGIN'>log-action-login<cfelseif action EQ 'LOGOUT'>log-action-logout<cfelseif action EQ 'SUBMIT_REQUEST'>log-action-request<cfelseif action EQ 'EDIT_REQUEST'>log-action-edit<cfelseif action EQ 'DELETE_REQUEST'>log-action-delete<cfelse>log-action-default</cfif>">
                                        #encodeForHTML(action)#
                                    </span>

                                </td>


                                <!--- DESCRIPTION --->
                                <td>

                                    <div class="log-description">

                                        <cfif len(trim(description ?: ""))>
                                            #encodeForHTML(description)#
                                        <cfelse>
                                            No description available.
                                        </cfif>

                                    </div>

                                </td>


                                <!--- DATE AND TIME --->
                                <td>

                                    <span class="log-date">

                                        #dateFormat(
                                            created_at,
                                            "dd-mmm-yyyy"
                                        )#

                                        <br>

                                        #timeFormat(
                                            created_at,
                                            "hh:mm tt"
                                        )#

                                    </span>

                                </td>

                            </tr>

                        </cfoutput>

                    </cfif>

                </tbody>

            </table>

        </div>


        <!--- =================================================
             PAGINATION
        ================================================== --->
        <div class="logs-pagination">

            <cfoutput>

                <!--- PAGE INFORMATION --->
                <div class="logs-pagination-info">
                    Page
                    <strong>#currentPage#</strong>
                    of
                    <strong>#totalPages#</strong>
                </div>


                <!--- PAGINATION CONTROLS --->
                <div class="logs-pagination-controls">

                    <!--- PREVIOUS BUTTON --->
                    <cfif currentPage GT 1>

                        <a
                            class="logs-page-btn logs-prev-btn"
                            href="/CRM/index.cfm?fuse=viewlogs&p=#currentPage - 1#&search=#urlEncodedFormat(searchText)#&actionFilter=#urlEncodedFormat(selectedAction)#">
                            &lt; Prev
                        </a>

                    <cfelse>

                        <span class="logs-page-btn logs-prev-btn disabled">
                            &lt; Prev
                        </span>

                    </cfif>


                    <!--- FIRST PAGE --->
                    <a
                        class="logs-page-btn logs-page-number <cfif currentPage EQ 1>active</cfif>"
                        href="/CRM/index.cfm?fuse=viewlogs&p=1&search=#urlEncodedFormat(searchText)#&actionFilter=#urlEncodedFormat(selectedAction)#"
                        <cfif currentPage EQ 1>aria-current="page"</cfif>>
                        1
                    </a>


                    <!--- LEFT ELLIPSIS --->
                    <cfif currentPage GT 4>
                        <span class="logs-page-ellipsis">&hellip;</span>
                    </cfif>


                    <!--- NEARBY PAGE NUMBERS --->
                    <cfif totalPages GT 2>

                        <cfloop
                            from="#max(2, currentPage - 1)#"
                            to="#min(totalPages - 1, currentPage + 1)#"
                            index="pageNumber">

                            <a
                                class="logs-page-btn logs-page-number <cfif pageNumber EQ currentPage>active</cfif>"
                                href="/CRM/index.cfm?fuse=viewlogs&p=#pageNumber#&search=#urlEncodedFormat(searchText)#&actionFilter=#urlEncodedFormat(selectedAction)#"
                                <cfif pageNumber EQ currentPage>aria-current="page"</cfif>>
                                #pageNumber#
                            </a>

                        </cfloop>

                    </cfif>


                    <!--- RIGHT ELLIPSIS --->
                    <cfif currentPage LT totalPages - 3>
                        <span class="logs-page-ellipsis">&hellip;</span>
                    </cfif>


                    <!--- LAST PAGE --->
                    <cfif totalPages GT 1>

                        <a
                            class="logs-page-btn logs-page-number <cfif currentPage EQ totalPages>active</cfif>"
                            href="/CRM/index.cfm?fuse=viewlogs&p=#totalPages#&search=#urlEncodedFormat(searchText)#&actionFilter=#urlEncodedFormat(selectedAction)#"
                            <cfif currentPage EQ totalPages>aria-current="page"</cfif>>
                            #totalPages#
                        </a>

                    </cfif>


                    <!--- NEXT BUTTON --->
                    <cfif currentPage LT totalPages>

                        <a
                            class="logs-page-btn logs-next-btn"
                            href="/CRM/index.cfm?fuse=viewlogs&p=#currentPage + 1#&search=#urlEncodedFormat(searchText)#&actionFilter=#urlEncodedFormat(selectedAction)#">
                            Next &gt;
                        </a>

                    <cfelse>

                        <span class="logs-page-btn logs-next-btn disabled">
                            Next &gt;
                        </span>

                    </cfif>

                </div>

            </cfoutput>

        </div>

    </div>

</div>


