<cfsetting showdebugoutput="false">
<!--- =====================================================
     CRM MAIN ENTRY POINT
     Header and footer are loaded only for authenticated
     CRM pages that use the main application layout.
===================================================== --->

<!--- GET CURRENT ROUTE --->
<cfparam name="url.fuse" default="home">
<cfset currentFuse = lcase(trim(url.fuse))>

<!--- ROUTES THAT USE THE CRM HEADER AND FOOTER --->
<cfset layoutRoutes =
    "home,profile,submitrequest,requests,editrequest,users,viewlogs,applicationstatistics,customers">

<!--- LOAD CRM LAYOUT ONLY FOR APPROPRIATE ROUTES --->
<cfif listFindNoCase(layoutRoutes, currentFuse)>

    <cfinclude template="/CRM/includes/header.cfm">

    <cfinclude template="Router.cfm">

    <cfinclude template="/CRM/includes/footer.cfm">

<cfelse>

    <!--- LOGIN, REGISTRATION, OTP, PASSWORD PAGES,
          LOGOUT AND OTHER ROUTES USE THEIR OWN OUTPUT --->
    <cfinclude template="Router.cfm">

</cfif>