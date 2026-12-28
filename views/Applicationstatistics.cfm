
<cfsetting showdebugoutput="false">

<!--- GET PREPARED STATISTICS FROM CONTROLLER --->
<cfset controller = new CRM.Controller()>
<cfset stats = controller.getApplicationStatistics()>

<!--- PAGE SETTINGS --->
<cfset pageTitle = "Application Statistics">
<cfset pageCSS = "stats.css">

<link rel="stylesheet" href="/CRM/css/stats.css">

<!--- PAGE CONTENT --->
<div class="stats-page">

    <div class="stats-heading">
        <div>
            <p class="stats-eyebrow">ADMINISTRATION</p>
            <h1>Application Statistics</h1>
            <p class="stats-subtitle">
                Monitor application uptime, active sessions,
                and current user activity.
            </p>
        </div>

        <a href="/CRM/index.cfm?fuse=home"
           class="stats-back-button">
            <i class="bi bi-arrow-left"></i>
            Back to Home
        </a>
    </div>

    <!--- STATISTICS CARDS --->
    <div class="stats-grid">

        <!--- APPLICATION STATUS --->
        <div class="stats-card app-status-card">
            <div class="stats-card-top">
                <div class="stats-icon purple-icon">
                    <i class="bi bi-activity"></i>
                </div>

                <span class="stats-status-badge">
                    <span class="status-dot"></span>
                    Running
                </span>
            </div>

            <h2>Application Status</h2>
            <p class="stats-card-description">
                Application runtime information
            </p>

            <div class="stats-divider"></div>

            <div class="stats-detail">
                <span>Started On</span>
                <strong>
                    <cfoutput>
                        #encodeForHTML(
                            dateFormat(stats.appStartTime, "mmm dd, yyyy")
                        )#
                    </cfoutput>
                </strong>
            </div>

            <div class="stats-detail">
                <span>Start Time</span>
                <strong>
                    <cfoutput>
                        #encodeForHTML(
                            timeFormat(stats.appStartTime, "hh:mm:ss tt")
                        )#
                    </cfoutput>
                </strong>
            </div>

            <div class="stats-detail">
                <span>Uptime</span>
                <strong>
                    <cfoutput>
                        #stats.uptimeDays#d
                        #stats.uptimeHours#h
                        #stats.uptimeMinutes#m
                        #stats.uptimeRemainingSeconds#s
                    </cfoutput>
                </strong>
            </div>
        </div>

        <!--- ACTIVE USERS COUNT --->
        <div class="stats-card active-users-card">
            <div class="stats-card-top">
                <div class="stats-icon green-icon">
                    <i class="bi bi-people"></i>
                </div>

                <span class="stats-small-label">LIVE TRACKING</span>
            </div>

            <h2>Active Users</h2>
            <p class="stats-card-description">
                Currently tracked logged-in sessions
            </p>

            <div class="stats-number">
                <cfoutput>#stats.activeSessionCount#</cfoutput>
            </div>

            <p class="stats-number-caption">Active session(s)</p>

            <div class="stats-divider"></div>

            <div class="stats-detail">
                <span>Current Account</span>
                <strong>
                    <cfoutput>#encodeForHTML(stats.userName)#</cfoutput>
                </strong>
            </div>
        </div>

        <!--- CURRENT USER SESSION --->
        <div class="stats-card current-session-card">
            <div class="stats-card-top">
                <div class="stats-icon blue-icon">
                    <i class="bi bi-person-badge"></i>
                </div>

                <span class="stats-small-label">YOUR SESSION</span>
            </div>

            <h2>Current User Session</h2>
            <p class="stats-card-description">
                Details about your current login session
            </p>

            <div class="stats-divider"></div>

            <div class="stats-detail">
                <span>User ID</span>
                <strong>
                    <cfoutput>#stats.currentUserID#</cfoutput>
                </strong>
            </div>

            <div class="stats-detail">
                <span>Username</span>
                <strong>
                    <cfoutput>#encodeForHTML(stats.userName)#</cfoutput>
                </strong>
            </div>

            <div class="stats-detail">
                <span>Session Started</span>
                <strong>
                    <cfoutput>
                        #dateFormat(stats.sessionStartTime, "mmm dd, yyyy")#
                        #timeFormat(stats.sessionStartTime, "hh:mm:ss tt")#
                    </cfoutput>
                </strong>
            </div>

            <div class="stats-detail">
                <span>Last Activity</span>
                <strong>
                    <cfoutput>
                        #dateFormat(stats.lastActivity, "mmm dd, yyyy")#
                        #timeFormat(stats.lastActivity, "hh:mm:ss tt")#
                    </cfoutput>
                </strong>
            </div>
        </div>

        <!--- ALL USER SESSIONS SUMMARY --->
        <div class="stats-card sessions-summary-card">
            <div class="stats-card-top">
                <div class="stats-icon orange-icon">
                    <i class="bi bi-window-stack"></i>
                </div>

                <span class="stats-small-label">SESSION OVERVIEW</span>
            </div>

            <h2>All User Sessions</h2>
            <p class="stats-card-description">
                Overview of sessions currently in the registry
            </p>

            <div class="stats-number">
                <cfoutput>#stats.activeSessionCount#</cfoutput>
            </div>

            <p class="stats-number-caption">Tracked session(s)</p>

            <div class="stats-divider"></div>

            <div class="stats-detail">
                <span>Tracking Status</span>
                <strong class="tracking-enabled">
                    <i class="bi bi-check-circle-fill"></i>
                    Enabled
                </strong>
            </div>
        </div>

    </div>

    <!--- ALL USER SESSIONS TABLE --->
    <div class="stats-table-card">

        <div class="stats-table-heading">
            <div>
                <h2>
                    <i class="bi bi-list-ul"></i>
                    All User Sessions
                </h2>

                <p>User sessions sorted by most recent activity</p>
            </div>

            <span class="session-count-badge">
                <cfoutput>#stats.activeSessionCount#</cfoutput>
                session(s)
            </span>
        </div>

        <div class="stats-table-wrapper">
            <table class="stats-table">
                <thead>
                    <tr>
                        <th>User ID</th>
                        <th>Username</th>
                        <th>Session Started</th>
                        <th>Last Activity</th>
                        <th>Status</th>
                    </tr>
                </thead>

                <tbody>

                    <cfif stats.activeSessionCount GT 0>

                        <cfloop array="#stats.allSessions#" index="s">
                            <tr>

                                <!--- USER ID --->
                                <td>
                                    <span class="user-id-badge">
                                        <cfoutput>
                                            #encodeForHTML(s.user_id)#
                                        </cfoutput>
                                    </span>
                                </td>

                                <!--- USERNAME --->
                                <td>
                                    <div class="session-user">

                                        <div class="session-avatar">
                                            <cfoutput>
                                                #encodeForHTML(
                                                    ucase(
                                                        left(
                                                            len(trim(s.username)) GT 0
                                                                ? trim(s.username)
                                                                : "U",
                                                            1
                                                        )
                                                    )
                                                )#
                                            </cfoutput>
                                        </div>

                                        <strong>
                                            <cfoutput>
                                                #encodeForHTML(s.username)#
                                            </cfoutput>
                                        </strong>

                                    </div>
                                </td>

                                <!--- SESSION STARTED --->
                                <td>
                                    <div class="session-date">
                                        <cfoutput>
                                            #dateFormat(
                                                s.sessionStartTime,
                                                "mmm dd, yyyy"
                                            )#
                                        </cfoutput>
                                    </div>

                                    <div class="session-time">
                                        <cfoutput>
                                            #timeFormat(
                                                s.sessionStartTime,
                                                "hh:mm:ss tt"
                                            )#
                                        </cfoutput>
                                    </div>
                                </td>

                                <!--- LAST ACTIVITY --->
                                <td>
                                    <div class="session-date">
                                        <cfoutput>
                                            #dateFormat(
                                                s.lastActivity,
                                                "mmm dd, yyyy"
                                            )#
                                        </cfoutput>
                                    </div>

                                    <div class="session-time">
                                        <cfoutput>
                                            #timeFormat(
                                                s.lastActivity,
                                                "hh:mm:ss tt"
                                            )#
                                        </cfoutput>
                                    </div>
                                </td>

                                <!--- SESSION STATUS --->
                                <td>
                                    <span class="session-status">
                                        <span class="status-dot"></span>
                                        Active
                                    </span>
                                </td>

                            </tr>
                        </cfloop>

                    <cfelse>

                        <tr>
                            <td colspan="5" class="empty-sessions">
                                <i class="bi bi-people"></i>

                                <strong>No active sessions found</strong>

                                <p>
                                    Logged-in sessions will appear here
                                    when they are registered.
                                </p>
                            </td>
                        </tr>

                    </cfif>

                </tbody>
            </table>
        </div>

        <div class="stats-table-footer">
            <i class="bi bi-info-circle"></i>
            Only tracked logged-in sessions are displayed.
        </div>

    </div>

</div>
