<cfsetting showdebugoutput="false">


<!--- =====================================================
     LOGIN CHECK
===================================================== --->

<cfif
    NOT structKeyExists(session, "isLoggedIn")
    OR session.isLoggedIn NEQ true
>

    <cflocation
        url="/CRM/index.cfm?page=login"
        addtoken="false">

    <cfabort>

</cfif>


<!--- =====================================================
     DEPARTMENT FILTER
===================================================== --->

<cfparam
    name="url.department"
    default="All Departments">

<cfset departmentFilter =
    trim(url.department)
>


<!--- =====================================================
     ALLOWED DEPARTMENTS
===================================================== --->

<cfset allowedDepartments =
    "All Departments,IT Support,Human Resources,Faculties,Finance"
>


<!--- =====================================================
     VALIDATE DEPARTMENT
===================================================== --->

<cfif
    NOT listFindNoCase(
        allowedDepartments,
        departmentFilter
    )
>

    <cfset departmentFilter =
        "All Departments"
    >

</cfif>


<!--- =====================================================
     CONTROLLER
===================================================== --->

<cfset controller =
    new CRM.Controller()
>


<!--- =====================================================
     GET CURRENT USER'S REQUESTS ONLY

     BOTH USER AND ADMIN CAN ONLY SEE
     THEIR OWN REQUESTS.
===================================================== --->

<cfif departmentFilter EQ "All Departments">

    <cfset requestQuery =
        controller.getRequests(
            session.userID,
            false,
            ""
        )
    >

<cfelse>

    <cfset requestQuery =
        controller.getRequests(
            session.userID,
            false,
            departmentFilter
        )
    >

</cfif>


<!--- =====================================================
     GENERATE PDF
===================================================== --->

<cfdocument
    format="pdf"
    pagetype="a4"
    orientation="portrait"
    margintop="0.45"
    marginbottom="0.45"
    marginleft="0.4"
    marginright="0.4"
    name="pdfContent"
>


<html>

<head>

<style>

body {
    font-family: Arial, Helvetica, sans-serif;
    color: #1e293b;
    font-size: 8.5pt;
    margin: 0;
    padding: 0;
}


/* =====================================================
   REPORT HEADER
===================================================== */

.report-header {
    width: 100%;
    text-align: center;
    margin-bottom: 12px;
    padding-bottom: 8px;
    border-bottom: 2px solid #1e293b;
}

.report-header h1 {
    margin: 0;
    padding: 0;
    font-size: 19pt;
    font-weight: bold;
    color: #0f172a;
}

.report-header p {
    margin: 4px 0 0 0;
    padding: 0;
    font-size: 8pt;
    color: #64748b;
}


/* =====================================================
   FILTER BAR
===================================================== */

.filter-bar {
    width: 100%;
    margin-bottom: 14px;
    padding: 8px 12px;
    background-color: #f8fafc;
    border: 1px solid #e2e8f0;
    font-size: 8.5pt;
}

.filter-label {
    font-weight: bold;
    color: #475569;
}

.filter-value {
    color: #1e293b;
}


/* =====================================================
   REQUEST TABLE
===================================================== */

.request-table {
    width: 100%;
    border-collapse: collapse;
    border: 1px solid #e2e8f0;
    table-layout: fixed;
}

.request-table thead {
    display: table-header-group;
}

.request-table th {
    background-color: #1e293b;
    color: #ffffff;
    font-size: 8pt;
    font-weight: bold;
    text-align: left;
    padding: 9px 8px;
    border: 1px solid #e2e8f0;
    vertical-align: middle;
}

.request-table td {
    padding: 9px 8px;
    border: 1px solid #e2e8f0;
    vertical-align: top;
    color: #1e293b;
    font-size: 8pt;
    line-height: 1.4;
    word-wrap: break-word;
}


/* =====================================================
   ALTERNATING ROWS
===================================================== */

.request-table tbody tr:nth-child(odd) td {
    background-color: #ffffff;
}

.request-table tbody tr:nth-child(even) td {
    background-color: #f8fafc;
}


/* =====================================================
   COLUMN WIDTHS
===================================================== */

.col-id {
    width: 7%;
    text-align: center;
}

.col-title {
    width: 18%;
}

.col-department {
    width: 15%;
}

.col-submitted {
    width: 25%;
}

.col-description {
    width: 35%;
}


/* =====================================================
   REQUEST ID
===================================================== */

.request-id {
    text-align: center;
    vertical-align: middle !important;
    font-weight: bold;
    color: #0f172a;
}


/* =====================================================
   REQUEST TITLE
===================================================== */

.request-title {
    font-weight: bold;
    color: #0f172a;
    word-wrap: break-word;
}


/* =====================================================
   DEPARTMENT
===================================================== */

.request-department {
    color: #334155;
    word-wrap: break-word;
}


/* =====================================================
   SUBMITTED BY
===================================================== */

.request-submitted {
    word-wrap: break-word;
    overflow-wrap: break-word;
}

.request-submitted-name {
    font-weight: bold;
    color: #1e293b;
}

.request-email {
    color: #64748b;
    font-size: 7.5pt;
    word-wrap: break-word;
    overflow-wrap: break-word;
}


/* =====================================================
   DESCRIPTION
===================================================== */

.request-description {
    color: #334155;
    word-wrap: break-word;
    overflow-wrap: break-word;
    white-space: normal;
}


/* =====================================================
   NO RECORDS
===================================================== */

.no-records {
    width: 100%;
    padding: 20px 10px;
    text-align: center;
    color: #64748b;
    background-color: #f8fafc;
    border: 1px solid #e2e8f0;
    font-size: 8.5pt;
}


/* =====================================================
   FOOTER
===================================================== */

.report-footer {
    margin-top: 15px;
    padding-top: 7px;
    border-top: 1px solid #e2e8f0;
    text-align: center;
    color: #64748b;
    font-size: 7pt;
    text-align: center;
}

</style>

</head>


<body>


<!--- =====================================================
     REPORT HEADER
===================================================== --->

<div class="report-header">

    <h1>
        My Request Report
    </h1>

    <p>

        Generated on

        <cfoutput>
            #dateFormat(now(), "dd-mmm-yyyy")#
        </cfoutput>

        at

        <cfoutput>
            #timeFormat(now(), "hh\:mm tt")#
        </cfoutput>

    </p>

</div>


<!--- =====================================================
     FILTER INFORMATION
===================================================== --->

<div class="filter-bar">

    <span class="filter-label">
        Department:
    </span>

    <span class="filter-value">

        <cfoutput>
            #encodeForHTML(departmentFilter)#
        </cfoutput>

    </span>

</div>


<!--- =====================================================
     CHECK REQUEST COUNT
===================================================== --->

<cfif requestQuery.recordCount EQ 0>


    <!--- =================================================
         NO REQUESTS
    ================================================== --->

    <div class="no-records">

        No requests found for the selected department.

    </div>


<cfelse>


    <!--- =================================================
         REQUEST TABLE
    ================================================== --->

    <table class="request-table">

        <thead>

            <tr>

                <th class="col-id">
                    ID
                </th>

                <th class="col-title">
                    Title
                </th>

                <th class="col-department">
                    Department
                </th>

                <th class="col-submitted">
                    Submitted By / Email
                </th>

                <th class="col-description">
                    Description
                </th>

            </tr>

        </thead>


        <tbody>


            <!--- =================================================
                 LOOP THROUGH CURRENT USER'S REQUESTS
            ================================================== --->

            <cfloop query="requestQuery">

                <tr>


                    <!--- ID --->

                    <td class="request-id">

                        <cfoutput>
                            #requestQuery.id#
                        </cfoutput>

                    </td>


                    <!--- TITLE --->

                    <td class="request-title">

                        <cfoutput>
                            #encodeForHTML(requestQuery.subject)#
                        </cfoutput>

                    </td>


                    <!--- DEPARTMENT --->

                    <td class="request-department">

                        <cfoutput>
                            #encodeForHTML(requestQuery.department)#
                        </cfoutput>

                    </td>


                    <!--- SUBMITTED BY / EMAIL --->

                    <td class="request-submitted">

                        <span class="request-submitted-name">

                            <cfoutput>
                                #encodeForHTML(requestQuery.full_name)#
                            </cfoutput>

                        </span>

                        <br>

                        <span class="request-email">

                            <cfoutput>
                                #encodeForHTML(requestQuery.email)#
                            </cfoutput>

                        </span>

                    </td>


                    <!--- DESCRIPTION --->

                    <td class="request-description">

                        <cfoutput>
                            #encodeForHTML(requestQuery.description)#
                        </cfoutput>

                    </td>


                </tr>

            </cfloop>


        </tbody>

    </table>


</cfif>


<!--- =====================================================
     PDF FOOTER
===================================================== --->

<div class="report-footer">

    CRM Application - My Request Report

</div>


</body>

</html>


</cfdocument>


<!--- =====================================================
     SEND PDF TO BROWSER
===================================================== --->

<cfheader
    name="Content-Disposition"
    value="inline; filename=My_Request_Report.pdf">

<cfcontent
    type="application/pdf"
    variable="#pdfContent#">