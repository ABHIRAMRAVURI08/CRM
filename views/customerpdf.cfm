<cfsetting showdebugoutput="false">

<!--- =====================================================
     ADMIN ACCESS CHECK
===================================================== --->

<cfif
    NOT structKeyExists(session, "isLoggedIn")
    OR session.isLoggedIn NEQ true
    OR NOT structKeyExists(session, "userRole")
    OR lcase(trim(session.userRole)) NEQ "admin"
>
    <cflocation
        url="/CRM/index.cfm?fuse=login"
        addtoken="false">
    <cfabort>
</cfif>


<!--- =====================================================
     GET ACTIVE SEARCH TERM
===================================================== --->

<cfparam name="url.search" default="">
<cfset searchText = trim(url.search)>


<!--- Fetch report data through the controller CFC. --->
<cfset controller = new CRM.Controller()>
<cfset qCustomers = controller.getCustomerPDFData(search = searchText)>


<!--- =====================================================
     GENERATE CUSTOMER PDF
===================================================== --->

<cfdocument
    format="pdf"
    pagetype="a4"
    orientation="portrait"
    margintop="0.45"
    marginbottom="0.45"
    marginleft="0.4"
    marginright="0.4"
    name="pdfContent">

<html>
<head>

<style>
    body {
        font-family: Arial, Helvetica, sans-serif;
        color: #1e293b;
        font-size: 10px;
    }

    h1 {
        color: #1e3a8a;
        text-align: center;
        font-size: 22px;
        margin-bottom: 6px;
    }

    .report-subtitle {
        text-align: center;
        color: #64748b;
        margin-bottom: 20px;
    }

    table {
        width: 100%;
        border-collapse: collapse;
        margin-top: 15px;
    }

    thead th {
        background-color: #1e3a8a;
        color: #ffffff;
        font-weight: bold;
        padding: 10px 7px;
        border: 1px solid #1e3a8a;
        text-align: left;
    }

    tbody td {
        padding: 8px 7px;
        border: 1px solid #cbd5e1;
        color: #334155;
    }

    tbody tr:nth-child(odd) {
        background-color: #eff6ff;
    }

    tbody tr:nth-child(even) {
        background-color: #ffffff;
    }

    .report-footer {
        color: #64748b;
        font-size: 9px;
        margin-top: 15px;
    }
</style>

</head>

<body>

    <!--- REPORT HEADER --->

    <div class="report-header">
        <h1>Customer Management Report</h1>
        <p>CRM Application</p>

        <p>
            Generated on
            <cfoutput>
                #dateFormat(now(), "dd-mmm-yyyy")#
            </cfoutput>

            at

            <cfoutput>
                #timeFormat(now(), "hh:mm tt")#
            </cfoutput>
        </p>
    </div>


    <!--- SEARCH DETAILS --->

    <div class="filter-bar">

        <span class="filter-label">Search:</span>

        <span class="filter-value">
            <cfoutput>
                <cfif len(searchText) GT 0>
                    "#encodeForHTML(searchText)#"
                <cfelse>
                    All Customers
                </cfif>
            </cfoutput>
        </span>

        &nbsp;&nbsp;&nbsp;

        <span class="filter-label">Matching Customers:</span>

        <span class="filter-value">
            <cfoutput>#qCustomers.recordCount#</cfoutput>
        </span>

    </div>


    <!--- CUSTOMER TABLE OR EMPTY MESSAGE --->

    <cfif qCustomers.recordCount EQ 0>

        <div class="no-records">
            <cfoutput>
                <cfif len(searchText) GT 0>
                    No customers found matching
                    "#encodeForHTML(searchText)#".
                <cfelse>
                    No customers found.
                </cfif>
            </cfoutput>
        </div>

    <cfelse>

        <table class="customer-table">

            <thead>
                <tr>
                    <th class="col-id">ID</th>
                    <th class="col-username">Username</th>
                    <th class="col-name">Customer Name</th>
                    <th class="col-email">Email</th>
                    <th class="col-phone">Phone</th>
                </tr>
            </thead>

            <tbody>

                <cfoutput query="qCustomers">
                    <tr>
                        <td class="customer-id">
                            #qCustomers.id#
                        </td>

                        <td class="customer-username">
                            #encodeForHTML(qCustomers.username)#
                        </td>

                        <td class="customer-name">
                            #encodeForHTML(qCustomers.name)#
                        </td>

                        <td class="customer-email">
                            #encodeForHTML(qCustomers.email)#
                        </td>

                        <td class="customer-phone">
                            #encodeForHTML(qCustomers.phone)#
                        </td>
                    </tr>
                </cfoutput>

            </tbody>

        </table>

    </cfif>


    <!--- REPORT FOOTER --->

    <div class="report-footer">
        CRM Application - Customer Management Report
    </div>

</body>
</html>

</cfdocument>


<!--- =====================================================
     RETURN PDF TO BROWSER
===================================================== --->

<cfheader
    name="Content-Disposition"
    value="inline; filename=Customer_Management_Report.pdf">

<cfcontent
    type="application/pdf"
    variable="#pdfContent#"
    reset="true">
