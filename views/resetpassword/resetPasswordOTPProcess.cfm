
<cfsetting showdebugoutput="false">

<!--- Delegate all request processing to Controller.cfc --->
<cfset controller = new CRM.Controller()>

<cfset controller.handlePasswordResetOTPRequest(
    requestMethod = cgi.request_method,
    formData = form
)>
