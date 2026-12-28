/* =========================================================
   CUSTOMER MANAGEMENT - customers.js
   API: Controller.cfc
   Database: crmDB
========================================================= */

const API_URL = "/CRM/Controller.cfc";
const PAGE_SIZE = 5;

let currentPage = 1;
let currentSearch = "";
let totalPages = 1;
let searchTimer = null;
let editingCustomerId = 0;


/* =========================================================
   INITIALIZE PAGE
========================================================= */

document.addEventListener("DOMContentLoaded", function () {
    bindSearch();
    bindClearSearch();
    bindAddCustomerForm();
    bindEditCustomerForm();
    bindCustomerTableActions();
    bindEditModalControls();
    bindEmailModalControls();
    bindPdfButton();
    bindResetButton();

    loadCustomers();
});


/* =========================================================
   GET OBJECT PROPERTY CASE-INSENSITIVELY
========================================================= */

function getField(object, ...names) {
    if (!object || typeof object !== "object") {
        return undefined;
    }

    for (const name of names) {
        if (object[name] !== undefined && object[name] !== null) {
            return object[name];
        }

        const actualKey = Object.keys(object).find(
            key => key.toLowerCase() === name.toLowerCase()
        );

        if (actualKey && object[actualKey] !== undefined) {
            return object[actualKey];
        }
    }

    return undefined;
}


/* =========================================================
   HTML ESCAPING
========================================================= */

function escapeHTML(value) {
    return String(value ?? "").replace(/[&<>"']/g, function (character) {
        const entities = {
            "&": "&amp;",
            "<": "&lt;",
            ">": "&gt;",
            '"': "&quot;",
            "'": "&#39;"
        };

        return entities[character];
    });
}


/* =========================================================
   SHOW MESSAGE
========================================================= */

function showMessage(elementId, message, type = "") {
    const element = document.getElementById(elementId);

    if (!element) {
        return;
    }

    element.textContent = message;
    element.className = "customer-message";

    if (type) {
        element.classList.add(type);
    }
}


/* =========================================================
   CUSTOMER API
   Controller actions:
   list, get, save, delete, emailExists
========================================================= */

async function callCustomerAPI(action, parameters = {}) {
    const apiURL = new URL(API_URL, window.location.origin);

    apiURL.searchParams.set("method", "customersApi");
    apiURL.searchParams.set("returnformat", "json");
    apiURL.searchParams.set("action", action);

    Object.entries(parameters).forEach(function ([key, value]) {
        if (value !== undefined && value !== null) {
            apiURL.searchParams.set(key, String(value));
        }
    });

    const response = await fetch(apiURL.toString(), {
        method: "GET",
        credentials: "same-origin",
        headers: {
            "Accept": "application/json"
        }
    });

    const responseText = await response.text();

    console.log("Customer API [" + action + "]:", responseText);

    if (!response.ok) {
        throw new Error("Server returned HTTP " + response.status);
    }

    let result;

    try {
        result = JSON.parse(responseText);
    } catch (error) {
        throw new Error(
            "The server did not return valid JSON. Check the browser console."
        );
    }

    const success = getField(result, "success");

    if (success === false) {
        const message = getField(result, "message");
        const code = getField(result, "code");

        const apiError = new Error(
            message || "The customer operation failed."
        );

        apiError.code = code || "";
        throw apiError;
    }

    return result;
}


/* =========================================================
   FIND CUSTOMER TABLE BODY
   Your HTML uses <tbody id="customerTable">
========================================================= */

function getCustomerTableBody() {
    return document.getElementById("customerTable");
}


/* =========================================================
   SEARCH CUSTOMERS
========================================================= */

function bindSearch() {
    const searchInput = document.getElementById("customerSearch");

    if (!searchInput) {
        return;
    }

    searchInput.addEventListener("input", function () {
        currentSearch = searchInput.value.trim();
        currentPage = 1;

        clearTimeout(searchTimer);

        searchTimer = setTimeout(function () {
            loadCustomers();
        }, 300);
    });
}


function bindClearSearch() {
    const clearButton = document.getElementById("clearSearch");

    if (!clearButton) {
        return;
    }

    clearButton.addEventListener("click", function () {
        const searchInput = document.getElementById("customerSearch");

        if (searchInput) {
            searchInput.value = "";
        }

        currentSearch = "";
        currentPage = 1;

        loadCustomers();
    });
}


/* =========================================================
   LOAD CUSTOMERS
========================================================= */

async function loadCustomers() {
    const tableBody = getCustomerTableBody();

    if (!tableBody) {
        console.error(
            "Cannot find tbody#customerTable. Check customers.cfm."
        );
        return;
    }

    tableBody.innerHTML = `
        <tr>
            <td colspan="6">Loading customers...</td>
        </tr>
    `;

    showMessage("customerListMessage", "");

    try {
        const result = await callCustomerAPI("list", {
            search: currentSearch,
            page: currentPage,
            pageSize: PAGE_SIZE
        });

        const records = getField(result, "data");
        const totalValue = getField(result, "total");

        const customers = Array.isArray(records) ? records : [];
        const totalRecords = Number(totalValue) || 0;

        totalPages = Math.max(
            1,
            Math.ceil(totalRecords / PAGE_SIZE)
        );

        if (currentPage > totalPages) {
            currentPage = totalPages;
            await loadCustomers();
            return;
        }

        renderCustomers(customers);
        updateCustomerStatistics(totalRecords);
        renderPagination(totalRecords);

    } catch (error) {
        console.error("Unable to load customers:", error);

        tableBody.innerHTML = `
            <tr>
                <td colspan="6">
                    Unable to load customers.
                </td>
            </tr>
        `;

        showMessage(
            "customerListMessage",
            error.message || "An error occurred while loading customers.",
            "error"
        );
    }
}


/* =========================================================
   DISPLAY CUSTOMER ROWS
========================================================= */

function renderCustomers(customers) {
    const tableBody = getCustomerTableBody();

    if (!tableBody) {
        return;
    }

    if (!customers.length) {
        tableBody.innerHTML = `
            <tr>
                <td colspan="6" style="text-align:center;">
                    No customers found.
                </td>
            </tr>
        `;
        return;
    }

    tableBody.innerHTML = customers.map(function (customer) {
        const id = getField(customer, "id");
        const displayIndex = getField(customer, "displayIndex");
        const username = getField(customer, "username");
        const name = getField(customer, "name");
        const email = getField(customer, "email");
        const phone = getField(customer, "phone");

        return `
            <tr>
                <td>${escapeHTML(displayIndex ?? id)}</td>
                <td>${escapeHTML(username)}</td>
                <td>${escapeHTML(name)}</td>
                <td>${escapeHTML(email)}</td>
                <td>${escapeHTML(phone)}</td>
                <td class="customer-actions">
                    <button
                        type="button"
                        class="customer-btn customer-btn-primary js-edit-customer"
                        data-id="${escapeHTML(id)}">
                        Edit
                    </button>

                    <button
                        type="button"
                        class="customer-btn customer-btn-secondary js-delete-customer"
                        data-id="${escapeHTML(id)}">
                        Delete
                    </button>
                </td>
            </tr>
        `;
    }).join("");
}


/* =========================================================
   UPDATE STATISTICS
========================================================= */

function updateCustomerStatistics(totalRecords) {
    const matchesElement = document.getElementById("customerMatches");
    const totalElement = document.getElementById("customerTotal");

    if (matchesElement) {
        matchesElement.textContent = String(totalRecords);
    }

    if (totalElement) {
        // When no search is active, totalRecords is the full count.
        // With a search active, preserve the previously displayed
        // overall total rather than replacing it with the filtered count.
        if (!currentSearch) {
            totalElement.textContent = String(totalRecords);
        } else if (totalElement.textContent === "0") {
            totalElement.textContent = String(totalRecords);
        }
    }
}
/* =========================================================
   PAGINATION
   Compact page numbers with Prev / Next controls
========================================================= */

function renderPagination(totalRecords) {
    const pagination = document.getElementById("pagination");
    const pageInfo = document.getElementById("customerPageInfo");

    // LEFT SIDE: PAGE INFORMATION
    if (pageInfo) {
        pageInfo.innerHTML = `
            Page <strong>${currentPage}</strong>
            of <strong>${totalPages}</strong>
        `;
    }

    if (!pagination) {
        return;
    }

    // Do not show navigation when there is only one page.
    // The page information remains visible.
    if (totalRecords <= PAGE_SIZE) {
        pagination.innerHTML = "";
        return;
    }

    // Build a compact list of page numbers.
    const pages = new Set();

    pages.add(1);
    pages.add(totalPages);

    // Show the current page and nearby pages.
    for (
        let page = Math.max(2, currentPage - 1);
        page <= Math.min(totalPages - 1, currentPage + 1);
        page++
    ) {
        pages.add(page);
    }

    const visiblePages = [...pages].sort((a, b) => a - b);

    let pageButtons = "";
    let previousPage = 0;

    visiblePages.forEach(function (page) {

        // Add ellipsis when page numbers are skipped.
        if (previousPage > 0 && page - previousPage > 1) {
            pageButtons += `
                <span
                    class="customer-page-ellipsis"
                    aria-hidden="true">
                    &hellip;
                </span>
            `;
        }

        const isActive = page === currentPage;

        pageButtons += `
            <button
                type="button"
                class="customer-page-btn customer-page-number
                    ${isActive ? "active" : ""}"
                data-page="${page}"
                ${isActive ? 'aria-current="page"' : ""}
                aria-label="Go to page ${page}"
                ${isActive ? "disabled" : ""}>
                ${page}
            </button>
        `;

        previousPage = page;
    });

    pagination.innerHTML = `
        <div class="customer-pagination-controls">

            <button
                type="button"
                class="customer-page-btn customer-prev-btn"
                id="customerPrevPage"
                aria-label="Previous page"
                ${currentPage <= 1 ? "disabled" : ""}>
                &lt; Prev
            </button>

            ${pageButtons}

            <button
                type="button"
                class="customer-page-btn customer-next-btn"
                id="customerNextPage"
                aria-label="Next page"
                ${currentPage >= totalPages ? "disabled" : ""}>
                Next &gt;
            </button>

        </div>
    `;

    // PREVIOUS PAGE
    document.getElementById("customerPrevPage")
        ?.addEventListener("click", function () {
            if (currentPage > 1) {
                currentPage--;
                loadCustomers();
            }
        });

    // NEXT PAGE
    document.getElementById("customerNextPage")
        ?.addEventListener("click", function () {
            if (currentPage < totalPages) {
                currentPage++;
                loadCustomers();
            }
        });

    // NUMBERED PAGE BUTTONS
    pagination.querySelectorAll(
        ".customer-page-number:not(.active)"
    ).forEach(function (button) {

        button.addEventListener("click", function () {
            const selectedPage = Number(button.dataset.page);

            if (
                Number.isInteger(selectedPage) &&
                selectedPage >= 1 &&
                selectedPage <= totalPages &&
                selectedPage !== currentPage
            ) {
                currentPage = selectedPage;
                loadCustomers();
            }
        });

    });
}
/* =========================================================
   ADD CUSTOMER FORM
========================================================= */

function bindAddCustomerForm() {
    const form = document.getElementById("customerForm");

    if (!form) {
        return;
    }

    form.addEventListener("submit", async function (event) {
        event.preventDefault();

        const name = form.elements["name"].value.trim();
        const email = form.elements["email"].value.trim();
        const phone = form.elements["phone"].value.trim();
        const saveButton = document.getElementById("saveBtn");

        if (!name || !email) {
            showMessage(
                "customerFormMessage",
                "Customer name and email are required.",
                "error"
            );
            return;
        }

        if (saveButton) {
            saveButton.disabled = true;
            saveButton.textContent = "Saving...";
        }

        try {
            const result = await callCustomerAPI("save", {
                id: 0,
                name: name,
                email: email,
                phone: phone
            });

            showMessage(
                "customerFormMessage",
                getField(result, "message") || "Customer added successfully.",
                "success"
            );

            form.reset();
            currentPage = 1;

            await loadCustomers();

        } catch (error) {
            console.error("ADD CUSTOMER ERROR:", error);

            if (error.code === "duplicate_email") {
                openEmailModal();
            } else {
                showMessage(
                    "customerFormMessage",
                    error.message || "Unable to add customer.",
                    "error"
                );
            }

        } finally {
            if (saveButton) {
                saveButton.disabled = false;
                saveButton.textContent = "Save Customer";
            }
        }
    });
}


/* =========================================================
   CLEAR ADD CUSTOMER FORM
========================================================= */

function bindResetButton() {
    const resetButton = document.getElementById("resetCustomerForm");

    if (!resetButton) {
        return;
    }

    resetButton.addEventListener("click", function () {
        showMessage("customerFormMessage", "");
    });
}


/* =========================================================
   EDIT CUSTOMER - OPEN MODAL
========================================================= */

async function editCustomer(id) {
    const customerID = Number(id);

    if (!Number.isInteger(customerID) || customerID <= 0) {
        alert("Invalid customer ID.");
        return;
    }

    try {
        const result = await callCustomerAPI("get", {
            id: customerID
        });

        const customer = getField(result, "customer");

        if (!customer) {
            throw new Error("Customer details were not returned by the server.");
        }

        editingCustomerId = customerID;

        document.getElementById("edit_id").value =
            getField(customer, "id") ?? customerID;

        document.getElementById("edit_name").value =
            getField(customer, "name") ?? "";

        document.getElementById("edit_email").value =
            getField(customer, "email") ?? "";

        document.getElementById("edit_phone").value =
            getField(customer, "phone") ?? "";

        showMessage("editFormMessage", "");

        const modal = document.getElementById("editModal");

        if (modal) {
            modal.hidden = false;
        }

    } catch (error) {
        console.error("EDIT CUSTOMER ERROR:", error);
        alert(error.message || "Unable to load customer details.");
    }
}


/* =========================================================
   UPDATE CUSTOMER FORM
========================================================= */

function bindEditCustomerForm() {
    const form = document.getElementById("editCustomerForm");

    if (!form) {
        return;
    }

    form.addEventListener("submit", async function (event) {
        event.preventDefault();

        const id = Number(document.getElementById("edit_id").value);
        const name = document.getElementById("edit_name").value.trim();
        const email = document.getElementById("edit_email").value.trim();
        const phone = document.getElementById("edit_phone").value.trim();
        const updateButton = document.getElementById("updateBtn");

        if (!id || !name || !email) {
            showMessage(
                "editFormMessage",
                "Customer name and email are required.",
                "error"
            );
            return;
        }

        if (updateButton) {
            updateButton.disabled = true;
            updateButton.textContent = "Updating...";
        }

        try {
            const result = await callCustomerAPI("save", {
                id: id,
                name: name,
                email: email,
                phone: phone
            });

            showMessage(
                "editFormMessage",
                getField(result, "message") || "Customer updated successfully.",
                "success"
            );

            closeEditModal();
            await loadCustomers();

        } catch (error) {
            console.error("UPDATE CUSTOMER ERROR:", error);

            if (error.code === "duplicate_email") {
                openEmailModal();
            } else {
                showMessage(
                    "editFormMessage",
                    error.message || "Unable to update customer.",
                    "error"
                );
            }

        } finally {
            if (updateButton) {
                updateButton.disabled = false;
                updateButton.textContent = "Update Customer";
            }
        }
    });
}


/* =========================================================
   DELETE CUSTOMER
========================================================= */

async function deleteCustomer(id) {
    const customerID = Number(id);

    if (!Number.isInteger(customerID) || customerID <= 0) {
        alert("Invalid customer ID.");
        return;
    }

    if (!confirm("Are you sure you want to delete this customer?")) {
        return;
    }

    try {
        const result = await callCustomerAPI("delete", {
            id: customerID
        });

        showMessage(
            "customerListMessage",
            getField(result, "message") || "Customer deleted successfully.",
            "success"
        );

        await loadCustomers();

    } catch (error) {
        console.error("DELETE CUSTOMER ERROR:", error);

        showMessage(
            "customerListMessage",
            error.message || "Unable to delete customer.",
            "error"
        );
    }
}


/* =========================================================
   TABLE ACTION BUTTONS
========================================================= */

function bindCustomerTableActions() {
    const tableBody = getCustomerTableBody();

    if (!tableBody) {
        return;
    }

    tableBody.addEventListener("click", function (event) {
        const editButton = event.target.closest(".js-edit-customer");
        const deleteButton = event.target.closest(".js-delete-customer");

        if (editButton) {
            editCustomer(editButton.dataset.id);
        }

        if (deleteButton) {
            deleteCustomer(deleteButton.dataset.id);
        }
    });
}


/* =========================================================
   EDIT MODAL CONTROLS
========================================================= */

function closeEditModal() {
    const modal = document.getElementById("editModal");

    if (modal) {
        modal.hidden = true;
    }

    const form = document.getElementById("editCustomerForm");

    if (form) {
        form.reset();
    }

    editingCustomerId = 0;
    showMessage("editFormMessage", "");
}


function bindEditModalControls() {
    const closeButton = document.getElementById("cancelEdit");
    const cancelButton = document.getElementById("cancelEditForm");
    const backdrop = document.getElementById("closeEditModal");

    closeButton?.addEventListener("click", closeEditModal);
    cancelButton?.addEventListener("click", closeEditModal);
    backdrop?.addEventListener("click", closeEditModal);

    document.addEventListener("keydown", function (event) {
        if (event.key === "Escape") {
            closeEditModal();
            closeEmailModal();
        }
    });
}


/* =========================================================
   DUPLICATE EMAIL MODAL
========================================================= */

function openEmailModal() {
    const modal = document.getElementById("emailExistsModal");

    if (modal) {
        modal.hidden = false;
    }
}


function closeEmailModal() {
    const modal = document.getElementById("emailExistsModal");

    if (modal) {
        modal.hidden = true;
    }
}


function bindEmailModalControls() {
    document.getElementById("closeEmailPopup")
        ?.addEventListener("click", closeEmailModal);

    document.getElementById("closeEmailPopupButton")
        ?.addEventListener("click", closeEmailModal);

    const modal = document.getElementById("emailExistsModal");

    modal?.querySelector(".customer-modal-backdrop")
        ?.addEventListener("click", closeEmailModal);
}


/* =========================================================
   PDF EXPORT
   Use the router route: fuse=customerspdf
========================================================= */

function bindPdfButton() {
    const pdfButton = document.querySelector(".customer-btn-pdf");

    if (!pdfButton) {
        return;
    }

    pdfButton.addEventListener("click", function (event) {
        event.preventDefault();

        const searchInput = document.getElementById("customerSearch");
        const searchTerm = searchInput
            ? searchInput.value.trim()
            : currentSearch;

        const pdfURL = new URL(
            "/CRM/index.cfm",
            window.location.origin
        );

        pdfURL.searchParams.set("fuse", "customerspdf");

        if (searchTerm) {
            pdfURL.searchParams.set("search", searchTerm);
        }

        window.open(pdfURL.toString(), "_blank");
    });
}