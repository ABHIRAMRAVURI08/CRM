
<cfsetting showdebugoutput="false">

<cfset controller = new CRM.Controller()>

<cfset controller.handleProfileRequest(
    requestMethod = cgi.request_method,
    formData = form
)>
