<cfcomponent displayname="Customer" output="false">

    <!--- Get customers with search and pagination --->
    <cffunction name="getCustomers" access="public" returntype="struct" output="false">
        <cfargument name="search" type="string" required="false" default="">
        <cfargument name="page" type="numeric" required="false" default="1">
        <cfargument name="pageSize" type="numeric" required="false" default="5">

        <cfset var result = {
            success=true,
            data=[],
            total=0,
            page=1,
            pageSize=5
        }>

        <cfset var qCustomers = "">
        <cfset var qCount = "">
        <cfset var offsetValue = 0>
        <cfset var displayIndex = 0>
        <cfset var searchValue = trim(arguments.search)>

        <!--- Validate pagination values --->
        <cfset arguments.page = max(1, int(arguments.page))>
        <cfset arguments.pageSize = min(50, max(1, int(arguments.pageSize)))>

        <cfset offsetValue = (arguments.page - 1) * arguments.pageSize>

        <!--- Count all matching customers for descending numbering --->
        <cfquery name="qCount" datasource="crmDB">
            SELECT COUNT(*) AS total
            FROM customers
            WHERE
                name LIKE <cfqueryparam
                    value="%#searchValue#%"
                    cfsqltype="cf_sql_varchar">
                OR email LIKE <cfqueryparam
                    value="%#searchValue#%"
                    cfsqltype="cf_sql_varchar">
        </cfquery>

        <!--- Get customers newest first --->
        <cfquery name="qCustomers" datasource="crmDB">
            SELECT
                id,
                username,
                name,
                email,
                phone,
                created_at
            FROM customers
            WHERE
                name LIKE <cfqueryparam
                    value="%#searchValue#%"
                    cfsqltype="cf_sql_varchar">
                OR email LIKE <cfqueryparam
                    value="%#searchValue#%"
                    cfsqltype="cf_sql_varchar">
            ORDER BY created_at DESC, id DESC
            LIMIT <cfqueryparam
                value="#arguments.pageSize#"
                cfsqltype="cf_sql_integer">
            OFFSET <cfqueryparam
                value="#offsetValue#"
                cfsqltype="cf_sql_integer">
        </cfquery>

        <!---
            Calculate display numbers across the entire filtered result.
            Example: total = 7, page size = 5
            Page 1: 7, 6, 5, 4, 3
            Page 2: 2, 1
        --->
        <cfset displayIndex = qCount.total - offsetValue>

        <cfloop query="qCustomers">
            <cfset arrayAppend(result.data, {
                id=qCustomers.id,
                displayIndex=displayIndex,
                username=qCustomers.username,
                name=qCustomers.name,
                email=qCustomers.email,
                phone=qCustomers.phone
            })>

            <cfset displayIndex = displayIndex - 1>
        </cfloop>

        <cfset result.total = qCount.total>
        <cfset result.page = arguments.page>
        <cfset result.pageSize = arguments.pageSize>

        <cfreturn result>
    </cffunction>


    <!--- Get one customer using the real database ID --->
    <cffunction name="getCustomer" access="public" returntype="struct" output="false">
        <cfargument name="id" type="numeric" required="true">

        <cfset var qCustomer = "">
        <cfset var result = {
            success=false,
            message="Customer not found."
        }>

        <cfquery name="qCustomer" datasource="crmDB">
            SELECT id, username, name, email, phone
            FROM customers
            WHERE id = <cfqueryparam
                value="#arguments.id#"
                cfsqltype="cf_sql_integer">
        </cfquery>

        <cfif qCustomer.recordCount EQ 1>
            <cfset result = {
                success=true,
                customer={
                    id=qCustomer.id,
                    username=qCustomer.username,
                    name=qCustomer.name,
                    email=qCustomer.email,
                    phone=qCustomer.phone
                }
            }>
        </cfif>

        <cfreturn result>
    </cffunction>


    <!--- Check duplicate email --->
    <cffunction name="emailExists" access="public" returntype="struct" output="false">
        <cfargument name="email" type="string" required="true">
        <cfargument name="id" type="numeric" required="false" default="0">

        <cfset var qEmail = "">

        <cfquery name="qEmail" datasource="crmDB">
            SELECT id
            FROM customers
            WHERE email = <cfqueryparam
                value="#lcase(trim(arguments.email))#"
                cfsqltype="cf_sql_varchar">
            AND id <> <cfqueryparam
                value="#arguments.id#"
                cfsqltype="cf_sql_integer">
            LIMIT 1
        </cfquery>

        <cfreturn {
            success=true,
            exists=(qEmail.recordCount GT 0)
        }>
    </cffunction>


    <!--- Add or update customer --->
    <cffunction name="saveCustomer" access="public" returntype="struct" output="false">
        <cfargument name="id" type="numeric" required="false" default="0">
        <cfargument name="name" type="string" required="true">
        <cfargument name="email" type="string" required="true">
        <cfargument name="phone" type="string" required="false" default="">

        <cfset var qEmail = "">
        <cfset var qExisting = "">
        <cfset var result = {
            success=false,
            message="Unable to save customer."
        }>

        <cfset var customerName = trim(arguments.name)>
        <cfset var customerEmail = lcase(trim(arguments.email))>
        <cfset var customerPhone = trim(arguments.phone)>
        <cfset var currentUsername = "">

        <!--- Required fields --->
        <cfif NOT len(customerName) OR NOT len(customerEmail)>
            <cfreturn {
                success=false,
                message="Name and email are required."
            }>
        </cfif>

        <!--- Field length validation --->
        <cfif len(customerName) GT 100
            OR len(customerEmail) GT 150
            OR len(customerPhone) GT 20>
            <cfreturn {
                success=false,
                message="One or more fields exceed the allowed length."
            }>
        </cfif>

        <!--- Email validation --->
        <cfif NOT isValid("email", customerEmail)>
            <cfreturn {
                success=false,
                message="Enter a valid email address."
            }>
        </cfif>

        <!--- Require exactly 10 digits when a phone is provided --->
        <cfif len(customerPhone) AND NOT reFind("^[0-9]{10}$", customerPhone)>
            <cfreturn {
                success=false,
                message="Phone number must contain exactly 10 digits."
            }>
        </cfif>

        <!--- Prevent duplicate email addresses --->
        <cfquery name="qEmail" datasource="crmDB">
            SELECT id
            FROM customers
            WHERE email = <cfqueryparam
                value="#customerEmail#"
                cfsqltype="cf_sql_varchar">
            AND id <> <cfqueryparam
                value="#arguments.id#"
                cfsqltype="cf_sql_integer">
            LIMIT 1
        </cfquery>

        <cfif qEmail.recordCount GT 0>
            <cfreturn {
                success=false,
                code="duplicate_email",
                message="That email address is already registered."
            }>
        </cfif>

        <!--- Get current username --->
        <cfif structKeyExists(session, "userName")
            AND len(trim(session.userName))>
            <cfset currentUsername = trim(session.userName)>
        <cfelse>
            <cfset currentUsername = "Admin">
        </cfif>

        <!--- Insert new customer --->
        <cfif arguments.id LTE 0>

            <cfquery datasource="crmDB">
                INSERT INTO customers (
                    username,
                    name,
                    email,
                    phone
                )
                VALUES (
                    <cfqueryparam
                        value="#currentUsername#"
                        cfsqltype="cf_sql_varchar">,
                    <cfqueryparam
                        value="#customerName#"
                        cfsqltype="cf_sql_varchar">,
                    <cfqueryparam
                        value="#customerEmail#"
                        cfsqltype="cf_sql_varchar">,
                    <cfqueryparam
                        value="#customerPhone#"
                        null="#NOT len(customerPhone)#"
                        cfsqltype="cf_sql_varchar">
                )
            </cfquery>

            <cfset result = {
                success=true,
                message="Customer added successfully."
            }>

        <cfelse>

            <!--- Confirm the customer exists before updating --->
            <cfquery name="qExisting" datasource="crmDB">
                SELECT id
                FROM customers
                WHERE id = <cfqueryparam
                    value="#arguments.id#"
                    cfsqltype="cf_sql_integer">
            </cfquery>

            <cfif qExisting.recordCount EQ 0>
                <cfreturn {
                    success=false,
                    message="Customer not found."
                }>
            </cfif>

            <cfquery datasource="crmDB">
                UPDATE customers
                SET
                    username = <cfqueryparam
                        value="#currentUsername#"
                        cfsqltype="cf_sql_varchar">,
                    name = <cfqueryparam
                        value="#customerName#"
                        cfsqltype="cf_sql_varchar">,
                    email = <cfqueryparam
                        value="#customerEmail#"
                        cfsqltype="cf_sql_varchar">,
                    phone = <cfqueryparam
                        value="#customerPhone#"
                        null="#NOT len(customerPhone)#"
                        cfsqltype="cf_sql_varchar">
                WHERE id = <cfqueryparam
                    value="#arguments.id#"
                    cfsqltype="cf_sql_integer">
            </cfquery>

            <cfset result = {
                success=true,
                message="Customer updated successfully."
            }>

        </cfif>

        <cfreturn result>
    </cffunction>


    <!--- Delete customer; actual primary keys remain unchanged --->
    <cffunction name="deleteCustomer" access="public" returntype="struct" output="false">
        <cfargument name="id" type="numeric" required="true">

        <cfset var qCustomer = "">

        <cfquery name="qCustomer" datasource="crmDB">
            SELECT id
            FROM customers
            WHERE id = <cfqueryparam
                value="#arguments.id#"
                cfsqltype="cf_sql_integer">
        </cfquery>

        <cfif qCustomer.recordCount EQ 0>
            <cfreturn {
                success=false,
                message="Customer not found."
            }>
        </cfif>

        <cfquery datasource="crmDB">
            DELETE FROM customers
            WHERE id = <cfqueryparam
                value="#arguments.id#"
                cfsqltype="cf_sql_integer">
        </cfquery>

        <cfreturn {
            success=true,
            message="Customer deleted successfully."
        }>
    </cffunction>

</cfcomponent>
