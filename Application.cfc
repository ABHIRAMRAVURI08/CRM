component {

    // =====================================================
    // APPLICATION SETTINGS
    // =====================================================
    this.name = "CRMApplication";
    this.sessionManagement = true;
    this.sessionTimeout = createTimeSpan(0, 1, 0, 0);
    this.datasource = "crmDB";
    // =====================================================
    // APPLICATION START
    // =====================================================
    function onApplicationStart() {
        application.datasource = "crmDB";
        application.appStartTime = now();
        application.allSessions = {};
        return true;
    }
    // =====================================================
    // SESSION START
    // =====================================================
    function onSessionStart() {
        session.isLoggedIn = false;
        session.userID = 0;
        session.userName = "";
        session.userEmail = "";
        session.userRole = "";
        // Unique ID used to track this browser session
        session.trackingKey = createUUID();
        // Session tracking timestamps
        session.sessionStartTime = now();
        session.lastActivity = now();
    }
    // =====================================================
    // REQUEST START
    // =====================================================
    function onRequestStart(required string targetPage) {
        // -------------------------------------------------
        // PREVENT BROWSER CACHING
        // Helps prevent protected CRM pages from being
        // displayed from the browser cache after logout.
        // -------------------------------------------------
        cfheader(
            name = "Cache-Control",
            value = "no-store, no-cache, must-revalidate, private"
        );
        cfheader(
            name = "Pragma",
            value = "no-cache"
        );
        cfheader(
            name = "Expires",
            value = "0"
        );
        // -------------------------------------------------
        // ENSURE APPLICATION VARIABLES EXIST
        // -------------------------------------------------
        if (!structKeyExists(application, "datasource")) {
            application.datasource = "crmDB";
        }
        if (!structKeyExists(application, "appStartTime")) {
            application.appStartTime = now();
        }
        if (!structKeyExists(application, "allSessions")) {
            application.allSessions = {};
        }
        // -------------------------------------------------
        // ENSURE SESSION VARIABLES EXIST
        // -------------------------------------------------
        if (!structKeyExists(session, "isLoggedIn")) {
            session.isLoggedIn = false;
        }
        if (!structKeyExists(session, "userID")) {
            session.userID = 0;
        }
        if (!structKeyExists(session, "userName")) {
            session.userName = "";
        }
        if (!structKeyExists(session, "userEmail")) {
            session.userEmail = "";
        }
        if (!structKeyExists(session, "userRole")) {
            session.userRole = "";
        }
        if (!structKeyExists(session, "trackingKey")) {
            session.trackingKey = createUUID();
        }
        if (!structKeyExists(session, "sessionStartTime")) {
            session.sessionStartTime = now();
        }
        if (!structKeyExists(session, "lastActivity")) {
            session.lastActivity = now();
        }
        // -------------------------------------------------
        // UPDATE LAST ACTIVITY
        // -------------------------------------------------
        session.lastActivity = now();
        // -------------------------------------------------
        // CLEAN UP INACTIVE SESSION RECORDS
        // Remove tracking records inactive for 60 minutes.
        // -------------------------------------------------
        lock
            scope = "application"
            type = "exclusive"
            timeout = 10 {
            var expiredSessions = [];
            var trackingID = "";
            for (
                trackingID in application.allSessions
            ) {
                if (
                    structKeyExists(
                        application.allSessions[trackingID],
                        "lastActivity"
                    )
                    AND
                    dateDiff(
                        "n",
                        application.allSessions[trackingID].lastActivity,
                        now()
                    ) >= 60
                ) {
                 arrayAppend(
                        expiredSessions,
                        trackingID
                    );
                }
            }
            for (
                var expiredID in expiredSessions
            ) {
                structDelete(
                    application.allSessions,
                    expiredID
                );
            }
            // ---------------------------------------------
            // REGISTER OR UPDATE LOGGED-IN USERS
            // ---------------------------------------------
            if (
                session.isLoggedIn EQ true
                AND
                val(session.userID) GT 0
            ) {
                if (
                    NOT structKeyExists(
                        session,
                        "trackingKey"
                    )
                ) {
                    session.trackingKey = createUUID();
                }
                application.allSessions[
                    session.trackingKey
                ] = {
                    userID = session.userID,
                    userName = session.userName,
                    userEmail = session.userEmail,
                    userRole = session.userRole,
                    sessionStartTime = session.sessionStartTime,
                    lastActivity = now()
                };
            }
        }
        return true;
    }
    // =====================================================
    // SESSION END
    // =====================================================
    function onSessionEnd(
        required struct sessionScope,
        required struct applicationScope
    ) {
        // Remove the ended session from active-session
        // tracking when its tracking key is available.
        if (
            structKeyExists(
                arguments.sessionScope,
                "trackingKey"
            )
            AND
            structKeyExists(
                arguments.applicationScope,
                "allSessions"
            )
        ) {
            lock
                scope = "application"
                type = "exclusive"
                timeout = 10 {

                structDelete(
                    arguments.applicationScope.allSessions,
                    arguments.sessionScope.trackingKey
                );
            }
        }
    }
}