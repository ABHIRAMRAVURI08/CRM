<cfcomponent
    displayname="CRM Controller"
    output="false"
    hint="Main controller for CRM application">


    <!--- =====================================================
         1. INITIALIZATION AND PRIVATE HELPERS
    ====================================================== --->

    <cffunction name="init" access="public" returntype="any" output="false">
        <cfreturn this>
    </cffunction>


    <!--- Single place to change the log folder. --->
    <cffunction name="getLogDirectory" access="private" returntype="string" output="false">
        <cfreturn "C:\ColdFusion2025\cfusion\wwwroot\CRM\logs">
    </cffunction>


    <!--- Single place to change the "from" address of all emails. --->
    <cffunction name="getMailSender" access="private" returntype="string" output="false">
        <cfreturn "mohanlikhilabhiramnaidu@gmail.com">
    </cffunction>


    <!--- One shared department list for submit, edit and filter. --->
    <cffunction name="getAllowedDepartments" access="private" returntype="string" output="false">
        <cfreturn "IT Support,Human Resources,Finance,Facilities,Sales,Marketing,Customer Support,Operations">
    </cffunction>


    <!--- True when the user is logged in and has a valid user ID. --->
    <cffunction name="hasValidSession" access="private" returntype="boolean" output="false">
        <cfreturn isLoggedIn() AND getCurrentUserID() GT 0>
    </cffunction>


    <!--- Secure six-digit OTP used by registration and password reset. --->
    <cffunction name="generateSixDigitOTP" access="private" returntype="string" output="false">
        <cfset var secureRandom = createObject("java", "java.security.SecureRandom")>
        <cfreturn toString(secureRandom.nextInt(900000) + 100000)>
    </cffunction>


    <!--- Deletes a profile image by file name only, never by arbitrary path. --->
    <cffunction name="deleteProfileImageFile" access="private" returntype="void" output="false">
        <cfargument name="folder" type="string" required="true">
        <cfargument name="fileName" type="string" required="true">

        <cfset var safeName = trim(arguments.fileName)>
        <cfset var filePath = "">

        <cfif
            len(safeName)
            AND getFileFromPath(safeName) EQ safeName
            AND safeName NEQ "."
            AND safeName NEQ ".."
        >
            <cfset filePath = arguments.folder & "/" & safeName>

            <cfif fileExists(filePath)>
                <cffile action="delete" file="#filePath#">
            </cfif>
        </cfif>
    </cffunction>


    <!--- =====================================================
         2. SESSION AND ACCESS CHECKS
         (No database query here, so no logging needed.)
    ====================================================== --->

    <cffunction name="isLoggedIn" access="public" returntype="boolean" output="false">
        <cfreturn
            structKeyExists(session, "isLoggedIn")
            AND session.isLoggedIn EQ true>
    </cffunction>

    <cffunction name="isAdmin" access="public" returntype="boolean" output="false">
        <cfreturn
            isLoggedIn()
            AND structKeyExists(session, "userRole")
            AND lcase(trim(session.userRole)) EQ "admin">
    </cffunction>

    <cffunction name="getCurrentUserID" access="public" returntype="numeric" output="false">
        <cfif structKeyExists(session, "userID")>
            <cfreturn val(session.userID)>
        </cfif>
        <cfreturn 0>
    </cffunction>

    <cffunction name="getCurrentUserName" access="public" returntype="string" output="false">
        <cfif structKeyExists(session, "userName")>
            <cfreturn session.userName>
        </cfif>
        <cfreturn "">
    </cffunction>

    <!--- REVIEW: possibly unused --->
    <cffunction name="getCurrentUserRole" access="public" returntype="string" output="false">
        <cfif structKeyExists(session, "userRole")>
            <cfreturn session.userRole>
        </cfif>
        <cfreturn "">
    </cffunction>


    <!--- =====================================================
         3. ACTIVITY LOGGING
         These ARE the loggers, so they must not include logfile.cfm.
    ====================================================== --->

    <!--- Saves to activity_logs and to a daily TXT file. --->
    <cffunction name="logActivity" access="public" returntype="boolean" output="false">
        <cfargument name="userID" type="numeric" required="true">
        <cfargument name="action" type="string" required="true">
        <cfargument name="description" type="string" required="true">
        <cfargument name="ipAddress" type="string" required="false" default="">

        <cfset var dbSaved = false>
        <cfset var fileSaved = false>
        <cfset var logDirectory = getLogDirectory()>
        <cfset var logFile = "">
        <cfset var logLine = "">
        <cfset var safeAction = trim(arguments.action)>
        <cfset var safeDescription = trim(arguments.description)>
        <cfset var safeIP = trim(arguments.ipAddress)>
        <cfset var logDate = now()>

        <cfif arguments.userID LTE 0 OR NOT len(safeAction)>
            <cfreturn false>
        </cfif>

        <cfset safeAction = replace(safeAction, chr(13), " ", "all")>
        <cfset safeAction = replace(safeAction, chr(10), " ", "all")>
        <cfset safeDescription = replace(safeDescription, chr(13), " ", "all")>
        <cfset safeDescription = replace(safeDescription, chr(10), " ", "all")>

        <cfif NOT len(safeIP) AND structKeyExists(cgi, "remote_addr")>
            <cfset safeIP = cgi.remote_addr>
        </cfif>

        <cfset logFile = logDirectory & "\activity_" & dateFormat(logDate, "yyyy-mm-dd") & ".txt">

        <cfset logLine =
            "==================================================" & chr(10) &
            "DateTime    : " & dateTimeFormat(logDate, "yyyy-mm-dd HH:nn:ss") & chr(10) &
            "Username    : " & getCurrentUserName() & chr(10) &
            "User ID     : " & arguments.userID & chr(10) &
            "IP          : " & safeIP & chr(10) &
            "Action      : " & safeAction & chr(10) &
            "Description : " & safeDescription & chr(10) &
            "==================================================">

        <!--- Database record (shared SQL lives in insertActivityLogRecord). --->
        <cfset dbSaved = insertActivityLogRecord(
            userID = arguments.userID,
            action = safeAction,
            description = safeDescription,
            ipAddress = safeIP
        )>

        <!--- Daily TXT file. --->
        <cftry>
            <cflock name="CRM_Daily_Activity_File_Lock" type="exclusive" timeout="15">
                <cfif NOT directoryExists(logDirectory)>
                    <cfdirectory action="create" directory="#logDirectory#">
                </cfif>

                <cffile
                    action="append"
                    file="#logFile#"
                    output="#logLine#"
                    addnewline="yes"
                    charset="utf-8">
            </cflock>

            <cfset fileSaved = true>

            <cfcatch type="any">
                <cflog
                    file="CRM_Activity_Log"
                    type="error"
                    text="TXT logging failed. Action: #safeAction#. Error: #cfcatch.message#">
            </cfcatch>
        </cftry>

        <cfreturn dbSaved AND fileSaved>
    </cffunction>


    <!--- Database-only insert. Also used by logfile.cfm.
          Must NOT include logfile.cfm, or it would loop. --->
    <cffunction name="insertActivityLogRecord" access="public" returntype="boolean" output="false">
        <cfargument name="userID" type="numeric" required="true">
        <cfargument name="action" type="string" required="true">
        <cfargument name="description" type="string" required="false" default="">
        <cfargument name="ipAddress" type="string" required="false" default="">

        <cfset var safeAction = trim(arguments.action)>
        <cfset var safeDescription = arguments.description>
        <cfset var safeIP = trim(arguments.ipAddress)>

        <cfif arguments.userID LTE 0 OR NOT len(safeAction)>
            <cfreturn false>
        </cfif>

        <cftry>
            <cfquery datasource="crmDB">
                INSERT INTO activity_logs (user_id, action, description, ip_address)
                VALUES
                (
                    <cfqueryparam value="#arguments.userID#" cfsqltype="cf_sql_integer">,
                    <cfqueryparam value="#left(safeAction, 100)#" cfsqltype="cf_sql_varchar">,
                    <cfqueryparam value="#safeDescription#" cfsqltype="cf_sql_longvarchar">,
                    <cfif len(safeIP)>
                        <cfqueryparam value="#safeIP#" cfsqltype="cf_sql_varchar">
                    <cfelse>
                        NULL
                    </cfif>
                )
            </cfquery>

            <cfreturn true>

            <cfcatch type="any">
                <cflog
                    file="CRM_Activity_Log"
                    type="error"
                    text="Database activity logging failed. Action: #safeAction#. Error: #cfcatch.message#">

                <cfreturn false>
            </cfcatch>
        </cftry>
    </cffunction>


    <!--- =====================================================
         4. LOGIN
         NOTE: runs before login, so only the TXT log is written
         by logfile.cfm.
    ====================================================== --->

    <!--- Authentication, validation, session setup, session tracking
          and successful-login logging. --->
    <cffunction name="authenticateAndStartSession" access="public" returntype="struct" output="false">
        <cfargument name="email" type="string" required="true">
        <cfargument name="password" type="string" required="true">

        <cfset var result = {success = false, message = "Invalid email or password."}>
        <cfset var loginEmail = lcase(trim(arguments.email))>
        <cfset var qUser = "">

        <cfif NOT len(loginEmail) OR NOT len(arguments.password)>
            <cfset result.message = "Please enter your email and password.">
            <cfreturn result>
        </cfif>

        <cfif NOT isValid("email", loginEmail)>
            <cfreturn result>
        </cfif>

        <cftry>
            <cfquery name="qUser" datasource="crmDB">
                SELECT id, full_name, email, password_hash, is_verified, role
                FROM users
                WHERE email = <cfqueryparam value="#loginEmail#" cfsqltype="cf_sql_varchar">
                LIMIT 1
            </cfquery>

            <cfif qUser.recordCount EQ 0>
                <cfreturn result>
            </cfif>

            <cfif val(qUser.is_verified[1]) NEQ 1>
                <cfset result.message = "Please verify your account before logging in.">
                <cfreturn result>
            </cfif>

            <cfif NOT verifyBCryptHash(arguments.password, qUser.password_hash[1])>
                <cfreturn result>
            </cfif>

            <!--- Store authenticated user details in the session. --->
            <cfset session.isLoggedIn = true>
            <cfset session.userID = val(qUser.id[1])>
            <cfset session.userName = qUser.full_name[1]>
            <cfset session.userEmail = qUser.email[1]>
            <cfset session.userRole = lcase(trim(qUser.role[1]))>

            <cfif NOT structKeyExists(session, "trackingKey") OR NOT len(trim(session.trackingKey))>
                <cfset session.trackingKey = createUUID()>
            </cfif>

            <cfset session.sessionStartTime = now()>
            <cfset session.lastActivity = now()>

            <!--- Register this authenticated session for statistics. --->
            <cflock scope="application" type="exclusive" timeout="5">
                <cfif NOT structKeyExists(application, "allSessions") OR NOT isStruct(application.allSessions)>
                    <cfset application.allSessions = {}>
                </cfif>

                <cfset application.allSessions[session.trackingKey] = {
                    userID = session.userID,
                    userName = session.userName,
                    userEmail = session.userEmail,
                    userRole = session.userRole,
                    sessionStartTime = session.sessionStartTime,
                    lastActivity = session.lastActivity
                }>
            </cflock>

            <cfset logActivity(
                userID = session.userID,
                action = "LOGIN",
                description = "User logged in successfully."
            )>

            <cfset result.success = true>
            <cfset result.message = "Login successful.">
            <cfreturn result>

            <cfcatch type="any">
                <cflog
                    file="CRM_Login"
                    type="error"
                    text="Login workflow failed. Error: #cfcatch.message#">

                <cfset result.success = false>
                <cfset result.message = "Unable to process login right now. Please try again.">
                <cfreturn result>
            </cfcatch>
        </cftry>
    </cffunction>


    <!--- Login form submission: validation, session messages, redirects. --->
    <cffunction name="handleLoginRequest" access="public" returntype="void" output="false">
        <cfargument name="requestMethod" type="string" required="true">
        <cfargument name="formData" type="struct" required="true">

        <cfset var email = "">
        <cfset var password = "">
        <cfset var loginResult = {}>

        <cfif  arguments.requestMethod NEQ "POST">
            <cflocation url="/CRM/index.cfm?fuse=login" addtoken="false">
        </cfif>

        <cfif structKeyExists(arguments.formData, "email")>
            <cfset email = arguments.formData.email>
        </cfif>

        <cfif structKeyExists(arguments.formData, "password")>
            <cfset password = arguments.formData.password>
        </cfif>

        <cfset loginResult = authenticateAndStartSession(email = email, password = password)>

        <cfif isStruct(loginResult) AND structKeyExists(loginResult, "success") AND loginResult.success>

            <cfset structDelete(session, "loginError", false)>
            <cflocation url="/CRM/index.cfm?fuse=home" addtoken="false">

        <cfelse>

            <cfif isStruct(loginResult) AND structKeyExists(loginResult, "message")>
                <cfset session.loginError = loginResult.message>
            <cfelse>
                <cfset session.loginError = "Login failed. Please try again.">
            </cfif>

            <cflocation url="/CRM/index.cfm?fuse=login" addtoken="false">

        </cfif>
    </cffunction>


    <!--- REVIEW: possibly unused. authenticateAndStartSession runs
          its own query, so this older lookup may be dead code. --->
    <cffunction name="getUserForLogin" access="public" returntype="query" output="false">
        <cfargument name="email" type="string" required="true">

        <cfset var qUser = "">
        <cfset var logData = {}>

        <cfquery name="qUser" datasource="crmDB">
            SELECT id, full_name, email, password_hash, is_verified, role
            FROM users
            WHERE email = <cfqueryparam value="#trim(arguments.email)#" cfsqltype="cf_sql_varchar">
            LIMIT 1
        </cfquery>

        <!--- LOG DATA (IMPORTANT) --->
        <cfset logData = {
            action_type = "LOGIN_ATTEMPT",
            description = "Login attempt for email #trim(arguments.email)# (account found: #yesNoFormat(qUser.recordCount GT 0)#)"
        }>
        <cfinclude template="/CRM/views/logfile.cfm">

        <cfreturn qUser>
    </cffunction>


    <!--- =====================================================
         5. REGISTRATION AND OTP VERIFICATION
    ====================================================== --->

    <cffunction name="getUserForRegistration" access="public" returntype="query" output="false">
        <cfargument name="email" type="string" required="true">

        <cfset var qUser = "">
        <cfset var logData = {}>

        <cfquery name="qUser" datasource="crmDB">
            SELECT id, is_verified
            FROM users
            WHERE email = <cfqueryparam value="#lcase(trim(arguments.email))#" cfsqltype="cf_sql_varchar">
            LIMIT 1
        </cfquery>

        <!--- LOG DATA (IMPORTANT) --->
        <cfset logData = {
            action_type = "CHECK_REGISTRATION_EMAIL",
            description = "Registration email check for #lcase(trim(arguments.email))#"
        }>
        <cfinclude template="/CRM/views/logfile.cfm">

        <cfreturn qUser>
    </cffunction>


    <cffunction name="deleteUnverifiedUser" access="public" returntype="boolean" output="false">
        <cfargument name="email" type="string" required="true">

        <cfset var logData = {}>

        <cfquery datasource="crmDB">
            DELETE FROM users
            WHERE email = <cfqueryparam value="#lcase(trim(arguments.email))#" cfsqltype="cf_sql_varchar">
              AND is_verified = <cfqueryparam value="0" cfsqltype="cf_sql_bit">
        </cfquery>

        <!--- LOG DATA (IMPORTANT) --->
        <cfset logData = {
            action_type = "DELETE_UNVERIFIED_USER",
            description = "Unverified registration deleted for #lcase(trim(arguments.email))#"
        }>
        <cfinclude template="/CRM/views/logfile.cfm">

        <cfreturn true>
    </cffunction>


    <cffunction name="createPendingRegistration" access="public" returntype="boolean" output="false">
        <cfargument name="fullName" type="string" required="true">
        <cfargument name="email" type="string" required="true">
        <cfargument name="passwordHash" type="string" required="true">
        <cfargument name="otpHash" type="string" required="true">
        <cfargument name="otpExpiresAt" type="date" required="true">

        <cfset var logData = {}>

        <cfquery datasource="crmDB">
            INSERT INTO users
            (full_name, email, password_hash, is_verified, role, otp_hash, otp_expires_at, otp_type)
            VALUES
            (
                <cfqueryparam value="#arguments.fullName#" cfsqltype="cf_sql_varchar">,
                <cfqueryparam value="#lcase(trim(arguments.email))#" cfsqltype="cf_sql_varchar">,
                <cfqueryparam value="#arguments.passwordHash#" cfsqltype="cf_sql_varchar">,
                <cfqueryparam value="0" cfsqltype="cf_sql_bit">,
                <cfqueryparam value="user" cfsqltype="cf_sql_varchar">,
                <cfqueryparam value="#arguments.otpHash#" cfsqltype="cf_sql_varchar">,
                <cfqueryparam value="#arguments.otpExpiresAt#" cfsqltype="cf_sql_timestamp">,
                <cfqueryparam value="registration" cfsqltype="cf_sql_varchar">
            )
        </cfquery>

        <!--- LOG DATA (IMPORTANT) --->
        <cfset logData = {
            action_type = "CREATE_PENDING_REGISTRATION",
            description = "Pending registration created for #lcase(trim(arguments.email))#"
        }>
        <cfinclude template="/CRM/views/logfile.cfm">

        <cfreturn true>
    </cffunction>


    <cffunction name="getRegistrationForOTP" access="public" returntype="query" output="false">
        <cfargument name="email" type="string" required="true">

        <cfset var qUser = "">
        <cfset var logData = {}>

        <cfquery name="qUser" datasource="crmDB">
            SELECT id, email, otp_hash, otp_expires_at, otp_type, is_verified
            FROM users
            WHERE email = <cfqueryparam value="#arguments.email#" cfsqltype="cf_sql_varchar">
        </cfquery>

        <!--- LOG DATA (IMPORTANT) --->
        <cfset logData = {
            action_type = "CHECK_REGISTRATION_OTP",
            description = "Registration OTP checked for email #trim(arguments.email)#"
        }>
        <cfinclude template="/CRM/views/logfile.cfm">

        <cfreturn qUser>
    </cffunction>


    <cffunction name="verifyRegistrationAccount" access="public" returntype="boolean" output="false">
        <cfargument name="userID" type="numeric" required="true">

        <cfset var updateResult = {}>
        <cfset var wasVerified = false>
        <cfset var logData = {}>

        <cfquery datasource="crmDB" result="updateResult">
            UPDATE users
            SET
                is_verified = 1,
                otp_hash = NULL,
                otp_expires_at = NULL,
                otp_type = NULL
            WHERE id = <cfqueryparam value="#arguments.userID#" cfsqltype="cf_sql_integer">
              AND is_verified = 0
              AND otp_type = <cfqueryparam value="registration" cfsqltype="cf_sql_varchar">
        </cfquery>

        <cfset wasVerified = val(updateResult.recordCount) GT 0>

        <!--- LOG DATA (IMPORTANT) --->
        <cfset logData = {
            action_type = "VERIFY_REGISTRATION",
            description = "Registration verification for user ID #arguments.userID# (verified: #yesNoFormat(wasVerified)#)"
        }>
        <cfinclude template="/CRM/views/logfile.cfm">

        <cfreturn wasVerified>
    </cffunction>


    <!--- Validates registration input and creates the pending user. --->
    <cffunction name="processRegistration" access="public" returntype="struct" output="false"
        hint="Validates registration and creates a pending user">

        <cfargument name="fullName" type="string" required="true">
        <cfargument name="email" type="string" required="true">
        <cfargument name="password" type="string" required="true">
        <cfargument name="confirmPassword" type="string" required="true">

        <cfset var result = {
            success = false,
            status = "",
            message = "",
            fullName = "",
            email = "",
            otp = ""
        }>
        <cfset var cleanName = trim(arguments.fullName)>
        <cfset var cleanEmail = lcase(trim(arguments.email))>
        <cfset var existingUser = "">
        <cfset var passwordHash = "">
        <cfset var otpHash = "">
        <cfset var otpExpiresAt = "">
        <cfset var generatedOTP = "">
        <cfset var registrationCreated = false>

        <cfif NOT len(cleanName)>
            <cfset result.status = "invalid_name">
            <cfset result.message = "Full name is required.">
            <cfreturn result>
        </cfif>

        <cfif NOT len(cleanEmail) OR NOT isValid("email", cleanEmail)>
            <cfset result.status = "invalid_email">
            <cfset result.message = "Please enter a valid email address.">
            <cfreturn result>
        </cfif>

        <cfif len(arguments.password) LT 8>
            <cfset result.status = "weak_password">
            <cfset result.message = "Password must contain at least 8 characters.">
            <cfreturn result>
        </cfif>

        <cfif arguments.password NEQ arguments.confirmPassword>
            <cfset result.status = "password_mismatch">
            <cfset result.message = "Passwords do not match.">
            <cfreturn result>
        </cfif>

        <!--- Block verified emails; replace unverified registrations. --->
        <cfset existingUser = getUserForRegistration(email = cleanEmail)>

        <cfif existingUser.recordCount GT 0>
            <cfif val(existingUser.is_verified[1]) EQ 1>
                <cfset result.status = "email_exists">
                <cfset result.message = "This email is already registered.">
                <cfreturn result>
            </cfif>

            <cfset deleteUnverifiedUser(email = cleanEmail)>
        </cfif>

        <cfset passwordHash = generateBCryptHash(arguments.password)>
        <cfset generatedOTP = generateSixDigitOTP()>
        <cfset otpHash = generateBCryptHash(generatedOTP)>
        <cfset otpExpiresAt = dateAdd("n", 10, now())>

        <cfset registrationCreated = createPendingRegistration(
            fullName = cleanName,
            email = cleanEmail,
            passwordHash = passwordHash,
            otpHash = otpHash,
            otpExpiresAt = otpExpiresAt
        )>

        <cfif NOT registrationCreated>
            <cfset result.status = "registration_failed">
            <cfset result.message = "Unable to create your registration. Please try again.">
            <cfreturn result>
        </cfif>

        <!--- Details needed by the email step. --->
        <cfset result.success = true>
        <cfset result.status = "success">
        <cfset result.message = "Registration created successfully.">
        <cfset result.fullName = cleanName>
        <cfset result.email = cleanEmail>
        <cfset result.otp = generatedOTP>

        <cfreturn result>
    </cffunction>


    <!--- Registration form: validate, create, email OTP, redirect. --->
    <cffunction name="handleRegistrationRequest" access="public" returntype="void" output="false">
        <cfargument name="requestMethod" type="string" required="true">
        <cfargument name="formData" type="struct" required="true">

        <cfset var fullName = "">
        <cfset var email = "">
        <cfset var password = "">
        <cfset var confirmPassword = "">
        <cfset var registrationResult = {}>
        <cfset var mailSent = false>

        <cfif compareNoCase(arguments.requestMethod, "POST") NEQ 0>
            <cflocation url="/CRM/index.cfm?fuse=register" addtoken="false">
        </cfif>

        <cfif structKeyExists(arguments.formData, "fullName") AND isSimpleValue(arguments.formData.fullName)>
            <cfset fullName = trim(arguments.formData.fullName)>
        </cfif>

        <cfif structKeyExists(arguments.formData, "email") AND isSimpleValue(arguments.formData.email)>
            <cfset email = lcase(trim(arguments.formData.email))>
        </cfif>

        <!--- Passwords are never trimmed. --->
        <cfif structKeyExists(arguments.formData, "password") AND isSimpleValue(arguments.formData.password)>
            <cfset password = arguments.formData.password>
        </cfif>

        <cfif structKeyExists(arguments.formData, "confirmPassword") AND isSimpleValue(arguments.formData.confirmPassword)>
            <cfset confirmPassword = arguments.formData.confirmPassword>
        </cfif>

        <cftry>
            <cfset registrationResult = processRegistration(
                fullName = fullName,
                email = email,
                password = password,
                confirmPassword = confirmPassword
            )>

            <cfcatch type="any">
                <cflog
                    file="CRM_Registration"
                    type="error"
                    text="Registration processing failed. #cfcatch.message#">

                <cfset session.registrationMessage = "Registration could not be completed. Please try again.">
                <cfset session.registrationStatus = "processing_error">
                <cflocation url="/CRM/index.cfm?fuse=register" addtoken="false">
            </cfcatch>
        </cftry>

        <!--- Unexpected result shape. --->
        <cfif
            NOT isStruct(registrationResult)
            OR NOT structKeyExists(registrationResult, "success")
        >
            <cfset session.registrationMessage = "Registration could not be completed. Please try again.">
            <cfset session.registrationStatus = "processing_error">
            <cflocation url="/CRM/index.cfm?fuse=register" addtoken="false">
        </cfif>

        <!--- Validation failure. --->
        <cfif NOT registrationResult.success>
            <cfset session.registrationMessage =
                structKeyExists(registrationResult, "message")
                    ? registrationResult.message
                    : "Registration failed. Please try again.">

            <cfset session.registrationStatus =
                structKeyExists(registrationResult, "status")
                    ? registrationResult.status
                    : "registration_error">

            <cflocation url="/CRM/index.cfm?fuse=register" addtoken="false">
        </cfif>

        <!--- Success data must be complete. --->
        <cfif
            NOT structKeyExists(registrationResult, "email")
            OR NOT structKeyExists(registrationResult, "fullName")
            OR NOT structKeyExists(registrationResult, "otp")
        >
            <cfset session.registrationMessage = "Registration could not be completed. Please try again.">
            <cfset session.registrationStatus = "processing_error">
            <cflocation url="/CRM/index.cfm?fuse=register" addtoken="false">
        </cfif>

        <cfset session.pendingRegistrationEmail = registrationResult.email>

        <!--- Send the verification OTP. --->
        <cftry>
            <cfmail
                to="#registrationResult.email#"
                from="#getMailSender()#"
                subject="CRM Email Verification OTP"
                type="html">

                <html>
                <body>
                    <h2>CRM Email Verification</h2>
                    <p>Hello #encodeForHTML(registrationResult.fullName)#,</p>
                    <p>Thank you for registering with our CRM.</p>
                    <p>Your verification OTP is:</p>
                    <h1>#encodeForHTML(registrationResult.otp)#</h1>
                    <p>This OTP will expire in 10 minutes.</p>
                    <p>If you did not create this account, please ignore this email.</p>
                </body>
                </html>

            </cfmail>

            <cfset mailSent = true>

            <cfcatch type="any">
                <cflog
                    file="CRM_Registration"
                    type="error"
                    text="Verification email failed for a registration. #cfcatch.message#">
            </cfcatch>
        </cftry>

        <cfif NOT mailSent>
            <cfset session.registrationMessage =
                "Your verification email could not be sent. Please try again or contact the administrator.">
            <cfset session.registrationStatus = "email_error">
            <cflocation url="/CRM/index.cfm?fuse=register" addtoken="false">
        </cfif>

        <!--- Clear old feedback and continue to OTP verification. --->
        <cfset structDelete(session, "registrationMessage", false)>
        <cfset structDelete(session, "registrationStatus", false)>

        <cflocation url="/CRM/index.cfm?fuse=verifyotp" addtoken="false">
    </cffunction>


    <!--- Reads and clears the registration feedback shown by the view. --->
    <cffunction name="getRegistrationFeedback" access="public" returntype="struct" output="false">
        <cfset var feedback = {message = "", status = ""}>

        <cfif structKeyExists(session, "registrationMessage")>
            <cfset feedback.message = session.registrationMessage>
        </cfif>

        <cfif structKeyExists(session, "registrationStatus")>
            <cfset feedback.status = session.registrationStatus>
        </cfif>

        <cfset structDelete(session, "registrationMessage", false)>
        <cfset structDelete(session, "registrationStatus", false)>

        <cfreturn feedback>
    </cffunction>


    <!--- Validates the registration OTP and verifies the account. --->
    <cffunction name="handleRegistrationOTPVerification" access="public" returntype="struct" output="false"
        hint="Validates registration OTP and verifies the account">

        <cfargument name="requestMethod" type="string" required="true">
        <cfargument name="formData" type="struct" required="true">

        <cfset var result = {
            success = false,
            title = "OTP Verification Failed",
            message = "Unable to verify your OTP. Please try again.",
            linkUrl = "/CRM/views/verifyOTP.cfm",
            linkText = "Try Again"
        }>
        <cfset var enteredOTP = "">
        <cfset var qUser = queryNew("")>
        <cfset var otpHash = "">
        <cfset var otpExpiry = "">
        <cfset var otpIsCorrect = false>
        <cfset var accountVerified = false>
        <cfset var userID = 0>

        <cfif compareNoCase(arguments.requestMethod, "POST") NEQ 0>
            <cfset result.message = "Please submit the OTP verification form.">
            <cfreturn result>
        </cfif>

        <cfif
            NOT structKeyExists(session, "pendingRegistrationEmail")
            OR NOT len(trim(session.pendingRegistrationEmail & ""))
        >
            <cfset result.title = "No Pending Registration">
            <cfset result.message = "No pending registration was found. Please register again.">
            <cfset result.linkUrl = "/CRM/views/register.cfm">
            <cfset result.linkText = "Register Again">
            <cfreturn result>
        </cfif>

        <cfif structKeyExists(arguments.formData, "otp")>
            <cfset enteredOTP = trim(arguments.formData.otp & "")>
        </cfif>

        <cfif NOT reFind("^[0-9]{6}$", enteredOTP)>
            <cfset result.message = "Please enter a valid 6-digit OTP.">
            <cfreturn result>
        </cfif>

        <cftry>

            <cfset qUser = getRegistrationForOTP(email = session.pendingRegistrationEmail)>

            <cfif qUser.recordCount EQ 0>
                <cfset result.title = "Registration Not Found">
                <cfset result.message = "The registration request was not found. Please register again.">
                <cfset result.linkUrl = "/CRM/views/register.cfm">
                <cfset result.linkText = "Register Again">
                <cfreturn result>
            </cfif>

            <cfif lcase(trim(qUser.otp_type[1] & "")) NEQ "registration">
                <cfset result.title = "Invalid Verification Request">
                <cfset result.message = "This OTP is not valid for registration verification.">
                <cfset result.linkUrl = "/CRM/views/register.cfm">
                <cfset result.linkText = "Register Again">
                <cfreturn result>
            </cfif>

            <cfif val(qUser.is_verified[1]) EQ 1>
                <cfset structDelete(session, "pendingRegistrationEmail")>

                <cfset result.title = "Account Already Verified">
                <cfset result.message = "This account has already been verified.">
                <cfset result.linkUrl = "/CRM/views/login.cfm">
                <cfset result.linkText = "Go to Login">
                <cfreturn result>
            </cfif>

            <cfset otpExpiry = qUser.otp_expires_at[1]>

            <cfif isNull(otpExpiry) OR NOT isDate(otpExpiry) OR now() GT otpExpiry>
                <cfset result.title = "OTP Expired">
                <cfset result.message = "Your OTP has expired. Please register again to receive a new OTP.">
                <cfset result.linkUrl = "/CRM/views/register.cfm">
                <cfset result.linkText = "Register Again">
                <cfreturn result>
            </cfif>

            <cfset otpHash = trim(qUser.otp_hash[1] ?: "")>

            <cfif NOT len(otpHash)>
                <cfset result.title = "OTP Unavailable">
                <cfset result.message = "OTP verification is unavailable. Please register again.">
                <cfset result.linkUrl = "/CRM/views/register.cfm">
                <cfset result.linkText = "Register Again">
                <cfreturn result>
            </cfif>

            <cfset otpIsCorrect = verifyBCryptHash(enteredOTP, otpHash)>

            <cfif NOT otpIsCorrect>
                <cfset result.message = "Invalid OTP. Please check the code sent to your email.">
                <cfreturn result>
            </cfif>

            <cfset userID = val(qUser.id[1])>
            <cfset accountVerified = verifyRegistrationAccount(userID = userID)>

            <cfif NOT accountVerified>
                <cfset result.title = "Account Verification Failed">
                <cfset result.message = "Unable to verify your account. Please try again or contact the administrator.">
                <cfreturn result>
            </cfif>

            <cfset structDelete(session, "pendingRegistrationEmail")>

            <cfset result.success = true>
            <cfset result.title = "Registration Successful">
            <cfset result.message = "Your email has been verified successfully. Your CRM account has been created.">
            <cfset result.linkUrl = "/CRM/views/login.cfm">
            <cfset result.linkText = "Go to Login">
            <cfreturn result>

            <cfcatch type="any">
                <!--- Do not expose internal exception details to users. --->
                <cfset result.title = "Verification Error">
                <cfset result.message = "An unexpected error occurred during verification. Please try again.">
                <cfreturn result>
            </cfcatch>

        </cftry>
    </cffunction>


    <!--- =====================================================
         6. PASSWORD RESET
         NOTE: these run before login, so there is no session
         user. logfile.cfm skips the database log and writes only
         the TXT file (username shows Unknown).
         Never put passwords, hashes or OTP values in a log.
    ====================================================== --->

    <cffunction name="getUserForPasswordReset" access="public" returntype="query" output="false">
        <cfargument name="email" type="string" required="true">

        <cfset var qUser = "">
        <cfset var logData = {}>

        <cfquery name="qUser" datasource="crmDB">
            SELECT id, full_name, email, is_verified
            FROM users
            WHERE email = <cfqueryparam value="#lcase(trim(arguments.email))#" cfsqltype="cf_sql_varchar">
            LIMIT 1
        </cfquery>

        <!--- LOG DATA (IMPORTANT) --->
        <cfset logData = {
            action_type = "PASSWORD_RESET_LOOKUP",
            description = "Password reset requested for email #lcase(trim(arguments.email))#"
        }>
        <cfinclude template="/CRM/views/logfile.cfm">

        <cfreturn qUser>
    </cffunction>


    <cffunction name="savePasswordResetOTP" access="public" returntype="boolean" output="false">
        <cfargument name="userID" type="numeric" required="true">
        <cfargument name="otpHash" type="string" required="true">
        <cfargument name="otpExpiresAt" type="date" required="true">

        <cfset var logData = {}>

        <cfquery datasource="crmDB">
            UPDATE users
            SET
                otp_hash = <cfqueryparam value="#arguments.otpHash#" cfsqltype="cf_sql_varchar">,
                otp_expires_at = <cfqueryparam value="#arguments.otpExpiresAt#" cfsqltype="cf_sql_timestamp">,
                otp_type = <cfqueryparam value="password_reset" cfsqltype="cf_sql_varchar">
            WHERE id = <cfqueryparam value="#arguments.userID#" cfsqltype="cf_sql_integer">
        </cfquery>

        <!--- LOG DATA (IMPORTANT) --->
        <cfset logData = {
            action_type = "SAVE_PASSWORD_RESET_OTP",
            description = "Password reset OTP generated for user ID #arguments.userID#"
        }>
        <cfinclude template="/CRM/views/logfile.cfm">

        <cfreturn true>
    </cffunction>


    <cffunction name="getPasswordResetOTPDetails" access="public" returntype="query" output="false">
        <cfargument name="email" type="string" required="true">

        <cfset var qOTP = "">
        <cfset var logData = {}>

        <cfquery name="qOTP" datasource="crmDB">
            SELECT id, email, otp_hash, otp_expires_at, otp_type
            FROM users
            WHERE email = <cfqueryparam value="#lcase(trim(arguments.email))#" cfsqltype="cf_sql_varchar">
            LIMIT 1
        </cfquery>

        <!--- LOG DATA (IMPORTANT) --->
        <cfset logData = {
            action_type = "CHECK_PASSWORD_RESET_OTP",
            description = "Password reset OTP checked for email #lcase(trim(arguments.email))#"
        }>
        <cfinclude template="/CRM/views/logfile.cfm">

        <cfreturn qOTP>
    </cffunction>


    <cffunction name="resetUserPassword" access="public" returntype="boolean" output="false">
        <cfargument name="userID" type="numeric" required="true">
        <cfargument name="passwordHash" type="string" required="true">

        <cfset var qUser = "">
        <cfset var logData = {}>

        <cfquery name="qUser" datasource="crmDB">
            SELECT id
            FROM users
            WHERE id = <cfqueryparam value="#arguments.userID#" cfsqltype="cf_sql_integer">
            LIMIT 1
        </cfquery>

        <cfif qUser.recordCount EQ 0>
            <cfreturn false>
        </cfif>

        <cfquery datasource="crmDB">
            UPDATE users
            SET
                password_hash = <cfqueryparam value="#arguments.passwordHash#" cfsqltype="cf_sql_varchar">,
                otp_hash = NULL,
                otp_expires_at = NULL,
                otp_type = NULL
            WHERE id = <cfqueryparam value="#arguments.userID#" cfsqltype="cf_sql_integer">
        </cfquery>

        <!--- LOG DATA (IMPORTANT) --->
        <cfset logData = {
            action_type = "RESET_PASSWORD",
            description = "Password was reset for user ID #arguments.userID#"
        }>
        <cfinclude template="/CRM/views/logfile.cfm">

        <cfreturn true>
    </cffunction>


    <!--- Validates the account and emails a password reset OTP. --->
    <cffunction name="processForgotPassword" access="public" returntype="struct" output="false"
        hint="Validates the account and sends a password reset OTP">

        <cfargument name="email" type="string" required="true">

        <cfset var result = {"success" = false, "code" = "ERROR"}>
        <cfset var localEmail = lcase(trim(arguments.email))>
        <cfset var userQuery = "">
        <cfset var otp = "">
        <cfset var otpHash = "">
        <cfset var otpExpiresAt = "">

        <cfif NOT len(localEmail) OR NOT isValid("email", localEmail)>
            <cfset result.code = "INVALID_EMAIL">
            <cfreturn result>
        </cfif>

        <cfset userQuery = getUserForPasswordReset(localEmail)>

        <cfif userQuery.recordCount EQ 0>
            <cfset result.code = "USER_NOT_FOUND">
            <cfreturn result>
        </cfif>

        <cfif val(userQuery.is_verified[1]) NEQ 1>
            <cfset result.code = "NOT_VERIFIED">
            <cfreturn result>
        </cfif>

        <cfset otp = generateSixDigitOTP()>
        <cfset otpHash = generateBCryptHash(otp)>
        <cfset otpExpiresAt = dateAdd("n", 10, now())>

        <cfset savePasswordResetOTP(
            userID = val(userQuery.id[1]),
            otpHash = otpHash,
            otpExpiresAt = otpExpiresAt
        )>

        <cfset session.passwordResetEmail = localEmail>

        <cfmail
            to="#localEmail#"
            from="#getMailSender()#"
            subject="CRM Password Reset OTP"
            type="html">

            <html>
            <body>
                <h2>CRM Password Reset</h2>
                <p>Hello #encodeForHTML(userQuery.full_name[1])#,</p>
                <p>We received a request to reset your CRM password.</p>
                <p>Your password reset OTP is:</p>
                <h1>#encodeForHTML(otp)#</h1>
                <p>This OTP will expire in 10 minutes.</p>
                <p>If you did not request a password reset, please ignore this email.</p>
            </body>
            </html>

        </cfmail>

        <cfset result.success = true>
        <cfset result.code = "SUCCESS">

        <cfreturn result>
    </cffunction>


    <!--- Checks the entered password reset OTP. --->
    <cffunction name="validatePasswordResetOTP" access="public" returntype="struct" output="false"
        hint="Validates the password reset OTP and returns the verification result">

        <cfargument name="email" type="string" required="true">
        <cfargument name="enteredOTP" type="string" required="true">

        <cfset var result = {success = false, status = "", message = "", userID = 0}>
        <cfset var otpDetails = "">
        <cfset var storedOTPHash = "">
        <cfset var otpExpiry = "">

        <cfif NOT reFind("^[0-9]{6}$", trim(arguments.enteredOTP))>
            <cfset result.status = "invalid_format">
            <cfset result.message = "Please enter a valid 6-digit OTP.">
            <cfreturn result>
        </cfif>

        <cfif NOT len(trim(arguments.email))>
            <cfset result.status = "invalid_request">
            <cfset result.message = "Your password reset request is invalid.">
            <cfreturn result>
        </cfif>

        <cfset otpDetails = getPasswordResetOTPDetails(email = trim(arguments.email))>

        <cfif otpDetails.recordCount EQ 0>
            <cfset result.status = "not_found">
            <cfset result.message = "Password reset request not found.">
            <cfreturn result>
        </cfif>

        <cfif otpDetails.otp_type[1] NEQ "password_reset">
            <cfset result.status = "invalid_request">
            <cfset result.message = "Invalid password reset request.">
            <cfreturn result>
        </cfif>

        <cfif isNull(otpDetails.otp_expires_at[1])>
            <cfset result.status = "expired">
            <cfset result.message = "Your OTP has expired. Please request a new OTP.">
            <cfreturn result>
        </cfif>

        <cfset otpExpiry = otpDetails.otp_expires_at[1]>

        <cfif NOT isDate(otpExpiry) OR now() GT otpExpiry>
            <cfset result.status = "expired">
            <cfset result.message = "Your OTP has expired. Please request a new OTP.">
            <cfreturn result>
        </cfif>

        <cfif isNull(otpDetails.otp_hash[1])>
            <cfset result.status = "missing_hash">
            <cfset result.message = "No valid OTP was found. Please request a new OTP.">
            <cfreturn result>
        </cfif>

        <cfset storedOTPHash = trim(otpDetails.otp_hash[1])>

        <cfif NOT len(storedOTPHash)>
            <cfset result.status = "missing_hash">
            <cfset result.message = "No valid OTP was found. Please request a new OTP.">
            <cfreturn result>
        </cfif>

        <cfif NOT verifyBCryptHash(trim(arguments.enteredOTP), storedOTPHash)>
            <cfset result.status = "invalid_otp">
            <cfset result.message = "Invalid OTP. Please check the OTP sent to your email.">
            <cfreturn result>
        </cfif>

        <cfset result.success = true>
        <cfset result.status = "success">
        <cfset result.message = "OTP verified successfully.">
        <cfset result.userID = val(otpDetails.id[1])>

        <cfreturn result>
    </cffunction>


    <!--- Validates and updates a user's password. --->
    <cffunction name="processPasswordReset" access="public" returntype="struct" output="false"
        hint="Validates and updates a user's password">

        <cfargument name="userID" type="numeric" required="true">
        <cfargument name="password" type="string" required="true">
        <cfargument name="confirmPassword" type="string" required="true">

        <cfset var result = {success = false, status = "", message = ""}>
        <cfset var passwordHash = "">
        <cfset var passwordUpdated = false>

        <cfif val(arguments.userID) LTE 0>
            <cfset result.status = "invalid_user">
            <cfset result.message = "Invalid password reset request.">
            <cfreturn result>
        </cfif>

        <cfif len(arguments.password) LT 8>
            <cfset result.status = "weak_password">
            <cfset result.message = "Password must contain at least 8 characters.">
            <cfreturn result>
        </cfif>

        <cfif arguments.password NEQ arguments.confirmPassword>
            <cfset result.status = "password_mismatch">
            <cfset result.message = "Passwords do not match.">
            <cfreturn result>
        </cfif>

        <cfset passwordHash = generateBCryptHash(arguments.password)>

        <cfset passwordUpdated = resetUserPassword(
            userID = val(arguments.userID),
            passwordHash = passwordHash
        )>

        <cfif NOT passwordUpdated>
            <cfset result.status = "update_failed">
            <cfset result.message = "Unable to update your password. Please try again.">
            <cfreturn result>
        </cfif>

        <cfset result.success = true>
        <cfset result.status = "success">
        <cfset result.message = "Your password has been changed successfully.">

        <cfreturn result>
    </cffunction>


    <!--- Forgot password form: validate, send OTP, redirect. --->
    <cffunction name="handleForgotPasswordRequest" access="public" returntype="void" output="false"
        hint="Handles the forgot password form request">

        <cfargument name="requestMethod" type="string" required="true">
        <cfargument name="formData" type="struct" required="true">

        <cfset var email = "">
        <cfset var resetResult = {}>

        <cfif compareNoCase(arguments.requestMethod, "POST") NEQ 0>
            <cflocation url="/CRM/index.cfm?fuse=forgotpassword" addtoken="false">
        </cfif>

        <cfif structKeyExists(arguments.formData, "email")>
            <cfset email = lcase(trim(arguments.formData.email))>
        </cfif>

        <cftry>
            <cfset resetResult = processForgotPassword(email)>

            <cfcatch type="any">
                <cflog
                    file="CRM_Password_Reset"
                    type="error"
                    text="Forgot password request failed. Error: #cfcatch.message#">

                <cfset resetResult = {success = false, code = "PROCESSING_ERROR"}>
            </cfcatch>
        </cftry>

        <cfif NOT resetResult.success>

            <!--- Generic message so account existence is not revealed. --->
            <cfset session.forgotPasswordMessage =
                "If an eligible account exists, password reset instructions can be sent. Please try again.">

            <cfif structKeyExists(resetResult, "code") AND resetResult.code EQ "INVALID_EMAIL">
                <cfset session.forgotPasswordMessage = "Please enter a valid email address.">
            </cfif>

            <cflocation url="/CRM/index.cfm?fuse=forgotpassword" addtoken="false">
        </cfif>

        <cflocation url="/CRM/views/resetpassword/resetPasswordOTP.cfm" addtoken="false">
    </cffunction>


    <!--- OTP form: validate OTP, store verified state, redirect. --->
    <cffunction name="handlePasswordResetOTPRequest" access="public" returntype="void" output="false"
        hint="Handles the password reset OTP verification request">

        <cfargument name="requestMethod" type="string" required="true">
        <cfargument name="formData" type="struct" required="true">

        <cfset var enteredOTP = "">
        <cfset var otpResult = {}>
        <cfset var otpStatus = "verification_failed">
        <cfset var otpMessage = "OTP verification failed. Please try again.">

        <cfif compareNoCase(arguments.requestMethod, "POST") NEQ 0>
            <cflocation url="/CRM/views/resetpassword/resetPasswordOTP.cfm" addtoken="false">
        </cfif>

        <!--- A reset request must already be in progress. --->
        <cfif
            NOT structKeyExists(session, "passwordResetEmail")
            OR NOT isSimpleValue(session.passwordResetEmail)
            OR NOT len(trim(session.passwordResetEmail))
        >
            <cflocation url="/CRM/index.cfm?fuse=forgotpassword" addtoken="false">
        </cfif>

        <cfif structKeyExists(arguments.formData, "otp")>
            <cfset enteredOTP = trim(arguments.formData.otp)>
        </cfif>

        <cftry>
            <cfset otpResult = validatePasswordResetOTP(
                email = session.passwordResetEmail,
                enteredOTP = enteredOTP
            )>

            <cfcatch type="any">
                <!--- Do not expose internal error details. --->
                <cfset session.passwordResetOTPMessage = "Unable to verify the OTP right now. Please try again.">
                <cflocation url="/CRM/views/resetpassword/resetPasswordOTP.cfm" addtoken="false">
            </cfcatch>
        </cftry>

        <!--- Validation failed. --->
        <cfif NOT structKeyExists(otpResult, "success") OR NOT otpResult.success>

            <cfif structKeyExists(otpResult, "status")>
                <cfset otpStatus = lcase(trim(otpResult.status))>
            </cfif>

            <cfif structKeyExists(otpResult, "message")>
                <cfset otpMessage = otpResult.message>
            </cfif>

            <cfif otpStatus EQ "invalid_format" OR otpStatus EQ "invalid_otp">
                <!--- Wrong or badly formatted OTP: allow retry. --->
                <cfset session.passwordResetOTPMessage = otpMessage>
                <cflocation url="/CRM/views/resetpassword/resetPasswordOTP.cfm" addtoken="false">
            <cfelse>
                <!--- Expired, missing or invalid request: start over. --->
                <cfset session.forgotPasswordMessage = otpMessage>
                <cflocation url="/CRM/index.cfm?fuse=forgotpassword" addtoken="false">
            </cfif>

        </cfif>

        <cfif
            NOT structKeyExists(otpResult, "userID")
            OR NOT isNumeric(otpResult.userID)
            OR val(otpResult.userID) LTE 0
        >
            <cfset session.passwordResetOTPMessage = "Unable to verify the account. Please request a new OTP.">
            <cflocation url="/CRM/views/resetpassword/resetPasswordOTP.cfm" addtoken="false">
        </cfif>

        <cfset session.passwordResetUserID = val(otpResult.userID)>
        <cfset session.passwordResetVerified = true>
        <cfset structDelete(session, "passwordResetOTPMessage", false)>

        <cflocation url="/CRM/views/resetpassword/resetPassword.cfm" addtoken="false">
    </cffunction>


    <!--- New password form: authorize, update, clean up reset session. --->
    <cffunction name="handlePasswordResetRequest" access="public" returntype="void" output="false"
        hint="Handles the password reset form submission">

        <cfargument name="requestMethod" type="string" required="true">
        <cfargument name="formData" type="struct" required="true">

        <cfset var resetResult = {}>
        <cfset var resetStatus = "reset_failed">
        <cfset var resetMessage = "Unable to reset your password. Please try again.">
        <cfset var sessionKey = "">

        <cfif compareNoCase(arguments.requestMethod, "POST") NEQ 0>
            <cflocation url="/CRM/views/resetpassword/resetPassword.cfm" addtoken="false">
        </cfif>

        <!--- OTP verification must have been completed. --->
        <cfif
            NOT structKeyExists(session, "passwordResetVerified")
            OR NOT isBoolean(session.passwordResetVerified)
            OR NOT session.passwordResetVerified
        >
            <cflocation url="/CRM/index.cfm?fuse=forgotpassword" addtoken="false">
        </cfif>

        <cfif
            NOT structKeyExists(session, "passwordResetUserID")
            OR NOT isNumeric(session.passwordResetUserID)
            OR val(session.passwordResetUserID) LTE 0
        >
            <cflocation url="/CRM/index.cfm?fuse=forgotpassword" addtoken="false">
        </cfif>

        <cfif
            NOT structKeyExists(arguments.formData, "password")
            OR NOT structKeyExists(arguments.formData, "confirmPassword")
        >
            <cfset session.resetPasswordMessage = "Please enter your new password and confirm it.">
            <cflocation url="/CRM/views/resetpassword/resetPassword.cfm" addtoken="false">
        </cfif>

        <cftry>
            <cfset resetResult = processPasswordReset(
                userID = val(session.passwordResetUserID),
                password = arguments.formData.password,
                confirmPassword = arguments.formData.confirmPassword
            )>

            <cfcatch type="any">
                <!--- Log the internal error; do not expose details. --->
                <cflog file="application" type="error" text="Password reset processing failed.">

                <cfset session.resetPasswordMessage = "Unable to reset your password right now. Please try again.">
                <cflocation url="/CRM/views/resetpassword/resetPassword.cfm" addtoken="false">
            </cfcatch>
        </cftry>

        <cfif
            NOT isStruct(resetResult)
            OR NOT structKeyExists(resetResult, "success")
            OR NOT resetResult.success
        >

            <cfif isStruct(resetResult)>
                <cfif structKeyExists(resetResult, "status")>
                    <cfset resetStatus = lcase(trim(resetResult.status))>
                </cfif>

                <cfif structKeyExists(resetResult, "message")>
                    <cfset resetMessage = resetResult.message>
                </cfif>
            </cfif>

            <cfif resetStatus EQ "weak_password" OR resetStatus EQ "password_mismatch">
                <!--- Validation errors: allow retry. --->
                <cfset session.resetPasswordMessage = resetMessage>
                <cflocation url="/CRM/views/resetpassword/resetPassword.cfm" addtoken="false">
            <cfelse>
                <!--- Other failures: request a new OTP. --->
                <cfset session.forgotPasswordMessage =
                    "Password reset could not be completed. Please request a new OTP.">
                <cflocation url="/CRM/index.cfm?fuse=forgotpassword" addtoken="false">
            </cfif>

        </cfif>

        <!--- Success: clear the reset session data. --->
        <cfloop list="passwordResetVerified,passwordResetUserID,passwordResetEmail,resetPasswordMessage" item="sessionKey">
            <cfset structDelete(session, sessionKey, false)>
        </cfloop>
    </cffunction>


    <!--- =====================================================
         7. HOME PAGE
    ====================================================== --->

    <cffunction name="getHomePageData" access="public" returntype="struct" output="false"
        hint="Validates access and prepares data for the CRM home page">

        <cfset var homeData = {}>

        <cfif NOT isLoggedIn()>
            <cflocation url="/CRM/views/login.cfm" addtoken="false">
        </cfif>

        <cfif getCurrentUserID() LTE 0>
            <cflocation url="/CRM/index.cfm?fuse=logout" addtoken="false">
        </cfif>

        <cfset homeData.isAdmin = isAdmin()>
        <cfset homeData.userName = "User">

        <cfif
            structKeyExists(session, "userName")
            AND isSimpleValue(session.userName)
            AND len(trim(session.userName)) GT 0
        >
            <cfset homeData.userName = trim(session.userName)>
        </cfif>

        <cfset logActivity(
            userID = getCurrentUserID(),
            action = "VIEW_HOME",
            description = "User viewed the CRM home page."
        )>

        <cfset homeData.currentUserID = getCurrentUserID()>

        <cfreturn homeData>
    </cffunction>


    <!--- =====================================================
         8. PROFILE
    ====================================================== --->

    <!--- REVIEW: possibly unused. getUserProfile(getCurrentUserID())
          returns the same data. --->
    <cffunction name="getCurrentUser" access="public" returntype="query" output="false">
        <cfset var qUser = "">
        <cfset var logData = {}>

        <cfquery name="qUser" datasource="crmDB">
            SELECT id, full_name, email, phone, profile_pic, role, created_at, updated_at
            FROM users
            WHERE id = <cfqueryparam value="#getCurrentUserID()#" cfsqltype="cf_sql_integer">
        </cfquery>

        <!--- LOG DATA (IMPORTANT) --->
        <cfset logData = {
            action_type = "VIEW_CURRENT_USER",
            description = "User #getCurrentUserName()# viewed their account details"
        }>
        <cfinclude template="/CRM/views/logfile.cfm">

        <cfreturn qUser>
    </cffunction>


    <cffunction name="getUserProfile" access="public" returntype="query" output="false">
        <cfargument name="userID" type="numeric" required="true">

        <cfset var qUser = "">
        <cfset var logData = {}>

        <cfquery name="qUser" datasource="crmDB">
            SELECT id, full_name, email, phone, profile_pic, role, created_at, updated_at
            FROM users
            WHERE id = <cfqueryparam value="#arguments.userID#" cfsqltype="cf_sql_integer">
        </cfquery>

        <!--- LOG DATA (IMPORTANT) --->
        <cfset logData = {
            action_type = "VIEW_PROFILE",
            description = "User #getCurrentUserName()# viewed the profile of user ID #arguments.userID#"
        }>
        <cfinclude template="/CRM/views/logfile.cfm">

        <cfreturn qUser>
    </cffunction>


    <cffunction name="updateProfile" access="public" returntype="boolean" output="false">
        <cfargument name="userID" type="numeric" required="true">
        <cfargument name="fullName" type="string" required="true">
        <cfargument name="phone" type="string" required="false" default="">

        <cfset var logData = {}>

        <cfquery datasource="crmDB">
            UPDATE users
            SET
                full_name = <cfqueryparam value="#arguments.fullName#" cfsqltype="cf_sql_varchar">,
                phone =
                <cfif len(trim(arguments.phone))>
                    <cfqueryparam value="#arguments.phone#" cfsqltype="cf_sql_varchar">
                <cfelse>
                    NULL
                </cfif>
            WHERE id = <cfqueryparam value="#arguments.userID#" cfsqltype="cf_sql_integer">
        </cfquery>

        <cfif getCurrentUserID() EQ arguments.userID>
            <cfset session.userName = arguments.fullName>
        </cfif>

        <!--- LOG DATA (IMPORTANT) --->
        <cfset logData = {
            action_type = "UPDATE_PROFILE",
            description = "User #getCurrentUserName()# updated their profile"
        }>
        <cfinclude template="/CRM/views/logfile.cfm">

        <cfreturn true>
    </cffunction>


    <cffunction name="updateProfilePicture" access="public" returntype="boolean" output="false">
        <cfargument name="userID" type="numeric" required="true">
        <cfargument name="profilePic" type="string" required="true">

        <cfset var logData = {}>

        <cfquery datasource="crmDB">
            UPDATE users
            SET profile_pic = <cfqueryparam value="#arguments.profilePic#" cfsqltype="cf_sql_varchar">
            WHERE id = <cfqueryparam value="#arguments.userID#" cfsqltype="cf_sql_integer">
        </cfquery>

        <!--- LOG DATA (IMPORTANT) --->
        <cfset logData = {
            action_type = "UPDATE_PROFILE_PICTURE",
            description = "User #getCurrentUserName()# updated their profile picture"
        }>
        <cfinclude template="/CRM/views/logfile.cfm">

        <cfreturn true>
    </cffunction>


    <cffunction name="deleteProfilePicture" access="public" returntype="boolean" output="false">
        <cfargument name="userID" type="numeric" required="true">

        <cfset var logData = {}>

        <cfquery datasource="crmDB">
            UPDATE users
            SET profile_pic = NULL
            WHERE id = <cfqueryparam value="#arguments.userID#" cfsqltype="cf_sql_integer">
        </cfquery>

        <!--- LOG DATA (IMPORTANT) --->
        <cfset logData = {
            action_type = "DELETE_PROFILE_PICTURE",
            description = "User #getCurrentUserName()# deleted their profile picture"
        }>
        <cfinclude template="/CRM/views/logfile.cfm">

        <cfreturn true>
    </cffunction>


    <!--- Validates name and phone from the profile form. --->
    <cffunction name="validateProfileDetails" access="public" returntype="struct" output="false">
        <cfargument name="fullName" type="string" required="true">
        <cfargument name="phone" type="string" required="true">

        <cfset var result = {success = false, message = ""}>
        <cfset var cleanName = trim(arguments.fullName)>
        <cfset var cleanPhone = trim(arguments.phone)>

        <cfif NOT len(cleanName) OR len(cleanName) GT 100>
            <cfset result.message = "Full name is required and must not exceed 100 characters.">
            <cfreturn result>
        </cfif>

        <cfif len(cleanPhone) GT 20>
            <cfset result.message = "Phone number must not exceed 20 characters.">
            <cfreturn result>
        </cfif>

        <!--- Blank phone or exactly 10 digits. --->
        <cfif len(cleanPhone) AND NOT reFind("^[0-9]{10}$", cleanPhone)>
            <cfset result.message = "Phone number must contain exactly 10 digits.">
            <cfreturn result>
        </cfif>

        <cfset result.success = true>
        <cfreturn result>
    </cffunction>


    <!--- Validates an uploaded profile image (type, size, readable). --->
    <cffunction name="validateProfileImage" access="public" returntype="struct" output="false">
        <cfargument name="filePath" type="string" required="true">
        <cfargument name="fileName" type="string" required="true">
        <cfargument name="fileSize" type="numeric" required="true">

        <cfset var result = {success = false, message = ""}>
        <cfset var extension = "">
        <cfset var checkedImage = "">

        <cfif NOT find(".", arguments.fileName)>
            <cfset result.message = "Unsupported profile image type.">
            <cfreturn result>
        </cfif>

        <cfset extension = lcase(listLast(arguments.fileName, "."))>

        <cfif NOT listFindNoCase("jpg,jpeg,png,webp", extension)>
            <cfset result.message = "Only JPG, JPEG, PNG, and WEBP images are allowed.">
            <cfreturn result>
        </cfif>

        <!--- Maximum 2 MB. --->
        <cfif arguments.fileSize LTE 0 OR arguments.fileSize GT 2097152>
            <cfset result.message = "Image must be smaller than or equal to 2 MB.">
            <cfreturn result>
        </cfif>

        <!--- The file must be readable as a real image. --->
        <cftry>
            <cfset checkedImage = imageRead(arguments.filePath)>

            <cfcatch type="any">
                <cfset result.message = "The uploaded file is not a valid readable image.">
                <cfreturn result>
            </cfcatch>
        </cftry>

        <cfset result.success = true>
        <cfreturn result>
    </cffunction>


    <!--- Data for the profile page. --->
    <cffunction name="getProfilePageData" access="public" returntype="struct" output="false">
        <cfset var profileData = {}>
        <cfset var userQuery = "">
        <cfset var fullName = "">
        <cfset var profilePic = "">

        <cfif NOT isLoggedIn()>
            <cflocation url="/CRM/views/login.cfm" addtoken="false">
        </cfif>

        <cfif getCurrentUserID() LTE 0>
            <cflocation url="/CRM/views/logout.cfm" addtoken="false">
        </cfif>

        <cfset userQuery = getUserProfile(getCurrentUserID())>

        <cfif NOT isQuery(userQuery) OR userQuery.recordCount EQ 0>
            <cflocation url="/CRM/views/logout.cfm" addtoken="false">
        </cfif>

        <cfif NOT isNull(userQuery.full_name[1]) AND isSimpleValue(userQuery.full_name[1])>
            <cfset fullName = trim(userQuery.full_name[1])>
        </cfif>

        <cfif NOT isNull(userQuery.profile_pic[1]) AND isSimpleValue(userQuery.profile_pic[1])>
            <cfset profilePic = trim(userQuery.profile_pic[1])>
        </cfif>

        <cfset profileData.user = userQuery>
        <cfset profileData.profileInitial = "U">
        <cfset profileData.currentProfilePic = profilePic>

        <cfif len(fullName) GT 0>
            <cfset profileData.profileInitial = ucase(left(fullName, 1))>
        </cfif>

        <cfreturn profileData>
    </cffunction>


    <!--- Profile form actions: deleteProfilePic, updateProfilePic, updateProfile. --->
    <cffunction name="handleProfileRequest" access="public" returntype="void" output="false">
        <cfargument name="requestMethod" type="string" required="true">
        <cfargument name="formData" type="struct" required="true">

        <cfset var userID = 0>
        <cfset var actionName = "">
        <cfset var currentUser = "">
        <cfset var oldPicture = "">
        <cfset var profileFolder = "">
        <cfset var uploadedPicturePath = "">
        <cfset var newPictureName = "">
        <cfset var fullName = "">
        <cfset var phone = "">
        <cfset var profileValidation = {}>
        <cfset var imageValidation = {}>
        <cfset var uploadResult = {}>

        <cfif NOT isLoggedIn()>
            <cflocation url="/CRM/views/login.cfm" addtoken="false">
        </cfif>

        <cfif compareNoCase(arguments.requestMethod, "POST") NEQ 0>
            <cflocation url="/CRM/index.cfm?fuse=profile" addtoken="false">
        </cfif>

        <cfif getCurrentUserID() LTE 0>
            <cflocation url="/CRM/views/logout.cfm" addtoken="false">
        </cfif>

        <cfset userID = getCurrentUserID()>

        <cfif
            NOT structKeyExists(arguments.formData, "action")
            OR NOT isSimpleValue(arguments.formData.action)
            OR NOT len(trim(arguments.formData.action))
        >
            <cflocation url="/CRM/index.cfm?fuse=profile" addtoken="false">
        </cfif>

        <cfset actionName = trim(arguments.formData.action)>

        <!--- Confirm the user still exists. --->
        <cfset currentUser = getUserProfile(userID)>

        <cfif NOT isQuery(currentUser) OR currentUser.recordCount EQ 0>
            <cflocation url="/CRM/views/logout.cfm" addtoken="false">
        </cfif>

        <cfif NOT isNull(currentUser.profile_pic[1]) AND isSimpleValue(currentUser.profile_pic[1])>
            <cfset oldPicture = trim(currentUser.profile_pic[1])>
        </cfif>

        <cfset profileFolder = expandPath("/CRM/uploads/profiles")>


        <!--- ========== DELETE PROFILE PICTURE ========== --->
        <cfif actionName EQ "deleteProfilePic">

            <cfset deleteProfilePicture(userID)>
            <cfset deleteProfileImageFile(profileFolder, oldPicture)>

            <cfset logActivity(
                userID = userID,
                action = "DELETE_PROFILE_PICTURE",
                description = "Deleted profile picture"
            )>

            <cflocation url="/CRM/index.cfm?fuse=profile&photoDeleted=1" addtoken="false">

        </cfif>


        <!--- ========== UPDATE PROFILE PICTURE ========== --->
        <cfif actionName EQ "updateProfilePic">

            <cfif
                NOT structKeyExists(arguments.formData, "profilePic")
                OR NOT len(trim(arguments.formData.profilePic))
            >
                <cflocation url="/CRM/index.cfm?fuse=profile&profileError=1" addtoken="false">
            </cfif>

            <cfif NOT directoryExists(profileFolder)>
                <cfdirectory action="create" directory="#profileFolder#">
            </cfif>

            <cftry>

                <!--- Only image types are accepted at upload time. --->
                <cffile
                    action="upload"
                    fileField="profilePic"
                    destination="#profileFolder#"
                    accept="image/jpeg,image/png,image/webp"
                    allowedExtensions="jpg,jpeg,png,webp"
                    nameConflict="makeUnique"
                    result="uploadResult">

                <cfset newPictureName = uploadResult.serverFile>
                <cfset uploadedPicturePath = uploadResult.serverDirectory & "/" & uploadResult.serverFile>

                <cfset imageValidation = validateProfileImage(
                    filePath = uploadedPicturePath,
                    fileName = newPictureName,
                    fileSize = val(uploadResult.fileSize)
                )>

                <cfif
                    NOT isStruct(imageValidation)
                    OR NOT structKeyExists(imageValidation, "success")
                    OR NOT imageValidation.success
                >
                    <cfif fileExists(uploadedPicturePath)>
                        <cffile action="delete" file="#uploadedPicturePath#">
                    </cfif>

                    <cflocation url="/CRM/index.cfm?fuse=profile&profileError=1" addtoken="false">
                </cfif>

                <cfset updateProfilePicture(userID, newPictureName)>

                <!--- Delete the old image only after the database update. --->
                <cfif oldPicture NEQ newPictureName>
                    <cfset deleteProfileImageFile(profileFolder, oldPicture)>
                </cfif>

                <cfset logActivity(
                    userID = userID,
                    action = "UPLOAD_PROFILE_PICTURE",
                    description = "Uploaded a new profile picture"
                )>

                <cflocation url="/CRM/index.cfm?fuse=profile&photoUpdated=1" addtoken="false">

                <cfcatch type="any">

                    <!--- Remove the new image if the operation failed. --->
                    <cfif len(uploadedPicturePath) AND fileExists(uploadedPicturePath)>
                        <cffile action="delete" file="#uploadedPicturePath#">
                    </cfif>

                    <cflog
                        file="CRM_Profile"
                        type="error"
                        text="Profile picture update failed for user ID #userID#. #cfcatch.message#">

                    <cflocation url="/CRM/index.cfm?fuse=profile&profileError=1" addtoken="false">

                </cfcatch>
            </cftry>

        </cfif>


        <!--- ========== UPDATE PERSONAL INFORMATION ========== --->
        <cfif actionName EQ "updateProfile">

            <cfif structKeyExists(arguments.formData, "fullName")>
                <cfset fullName = trim(arguments.formData.fullName)>
            </cfif>

            <cfif structKeyExists(arguments.formData, "phone")>
                <cfset phone = trim(arguments.formData.phone)>
            </cfif>

            <cfset profileValidation = validateProfileDetails(fullName = fullName, phone = phone)>

            <cfif
                NOT isStruct(profileValidation)
                OR NOT structKeyExists(profileValidation, "success")
                OR NOT profileValidation.success
            >
                <cflocation url="/CRM/index.cfm?fuse=profile&profileError=1" addtoken="false">
            </cfif>

            <cftry>

                <cfset updateProfile(userID = userID, fullName = fullName, phone = phone)>

                <cfset logActivity(
                    userID = userID,
                    action = "UPDATE_PROFILE",
                    description = "Updated personal information"
                )>

                <cflocation url="/CRM/index.cfm?fuse=profile&updated=1" addtoken="false">

                <cfcatch type="any">
                    <cflog
                        file="CRM_Profile"
                        type="error"
                        text="Profile update failed for user ID #userID#. #cfcatch.message#">

                    <cflocation url="/CRM/index.cfm?fuse=profile&profileError=1" addtoken="false">
                </cfcatch>
            </cftry>

        </cfif>

        <!--- Unknown action. --->
        <cflocation url="/CRM/index.cfm?fuse=profile" addtoken="false">
    </cffunction>


    <!--- =====================================================
         9. REQUESTS
    ====================================================== --->

    <cffunction name="createRequest" access="public" returntype="numeric" output="false">
        <cfargument name="userID" type="numeric" required="true">
        <cfargument name="subject" type="string" required="true">
        <cfargument name="department" type="string" required="true">
        <cfargument name="description" type="string" required="true">

        <cfset var newRequestID = 0>
        <cfset var insertResult = {}>
        <cfset var logData = {}>

        <cfquery datasource="crmDB" result="insertResult">
            INSERT INTO requests (user_id, subject, department, description, status)
            VALUES
            (
                <cfqueryparam value="#arguments.userID#" cfsqltype="cf_sql_integer">,
                <cfqueryparam value="#arguments.subject#" cfsqltype="cf_sql_varchar">,
                <cfqueryparam value="#arguments.department#" cfsqltype="cf_sql_varchar">,
                <cfqueryparam value="#arguments.description#" cfsqltype="cf_sql_longvarchar">,
                <cfqueryparam value="Pending" cfsqltype="cf_sql_varchar">
            )
        </cfquery>

        <cfset newRequestID = val(insertResult.generatedKey)>

        <!--- LOG DATA (IMPORTANT) --->
        <cfset logData = {
            action_type = "SUBMIT_REQUEST",
            description = "User #getCurrentUserName()# submitted request ID #newRequestID#: #arguments.subject#"
        }>
        <cfinclude template="/CRM/views/logfile.cfm">

        <cfreturn newRequestID>
    </cffunction>


    <!--- Returns only the current user's requests, regardless of account role. --->
    <cffunction name="getRequests" access="public" returntype="query" output="false">
        <cfargument name="userID" type="numeric" required="true">
        <cfargument name="admin" type="boolean" required="true">
        <cfargument name="department" type="string" required="false" default="">
        <cfargument name="page" type="numeric" required="false" default="1">
        <cfargument name="pageSize" type="numeric" required="false" default="5">

        <cfset var qRequests = "">
        <cfset var logData = {}>
        <cfset var safePage = max(1, int(arguments.page))>
        <cfset var safePageSize = min(100, max(1, int(arguments.pageSize)))>
        <cfset var requestOffset = (safePage - 1) * safePageSize>

        <cfquery name="qRequests" datasource="crmDB">
            SELECT
                r.id, r.user_id, r.subject, r.department, r.description,
                r.status, r.created_at, r.updated_at, u.full_name, u.email
            FROM requests r
            LEFT JOIN users u ON r.user_id = u.id
            WHERE r.user_id = <cfqueryparam value="#arguments.userID#" cfsqltype="cf_sql_integer">

            <!--- Every account, including administrators, sees only its own requests. --->
            <cfif len(trim(arguments.department))>
                AND r.department = <cfqueryparam value="#trim(arguments.department)#" cfsqltype="cf_sql_varchar">
            </cfif>

            ORDER BY r.id DESC
            LIMIT <cfqueryparam value="#safePageSize#" cfsqltype="cf_sql_integer">
            OFFSET <cfqueryparam value="#requestOffset#" cfsqltype="cf_sql_integer">
        </cfquery>

        <!--- LOG DATA (IMPORTANT) --->
        <cfset logData = {
            action_type = "VIEW_REQUESTS",
            description = "User #getCurrentUserName()# viewed the request list"
        }>
        <cfinclude template="/CRM/views/logfile.cfm">

        <cfreturn qRequests>
    </cffunction>


    <cffunction name="getRequest" access="public" returntype="query" output="false">
        <cfargument name="requestID" type="numeric" required="true">
        <cfargument name="userID" type="numeric" required="true">

        <cfset var qRequest = "">
        <cfset var logData = {}>

        <cfquery name="qRequest" datasource="crmDB">
            SELECT
                r.id, r.user_id, r.subject, r.department, r.description,
                r.status, r.created_at, r.updated_at, u.full_name, u.email
            FROM requests r
            LEFT JOIN users u ON r.user_id = u.id
            WHERE r.id = <cfqueryparam value="#arguments.requestID#" cfsqltype="cf_sql_integer">
              AND r.user_id = <cfqueryparam value="#arguments.userID#" cfsqltype="cf_sql_integer">
        </cfquery>

        <!--- LOG DATA (IMPORTANT) --->
        <cfset logData = {
            action_type = "VIEW_REQUEST",
            description = "User #getCurrentUserName()# viewed request ID #arguments.requestID#"
        }>
        <cfinclude template="/CRM/views/logfile.cfm">

        <cfreturn qRequest>
    </cffunction>


    <!--- A request owned by the user, for the edit form. --->
    <cffunction name="getEditableRequest" access="public" returntype="query" output="false">
        <cfargument name="requestID" type="numeric" required="true">
        <cfargument name="userID" type="numeric" required="true">

        <cfset var qRequest = "">
        <cfset var logData = {}>

        <cfquery name="qRequest" datasource="crmDB">
            SELECT id, subject, department, description
            FROM requests
            WHERE id = <cfqueryparam value="#arguments.requestID#" cfsqltype="cf_sql_integer">
              AND user_id = <cfqueryparam value="#arguments.userID#" cfsqltype="cf_sql_integer">
        </cfquery>

        <!--- LOG DATA (IMPORTANT) --->
        <cfset logData = {
            action_type = "VIEW_EDIT_REQUEST",
            description = "User #getCurrentUserName()# opened request ID #arguments.requestID# for editing"
        }>
        <cfinclude template="/CRM/views/logfile.cfm">

        <cfreturn qRequest>
    </cffunction>


    <!--- Updates only a request owned by the user. --->
    <cffunction name="updateOwnedRequest" access="public" returntype="boolean" output="false">
        <cfargument name="requestID" type="numeric" required="true">
        <cfargument name="userID" type="numeric" required="true">
        <cfargument name="subject" type="string" required="true">
        <cfargument name="department" type="string" required="true">
        <cfargument name="description" type="string" required="true">

        <cfset var qOwner = "">
        <cfset var logData = {}>

        <cfquery name="qOwner" datasource="crmDB">
            SELECT id
            FROM requests
            WHERE id = <cfqueryparam value="#arguments.requestID#" cfsqltype="cf_sql_integer">
              AND user_id = <cfqueryparam value="#arguments.userID#" cfsqltype="cf_sql_integer">
        </cfquery>

        <cfif qOwner.recordCount EQ 0>
            <cfreturn false>
        </cfif>

        <cfquery datasource="crmDB">
            UPDATE requests
            SET
                subject = <cfqueryparam value="#arguments.subject#" cfsqltype="cf_sql_varchar">,
                department = <cfqueryparam value="#arguments.department#" cfsqltype="cf_sql_varchar">,
                description = <cfqueryparam value="#arguments.description#" cfsqltype="cf_sql_longvarchar">,
                updated_at = NOW()
            WHERE id = <cfqueryparam value="#arguments.requestID#" cfsqltype="cf_sql_integer">
              AND user_id = <cfqueryparam value="#arguments.userID#" cfsqltype="cf_sql_integer">
        </cfquery>

        <!--- LOG DATA (IMPORTANT) --->
        <cfset logData = {
            action_type = "UPDATE_REQUEST",
            description = "User #getCurrentUserName()# updated request ID #arguments.requestID#: #arguments.subject#"
        }>
        <cfinclude template="/CRM/views/logfile.cfm">

        <cfreturn true>
    </cffunction>


    <!--- REVIEW: possibly unused. It has no admin check inside, so
          only call it from code that already checks isAdmin(). --->
    <cffunction name="updateRequestStatus" access="public" returntype="boolean" output="false">
        <cfargument name="requestID" type="numeric" required="true">
        <cfargument name="status" type="string" required="true">

        <cfset var logData = {}>

        <cfquery datasource="crmDB">
            UPDATE requests
            SET status = <cfqueryparam value="#arguments.status#" cfsqltype="cf_sql_varchar">
            WHERE id = <cfqueryparam value="#arguments.requestID#" cfsqltype="cf_sql_integer">
        </cfquery>

        <!--- LOG DATA (IMPORTANT) --->
        <cfset logData = {
            action_type = "UPDATE_REQUEST_STATUS",
            description = "User #getCurrentUserName()# updated request ID #arguments.requestID# to status #arguments.status#"
        }>
        <cfinclude template="/CRM/views/logfile.cfm">

        <cfreturn true>
    </cffunction>


    <!--- Counts only the current user's requests, regardless of account role.
         The admin argument is retained for compatibility with existing callers. --->
    <cffunction name="getRequestCount" access="public" returntype="query" output="false">
        <cfargument name="userID" type="numeric" required="true">
        <cfargument name="department" type="string" required="false" default="">
        <cfargument name="admin" type="boolean" required="false" default="false">

        <cfset var qCount = "">
        <cfset var logData = {}>

        <cfquery name="qCount" datasource="crmDB">
            SELECT COUNT(id) AS totalRecords
            FROM requests
            WHERE user_id = <cfqueryparam value="#arguments.userID#" cfsqltype="cf_sql_integer">

            <!--- Every account, including administrators, counts only its own requests. --->
            <cfif len(trim(arguments.department))>
                AND department = <cfqueryparam value="#trim(arguments.department)#" cfsqltype="cf_sql_varchar">
            </cfif>
        </cfquery>

        <!--- LOG DATA (IMPORTANT) --->
        <cfset logData = {
            action_type = "COUNT_REQUESTS",
            description = "User #getCurrentUserName()# counted their requests"
        }>
        <cfinclude template="/CRM/views/logfile.cfm">

        <cfreturn qCount>
    </cffunction>


    <!--- Deletes only a request owned by the user. --->
    <cffunction name="deleteOwnedRequest" access="public" returntype="boolean" output="false">
        <cfargument name="requestID" type="numeric" required="true">
        <cfargument name="userID" type="numeric" required="true">

        <cfset var qOwner = "">
        <cfset var deleteResult = {}>
        <cfset var wasDeleted = false>
        <cfset var logData = {}>

        <cfquery name="qOwner" datasource="crmDB">
            SELECT id
            FROM requests
            WHERE id = <cfqueryparam value="#arguments.requestID#" cfsqltype="cf_sql_integer">
              AND user_id = <cfqueryparam value="#arguments.userID#" cfsqltype="cf_sql_integer">
            LIMIT 1
        </cfquery>

        <cfif qOwner.recordCount NEQ 1>
            <cfreturn false>
        </cfif>

        <cfquery datasource="crmDB" result="deleteResult">
            DELETE FROM requests
            WHERE id = <cfqueryparam value="#arguments.requestID#" cfsqltype="cf_sql_integer">
              AND user_id = <cfqueryparam value="#arguments.userID#" cfsqltype="cf_sql_integer">
        </cfquery>

        <cfset wasDeleted = val(deleteResult.recordCount) GT 0>

        <cfif wasDeleted>
            <!--- LOG DATA (IMPORTANT) --->
            <cfset logData = {
                action_type = "DELETE_REQUEST",
                description = "User #getCurrentUserName()# deleted request ID #arguments.requestID#"
            }>
            <cfinclude template="/CRM/views/logfile.cfm">
        </cfif>

        <cfreturn wasDeleted>
    </cffunction>


    <!--- Validates and creates a new request. --->
    <cffunction name="submitRequestWorkflow" access="public" returntype="struct" output="false">
        <cfargument name="userID" type="numeric" required="true">
        <cfargument name="title" type="string" required="true">
        <cfargument name="department" type="string" required="true">
        <cfargument name="description" type="string" required="true">

        <cfset var result = {success = false, message = "", requestID = 0}>
        <cfset var safeTitle = trim(arguments.title)>
        <cfset var safeDepartment = trim(arguments.department)>
        <cfset var safeDescription = trim(arguments.description)>

        <cfif arguments.userID LTE 0>
            <cfset result.message = "Your session is invalid. Please log in again.">
            <cfreturn result>
        </cfif>

        <cfif NOT len(safeTitle)>
            <cfset result.message = "Request title is required.">
            <cfreturn result>
        </cfif>

        <cfif NOT listFindNoCase(getAllowedDepartments(), safeDepartment)>
            <cfset result.message = "Please select a valid department.">
            <cfreturn result>
        </cfif>

        <cfif NOT len(safeDescription)>
            <cfset result.message = "Request description is required.">
            <cfreturn result>
        </cfif>

        <cftry>
            <cfset result.requestID = createRequest(
                userID = arguments.userID,
                subject = safeTitle,
                department = safeDepartment,
                description = safeDescription
            )>

            <cfset result.success = (val(result.requestID) GT 0)>

            <cfif NOT result.success>
                <cfset result.message = "The request could not be saved. Please try again.">
            </cfif>

            <cfcatch type="any">
                <cflog
                    file="CRM_Request_Submission"
                    type="error"
                    text="Request submission failed for user ID #arguments.userID#. #cfcatch.message#">

                <cfset result.success = false>
                <cfset result.message = "An error occurred while submitting your request. Please try again.">
            </cfcatch>
        </cftry>

        <cfreturn result>
    </cffunction>


    <!--- Submit request form: validate, create, redirect. --->
    <cffunction name="handleSubmitRequest" access="public" returntype="void" output="false">
        <cfargument name="requestMethod" type="string" required="true">
        <cfargument name="formData" type="struct" required="true">

        <cfset var submitResult = {}>

        <cfif NOT hasValidSession()>
            <cflocation url="/CRM/index.cfm?fuse=login&notice=login_required" addtoken="false">
        </cfif>

        <cfif compareNoCase(arguments.requestMethod, "POST") NEQ 0>
            <cflocation url="/CRM/index.cfm?fuse=submitrequest" addtoken="false">
        </cfif>

        <cfif
            NOT structKeyExists(arguments.formData, "title")
            OR NOT structKeyExists(arguments.formData, "department")
            OR NOT structKeyExists(arguments.formData, "description")
        >
            <cfset session.requestSubmitError = "Please complete all required fields.">
            <cflocation url="/CRM/index.cfm?fuse=submitrequest" addtoken="false">
        </cfif>

        <cftry>

            <cfset submitResult = submitRequestWorkflow(
                userID = getCurrentUserID(),
                title = trim(arguments.formData.title),
                department = trim(arguments.formData.department),
                description = trim(arguments.formData.description)
            )>

            <cfif isStruct(submitResult) AND structKeyExists(submitResult, "success") AND submitResult.success>

                <cflocation url="/CRM/index.cfm?fuse=requests&submitted=1" addtoken="false">

            <cfelse>

                <cfif isStruct(submitResult) AND structKeyExists(submitResult, "message")>
                    <cfset session.requestSubmitError = submitResult.message>
                <cfelse>
                    <cfset session.requestSubmitError = "Unable to submit your request. Please try again.">
                </cfif>

                <cflocation url="/CRM/index.cfm?fuse=submitrequest" addtoken="false">

            </cfif>

            <cfcatch type="any">
                <cflog
                    file="CRM_Submit_Request"
                    type="error"
                    text="Submit request failed for user #getCurrentUserID()#. Error: #cfcatch.message#. Detail: #cfcatch.detail#">

                <cfset session.requestSubmitError =
                    "An unexpected error occurred while submitting your request. Please try again.">

                <cflocation url="/CRM/index.cfm?fuse=submitrequest" addtoken="false">
            </cfcatch>

        </cftry>
    </cffunction>


    <!--- Data for the Requests Center page (filter, paging, totals). --->
    <cffunction name="getRequestsPageData" access="public" returntype="struct" output="false">
        <cfargument name="department" type="string" required="false" default="">
        <cfargument name="page" type="string" required="false" default="1">

        <cfset var result = {
            "success" = false,
            "selectedDepartment" = "",
            "currentPage" = 1,
            "pageSize" = 5,
            "totalRecords" = 0,
            "totalPages" = 1,
            "firstSerialNumber" = 0,
            "isAdmin" = false,
            "getRequests" = queryNew("")
        }>
        <cfset var selectedDepartment = trim(arguments.department)>
        <cfset var currentPage = 1>
        <cfset var countQuery = queryNew("")>
        <cfset var totalRecords = 0>
        <cfset var totalPages = 1>

        <cfif NOT hasValidSession()>
            <cflocation url="/CRM/index.cfm?fuse=login&notice=login_required" addtoken="false">
        </cfif>

        <!--- Ignore an unknown department filter. --->
        <cfif len(selectedDepartment) AND NOT listFindNoCase(getAllowedDepartments(), selectedDepartment)>
            <cfset selectedDepartment = "">
        </cfif>

        <cfif isNumeric(arguments.page) AND val(arguments.page) GTE 1>
            <cfset currentPage = int(val(arguments.page))>
        </cfif>

        <cftry>

            <cfset result.isAdmin = isAdmin()>

            <cfset countQuery = getRequestCount(
                userID = getCurrentUserID(),
                department = selectedDepartment,
                admin = result.isAdmin
            )>

            <cfif
                NOT isQuery(countQuery)
                OR countQuery.recordCount LT 1
                OR NOT listFindNoCase(countQuery.columnList, "totalRecords")
            >
                <cfthrow type="CRM.RequestCountError" message="The request count could not be retrieved.">
            </cfif>

            <cfset totalRecords = val(countQuery.totalRecords[1])>
            <cfset totalPages = max(1, ceiling(totalRecords / result.pageSize))>

            <!--- Keep the page within the valid range. --->
            <cfif currentPage GT totalPages>
                <cfset currentPage = totalPages>
            </cfif>

            <!--- Serial number shown for the first row of this page. --->
            <cfset result.firstSerialNumber = totalRecords - ((currentPage - 1) * result.pageSize)>

            <cfset result.getRequests = getRequests(
                userID = getCurrentUserID(),
                admin = result.isAdmin,
                department = selectedDepartment,
                page = currentPage,
                pageSize = result.pageSize
            )>

            <cfif NOT isQuery(result.getRequests)>
                <cfthrow type="CRM.RequestRetrievalError" message="The requests could not be retrieved.">
            </cfif>

            <cfset result.selectedDepartment = selectedDepartment>
            <cfset result.currentPage = currentPage>
            <cfset result.totalRecords = totalRecords>
            <cfset result.totalPages = totalPages>
            <cfset result.success = true>

            <cfcatch type="any">
                <cflog
                    file="CRM_Requests"
                    type="error"
                    text="Requests Center failed for user #getCurrentUserID()#. Error: #cfcatch.message#. Detail: #cfcatch.detail#">

                <cflocation url="/CRM/index.cfm?fuse=requests&error=loadfailed" addtoken="false">
            </cfcatch>

        </cftry>

        <cfreturn result>
    </cffunction>


    <!--- Edit request page: access, validation, update, redirect. --->
    <cffunction name="handleEditRequestPage" access="public" returntype="struct" output="false"
        hint="Processes and prepares the Edit Request page">

        <cfargument name="requestMethod" type="string" required="true">
        <cfargument name="urlData" type="struct" required="true">
        <cfargument name="formData" type="struct" required="true">
        <cfargument name="remoteAddress" type="string" required="false" default="">

        <cfset var result = {}>
        <cfset var requestID = 0>
        <cfset var userID = 0>
        <cfset var subject = "">
        <cfset var department = "">
        <cfset var description = "">
        <cfset var errorMessage = "">
        <cfset var updateSucceeded = false>
        <cfset var requestDetails = queryNew("id,subject,department,description")>
        <cfset var formValues = {subject = "", department = "", description = ""}>

        <cfif NOT hasValidSession()>
            <cflocation url="/CRM/views/login.cfm" addtoken="false">
        </cfif>

        <cfset userID = getCurrentUserID()>

        <cfif
            NOT structKeyExists(arguments.urlData, "id")
            OR NOT isValid("integer", arguments.urlData.id)
            OR val(arguments.urlData.id) LTE 0
        >
            <cflocation url="/CRM/index.cfm?fuse=requests" addtoken="false">
        </cfif>

        <cfset requestID = val(arguments.urlData.id)>

        <!--- Form submission. --->
        <cfif compareNoCase(arguments.requestMethod, "POST") EQ 0>

            <cfif structKeyExists(arguments.formData, "subject")>
                <cfset subject = trim(arguments.formData.subject)>
            </cfif>

            <cfif structKeyExists(arguments.formData, "department")>
                <cfset department = trim(arguments.formData.department)>
            </cfif>

            <cfif structKeyExists(arguments.formData, "description")>
                <cfset description = trim(arguments.formData.description)>
            </cfif>

            <cfset formValues.subject = subject>
            <cfset formValues.department = department>
            <cfset formValues.description = description>

            <cfif NOT len(subject) OR NOT len(department) OR NOT len(description)>

                <cfset errorMessage = "All fields are required.">

            <cfelseif NOT listFindNoCase(getAllowedDepartments(), department)>

                <cfset errorMessage = "Please select a valid department.">

            <cfelse>

                <cftry>
                    <cfset updateSucceeded = updateOwnedRequest(
                        requestID = requestID,
                        userID = userID,
                        subject = subject,
                        department = department,
                        description = description
                    )>

                    <cfif NOT updateSucceeded>
                        <cfset errorMessage =
                            "The request was not updated. It may no longer exist or you may not have permission to edit it.">
                    </cfif>

                    <cfcatch type="any">
                        <cflog
                            file="CRM_Request_Edit"
                            type="error"
                            text="Request update failed. User ID: #userID#. Request ID: #requestID#. Error: #cfcatch.message#">

                        <cfset errorMessage = "An error occurred while updating your request. Please try again.">
                        <cfset updateSucceeded = false>
                    </cfcatch>
                </cftry>

            </cfif>

            <cfif updateSucceeded>
                <cfset logActivity(
                    userID = userID,
                    action = "EDIT_REQUEST",
                    description = 'Edited request ###requestID# - "#subject#"',
                    ipAddress = arguments.remoteAddress
                )>

                <cflocation url="/CRM/index.cfm?fuse=requests&msg=updated" addtoken="false">
            </cfif>

        </cfif>

        <!--- Load the request and verify ownership. --->
        <cftry>
            <cfset requestDetails = getEditableRequest(requestID = requestID, userID = userID)>

            <cfcatch type="any">
                <cflog
                    file="CRM_Request_Edit"
                    type="error"
                    text="Loading request failed. User ID: #userID#. Request ID: #requestID#. Error: #cfcatch.message#">

                <cflocation url="/CRM/index.cfm?fuse=requests&error=load_failed" addtoken="false">
            </cfcatch>
        </cftry>

        <!--- Missing or not owned by this user. --->
        <cfif NOT isQuery(requestDetails) OR requestDetails.recordCount EQ 0>
            <cflocation url="/CRM/index.cfm?fuse=requests&error=unauthorized" addtoken="false">
        </cfif>

        <!--- Show database values when the form was not posted. --->
        <cfif compareNoCase(arguments.requestMethod, "POST") NEQ 0>
            <cfset formValues.subject = requestDetails.subject>
            <cfset formValues.department = requestDetails.department>
            <cfset formValues.description = requestDetails.description>
        </cfif>

        <cfset result.requestDetails = requestDetails>
        <cfset result.formValues = formValues>
        <cfset result.errorMessage = errorMessage>

        <cfreturn result>
    </cffunction>


    <!--- Delete request form: ownership check, delete, log, redirect. --->
    <cffunction name="handleRequestDeletion" access="public" returntype="void" output="false">
        <cfargument name="requestMethod" type="string" required="true">
        <cfargument name="formData" type="struct" required="true">
        <cfargument name="remoteAddress" type="string" required="false" default="">

        <cfset var deleteRequestID = 0>
        <cfset var requestToDelete = queryNew("")>
        <cfset var deletedSubject = "">
        <cfset var deletionSucceeded = false>

        <!--- Only process delete submissions. --->
        <cfif
            NOT structKeyExists(arguments.formData, "deleteRequest")
            OR arguments.formData.deleteRequest NEQ "1"
        >
            <cfreturn>
        </cfif>

        <cfif compareNoCase(arguments.requestMethod, "POST") NEQ 0>
            <cflocation url="/CRM/index.cfm?fuse=requests" addtoken="false">
        </cfif>

        <cfif NOT hasValidSession()>
            <cflocation url="/CRM/index.cfm?fuse=login&notice=login_required" addtoken="false">
        </cfif>

        <cfif
            NOT structKeyExists(arguments.formData, "deleteID")
            OR NOT isNumeric(arguments.formData.deleteID)
            OR val(arguments.formData.deleteID) LTE 0
        >
            <cflocation url="/CRM/index.cfm?fuse=requests&error=invalid" addtoken="false">
        </cfif>

        <cfset deleteRequestID = val(arguments.formData.deleteID)>

        <cftry>

            <!--- Ownership check (also gives the subject for the log). --->
            <cfset requestToDelete = getRequest(deleteRequestID, getCurrentUserID())>

            <cfif NOT isQuery(requestToDelete) OR requestToDelete.recordCount NEQ 1>
                <cflocation url="/CRM/index.cfm?fuse=requests&error=unauthorized" addtoken="false">
            </cfif>

            <cfset deletedSubject = requestToDelete.subject[1]>

            <cfset deletionSucceeded = deleteOwnedRequest(
                requestID = deleteRequestID,
                userID = getCurrentUserID()
            )>

            <cfif deletionSucceeded>
                <cfset logActivity(
                    userID = getCurrentUserID(),
                    action = "DELETE_REQUEST",
                    description = "Deleted request ##" & deleteRequestID & ' - "' & deletedSubject & '"',
                    ipAddress = arguments.remoteAddress
                )>

                <cflocation url="/CRM/index.cfm?fuse=requests&deleted=1" addtoken="false">
            <cfelse>
                <cflocation url="/CRM/index.cfm?fuse=requests&error=deletefailed" addtoken="false">
            </cfif>

            <cfcatch type="any">
                <cflog
                    file="CRM_Request_Delete"
                    type="error"
                    text="Request deletion failed. User ID: #getCurrentUserID()#. Request ID: #deleteRequestID#. Error: #cfcatch.message#. Detail: #cfcatch.detail#">

                <cflocation url="/CRM/index.cfm?fuse=requests&error=deletefailed" addtoken="false">
            </cfcatch>

        </cftry>
    </cffunction>


    <!--- =====================================================
         10. USER MANAGEMENT (REGISTERED USERS PAGE)
    ====================================================== --->

    <!--- REVIEW: possibly unused. getUsersPage replaces it. --->
    <cffunction name="getUsers" access="public" returntype="query" output="false">
        <cfset var qUsers = "">
        <cfset var logData = {}>

        <cfquery name="qUsers" datasource="crmDB">
            SELECT id, full_name, email, phone, profile_pic, role, status, created_at, updated_at
            FROM users
            ORDER BY created_at DESC
        </cfquery>

        <!--- LOG DATA (IMPORTANT) --->
        <cfset logData = {
            action_type = "VIEW_USERS",
            description = "User #getCurrentUserName()# viewed the users list"
        }>
        <cfinclude template="/CRM/views/logfile.cfm">

        <cfreturn qUsers>
    </cffunction>


    <!--- REVIEW: possibly unused --->
    <cffunction name="getUser" access="public" returntype="query" output="false">
        <cfargument name="userID" type="numeric" required="true">

        <cfset var qUser = "">
        <cfset var logData = {}>

        <cfquery name="qUser" datasource="crmDB">
            SELECT id, full_name, email, phone, profile_pic, role, status, created_at, updated_at
            FROM users
            WHERE id = <cfqueryparam value="#arguments.userID#" cfsqltype="cf_sql_integer">
        </cfquery>

        <!--- LOG DATA (IMPORTANT) --->
        <cfset logData = {
            action_type = "VIEW_USER",
            description = "User #getCurrentUserName()# viewed user ID #arguments.userID#"
        }>
        <cfinclude template="/CRM/views/logfile.cfm">

        <cfreturn qUser>
    </cffunction>


    <!--- REVIEW: possibly unused. Public sign-up uses
          processRegistration / createPendingRegistration. --->
    <cffunction name="registerUser" access="public" returntype="numeric" output="false">
        <cfargument name="fullName" type="string" required="true">
        <cfargument name="email" type="string" required="true">
        <cfargument name="passwordHash" type="string" required="true">
        <cfargument name="role" type="string" required="false" default="user">
        <cfargument name="phone" type="string" required="false" default="">

        <cfset var newUserID = 0>
        <cfset var insertResult = {}>
        <cfset var logData = {}>

        <cfquery datasource="crmDB" result="insertResult">
            INSERT INTO users
            (full_name, email, password_hash, role, phone, is_verified, status)
            VALUES
            (
                <cfqueryparam value="#arguments.fullName#" cfsqltype="cf_sql_varchar">,
                <cfqueryparam value="#arguments.email#" cfsqltype="cf_sql_varchar">,
                <cfqueryparam value="#arguments.passwordHash#" cfsqltype="cf_sql_varchar">,
                <cfqueryparam value="#arguments.role#" cfsqltype="cf_sql_varchar">,
                <cfif len(trim(arguments.phone))>
                    <cfqueryparam value="#arguments.phone#" cfsqltype="cf_sql_varchar">
                <cfelse>
                    NULL
                </cfif>,
                <cfqueryparam value="1" cfsqltype="cf_sql_integer">,
                <cfqueryparam value="active" cfsqltype="cf_sql_varchar">
            )
        </cfquery>

        <cfset newUserID = val(insertResult.generatedKey)>

        <!--- LOG DATA (IMPORTANT) --->
        <cfset logData = {
            action_type = "REGISTER_USER",
            description = "User #getCurrentUserName()# registered a new account for #arguments.email#"
        }>
        <cfinclude template="/CRM/views/logfile.cfm">

        <cfreturn newUserID>
    </cffunction>


    <cffunction name="getUserStatistics" access="public" returntype="query" output="false">
        <cfset var qStats = "">
        <cfset var logData = {}>

        <cfquery name="qStats" datasource="crmDB">
            SELECT
                COUNT(*) AS totalUsers,
                COALESCE(SUM(CASE WHEN LOWER(status) = 'active' THEN 1 ELSE 0 END), 0) AS activeUsers,
                COALESCE(SUM(CASE WHEN LOWER(status) = 'inactive' THEN 1 ELSE 0 END), 0) AS inactiveUsers,
                COALESCE(SUM(CASE WHEN LOWER(role) = 'admin' THEN 1 ELSE 0 END), 0) AS adminUsers
            FROM users
        </cfquery>

        <!--- LOG DATA (IMPORTANT) --->
        <cfset logData = {
            action_type = "VIEW_USER_STATISTICS",
            description = "User #getCurrentUserName()# viewed the user statistics"
        }>
        <cfinclude template="/CRM/views/logfile.cfm">

        <cfreturn qStats>
    </cffunction>


    <!--- User count after the search and role filters. --->
    <cffunction name="getFilteredUserCount" access="public" returntype="query" output="false">
        <cfargument name="searchText" type="string" required="false" default="">
        <cfargument name="selectedRole" type="string" required="false" default="all">

        <cfset var qCount = "">
        <cfset var logData = {}>

        <cfquery name="qCount" datasource="crmDB">
            SELECT COUNT(*) AS totalCount
            FROM users
            WHERE 1 = 1

            <cfif len(trim(arguments.searchText))>
                AND (
                    full_name LIKE <cfqueryparam value="%#trim(arguments.searchText)#%" cfsqltype="cf_sql_varchar">
                    OR email LIKE <cfqueryparam value="%#trim(arguments.searchText)#%" cfsqltype="cf_sql_varchar">
                    OR CAST(id AS CHAR) LIKE <cfqueryparam value="%#trim(arguments.searchText)#%" cfsqltype="cf_sql_varchar">
                )
            </cfif>

            <cfif lcase(trim(arguments.selectedRole)) NEQ "all">
                AND LOWER(role) = <cfqueryparam value="#lcase(trim(arguments.selectedRole))#" cfsqltype="cf_sql_varchar">
            </cfif>
        </cfquery>

        <!--- LOG DATA (IMPORTANT) --->
        <cfset logData = {
            action_type = "COUNT_USERS",
            description = "User #getCurrentUserName()# counted users (search: #trim(arguments.searchText)#, role: #trim(arguments.selectedRole)#)"
        }>
        <cfinclude template="/CRM/views/logfile.cfm">

        <cfreturn qCount>
    </cffunction>


    <!--- One page of users. --->
    <cffunction name="getUsersPage" access="public" returntype="query" output="false">
        <cfargument name="searchText" type="string" required="false" default="">
        <cfargument name="selectedRole" type="string" required="false" default="all">
        <cfargument name="pageSize" type="numeric" required="true">
        <cfargument name="offset" type="numeric" required="true">

        <cfset var qUsers = "">
        <cfset var logData = {}>

        <cfquery name="qUsers" datasource="crmDB">
            SELECT id, full_name, email, role, created_at
            FROM users
            WHERE 1 = 1

            <cfif len(trim(arguments.searchText))>
                AND (
                    full_name LIKE <cfqueryparam value="%#trim(arguments.searchText)#%" cfsqltype="cf_sql_varchar">
                    OR email LIKE <cfqueryparam value="%#trim(arguments.searchText)#%" cfsqltype="cf_sql_varchar">
                    OR CAST(id AS CHAR) LIKE <cfqueryparam value="%#trim(arguments.searchText)#%" cfsqltype="cf_sql_varchar">
                )
            </cfif>

            <cfif lcase(trim(arguments.selectedRole)) NEQ "all">
                AND LOWER(role) = <cfqueryparam value="#lcase(trim(arguments.selectedRole))#" cfsqltype="cf_sql_varchar">
            </cfif>

            ORDER BY created_at DESC, id DESC
            LIMIT <cfqueryparam value="#int(arguments.pageSize)#" cfsqltype="cf_sql_integer">
            OFFSET <cfqueryparam value="#int(arguments.offset)#" cfsqltype="cf_sql_integer">
        </cfquery>

        <!--- LOG DATA (IMPORTANT) --->
        <cfset logData = {
            action_type = "VIEW_USERS_PAGE",
            description = "User #getCurrentUserName()# viewed a page of users (search: #trim(arguments.searchText)#, role: #trim(arguments.selectedRole)#)"
        }>
        <cfinclude template="/CRM/views/logfile.cfm">

        <cfreturn qUsers>
    </cffunction>


    <!--- Data for the Registered Users page (admin only). --->
    <cffunction name="getRegisteredUsersPageData" access="public" returntype="struct" output="false"
        hint="Prepares all data required by the Registered Users page">

        <cfargument name="urlScope" type="struct" required="true">
        <cfargument name="ipAddress" type="string" required="false" default="">

        <cfset var result = {}>
        <cfset var searchText = "">
        <cfset var selectedRole = "all">
        <cfset var currentPage = 1>
        <cfset var pageSize = 5>
        <cfset var offset = 0>
        <cfset var totalUsers = 0>
        <cfset var totalPages = 1>
        <cfset var qStats = queryNew("")>
        <cfset var qUserCount = queryNew("")>
        <cfset var qUsers = queryNew("")>

        <cfif NOT hasValidSession()>
            <cflocation url="/CRM/index.cfm?fuse=login" addtoken="false">
        </cfif>

        <cfif NOT isAdmin()>
            <cflocation url="/CRM/index.cfm?fuse=home" addtoken="false">
        </cfif>

        <cfif structKeyExists(arguments.urlScope, "search")>
            <cfset searchText = trim(toString(arguments.urlScope.search))>
        </cfif>

        <cfif structKeyExists(arguments.urlScope, "role")>
            <cfset selectedRole = lcase(trim(toString(arguments.urlScope.role)))>
        </cfif>

        <cfif NOT listFindNoCase("all,admin,user", selectedRole)>
            <cfset selectedRole = "all">
        </cfif>

        <cfif structKeyExists(arguments.urlScope, "pageNum") AND isNumeric(arguments.urlScope.pageNum)>
            <cfset currentPage = max(1, int(val(arguments.urlScope.pageNum)))>
        </cfif>

        <cfset qStats = getUserStatistics()>

        <cfset qUserCount = getFilteredUserCount(searchText = searchText, selectedRole = selectedRole)>
        <cfset totalUsers = val(qUserCount.totalCount[1])>

        <cfset totalPages = max(1, ceiling(totalUsers / pageSize))>

        <cfif currentPage GT totalPages>
            <cfset currentPage = totalPages>
        </cfif>

        <cfset offset = (currentPage - 1) * pageSize>

        <cfset qUsers = getUsersPage(
            searchText = searchText,
            selectedRole = selectedRole,
            pageSize = pageSize,
            offset = offset
        )>

        <cfset logActivity(
            userID = getCurrentUserID(),
            action = "VIEW_USERS",
            description = "Viewed registered users page",
            ipAddress = arguments.ipAddress
        )>

        <cfset result.searchText = searchText>
        <cfset result.selectedRole = selectedRole>
        <cfset result.pageSize = pageSize>
        <cfset result.currentPage = currentPage>
        <cfset result.offset = offset>
        <cfset result.totalPages = totalPages>
        <cfset result.totalUsers = totalUsers>

        <cfset result.totalUsersStat = val(qStats.totalUsers[1])>
        <cfset result.activeUsersStat = val(qStats.activeUsers[1])>
        <cfset result.inactiveUsersStat = val(qStats.inactiveUsers[1])>
        <cfset result.adminUsersStat = val(qStats.adminUsers[1])>

        <cfset result.qUsers = qUsers>

        <cfreturn result>
    </cffunction>


    <!--- =====================================================
         11. CUSTOMERS
         Admin-only API, plus the PDF report query.
    ====================================================== --->

    <cffunction name="customersApi" access="remote" returntype="struct" returnformat="json" output="false"
        httpmethod="GET,POST">

        <cfargument name="action" type="string" required="false" default="list">
        <cfargument name="id" type="numeric" required="false" default="0">
        <cfargument name="name" type="string" required="false" default="">
        <cfargument name="email" type="string" required="false" default="">
        <cfargument name="phone" type="string" required="false" default="">
        <cfargument name="search" type="string" required="false" default="">
        <cfargument name="page" type="numeric" required="false" default="1">
        <cfargument name="pageSize" type="numeric" required="false" default="5">

        <cfset var customerService = new CRM.component.Customer()>
        <cfset var result = {}>
        <cfset var requestedAction = lcase(trim(arguments.action))>
        <cfset var requestedPage = max(1, int(arguments.page))>
        <cfset var requestedPageSize = max(1, min(100, int(arguments.pageSize)))>
        <cfset var currentAdminID = 0>

        <cfif NOT isAdmin()>
            <cfreturn {
                "success" = false,
                "message" = "Access denied. Administrator access is required."
            }>
        </cfif>

        <cfset currentAdminID = getCurrentUserID()>

        <cftry>

            <!--- NOTE: cfswitch is case-sensitive, so case values must be lowercase. --->
            <cfswitch expression="#requestedAction#">

                <cfcase value="list">
                    <cfset result = customerService.getCustomers(
                        search = trim(arguments.search),
                        page = requestedPage,
                        pageSize = requestedPageSize
                    )>
                </cfcase>

                <cfcase value="get">
                    <cfif arguments.id LTE 0>
                        <cfset result = {"success" = false, "message" = "A valid customer ID is required."}>
                    <cfelse>
                        <cfset result = customerService.getCustomer(id = arguments.id)>
                    </cfif>
                </cfcase>

                <cfcase value="save">
                    <cfset result = customerService.saveCustomer(
                        id = arguments.id,
                        name = trim(arguments.name),
                        email = lcase(trim(arguments.email)),
                        phone = trim(arguments.phone)
                    )>

                    <cfif structKeyExists(result, "success") AND result.success EQ true>
                        <cfif arguments.id LTE 0>
                            <cfset logActivity(
                                userID = currentAdminID,
                                action = "CREATE_CUSTOMER",
                                description = "Customer created: " & trim(arguments.name)
                            )>
                        <cfelse>
                            <cfset logActivity(
                                userID = currentAdminID,
                                action = "UPDATE_CUSTOMER",
                                description = "Customer ID " & arguments.id & " updated: " & trim(arguments.name)
                            )>
                        </cfif>
                    </cfif>
                </cfcase>

                <cfcase value="delete">
                    <cfif arguments.id LTE 0>
                        <cfset result = {"success" = false, "message" = "A valid customer ID is required."}>
                    <cfelse>
                        <cfset result = customerService.deleteCustomer(id = arguments.id)>

                        <cfif structKeyExists(result, "success") AND result.success EQ true>
                            <cfset logActivity(
                                userID = currentAdminID,
                                action = "DELETE_CUSTOMER",
                                description = "Customer ID " & arguments.id & " deleted."
                            )>
                        </cfif>
                    </cfif>
                </cfcase>

                <!--- Was "emailExists", which could never match the lowercased action. --->
                <cfcase value="emailexists">
                    <cfif NOT len(trim(arguments.email))>
                        <cfset result = {"success" = false, "message" = "Email address is required."}>
                    <cfelse>
                        <cfset result = customerService.emailExists(
                            email = lcase(trim(arguments.email)),
                            id = arguments.id
                        )>
                    </cfif>
                </cfcase>

                <cfdefaultcase>
                    <cfset result = {"success" = false, "message" = "Invalid customer action."}>
                </cfdefaultcase>

            </cfswitch>

            <cfcatch type="any">
                <cflog
                    file="CRM_Customer_API"
                    type="error"
                    text="Customer API error. Action: #requestedAction#. Error: #cfcatch.message#. Detail: #cfcatch.detail#">

                <cfset result = {
                    "success" = false,
                    "message" = "The customer operation failed. Please check the ColdFusion logs."
                }>
            </cfcatch>

        </cftry>

        <cfreturn result>
    </cffunction>


    <!--- SQL for the customer PDF report; the CFM renders the PDF. --->
    <cffunction name="getCustomerPDFData" access="public" returntype="query" output="false">
        <cfargument name="search" type="string" required="false" default="">

        <cfset var qCustomers = "">
        <cfset var safeSearch = trim(arguments.search)>

        <cfquery name="qCustomers" datasource="crmDB">
            SELECT id, username, name, email, phone
            FROM customers
            <cfif len(safeSearch)>
                WHERE
                    name LIKE <cfqueryparam value="%#safeSearch#%" cfsqltype="cf_sql_varchar">
                    OR username LIKE <cfqueryparam value="%#safeSearch#%" cfsqltype="cf_sql_varchar">
                    OR email LIKE <cfqueryparam value="%#safeSearch#%" cfsqltype="cf_sql_varchar">
                    OR phone LIKE <cfqueryparam value="%#safeSearch#%" cfsqltype="cf_sql_varchar">
            </cfif>
            ORDER BY id DESC
        </cfquery>

        <cfreturn qCustomers>
    </cffunction>


    <!--- =====================================================
         12. ACTIVITY LOGS PAGE
    ====================================================== --->

    <cffunction name="getActivityLogCount" access="public" returntype="query" output="false">
        <cfargument name="searchText" type="string" required="false" default="">
        <cfargument name="selectedAction" type="string" required="false" default="">

        <cfset var qCount = "">
        <cfset var safeSearch = trim(arguments.searchText)>
        <cfset var safeAction = trim(arguments.selectedAction)>
        <cfset var logData = {}>

        <cfquery name="qCount" datasource="crmDB">
            SELECT COUNT(*) AS totalRecords
            FROM activity_logs al
            LEFT JOIN users u ON al.user_id = u.id
            WHERE 1 = 1

            <cfif len(safeSearch)>
                AND (
                    u.full_name LIKE <cfqueryparam value="%#safeSearch#%" cfsqltype="cf_sql_varchar">
                    OR u.email LIKE <cfqueryparam value="%#safeSearch#%" cfsqltype="cf_sql_varchar">
                    OR al.action LIKE <cfqueryparam value="%#safeSearch#%" cfsqltype="cf_sql_varchar">
                    OR al.description LIKE <cfqueryparam value="%#safeSearch#%" cfsqltype="cf_sql_varchar">
                )
            </cfif>

            <cfif len(safeAction)>
                AND al.action = <cfqueryparam value="#safeAction#" cfsqltype="cf_sql_varchar">
            </cfif>
        </cfquery>

        <!--- LOG DATA (IMPORTANT) --->
        <cfset logData = {
            action_type = "COUNT_ACTIVITY_LOGS",
            description = "User #getCurrentUserName()# counted activity log records"
        }>
        <cfinclude template="/CRM/views/logfile.cfm">

        <cfreturn qCount>
    </cffunction>


    <cffunction name="getActivityLogs" access="public" returntype="query" output="false">
        <cfargument name="searchText" type="string" required="false" default="">
        <cfargument name="selectedAction" type="string" required="false" default="">
        <cfargument name="recordsPerPage" type="numeric" required="true">
        <cfargument name="offset" type="numeric" required="true">

        <cfset var qLogs = "">
        <cfset var safeSearch = trim(arguments.searchText)>
        <cfset var safeAction = trim(arguments.selectedAction)>
        <cfset var safeLimit = max(1, int(arguments.recordsPerPage))>
        <cfset var safeOffset = max(0, int(arguments.offset))>
        <cfset var logData = {}>

        <cfquery name="qLogs" datasource="crmDB">
            SELECT
                al.id, al.action, al.description, al.created_at, al.ip_address,
                u.full_name, u.email
            FROM activity_logs al
            LEFT JOIN users u ON al.user_id = u.id
            WHERE 1 = 1

            <cfif len(safeSearch)>
                AND (
                    u.full_name LIKE <cfqueryparam value="%#safeSearch#%" cfsqltype="cf_sql_varchar">
                    OR u.email LIKE <cfqueryparam value="%#safeSearch#%" cfsqltype="cf_sql_varchar">
                    OR al.action LIKE <cfqueryparam value="%#safeSearch#%" cfsqltype="cf_sql_varchar">
                    OR al.description LIKE <cfqueryparam value="%#safeSearch#%" cfsqltype="cf_sql_varchar">
                )
            </cfif>

            <cfif len(safeAction)>
                AND al.action = <cfqueryparam value="#safeAction#" cfsqltype="cf_sql_varchar">
            </cfif>

            ORDER BY al.created_at DESC, al.id DESC
            LIMIT <cfqueryparam value="#safeLimit#" cfsqltype="cf_sql_integer">
            OFFSET <cfqueryparam value="#safeOffset#" cfsqltype="cf_sql_integer">
        </cfquery>

        <!--- LOG DATA (IMPORTANT) --->
        <cfset logData = {
            action_type = "VIEW_ACTIVITY_LOGS",
            description = "User #getCurrentUserName()# viewed the activity logs"
        }>
        <cfinclude template="/CRM/views/logfile.cfm">

        <cfreturn qLogs>
    </cffunction>


    <cffunction name="getActivityLogActions" access="public" returntype="query" output="false">
        <cfset var qActions = "">
        <cfset var logData = {}>

        <cfquery name="qActions" datasource="crmDB">
            SELECT DISTINCT action
            FROM activity_logs
            WHERE action IS NOT NULL
              AND action <> ''
            ORDER BY action
        </cfquery>

        <!--- LOG DATA (IMPORTANT) --->
        <cfset logData = {
            action_type = "VIEW_ACTIVITY_LOG_ACTIONS",
            description = "User #getCurrentUserName()# loaded the activity log action filter"
        }>
        <cfinclude template="/CRM/views/logfile.cfm">

        <cfreturn qActions>
    </cffunction>


    <!--- =====================================================
         13. APPLICATION STATISTICS (admin only)
    ====================================================== --->

    <cffunction name="getApplicationStatistics" access="public" returntype="struct" output="false"
        hint="Prepares application statistics for the admin page">

        <cfset var stats = {}>
        <cfset var appStartTime = now()>
        <cfset var uptimeSeconds = 0>
        <cfset var currentTrackedSession = {}>
        <cfset var sessionKey = "">
        <cfset var allSessions = []>

        <cfif NOT isAdmin()>
            <cflocation url="/CRM/index.cfm?fuse=home" addtoken="false">
        </cfif>

        <cfif getCurrentUserID() LTE 0>
            <cflocation url="/CRM/index.cfm?fuse=logout" addtoken="false">
        </cfif>

        <!--- Defaults for the current session. --->
        <cfif NOT structKeyExists(session, "sessionStartTime")>
            <cfset session.sessionStartTime = now()>
        </cfif>

        <cfif NOT structKeyExists(session, "lastActivity")>
            <cfset session.lastActivity = now()>
        </cfif>

        <cfif NOT structKeyExists(session, "userName")>
            <cfset session.userName = "Administrator">
        </cfif>

        <cflock scope="application" type="readonly" timeout="10">

            <cfif structKeyExists(application, "appStartTime")>
                <cfset appStartTime = application.appStartTime>
            </cfif>

            <!--- Copy tracked sessions safely. --->
            <cfif structKeyExists(application, "allSessions") AND isStruct(application.allSessions)>

                <cfloop collection="#application.allSessions#" item="sessionKey">

                    <cfset currentTrackedSession = duplicate(application.allSessions[sessionKey])>

                    <!--- Sessions are stored as userID / userName (see login),
                          so map them to the user_id / username keys the view reads.
                          Previously these were always "0" and "Unknown User". --->
                    <cfif NOT structKeyExists(currentTrackedSession, "user_id")>
                        <cfset currentTrackedSession.user_id =
                            structKeyExists(currentTrackedSession, "userID")
                                ? currentTrackedSession.userID
                                : 0>
                    </cfif>

                    <cfif NOT structKeyExists(currentTrackedSession, "username")>
                        <cfset currentTrackedSession.username =
                            structKeyExists(currentTrackedSession, "userName")
                                ? currentTrackedSession.userName
                                : "Unknown User">
                    </cfif>

                    <cfif NOT structKeyExists(currentTrackedSession, "sessionStartTime")>
                        <cfset currentTrackedSession.sessionStartTime = now()>
                    </cfif>

                    <cfif NOT structKeyExists(currentTrackedSession, "lastActivity")>
                        <cfset currentTrackedSession.lastActivity = currentTrackedSession.sessionStartTime>
                    </cfif>

                    <cfset arrayAppend(allSessions, currentTrackedSession)>

                </cfloop>

            </cfif>

        </cflock>

        <cfset uptimeSeconds = max(0, dateDiff("s", appStartTime, now()))>

        <!--- Most recent activity first. --->
        <cfset arraySort(
            allSessions,
            function(a, b) {
                if (a.lastActivity GT b.lastActivity) {
                    return -1;
                }

                if (a.lastActivity LT b.lastActivity) {
                    return 1;
                }

                return 0;
            }
        )>

        <cfset logActivity(
            userID = getCurrentUserID(),
            action = "VIEW_APPLICATION_STATISTICS",
            description = "Administrator viewed the Application Statistics page."
        )>

        <cfset stats.appStartTime = appStartTime>

        <cfset stats.uptimeSeconds = uptimeSeconds>
        <cfset stats.uptimeDays = int(uptimeSeconds / 86400)>
        <cfset stats.uptimeHours = int((uptimeSeconds MOD 86400) / 3600)>
        <cfset stats.uptimeMinutes = int((uptimeSeconds MOD 3600) / 60)>
        <cfset stats.uptimeRemainingSeconds = uptimeSeconds MOD 60>

        <cfset stats.currentUserID = getCurrentUserID()>
        <cfset stats.userName = session.userName>
        <cfset stats.sessionStartTime = session.sessionStartTime>
        <cfset stats.lastActivity = session.lastActivity>

        <cfset stats.allSessions = allSessions>
        <cfset stats.activeSessionCount = arrayLen(allSessions)>

        <cfreturn stats>
    </cffunction>

</cfcomponent>