<cfsetting showdebugoutput="false">

<!--- =====================================================
     MODE 1: LOGGER INCLUDED FROM CONTROLLER.CFC
===================================================== --->

<cfif isDefined("logData") AND isStruct(logData)>

    <cfset local.localLogAction = "">
    <cfset local.localLogDescription = "">
    <cfset local.localLogIP = "">

    <!--- Get activity details. --->
    <cfif structKeyExists(logData, "action_type")>
        <cfset local.localLogAction = trim(logData.action_type)>
    </cfif>

    <cfif structKeyExists(logData, "description")>
        <cfset local.localLogDescription = trim(logData.description)>
    </cfif>

    <cfif structKeyExists(cgi, "remote_addr")>
        <cfset local.localLogIP = cgi.remote_addr>
    </cfif>

    <!--- Log folder path. --->
    <cfset local.localLogFolder =
        "C:\ColdFusion2025\cfusion\wwwroot\CRM\logs">

    <!--- Create folder if missing. --->
    <cfif NOT directoryExists(local.localLogFolder)>

        <cflock
            name="CRM_Create_Logs_Folder"
            type="exclusive"
            timeout="15">

            <cfif NOT directoryExists(local.localLogFolder)>
                <cfdirectory
                    action="create"
                    directory="#local.localLogFolder#">
            </cfif>

        </cflock>

    </cfif>

    <!--- =================================================
         SAVE DATABASE LOG THROUGH CONTROLLER.CFC
    ================================================== --->

    <cfif structKeyExists(session, "userID")
        AND val(session.userID) GT 0
        AND len(local.localLogAction)>

        <cftry>

            <cfset local.logController = new CRM.Controller()>

            <cfset local.databaseLogSaved =
                local.logController.insertActivityLogRecord(
                    userID = val(session.userID),
                    action = local.localLogAction,
                    description = local.localLogDescription,
                    ipAddress = local.localLogIP
                )>

            <cfcatch type="any">

                <cflog
                    file="CRM_Activity_Log"
                    type="error"
                    text="Unable to call Controller database logger. Action: #local.localLogAction#. Error: #cfcatch.message#">

            </cfcatch>

        </cftry>

    </cfif>

    <!--- =================================================
         SAVE ACTIVITY TO DAILY TXT FILE
    ================================================== --->

    <cfset local.localLogFile =
        local.localLogFolder & "\activity_" &
        dateFormat(now(), "yyyy-mm-dd") & ".txt">

    <cfset local.localLogUsername = "Unknown">
    <cfset local.localLogUserID = 0>

    <cfif structKeyExists(session, "userName")>
        <cfset local.localLogUsername = session.userName>
    </cfif>

    <cfif structKeyExists(session, "userID")>
        <cfset local.localLogUserID = val(session.userID)>
    </cfif>

    <cfset local.localLogText =
        "==================================================" & chr(10) &
        "DateTime    : " & dateTimeFormat(now(), "yyyy-mm-dd HH:nn:ss") & chr(10) &
        "Username    : " & local.localLogUsername & chr(10) &
        "User ID     : " & local.localLogUserID & chr(10) &
        "IP          : " & local.localLogIP & chr(10) &
        "Action      : " & local.localLogAction & chr(10) &
        "Description : " & local.localLogDescription & chr(10) &
        "==================================================">

    <!--- Append to the daily file instead of overwriting. --->
    <cftry>

        <cflock
            name="CRM_Daily_Activity_File_Lock"
            type="exclusive"
            timeout="15">

            <cffile
                action="append"
                file="#local.localLogFile#"
                output="#local.localLogText#"
                addnewline="yes"
                charset="utf-8">

        </cflock>

        <cfcatch type="any">

            <cflog
                file="CRM_Activity_Log"
                type="error"
                text="TXT logging failed. Action: #local.localLogAction#. Error: #cfcatch.message#">

        </cfcatch>

    </cftry>

</cfif>
