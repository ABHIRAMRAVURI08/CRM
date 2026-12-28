<cfsetting showdebugoutput="false">

<!--- =====================================================
     LOGOUT PROCESS
===================================================== --->

<!--- Log logout before invalidating the session --->

<cfif
    structKeyExists(session, "isLoggedIn")
    AND session.isLoggedIn EQ true
    AND structKeyExists(session, "userID")
    AND val(session.userID) GT 0
>

    <cfset controller = new CRM.Controller()>
    <cfset logoutIP = "">

    <cfif structKeyExists(cgi, "remote_addr")>
        <cfset logoutIP = cgi.remote_addr>
    </cfif>

    <cfset logoutLogged = controller.logActivity(
        userID = val(session.userID),
        action = "LOGOUT",
        description = "User logged out successfully.",
        ipAddress = logoutIP
    )>

</cfif>


<!--- =====================================================
     REMOVE SESSION FROM APPLICATION REGISTRY
===================================================== --->

<cfif
    structKeyExists(session, "trackingKey")
    AND structKeyExists(application, "allSessions")
>

    <cflock
        scope="application"
        type="exclusive"
        timeout="5">

        <cfif structKeyExists(
            application.allSessions,
            session.trackingKey
        )>

            <cfset structDelete(
                application.allSessions,
                session.trackingKey
            )>

        </cfif>

    </cflock>

</cfif>


<!--- =====================================================
     INVALIDATE SESSION
===================================================== --->

<cfset sessionInvalidate()>


<!--- =====================================================
     REDIRECT TO ROUTED LOGIN PAGE
===================================================== --->

<cflocation
    url="/CRM/index.cfm?fuse=login"
    addtoken="false">

<cfabort>