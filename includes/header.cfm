<cfsetting showdebugoutput="false">

<!--- =====================================================
     PAGE TITLE
===================================================== --->

<cfparam name="pageTitle" default="CRM">


<!--- =====================================================
     PAGE-SPECIFIC CSS
===================================================== --->

<cfparam name="pageCSS" default="">


<!--- =====================================================
     SESSION VALUES
===================================================== --->

<cfset currentUserName =
    structKeyExists(session, "userName")
    AND len(trim(session.userName))
    ? session.userName
    : "USER"
>

<cfset currentUserRole =
    structKeyExists(session, "userRole")
    AND len(trim(session.userRole))
    ? session.userRole
    : "USER"
>

<cfset currentUserEmail =
    structKeyExists(session, "userEmail")
    ? session.userEmail
    : ""
>

<cfset isUserAdmin =
    structKeyExists(session, "isLoggedIn")
    AND session.isLoggedIn EQ true
    AND lcase(trim(currentUserRole)) EQ "admin"
>


<!--- =====================================================
     CURRENT ROUTE
===================================================== --->

<cfparam name="url.fuse" default="home">
<cfset currentFuse = lcase(trim(url.fuse))>


<!DOCTYPE html>
<html lang="en">

<head>

    <meta charset="UTF-8">

    <meta name="viewport" content="width=device-width, initial-scale=1.0">

    <title>
        <cfoutput>#encodeForHTML(pageTitle)# - CRM</cfoutput>
    </title>

    <!--- BOOTSTRAP ICONS --->
    <link
        rel="stylesheet"
        href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.1/font/bootstrap-icons.css">

    <!--- GLOBAL CSS --->
    <link
        rel="stylesheet"
        href="/CRM/css/global.css">

    <!--- PAGE-SPECIFIC CSS --->
    <cfif len(trim(pageCSS))>
        <link
            rel="stylesheet"
            href="/CRM/css/<cfoutput>#encodeForHTMLAttribute(pageCSS)#</cfoutput>">
    </cfif>

</head>

<body>

<div class="crm-page-wrapper">

    <!--- SIDEBAR OVERLAY --->
    <div
        class="crm-sidebar-overlay"
        id="sidebarOverlay">
    </div>

    <!--- SIDEBAR --->
    <aside
        class="crm-sidebar"
        id="crmSidebar">

        <!--- SIDEBAR HEADER --->
        <div class="crm-sidebar-header">

            <div class="crm-sidebar-brand">
                <span class="crm-brand-mark">C</span>
                <span>CRM</span>
            </div>

            <button
                class="sidebar-close-btn"
                id="sidebarCloseBtn"
                type="button"
                aria-label="Close Navigation">

                <i class="bi bi-x-lg"></i>

            </button>

        </div>

        <!--- SIDEBAR USER --->
        <div class="sidebar-user">

            <div class="sidebar-user-avatar">
                <cfoutput>
                    #encodeForHTML(ucase(left(trim(currentUserName), 1)))#
                </cfoutput>
            </div>

            <div class="sidebar-user-info">

                <strong>
                    <cfoutput>#encodeForHTML(currentUserName)#</cfoutput>
                </strong>

                <span>
                    <cfoutput>#encodeForHTML(currentUserEmail)#</cfoutput>
                </span>

                <small>
                    <cfoutput>#encodeForHTML(ucase(currentUserRole))#</cfoutput>
                </small>

            </div>

        </div>

        <!--- SIDEBAR NAVIGATION --->
        <nav class="crm-sidebar-navigation">

            <div class="sidebar-section-title">
                MAIN MENU
            </div>

            <!--- HOME --->
            <a
                href="/CRM/index.cfm?fuse=home"
                class="sidebar-nav-item <cfif currentFuse EQ 'home'>active</cfif>">

                <i class="bi bi-grid-1x2-fill"></i>
                <span>HOME</span>

            </a>

            <!--- PROFILE --->
            <a
                href="/CRM/index.cfm?fuse=profile"
                class="sidebar-nav-item <cfif currentFuse EQ 'profile'>active</cfif>">

                <i class="bi bi-person-fill"></i>
                <span>My Profile</span>

            </a>

            <!--- SUBMIT REQUEST --->
            <a
                href="/CRM/index.cfm?fuse=submitrequest"
                class="sidebar-nav-item <cfif currentFuse EQ 'submitrequest'>active</cfif>">

                <i class="bi bi-plus-circle-fill"></i>
                <span>Submit Request</span>

            </a>

            <!--- MY REQUESTS --->
            <a
                href="/CRM/index.cfm?fuse=requests"
                class="sidebar-nav-item <cfif currentFuse EQ 'requests'>active</cfif>">

                <i class="bi bi-list-check"></i>
                <span>My Requests</span>

            </a>

            <!--- =================================================
                 ADMINISTRATION: ADMIN ONLY
            ================================================== --->

            <cfif isUserAdmin>

                <div class="sidebar-section-title admin-section-title">
                    ADMINISTRATION
                </div>

                <!--- ACTIVITY LOGS --->
                <a
                    href="/CRM/index.cfm?fuse=viewlogs"
                    class="sidebar-nav-item admin-nav-item <cfif currentFuse EQ 'viewlogs'>active</cfif>">

                    <i class="bi bi-journal-text"></i>
                    <span>View Logs</span>

                </a>

                <!--- CUSTOMER MANAGEMENT --->
                <a
                    href="/CRM/index.cfm?fuse=customers"
                    class="sidebar-nav-item admin-nav-item <cfif currentFuse EQ 'customers'>active</cfif>">

                    <i class="bi bi-person-lines-fill"></i>
                    <span>Customer Management</span>

                </a>

                <!--- REGISTERED USERS --->
                <a
                    href="/CRM/index.cfm?fuse=users"
                    class="sidebar-nav-item admin-nav-item <cfif currentFuse EQ 'users'>active</cfif>">

                    <i class="bi bi-people-fill"></i>
                    <span>Registered Users</span>

                </a>

                <!--- APPLICATION STATISTICS --->
                <a
                    href="/CRM/index.cfm?fuse=applicationstatistics"
                    class="sidebar-nav-item admin-nav-item <cfif currentFuse EQ 'applicationstatistics'>active</cfif>">

                    <i class="bi bi-graph-up-arrow"></i>
                    <span>Application Statistics</span>

                </a>

            </cfif>

        </nav>

        <!--- SIDEBAR FOOTER --->
        <div class="crm-sidebar-footer">

            <a
                href="/CRM/index.cfm?fuse=logout"
                class="sidebar-logout">

                <i class="bi bi-box-arrow-right"></i>
                <span>Logout</span>

            </a>

        </div>

    </aside>

    <!--- TOP NAVBAR --->
    <nav class="crm-top-navbar">

        <!--- LEFT SIDE --->
        <div class="top-navbar-left">

            <button
                class="sidebar-toggle-btn"
                id="sidebarToggleBtn"
                type="button"
                aria-label="Toggle Navigation"
                aria-expanded="false">

                <i class="bi bi-list"></i>

            </button>

            <span class="top-page-title">
                <cfoutput>#encodeForHTML(pageTitle)#</cfoutput>
            </span>

        </div>

        <!--- RIGHT SIDE --->
        <div class="top-navbar-user">

            <!--- USER AVATAR --->
            <div class="top-user-avatar">
                <i class="bi bi-person-fill"></i>
            </div>

            <!--- USER INFORMATION --->
            <div class="top-user-info">

                <strong>
                    <cfoutput>#encodeForHTML(currentUserName)#</cfoutput>
                </strong>

                <span>
                    <cfoutput>#encodeForHTML(ucase(currentUserRole))#</cfoutput>
                </span>

            </div>

            <!--- LOGOUT --->
            <a
                href="/CRM/index.cfm?fuse=logout"
                class="btn-logout"
                aria-label="Logout">

                <i class="bi bi-box-arrow-right"></i>

            </a>

        </div>

    </nav>

    <!--- MAIN CONTENT START --->
    <main class="crm-main-content">