
<cfsetting showdebugoutput="false">

<cfset controller = new CRM.Controller()>

<cfset controller.handleLoginRequest(
    requestMethod = cgi.request_method,
    formData = form
)>
