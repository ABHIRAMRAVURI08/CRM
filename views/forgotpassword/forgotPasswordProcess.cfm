
<cfsetting showdebugoutput="false">

<!--- DELEGATE REQUEST PROCESSING TO CONTROLLER --->
<cfset controller = new CRM.Controller()>

<cfset controller.handleForgotPasswordRequest(
    requestMethod = cgi.request_method,
    formData = form
)>
