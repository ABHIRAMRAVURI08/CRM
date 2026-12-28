
<cfsetting showdebugoutput="false" requesttimeout="120">

<!--- =====================================================
     SECURITY: TOKEN CHECK
     Use the same token in the ColdFusion scheduled task URL.
     Replace this example with your own long random secret.
===================================================== --->
<cfset expectedToken = "CRM_REPORT_7f91b6e4c82a45d3a910f5b7c6e2a841">
<cfset suppliedToken = structKeyExists(url, "token") ? toString(url.token) : "">

<cfif NOT len(suppliedToken) OR NOT (suppliedToken EQ expectedToken)>
    <cfheader statuscode="403">
    <cfcontent type="text/plain; charset=utf-8" reset="true">
    <cfoutput>Access denied.</cfoutput>
    <cfabort>
</cfif>

<!--- =====================================================
     CONFIGURATION
===================================================== --->
<cfset datasourceName = "crmDB">
<cfset recipientEmail = "mohanlikhilabhiramnaidu@gmail.com">

<!--- Replace with the sender address verified in CF Admin. --->
<cfset senderEmail = "mohanlikhilabhiramnaidu@gmail.com">

<cfset downloadsFolder = "C:\ColdFusion2025\cfusion\wwwroot\CRM\downloads">
<cfset pdfPath = downloadsFolder & "\Customer_Management_Report.pdf">

<cftry>

    <!--- Create downloads folder if missing. --->
    <cfif NOT directoryExists(downloadsFolder)>
        <cfdirectory
            action="create"
            directory="#downloadsFolder#">
    </cfif>

    <!--- =================================================
         GET ALL CUSTOMERS FROM EXISTING DATABASE
    ================================================== --->
    <cfquery name="qCustomers" datasource="#datasourceName#">
        SELECT
            id,
            username,
            name,
            email,
            phone
        FROM customers
        ORDER BY id DESC
    </cfquery>

    <!--- =================================================
         GENERATE AND SAVE PDF TO CRM/downloads
    ================================================== --->
    <cfdocument
        format="pdf"
        filename="#pdfPath#"
        overwrite="true"
        pagetype="a4"
        orientation="portrait"
        marginTop="0.5"
        marginBottom="0.5"
        marginLeft="0.5"
        marginRight="0.5">

        <cfoutput>
            <html>
            <head>
                <style>
                    body {
                        font-family: Arial, Helvetica, sans-serif;
                        font-size: 10px;
                        color: ##222;
                    }

                    h1 {
                        text-align: center;
                        color: ##263449;
                        font-size: 20px;
                        margin-bottom: 5px;
                    }

                    .subtitle {
                        text-align: center;
                        color: ##666;
                        font-size: 10px;
                        margin-bottom: 20px;
                    }

                    .summary {
                        margin: 12px 0;
                        padding: 9px;
                        background-color: ##f0f3f8;
                        border: 1px solid ##d7deea;
                    }

                    table {
                        width: 100%;
                        border-collapse: collapse;
                    }

                    th {
                        background-color: ##263449;
                        color: ##ffffff;
                        font-weight: bold;
                        padding: 8px 5px;
                        border: 1px solid ##263449;
                    }

                    td {
                        padding: 7px 5px;
                        border: 1px solid ##d8dee8;
                        vertical-align: top;
                    }

                    .empty {
                        text-align: center;
                        padding: 18px;
                    }
                </style>
            </head>
            <body>

                <h1>Customer Management Report</h1>

                <div class="subtitle">
                    Generated on #dateTimeFormat(now(), "dd-mmm-yyyy hh:nn tt")#
                </div>

                <div class="summary">
                    <strong>Total customer records:</strong>
                    #qCustomers.recordCount#
                </div>

                <cfif qCustomers.recordCount GT 0>
                    <table>
                        <thead>
                            <tr>
                                <th>ID</th>
                                <th>Username</th>
                                <th>Name</th>
                                <th>Email</th>
                                <th>Phone</th>
                            </tr>
                        </thead>
                        <tbody>
                            <cfloop query="qCustomers">
                                <tr>
                                    <td>#encodeForHTML(qCustomers.id)#</td>
                                    <td>#encodeForHTML(qCustomers.username)#</td>
                                    <td>#encodeForHTML(qCustomers.name)#</td>
                                    <td>#encodeForHTML(qCustomers.email)#</td>
                                    <td>#encodeForHTML(qCustomers.phone)#</td>
                                </tr>
                            </cfloop>
                        </tbody>
                    </table>
                <cfelse>
                    <div class="empty">No customer records were found.</div>
                </cfif>

            </body>
            </html>
        </cfoutput>
    </cfdocument>

    <!--- Confirm that the PDF exists before attempting email. --->
    <cfif NOT fileExists(pdfPath)>
        <cfthrow
            type="CustomerReport.PDFMissing"
            message="The PDF was not created at the expected path.">
    </cfif>

    <!--- =================================================
         EMAIL THE SAVED PDF AS AN ATTACHMENT
    ================================================== --->

    <cfif senderEmail EQ "REPLACE_WITH_VERIFIED_SENDER_EMAIL"
        OR NOT isValid("email", senderEmail)>
        <cfthrow
            type="CustomerReport.SenderNotConfigured"
            message="Set senderEmail to the verified sender address from ColdFusion Administrator.">
    </cfif>

    <cfmail
        to="#recipientEmail#"
        from="#senderEmail#"
        subject="Daily Customer Management Report"
        type="html">

        <p>Hello,</p>

        <p>
            The daily customer management report has been generated.
            The PDF is attached to this email.
        </p>

        <p>
            <strong>Generated:</strong>
            #dateTimeFormat(now(), "dd-mmm-yyyy hh:nn tt")#<br>
            <strong>Total customers:</strong>
            #qCustomers.recordCount#
        </p>

        <p>Regards,<br>CRM System</p>

        <cfmailparam
            file="#pdfPath#"
            type="application/pdf">
    </cfmail>

    <!--- Return a simple success response to the scheduler. --->
    <cfcontent type="text/plain; charset=utf-8" reset="true">
    <cfoutput>
Customer PDF report generated and email submitted successfully.
PDF path: #pdfPath#
Customer count: #qCustomers.recordCount#
    </cfoutput>

    <cfcatch type="any">
        <cfheader statuscode="500">
        <cfcontent type="text/plain; charset=utf-8" reset="true">
        <cfoutput>
Customer PDF report failed.
Error: #encodeForHTML(cfcatch.message)#
        </cfoutput>
        <cflog
            file="CRM_Scheduled_Customer_Report"
            type="error"
            text="Scheduled customer report failed: #cfcatch.message# | #cfcatch.detail#">
    </cfcatch>

</cftry>