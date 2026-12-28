<cfsetting showdebugoutput="false">
<!--- =====================================================
     CRM ROUTER
===================================================== --->

<cfparam name="url.fuse" default="home">
<cfset fuse = lcase(trim(url.fuse))>


<!--- =====================================================
     PROTECTED ROUTES
===================================================== --->

<cfset protectedRoutes =
    "home,profile,submitrequest,requests,editrequest,users,viewlogs,applicationstatistics,customers,customerspdf">


<!--- =====================================================
     CREATE CONTROLLER
===================================================== --->

<cfset controller = new CRM.Controller()>


<!--- =====================================================
     SESSION STATUS CHECK FOR BROWSER HISTORY
===================================================== --->

<cfif fuse EQ "sessioncheck">

    <cfif controller.isLoggedIn()>

        <!--- HTTP 204: Session is valid --->
        <cfheader statuscode="204">
        <cfabort>

    <cfelse>

        <!--- HTTP 401: Session is invalid --->
        <cfheader statuscode="401">
        <cfcontent type="application/json" reset="true">
        <cfoutput>{"authenticated":false}</cfoutput>
        <cfabort>

    </cfif>

</cfif>


<!--- =====================================================
     CENTRAL AUTHENTICATION CHECK
===================================================== --->

<cfif listFindNoCase(protectedRoutes, fuse)>

    <cfif NOT controller.isLoggedIn()>

        <cflocation
            url="/CRM/index.cfm?fuse=login&notice=login_required"
            addtoken="false">

        <cfabort>

    </cfif>

</cfif>


<!--- =====================================================
     BACK/FORWARD CACHE PROTECTION
===================================================== --->

<cfif listFindNoCase(protectedRoutes, fuse)>

    <script>
    (function () {

        window.addEventListener("pageshow", function (event) {

            // Check only pages restored from browser history.
            if (!event.persisted) {
                return;
            }

            // Hide old protected content until the session is checked.
            document.documentElement.style.visibility = "hidden";

            fetch("/CRM/index.cfm?fuse=sessioncheck", {
                method: "GET",
                credentials: "same-origin",
                cache: "no-store"
            })
            .then(function (response) {

                if (response.status === 204) {

                    // Session is still valid.
                    document.documentElement.style.visibility = "";
                    return;
                }

                // Session is invalid or response is unexpected.
                alert("Please login to continue");

                window.location.replace(
                    "/CRM/index.cfm?fuse=login"
                );

            })
            .catch(function () {

                // If verification fails, do not display old content.
                alert("Please login to continue");

                window.location.replace(
                    "/CRM/index.cfm?fuse=login"
                );

            });

        });

    })();
    </script>

</cfif>


<!--- =====================================================
     HOME
===================================================== --->

<cfif fuse EQ "home">

    <cfinclude template="views/Home.cfm">


<!--- =====================================================
     REGISTRATION PAGE
===================================================== --->

<cfelseif fuse EQ "register">

    <cfinclude template="views/register.cfm">


<!--- =====================================================
     OTP VERIFICATION PAGE
===================================================== --->

<cfelseif fuse EQ "verifyotp">

    <cfinclude template="views/verifyOTP.cfm">


<!--- =====================================================
     PROFILE
===================================================== --->

<cfelseif fuse EQ "profile">

    <cfinclude template="views/profile.cfm">


<!--- =====================================================
     SUBMIT REQUEST
===================================================== --->

<cfelseif fuse EQ "submitrequest">

    <cfinclude template="views/submitRequest.cfm">


<!--- =====================================================
     VIEW REQUESTS
===================================================== --->

<cfelseif fuse EQ "requests">

    <cfinclude template="views/requests.cfm">


<!--- =====================================================
     EDIT REQUEST
===================================================== --->

<cfelseif fuse EQ "editrequest">

    <cfinclude template="views/editRequest.cfm">


<!--- =====================================================
     REGISTERED USERS - ADMIN ONLY
===================================================== --->

<cfelseif fuse EQ "users">

    <cfif controller.isAdmin()>

        <cfinclude template="views/users.cfm">

    <cfelse>

        <cflocation
            url="/CRM/index.cfm?fuse=home"
            addtoken="false">

        <cfabort>

    </cfif>


<!--- =====================================================
     VIEW LOGS - ADMIN ONLY
===================================================== --->

<cfelseif fuse EQ "viewlogs">

    <cfif controller.isAdmin()>

        <cfinclude template="views/viewLogs.cfm">

    <cfelse>

        <cflocation
            url="/CRM/index.cfm?fuse=home"
            addtoken="false">

        <cfabort>

    </cfif>


<!--- =====================================================
     APPLICATION STATISTICS - ADMIN ONLY
===================================================== --->

<cfelseif fuse EQ "applicationstatistics">

    <cfif controller.isAdmin()>

        <cfinclude template="views/applicationStatistics.cfm">

    <cfelse>

        <cflocation
            url="/CRM/index.cfm?fuse=home"
            addtoken="false">

        <cfabort>

    </cfif>


<!--- =====================================================
     CUSTOMER MANAGEMENT - ADMIN ONLY
===================================================== --->

<cfelseif fuse EQ "customers">

    <cfif controller.isAdmin()>

        <cfinclude template="views/customers.cfm">

    <cfelse>

        <cflocation
            url="/CRM/index.cfm?fuse=home"
            addtoken="false">

        <cfabort>

    </cfif>


<!--- =====================================================
     CUSTOMER PDF - ADMIN ONLY
===================================================== --->

<cfelseif fuse EQ "customerspdf">

    <cfif controller.isAdmin()>

        <cfinclude template="views/customerpdf.cfm">

    <cfelse>

        <cflocation
            url="/CRM/index.cfm?fuse=home"
            addtoken="false">

        <cfabort>

    </cfif>


<!--- =====================================================
     LOGIN
===================================================== --->

<cfelseif fuse EQ "login">

    <cfif controller.isLoggedIn()>

        <cflocation
            url="/CRM/index.cfm?fuse=home"
            addtoken="false">

        <cfabort>

    <cfelse>

        <!--- Show popup only when redirected from a protected page. --->
        <cfif
            structKeyExists(url, "notice")
            AND url.notice EQ "login_required"
        >

            <script>
                alert("Please login to continue");
            </script>

        </cfif>

        <cfinclude template="views/login.cfm">

    </cfif>


<!--- =====================================================
     LOGIN PROCESS
===================================================== --->

<cfelseif fuse EQ "loginprocess">

    <cfinclude template="views/loginProcess.cfm">


<!--- =====================================================
     FORGOT PASSWORD
===================================================== --->

<cfelseif fuse EQ "forgotpassword">

    <cfinclude
        template="views/forgotpassword/forgotPassword.cfm">


<!--- =====================================================
     LOGOUT
===================================================== --->

<cfelseif fuse EQ "logout">

    <cfinclude template="views/logout.cfm">


<!--- =====================================================
     UNKNOWN ROUTE
===================================================== --->

<cfelse>

    <!--- Do not treat an unknown route as a login-required event. --->
    <cflocation
        url="/CRM/index.cfm?fuse=login"
        addtoken="false">

    <cfabort>

</cfif>