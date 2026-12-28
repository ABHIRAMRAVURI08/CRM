
<cfsetting showdebugoutput="false">

<cfset controller = new CRM.Controller()>

<cfset controller.handleRegistrationRequest(
    requestMethod = cgi.request_method,
    formData = form
)>
