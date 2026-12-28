(function() {

    function initSidebar() {

        const toggleBtn = document.getElementById('sidebarToggleBtn');
        const closeBtn = document.getElementById('sidebarCloseBtn');
        const sidebar = document.getElementById('crmSidebar');
        const overlay = document.getElementById('sidebarOverlay');

        function openSidebar() {

            if (sidebar) {
                sidebar.classList.add('sidebar-open');
            }

            if (overlay) {
                overlay.classList.add('overlay-visible');
            }

            document.body.classList.add('sidebar-active');
        }

        function closeSidebar() {

            if (sidebar) {
                sidebar.classList.remove('sidebar-open');
            }

            if (overlay) {
                overlay.classList.remove('overlay-visible');
            }

            document.body.classList.remove('sidebar-active');
        }

        function toggleSidebar() {

            if (
                sidebar &&
                sidebar.classList.contains('sidebar-open')
            ) {
                closeSidebar();
            } else {
                openSidebar();
            }
        }

        if (toggleBtn) {
            toggleBtn.addEventListener(
                'click',
                toggleSidebar
            );
        }

        if (closeBtn) {
            closeBtn.addEventListener(
                'click',
                closeSidebar
            );
        }

        if (overlay) {
            overlay.addEventListener(
                'click',
                closeSidebar
            );
        }

        document.addEventListener(
            'keydown',
            function(event) {

                if (event.key === 'Escape') {
                    closeSidebar();
                }

            }
        );
    }

    if (document.readyState === 'loading') {

        document.addEventListener(
            'DOMContentLoaded',
            initSidebar
        );

    } else {

        initSidebar();

    }

})();