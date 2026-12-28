<cfsetting showdebugoutput="false">

<cfset controller = new CRM.Controller()>

<cfset controller.handleSubmitRequest(
    requestMethod = cgi.request_method,
    formData = form
)>