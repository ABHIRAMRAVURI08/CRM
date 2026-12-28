
<cfsetting showdebugoutput="false">

<!--- =====================================================
     HOME PAGE
     Presentation only
====================================================== --->

<!--- GET PAGE DATA FROM CONTROLLER --->
<cfset controller = new CRM.Controller()>
<cfset homeData = controller.getHomePageData()>

<!--- PAGE SETTINGS --->
<cfset pageTitle = "HOME">
<cfset pageCSS = "Home.css">

<link rel="stylesheet" href="/CRM/css/Home.css">


<!--- =====================================================
     WELCOME SECTION
====================================================== --->

<section class="HOME-welcome">

    <div class="welcome-text">

        <span class="welcome-label">
            CRM HOME
        </span>

        <h1>
            Welcome back,
            <cfoutput>#encodeForHTML(homeData.userName)#</cfoutput>
        </h1>

        <p>
            Manage your profile, requests and CRM activities
            from one place.
        </p>

    </div>

    <!--- NEW REQUEST --->
    <a
        href="/CRM/index.cfm?fuse=submitRequest"
        class="HOME-primary-btn">

        <i class="bi bi-plus-lg"></i>
        New Request

    </a>

</section>


<!--- =====================================================
     QUICK ACCESS SECTION
====================================================== --->

<section class="HOME-section">

    <div class="section-heading">

        <div>

            <span>QUICK ACCESS</span>

            <h2>What would you like to do?</h2>

        </div>

    </div>

    <div class="quick-access-grid">

        <!--- MY PROFILE --->
        <a
            href="/CRM/index.cfm?fuse=profile"
            class="quick-access-card">

            <div class="quick-card-icon purple">
                <i class="bi bi-person-vcard-fill"></i>
            </div>

            <div class="quick-card-content">

                <h3>My Profile</h3>

                <p>
                    View and update your personal information.
                </p>

            </div>

            <i class="bi bi-arrow-right quick-card-arrow"></i>

        </a>


        <!--- SUBMIT REQUEST --->
        <a
            href="/CRM/index.cfm?fuse=submitRequest"
            class="quick-access-card">

            <div class="quick-card-icon blue">
                <i class="bi bi-send-fill"></i>
            </div>

            <div class="quick-card-content">

                <h3>Submit Request</h3>

                <p>
                    Create and submit a new CRM request.
                </p>

            </div>

            <i class="bi bi-arrow-right quick-card-arrow"></i>

        </a>


        <!--- VIEW REQUESTS --->
        <a
            href="/CRM/index.cfm?fuse=requests"
            class="quick-access-card">

            <div class="quick-card-icon green">
                <i class="bi bi-clipboard-check-fill"></i>
            </div>

            <div class="quick-card-content">

                <h3>View Requests</h3>

                <p>
                    Track and view your submitted requests.
                </p>

            </div>

            <i class="bi bi-arrow-right quick-card-arrow"></i>

        </a>


        <!--- ADMIN QUICK ACCESS --->
        <cfif homeData.isAdmin>

            <!--- REGISTERED USERS --->
            <a
                href="/CRM/index.cfm?fuse=users"
                class="quick-access-card admin-card">

                <div class="quick-card-icon pink">
                    <i class="bi bi-people-fill"></i>
                </div>

                <div class="quick-card-content">

                    <span class="admin-badge">ADMIN</span>

                    <h3>Registered Users</h3>

                    <p>
                        View and manage registered CRM users.
                    </p>

                </div>

                <i class="bi bi-arrow-right quick-card-arrow"></i>

            </a>


            <!--- VIEW LOGS --->
            <a
                href="/CRM/index.cfm?fuse=viewLogs"
                class="quick-access-card admin-card">

                <div class="quick-card-icon purple">
                    <i class="bi bi-journal-text"></i>
                </div>

                <div class="quick-card-content">

                    <span class="admin-badge">ADMIN</span>

                    <h3>View Logs</h3>

                    <p>
                        Inspect user activities and audit trail.
                    </p>

                </div>

                <i class="bi bi-arrow-right quick-card-arrow"></i>

            </a>


            <!--- APPLICATION STATISTICS --->
            <a
                href="/CRM/index.cfm?fuse=applicationstatistics"
                class="quick-access-card admin-card">

                <div class="quick-card-icon blue">
                    <i class="bi bi-graph-up-arrow"></i>
                </div>

                <div class="quick-card-content">

                    <span class="admin-badge">ADMIN</span>

                    <h3>Application Statistics</h3>

                    <p>
                        Monitor application uptime, active users
                        and user sessions.
                    </p>

                </div>

                <i class="bi bi-arrow-right quick-card-arrow"></i>

            </a>


            <!--- CUSTOMER MANAGEMENT --->
            <a
                href="/CRM/index.cfm?fuse=customers"
                class="quick-access-card admin-card">

                <div class="quick-card-icon">
                    <i class="bi bi-person-lines-fill"></i>
                </div>

                <div class="quick-card-content">

                    <span class="admin-badge">ADMIN</span>

                    <h3>Customer Management</h3>

                    <p>
                        View and manage customer records.
                    </p>

                </div>

                <i class="bi bi-arrow-right quick-card-arrow"></i>

            </a>

        </cfif>

    </div>

</section>
