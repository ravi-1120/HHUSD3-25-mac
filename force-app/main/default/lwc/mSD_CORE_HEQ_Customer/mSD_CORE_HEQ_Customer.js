import { LightningElement, track, wire, api } from 'lwc';
import { NavigationMixin } from 'lightning/navigation';

// Custom Label
import HEQ_NoRecordFound from '@salesforce/label/c.MSD_CORE_HEQ_NoRecordFound';
import isInvitedMsg from '@salesforce/label/c.MSD_CORE_HEQ_IsInvitedMsg';
import recordPerPage from '@salesforce/label/c.MSD_CORE_HEQ_RecordPerPage';
import pageOption from '@salesforce/label/c.MSD_CORE_HEQ_PageOption';
import recordsperpage from '@salesforce/label/c.MSD_CORE_HEQ_CustomerPerPage';
import recordperpageoption from '@salesforce/label/c.MSD_CORE_HEQ_CustomerPerPageOptions';
import lastlogin from '@salesforce/label/c.MSD_CORE_HEQ_Last_Login';
import home from '@salesforce/label/c.MSD_CORE_HEQ_Home';
import customers from '@salesforce/label/c.MSD_CORE_HEQ_Customers';
import accountName from '@salesforce/label/c.MSD_CORE_HEQ_Account_name';
import firstName from '@salesforce/label/c.MSD_CORE_HEQ_First_name'
import lastName from '@salesforce/label/c.MSD_CORE_HEQ_Last_name';
import email from '@salesforce/label/c.MSD_CORE_HEQ_Email';
import address from '@salesforce/label/c.MSD_CORE_HEQ_Address';
import lastLoginCustomer from '@salesforce/label/c.MSD_CORE_HEQ_Last_login_customer';
import otherAddresses from '@salesforce/label/c.MSD_CORE_HEQ_Other_addresses';
import selectCustomer from '@salesforce/label/c.MSD_CORE_HEQ_Select_customer';
import firstNameRequired from '@salesforce/label/c.MSD_CORE_HEQ_First_name_required';
import lastNameRequired from '@salesforce/label/c.MSD_CORE_HEQ_Last_name_required';
import invalidEmailFormat from '@salesforce/label/c.MSD_CORE_HEQ_Invalid_email_format';
import remove from '@salesforce/label/c.MSD_CORE_HEQ_Remove';
import noCustomersFound from '@salesforce/label/c.MSD_CORE_HEQ_No_customers_found';
import addRecipient from '@salesforce/label/c.MSD_CORE_HEQ_Add_recipient';
import emailToSelf from '@salesforce/label/c.MSD_CORE_HEQ_Email_to_self';


// Apex class
import getCustomerList from '@salesforce/apex/MSD_CORE_HEQ_CustomerController.getCustomerList';
import sendRegistrationInvite from '@salesforce/apex/MSD_CORE_HEQ_AuthController.sendRegistrationInvite';
import saveRecipients from '@salesforce/apex/MSD_CORE_HEQ_CustomerController.saveRecipients';
import getRecipients from '@salesforce/apex/MSD_CORE_HEQ_CustomerController.getRecipients';
import getUser from '@salesforce/apex/MSD_CORE_HEQ_HeaderController.getuser';

import formfactor from '@salesforce/client/formFactor';

export default class MSD_CORE_HEQ_Customer extends NavigationMixin(LightningElement) {

    @api mainHeader;
    @api isFooterbutton;
    @api isRegisterUserOnly;
    @api footerbtnname;
    @api customertype;
    @api feature;
    @api hideAddRecipient;

    // Pagination
    @track isPagination = true;
    @track totalRecords = 0;
    @track totalPages = 1;
    @track currentPage = 1;
    @track recordsPerPage = recordsperpage;
    @track allRecords = [];
    @track recordsPerPageOptions = [];
    @track newallCustomer = [];
    @track searchCategory = [];
    @track mycustomerlist = [];
    @track newRecipients = [];
    @track searchKey = '';
    @track norecordfound = HEQ_NoRecordFound;
    @track noSearchResults = false;
    @track searchMessage = '';

    //Other Address
    @track showOtherAddress = false;
    @track accountId;
    @track selfPrintAddress = false;

    @track isCustomerEmpty = false;
    @track activeTab = 'register';
    @track filterLayout = false;
    @track unfilterLayout = false;

    @track filteredCustomers = [];
    @track selectedCustomers = [];
    @track registeredCustomers = [];
    @track unregisteredCustomers = [];
    @track paginatedRegisteredCustomers = [];
    @track paginatedUnregisteredCustomers = [];
    @track currentPageRegistered = 1;
    @track totalPagesRegistered = 0;
    @track recordsPerPageRegistered = recordPerPage;
    @track noRegisteredRecords = false;
    @track noUnregisteredRecords = false;
    @track currentPageUnregistered = 1;
    @track totalPagesUnregistered = 0;
    @track recordsPerPageUnregistered = recordPerPage;
    @track isLastPageUnregistered;
    @track isFirstPageUnregistered;
    @track isFirstPageRegistered;
    @track isLastPageRegistered;
    @track selfPrint = false;
    // recordsPerPageOptions = [];
    totalRegisteredRecords = 0;
    totalUnregisteredRecords = 0;
    showSpinner = false;
    repfirstName = '';
    replastName = '';

    //Sorting
    @track accNameSortIcon = 'utility:arrowup';
    @track firstNameSortIcon = 'utility:arrowup';
    @track lastNameSortIcon = 'utility:arrowup';
    @track emailSortIcon = 'utility:arrowup';
    @track dateSortIcon = 'utility:arrowup';
    @track sortAccNameDirection = 'desc';
    @track sortFirstNameDirection = 'desc';
    @track sortLastNameDirection = 'desc';
    @track sortEmailDirection = 'desc';
    @track sotDateDirection = 'desc';

    @api isFooterpadding = false;

    @track isModalOpen = false;
    @track selectedCustomer = {};
    @track nonPrimaryAddresses = [];
    needScroll = false;
    @track mobClassVal = '';


    labels = {
        isInvitedMsg,
        lastlogin,
        home,
        customers,
        accountName,
        firstName,
        lastName,
        email,
        address,
        lastLoginCustomer,
        otherAddresses,
        selectCustomer,
        firstNameRequired,
        lastNameRequired,
        invalidEmailFormat,
        remove,
        noCustomersFound,
        addRecipient,
        emailToSelf
    };

    renderedCallback() {
        if (this.needScroll) {
            console.log('Focus being called');
            const scrollArea = this.template.querySelector('[data-scroll-area]');
            console.log('### scroll height ' + scrollArea.scrollHeight);
            scrollArea.scrollTop = 0;
            this.needScroll = false;
        }
    }
    // ConnectedCallback
    connectedCallback() {
        this.mobClassVal = formfactor == "Small" ? 'filter-container-mobile' : 'filter-container';
        console.log('mobClassVal>>>', this.mobClassVal);
        console.log('hideAddRecipient>>>', this.hideAddRecipient);
        this.fetchCustomers();
        this.getCustomerList();
        if (this.customertype == 'registered') {
            this.filterLayout = true;
        } else if (this.customertype == 'allcustomers') {
            this.unfilterLayout = true;
        } else if (this.customertype == 'registered-unregistered') {
            this.unfilterLayout = true;
        }

        const optionval = pageOption.split(',');

        this.recordsPerPageOptions = recordperpageoption.split(',').map(option => parseInt(option.trim()));

        const paramValue = this.getUrlParamValue(window.location.href, 'Id');
        getUser({ userId: paramValue })
            .then(result => {
                this.userVar = result;
                this.AEEmail = this.userVar.Email || '';
                const firstName = this.userVar.FirstName || '';
                const lastName = this.userVar.LastName || '';
                this.fullName = `${firstName} ${lastName}`.trim();
                console.log("getUser AEEmail==>: " + JSON.stringify(this.AEEmail));
            })
            .catch(error => {
                console.log("getUser error==>: " + JSON.stringify(error));
            });


    }


    /**
 * Utility method to extract parameter values from a URL
 * @param {string} url - The URL to parse
 * @param {string} key - The parameter key to look for
 * @returns {string} The value of the specified parameter
 */

    getUrlParamValue(url, key) {
        return new URL(url).searchParams.get(key);
    }

    /**
 * Getter that determines the footer container CSS class based on padding preference
 * @returns {string} CSS class name for footer container
 */

    get footerContainerClass() {
        return this.isFooterpadding ? 'no-padding' : 'footer-container';
    }


    /**
     * Fetches customer data from the server and transforms it to the required format
     * Maps custom field names to standard field names and handles default values
     */

    fetchCustomers() {
        getRecipients()
            .then(result => {
                this.newCustomers = result.map(customer => {
                    // Create a new object to avoid mutating the original
                    const transformedCustomer = { ...customer };

                    // If MSD_CORE_HEQ_FirstName__c exists, use it as FirstName
                    if (transformedCustomer.MSD_CORE_HEQ_FirstName__c) {
                        transformedCustomer.AccountName = 'N/A';
                        transformedCustomer.FirstName = transformedCustomer.MSD_CORE_HEQ_FirstName__c;
                        transformedCustomer.LastName = transformedCustomer.MSD_CORE_HEQ_LastName__c;
                        transformedCustomer.Email = transformedCustomer.MSD_CORE_HEQ_Email__c;
                    }
                    return transformedCustomer;
                });

                this.newallCustomer = this.newCustomers;
                console.log('Fetched Customers:', this.newCustomers);
            })
            .catch(error => {
                console.error('Error fetching customers:', error);
            });
    }
    /**
     * Getter that checks if both filter layouts are false
     * @returns {boolean} True if both filterLayout and unfilterLayout are false
     */
    get isBothFalse() {
        return !this.filterLayout && !this.unfilterLayout;
    }
    /**
     * Handles click event for viewing other addresses
     * Sets the selected customer and displays the other addresses modal
     * @param {Event} event - The click event object
     */
    handleOtherAddressesClick(event) {
        const customerId = event.currentTarget.dataset.id;
        this.accountId = customerId;
        const selectedCustomer = this.mycustomerlist.find(customer => customer.Id === customerId);
        this.showOtherAddress = true;
    }
    /**
     * Closes the modal dialog and resets selected customer data
     */
    closeModal() {
        this.isModalOpen = false;
        this.selectedCustomer = {};
        this.nonPrimaryAddresses = [];
    }
    /**
     * Handles the save action and closes the modal
     */
    handleSave() {
        this.isModalOpen = false;
    }

    /**
     * Retrieves the customer list from the server
     * Updates the component state with the fetched data and handles pagination
     */

    getCustomerList() {
        this.showSpinner = true;
        getCustomerList()
            .then(result => {
                console.log('result----->', result);
                if (result.length == 0) {
                    this.isCustomerEmpty = true;
                } else {
                    this.isCustomerEmpty = false;
                }
                this.mycustomerlist = result;

                console.log('this.mycustomerlist------->' + JSON.stringify(this.mycustomerlist));

                this.allRecords = result;
                this.filterAndPaginateCustomers();
                this.updatePagination();
                this.showSpinner = false;
            })
            .catch(error => {
                console.error('Error fetching customer list:', error);
            });
    }

    /**
     * Filters and paginates customer data based on search criteria and customer type
     * Handles registered, unregistered, and new customers separately
     */

    filterAndPaginateCustomers() {
        const searchKeyLower = this.searchKey.toLowerCase();

        this.allRecords = this.mycustomerlist.filter(customer =>
            (customer.FirstName && customer.FirstName.toLowerCase().includes(searchKeyLower)) ||
            (customer.LastName && customer.LastName.toLowerCase().includes(searchKeyLower)) ||
            (customer.Email && customer.Email.toLowerCase().includes(searchKeyLower)) ||
            ((customer.AccountName || 'N/A').toLowerCase().includes(searchKeyLower))
        );



        this.filteredCustomers = this.mycustomerlist.filter(customer =>
            (customer.FirstName && customer.FirstName.toLowerCase().includes(searchKeyLower)) ||
            (customer.LastName && customer.LastName.toLowerCase().includes(searchKeyLower)) ||
            (customer.Email && customer.Email.toLowerCase().includes(searchKeyLower)) ||
            ((customer.AccountName || 'N/A').toLowerCase().includes(searchKeyLower))
        );

        console.log('this.filteredCustomers---->for AddressCount--->' + JSON.stringify(this.filteredCustomers));



        this.newCustomers = this.newallCustomer.filter(customer =>
            (customer.FirstName && customer.FirstName.toLowerCase().includes(searchKeyLower)) ||
            (customer.LastName && customer.LastName.toLowerCase().includes(searchKeyLower)) ||
            (customer.Email && customer.Email.toLowerCase().includes(searchKeyLower))
        );

        if (this.filterLayout) {
            this.registeredCustomers = this.mycustomerlist
                .filter(customer => customer.IsRegister)
                .filter(customer =>
                    (customer.FirstName && customer.FirstName.toLowerCase().includes(searchKeyLower)) ||
                    (customer.LastName && customer.LastName.toLowerCase().includes(searchKeyLower)) ||
                    ((customer.AccountName || 'N/A').toLowerCase().includes(searchKeyLower))
                );
        } else {
            this.registeredCustomers = this.mycustomerlist
                .filter(customer => customer.IsRegister)
                .filter(customer =>
                    (customer.FirstName && customer.FirstName.toLowerCase().includes(searchKeyLower)) ||
                    (customer.LastName && customer.LastName.toLowerCase().includes(searchKeyLower)) ||
                    (customer.Email && customer.Email.toLowerCase().includes(searchKeyLower)) ||
                    ((customer.AccountName || 'N/A').toLowerCase().includes(searchKeyLower))
                );
        }

        this.unregisteredCustomers = this.mycustomerlist
            .filter(customer => !customer.IsRegister)
            .filter(customer =>
                (customer.FirstName && customer.FirstName.toLowerCase().includes(searchKeyLower)) ||
                (customer.LastName && customer.LastName.toLowerCase().includes(searchKeyLower)) ||
                (customer.Email && customer.Email.toLowerCase().includes(searchKeyLower)) ||
                ((customer.AccountName || 'N/A').toLowerCase().includes(searchKeyLower))
            );



        if (this.customertype === 'allcustomers') {
            this.allCustomers = [...this.registeredCustomers, ...this.unregisteredCustomers, ...this.newCustomers];
            if (this.allCustomers.length == 0) {
                this.isCustomerEmpty = true;
            } else {
                this.isCustomerEmpty = false;
            }
        } else if (this.customertype === 'registered-unregistered') {
            this.allCustomers = [...this.registeredCustomers, ...this.unregisteredCustomers];
            if (this.allCustomers.length == 0) {
                this.isCustomerEmpty = true;
            } else {
                this.isCustomerEmpty = false;
            }
        } else if (this.customertype === 'registered') {
            this.allCustomers = [...this.registeredCustomers, ...this.unregisteredCustomers];
            if (this.allCustomers.length == 0) {
                this.isCustomerEmpty = true;
            } else {
                this.isCustomerEmpty = false;
            }
        }else {
            this.allCustomers = [...this.registeredCustomers, ...this.unregisteredCustomers];
            if (this.allCustomers.length == 0) {
                this.isCustomerEmpty = true;
            } else {
                this.isCustomerEmpty = false;
            }
        } 
        console.log('this.registeredCustomers>>>' + JSON.stringify(this.registeredCustomers));
        console.log('this.allCustomers>>>' + JSON.stringify(this.allCustomers));

        this.totalRegisteredRecords = this.registeredCustomers.length;
        this.totalUnregisteredRecords = this.unregisteredCustomers.length;

        // this.noRegisteredRecords = this.registeredCustomers.length === 0;
        this.noRegisteredRecords = this.allCustomers.length === 0;
        this.noUnregisteredRecords = this.unregisteredCustomers.length === 0;
        this.noRecordsFound = this.noRegisteredRecords && this.noUnregisteredRecords;

        this.totalRecords = this.filteredCustomers.length;

        if (this.searchKey && this.totalRecords === 0) {
            this.noSearchResults = true;
            this.searchMessage = 'No search results found';
        } else {
            this.noSearchResults = false;
            this.searchMessage = '';
        }
    }
    /**
     * Navigates to the home page using the Navigation Mixin
     */

    redirectToHome() {
        this[NavigationMixin.Navigate]({
            type: 'standard__webPage',
            attributes: {
                url: '/home'
            }
        });
    }
    /**
     * Calculates pagination for both registered and unregistered customers
     * Updates page indicators and navigation states
     */

    calculatePagination() {
        this.totalPagesRegistered = Math.ceil(this.totalRegisteredRecords / parseInt(this.recordsPerPageRegistered));
        this.updatePaginatedRegisteredCustomers();

        this.totalPagesUnregistered = Math.ceil(this.totalUnregisteredRecords / parseInt(this.recordsPerPageUnregistered));
        this.updatePaginatedUnregisteredCustomers();
        console.log('>>>this.currentPageUnregistered>>>' + this.currentPageUnregistered);
        console.log('>>>this.totalPagesUnregistered>>>' + this.totalPagesUnregistered);
        if (this.currentPageRegistered == 1) {
            this.isFirstPageRegistered = true;
            this.isLastPageRegistered = false;
        } else {
            if (this.currentPageRegistered == this.totalPagesRegistered) {
                this.isLastPageRegistered = true;
                this.isFirstPageRegistered = false;
            } else {
                this.isLastPageRegistered = false;
            }
        }
        if (this.totalPagesRegistered == 1 || this.totalPagesRegistered == 0) {
            this.isLastPageRegistered = true;
        }
        if (this.currentPageUnregistered == 1) {
            this.isFirstPageUnregistered = true;
            this.isLastPageUnregistered = false;
        } else {
            if (this.currentPageUnregistered == this.totalPagesUnregistered) {
                this.isLastPageUnregistered = true;
                this.isFirstPageUnregistered = false;
            } else {
                this.isLastPageUnregistered = false;
            }
        }
        if (this.totalPagesUnregistered == 1 || this.totalPagesUnregistered == 0) {
            this.isLastPageUnregistered = true;
        }
    }
    /**
     * Updates the paginated list of registered customers based on current page
     * Handles empty state for registered customers
     */

    updatePaginatedRegisteredCustomers() {
        const startIdx = (this.currentPageRegistered - 1) * parseInt(this.recordsPerPageRegistered);
        const endIdx = startIdx + parseInt(this.recordsPerPageRegistered);
        this.paginatedRegisteredCustomers = this.registeredCustomers.slice(startIdx, endIdx);
        this.noRegisteredRecords = this.paginatedRegisteredCustomers.length === 0;
    }
    /**
     * Updates the paginated list of unregistered customers based on current page
     * Handles empty state for unregistered customers
     */

    updatePaginatedUnregisteredCustomers() {
        const startIdx = (this.currentPageUnregistered - 1) * parseInt(this.recordsPerPageUnregistered);
        const endIdx = startIdx + parseInt(this.recordsPerPageUnregistered);
        this.paginatedUnregisteredCustomers = this.unregisteredCustomers.slice(startIdx, endIdx);
        this.noUnregisteredRecords = this.paginatedUnregisteredCustomers.length === 0;
    }
    /**
     * Adds a new recipient to the list with default empty values
     * Generates a unique ID for the new recipient
     */

    addRecipient() {
        const newRecipient = {
            Id: Math.random().toString(36).substring(2, 11),
            FirstName: '',
            LastName: '',
            Email: '',
            LastLoginDate: null,
            IsNew: true,
            self: false
        };

        this.newRecipients = [...this.newRecipients, newRecipient];
        console.log('newRecipients', JSON.stringify(this.newRecipients));
        this.needScroll = true;
    }

    handleKeyDown(event) {
        if (event.key === 'Enter') {
            this.addRecipient();
            this.needScroll = true;
        }
    }

    handleClose(event) {
        if (event.key === 'Enter') {
            this.closeCustomerModel();
        }
    }

    handleremoveRecipient(event) {
        if (event.key === 'Enter') {
            this.removeRecipient(event);
        }
    }

    handlekeydowncheck(event) {
        console.log('Key pressed:', event.key);
        if (event.key === 'Enter') {
            this.handleCheck(event);
            let checkbox = event.target.checked;
        }
    }

    handleCheckboxkeydown(event) {
        console.log('Key pressed:', event.key);
        if (event.key === 'Enter') {
            let checkbox = event.target.checked;
            let { firstname, lastname, email, isregister, accid } = event.currentTarget.dataset;

            console.log('Account Id>>>' + accid);

            if (checkbox) {
                this.selectedCustomers.push({
                    id: event.target.value,
                    name: firstname + ' ' + lastname,
                    email: email,
                    isregister: isregister,
                    accountId: accid
                });
            } else {
                this.selectedCustomers = this.selectedCustomers.filter(customer => customer.id !== event.target.value);
            }

            console.log('Account selectedCustomers>>>' + JSON.stringify(this.selectedCustomer));
        }
    }

    /**
     * Removes a recipient from the list based on their ID
     * @param {Event} event - The event containing the recipient's ID to remove
     */

    removeRecipient(event) {
        const recipientId = event.target.dataset.id;
        console.log('Removing recipient with ID:', recipientId);

        // Check each recipient's ID
        this.newRecipients.forEach(recipient => {
            console.log('Current recipient ID:', recipient.Id);
        });

        this.newRecipients = this.newRecipients.filter(recipient => recipient.Id !== recipientId);
        console.log('Remaining recipients:', this.newRecipients);
    }

    /**
     * Handles changes to recipient information fields
     * Performs validation on FirstName, LastName, and Email
     * @param {Event} event - The input change event
     */

    handleRecipient(event) {
        const field = event.target.name;
        const fieldVal = event.target.value;
        const recipientId = event.target.dataset.id;
        let name;
        let email;
        let self;

        if (field === 'FirstName') {
            this.repfirstName = fieldVal;
        } else if (field === 'LastName') {
            this.replastName = fieldVal;
        } else if (field === 'Email') {
            email = fieldVal;
        }

        name = `${this.repfirstName || ''} ${this.replastName || ''}`.trim();

        const index = this.selectedCustomers.findIndex(c => c.cid === recipientId);
        
        if (index !== -1) {
            var customer = this.selectedCustomers[index];
            if (name) customer.name = name;
            if (email) customer.email = email;
            if (self !== undefined) customer.self = self;
        } else {
            this.selectedCustomers.push({
                cid: recipientId,
                name,
                email: email || '',
                self: false
            });
        }
        this.newRecipients = this.newRecipients.map(recipient => {
            if (recipient.Id === recipientId) {
                recipient[field] = event.target.value;

                if (field === 'FirstName') {
                    recipient.firstNameError = !recipient.FirstName;
                } else if (field === 'LastName') {
                    recipient.lastNameError = !recipient.LastName;
                } else if (field === 'Email') {

                    if (recipient.Email) {
                        const emailPattern = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;
                        recipient.emailError = !emailPattern.test(recipient.Email);
                    } else {
                        recipient.emailError = true;
                    }
                }
            }
            return recipient;
        });
    }

    /**
     * Handles search input changes and updates filtered results
     * @param {Event} event - The search input change event
     */

    handlesearch(event) {
        this.searchKey = event.target.value;
        this.filterAndPaginateCustomers();
    }

    /**
     * Closes the customer model and dispatches an event
     */

    closeCustomerModel() {
        let closeModel = new CustomEvent('closemodel', { detail: true });
        this.dispatchEvent(closeModel);
    }
    /**
     * Handles search key changes and updates pagination
     * @param {Event} event - The search input change event
     */

    handleSearchKeyChange(event) {
        this.searchKey = event.target.value;
        this.currentPage = 1;
        this.filterAndPaginateCustomers();
        this.updatePagination();
    }
    /**
     * Navigates to the previous page for registered customers
     * Updates pagination state and navigation buttons
     */

    handlePreviousPageRegistered() {
        if (this.currentPageRegistered > 1) {
            this.currentPageRegistered -= 1;
            this.updatePaginatedRegisteredCustomers();
        }
        if (this.currentPageRegistered == 1) {
            this.isFirstPageRegistered = true;
            this.isLastPageRegistered = false;
        } else {
            this.isFirstPageRegistered = false;
        }
        if (this.currentPageRegistered == this.totalPagesRegistered) {
            this.isLastPageRegistered = true;
            this.isFirstPageRegistered = false;
        } else {
            this.isLastPageRegistered = false;
        }
    }
    /**
     * Navigates to the next page for registered customers
     * Updates pagination state and navigation buttons
     */

    handleNextPageRegistered() {
        if (this.currentPageRegistered < this.totalPagesRegistered) {
            this.currentPageRegistered += 1;
            this.updatePaginatedRegisteredCustomers();
        }
        if (this.currentPageRegistered == 1) {
            this.isFirstPageRegistered = true;
            this.isLastPageRegistered = false;
        } else {
            this.isFirstPageRegistered = false;
        }
        if (this.currentPageRegistered == this.totalPagesRegistered) {
            this.isLastPageRegistered = true;
            this.isFirstPageRegistered = false;
        } else {
            this.isLastPageRegistered = false;
        }
    }
    /**
     * Handles page number selection for registered customers
     * @param {Event} event - The page selection event
     */

    handlePageChangeRegistered(event) {
        const pageNumber = parseInt(event.target.dataset.id, 10);
        this.currentPageRegistered = pageNumber;
        this.updatePaginatedRegisteredCustomers();
    }
    /**
     * Updates the number of records shown per page for registered customers
     * @param {Event} event - The records per page change event
     */

    handleRecordsPerPageRegisteredChange(event) {
        this.recordsPerPageRegistered = event.target.value, 10;
        this.currentPageRegistered = 1;
        this.calculatePagination();
    }
    /**
     * Navigates to the previous page for unregistered customers
     * Updates pagination state and navigation buttons
     */

    handlePreviousPageUnregistered() {
        if (this.currentPageUnregistered > 1) {
            this.currentPageUnregistered -= 1;
            this.updatePaginatedUnregisteredCustomers();
        }
        if (this.currentPageUnregistered == 1) {
            this.isFirstPageUnregistered = true;
            this.isLastPageUnregistered = false;
        } else {
            this.isFirstPageUnregistered = false;
        }
        if (this.currentPageUnregistered == this.totalPagesUnregistered) {
            this.isLastPageUnregistered = true;
            this.isFirstPageUnregistered = false;
        } else {
            this.isLastPageUnregistered = false;
        }
    }
    /**
     * Navigates to the next page for unregistered customers
     * Updates pagination state and navigation buttons
     */

    handleNextPageUnregistered() {
        if (this.currentPageUnregistered < this.totalPagesUnregistered) {
            this.currentPageUnregistered += 1;
            this.updatePaginatedUnregisteredCustomers();
        }
        if (this.currentPageUnregistered == 1) {
            this.isFirstPageUnregistered = true;
            this.isLastPageUnregistered = false;
        } else {
            this.isFirstPageUnregistered = false;
        }
        if (this.currentPageUnregistered == this.totalPagesUnregistered) {
            this.isLastPageUnregistered = true;
            this.isFirstPageUnregistered = false;
        } else {
            this.isLastPageUnregistered = false;
        }
    }
    /**
     * Handles page number selection for unregistered customers
     * @param {Event} event - The page selection event
     */

    handlePageChangeUnregistered(event) {
        const pageNumber = parseInt(event.target.dataset.id, 10);
        this.currentPageUnregistered = pageNumber;
        this.updatePaginatedUnregisteredCustomers();
    }
    /**
     * Updates the number of records shown per page for unregistered customers
     * @param {Event} event - The records per page change event
     */

    handleRecordsPerPageUnregisteredChange(event) {
        this.recordsPerPageUnregistered = event.target.value, 10;
        this.currentPageUnregistered = 1;
        this.calculatePagination();
    }
    /**
     * Handles tab switching between registered and unregistered customers
     * Resets search and updates filtered results
     * @param {Event} event - The tab click event
     */

    handleTabClick(event) {
        this.activeTab = event.target.dataset.tab;
        this.searchKey = '';
        this.filterAndPaginateCustomers();
    }
    /**
     * Returns the CSS class for the register tab based on active state
     * @returns {string} CSS class name for register tab
     */

    get registerTabClass() {
        return `tab-button ${this.activeTab === 'register' ? 'active' : ''}`;
    }
    /**
     * Returns the CSS class for the unregister tab based on active state
     * @returns {string} CSS class name for unregister tab
     */
    get unregisterTabClass() {
        return `tab-button ${this.activeTab === 'unregister' ? 'active' : ''}`;
    }
    /**
     * Checks if register tab is active
     * @returns {boolean} True if register tab is active
     */

    get isRegisterActive() {
        return this.activeTab === 'register';
    }
    /**
     * Checks if unregister tab is active
     * @returns {boolean} True if unregister tab is active
     */
    get isUnregisterActive() {
        return this.activeTab === 'unregister';
    }
    /**
     * Sends registration invite to a customer
     * Updates UI state and shows success/error toast
     * @param {Event} event - The send invite event
     */

    sendInvite(event) {
        this.showSpinner = true;
        let accId = event.currentTarget.dataset.id;
        console.log('accountId ' + accId);
        sendRegistrationInvite({ accountId: accId })
            .then(result => {
                if (result == 'Success') {
                    this.template.querySelector('c-custom-toast').showToast('success', this.labels.isInvitedMsg);
                    this.mycustomerlist = this.mycustomerlist.map(record => {
                        if (record.Id === accId && record.isInvited === false) {
                            return { ...record, isInvited: true };
                        }
                        return record;
                    });
                    this.filterAndPaginateCustomers();
                    console.log('Success' + JSON.stringify(this.paginatedUnregisteredCustomers));
                } else {
                    console.error('Error ' + JSON.stringify(result));
                }
                this.showSpinner = false;
            })
            .catch(error => {
                this.showSpinner = false;
                console.error('Error sendRegistrationInvite:', error);
            });
    }
    /**
     * Handles share button click
     * Validates recipient data and saves new recipients
     * Dispatches event with selected customer data
     */

    handleShareClick() {
        let hasErrors = false;

        this.newRecipients = this.newRecipients.map(recipient => {
            recipient.firstNameError = false;
            recipient.lastNameError = false;

            // Check for validation
            if (!recipient.FirstName) {
                recipient.firstNameError = true;
                hasErrors = true;
            }
            if (!recipient.LastName) {
                recipient.lastNameError = true;
                hasErrors = true;
            }
            if (!recipient.Email) {
                recipient.emailError = true;
                hasErrors = true;
            }

            return recipient;
        });

        if (hasErrors) {
            return;
        }

        // Proceed with saving recipients if validation passes
        if (this.newRecipients && this.newRecipients.length > 0) {
            const recipientsToSave = this.newRecipients.map(recipient => ({
                MSD_CORE_HEQ_FirstName__c: recipient.FirstName || '',
                MSD_CORE_HEQ_LastName__c: recipient.LastName || '',
                MSD_CORE_HEQ_Email__c: recipient.Email || ''
            }));

            saveRecipients({ recipients: recipientsToSave })
                .then(() => {
                    console.log('Recipients saved successfully');
                })
                .catch(error => {
                    console.error('Error saving recipients: ', error);
                });
        }

        //this.selectedCustomers = this.selectedCustomers.map(({ cid, ...rest }) => rest);
        //console.log(' this.selectedCustomers>>', JSON.stringify( this.selectedCustomers));
        const allSelectedCustomers = [...this.selectedCustomers];
        //console.log('allSelectedCustomers>>', JSON.stringify(allSelectedCustomers));
        let shareclick = new CustomEvent('sharecustomerdata', { detail: { data: allSelectedCustomers, feature: this.feature, selfprint: this.selfPrint } });
        this.dispatchEvent(shareclick);
    }
    /**
     * Handles changes to the email to self checkbox
     * Updates selected customers list based on checkbox state
     * @param {Event} event - The checkbox change event
     */
    emailToSelfCheckboxChange(event) {
        this.emailToSelf = event.target.checked;

        // If checked, ensure to add self to the list if no other customer is selected
        if (this.emailToSelf) {
            const selfEmailExists = this.selectedCustomers.some(customer => customer.id === 'self');
            if (!selfEmailExists) {
                this.selectedCustomers.push({
                    name: this.fullName,
                    email: this.AEEmail,
                    self: true
                    // isAccountExe: isAccountExe
                });
            }
        } else {
            this.selectedCustomers = this.selectedCustomers.filter(customer => customer.id !== 'self');
        }

    }

    /**
     * Handles customer selection checkbox changes
     * Updates selected customers list with customer details
     * @param {Event} event - The checkbox change event
     */
    handleCheckbox(event) {


        let checkbox = event.target.checked;
        let { firstname, lastname, email, isregister, accid } = event.currentTarget.dataset;

        console.log('Account Id>>>' + accid);

        if (checkbox) {
            this.selectedCustomers.push({
                id: event.target.value,
                name: firstname + ' ' + lastname,
                email: email,
                isregister: isregister,
                accountId: accid,
                self: false
            });
        } else {
            this.selectedCustomers = this.selectedCustomers.filter(customer => customer.id !== event.target.value);
        }

        console.log('Account selectedCustomers>>>' + JSON.stringify(this.selectedCustomer));
    }
    /**
     * Handles recipient checkbox changes
     * Updates selected customers list with recipient details
     * @param {Event} event - The checkbox change event
     */
    handleCheck(event) {

        let checkbox = event.target.checked;
        let { firstname, lastname, email } = event.currentTarget.dataset;

        if (checkbox) {
            this.selectedCustomers.push({
                name: firstname + ' ' + lastname,
                email: email,
                self: false
            });
        } else {
            this.selectedCustomers = this.selectedCustomers.filter(customer => customer.email !== email);
        }
    }
    /**
     * Handles self-print checkbox changes
     * Updates self-print flag based on checkbox state
     * @param {Event} event - The checkbox change event
     */
    handleSelfPrint(event) {
        let checkbox = event.target.checked;
        if (checkbox) {
            this.selfPrint = true;
        } else {
            this.selfPrint = false;
        }
    }

    handleCloseOtherAddress() {
        this.showOtherAddress = false;
    }
    /**
     * Refreshes the address list
     * Updates customer list and hides other address modal
     */
    handleAddressRefresh() {
        this.showSpinner = true;
        this.getCustomerList();
        this.showOtherAddress = false;
        this.showSpinner = false;
    }

    showCancelModal() {
        let closeModel = new CustomEvent('closemodel', { detail: true });
        this.dispatchEvent(closeModel);
    }

    //Pagination
    resetVariableValue() {
        this.totalRecords = 0;
        this.totalPages = 1;
        this.currentPage = 1;
    }

    // Pagination
    updatePagination() {

        this.totalRecords = this.allRecords.length;
        console.log('this.totalRecords----->' + JSON.stringify(this.totalRecords));
        if (this.totalRecords > 0) {
            this.isPagination = true;
        }
        this.totalPages = Math.ceil(this.allRecords.length / parseInt(this.recordsPerPage));
        console.log('this.totalPages>>' + JSON.stringify(this.totalPages));

        const startIndex = (this.currentPage - 1) * parseInt(this.recordsPerPage);
        const endIndex = startIndex + parseInt(this.recordsPerPage);
        this.paginatedTopics = this.allRecords.slice(startIndex, endIndex);
        this.filteredCustomers = this.paginatedTopics;
        console.log('this.filteredCustomers>>>' + JSON.stringify(this.filteredCustomers));
        console.log('this.filteredCustomers>>>' + JSON.stringify(this.filteredCustomers.length));
        // Sync 2 Pagination Components
        let pagination = this.template.querySelectorAll('c-m-s-d_-c-o-r-e_-h-e-q_-pagination');
        for (let index = 0; index < pagination.length; index++) {
            pagination[index].updatecurrentpage(this.currentPage, this.totalRecords, this.totalPages);
        }
    }

    handlePageOptionChange(event) {
        this.currentPage = 1;
        this.recordsPerPage = event.detail.recordsPerPage;
        this.totalPages = Math.ceil(this.allRecords.length / parseInt(this.recordsPerPage));
        this.updatePagination();
    }

    handlePageChange(event) {
        this.currentPage = event.detail.currentPage;
        this.recordsPerPage = event.detail.recordsPerPage;
        this.totalPages = Math.ceil(this.allRecords.length / parseInt(this.recordsPerPage));
        this.updatePagination();
    }

    //Sorting
    // handleSort(event) {
    //     const field = event.currentTarget.dataset.field;
    //     this.handlesorting(field);
    // }

    // handleSortdown(event) {
    //     const field = event.currentTarget.dataset.field;
    //     if (event.keyCode === 13) {
    //         this.handlesorting(field);
    //     }
    // }

    // handlesorting(field) {
    //     let sortorder;
    //     if (field == 'accountName') {
    //         this.sortAccNameDirection = (this.sortAccNameDirection == 'asc') ? 'desc' : 'asc';
    //         sortorder = this.sortAccNameDirection;
    //     } else if (field == 'firstName') {
    //         this.sortFirstNameDirection = (this.sortFirstNameDirection == 'asc') ? 'desc' : 'asc';
    //         sortorder = this.sortFirstNameDirection;
    //     } else if (field == 'lastName') {
    //         this.sortLastNameDirection = (this.sortLastNameDirection == 'desc') ? 'asc' : 'desc';
    //         sortorder = this.sortLastNameDirection;
    //         console.log('sortorderSharedby----->' + JSON.stringify(sortorder));
    //     } else if (field == 'emailId') {
    //         this.sortEmailDirection = (this.sortEmailDirection == 'asc') ? 'desc' : 'asc';
    //         sortorder = this.sortEmailDirection;
    //         console.log('sortordername----->' + JSON.stringify(sortorder));
    //     }
    //     this.sortRecords(field, sortorder);
    //     this.getSortIcon(field, sortorder);
    //     this.updatePagination();
    // }

    // sortRecords(field, order) {
    //     this.filteredCustomers.sort((a, b) => {
    //         let valueA;
    //         let valueB;

    //         if (field === 'accountName') {
    //             valueA = a.AccountName;
    //             valueB = b.AccountName;
    //         } else if (field === 'firstName') {
    //             valueA = a.FirstName;
    //             valueB = b.FirstName;
    //         } else if (field === 'lastName') {
    //             valueA = a.LastName;
    //             valueB = b.LastName;
    //         } else if (field === 'emailId') {
    //             valueA = a.Email;
    //             valueB = b.Email;
    //         }

    //         // if (field === 'name' || field === 'sharedby') {
    //         //     if (order === 'asc') {
    //         //         return valueA > valueB ? 1 : valueA < valueB ? -1 : 0;
    //         //     } else if (order === 'dsc') {
    //         //         return valueA < valueB ? 1 : valueA > valueB ? -1 : 0;
    //         //     }
    //         // }

    //         if (order === 'asc') {
    //             return valueB - valueA;
    //         } else if (order === 'desc') {
    //             return valueA - valueB;
    //         } else {
    //             return 0;
    //         }
    //     });
    // }

    // getSortIcon(field, order) {
    //     if (field == 'accountName') {
    //         this.accNameSortIcon = order === 'desc' ? 'utility:arrowup' : 'utility:arrowdown';
    //     } else if (field == 'firstName') {
    //         this.firstNameSortIcon = order === 'desc' ? 'utility:arrowup' : 'utility:arrowdown';
    //     } else if (field == 'lastName') {
    //         this.lastNameSortIcon = order === 'desc' ? 'utility:arrowup' : 'utility:arrowdown';
    //     } else if (field == 'emailId') {
    //         this.emailSortIcon = order === 'desc' ? 'utility:arrowup' : 'utility:arrowdown';
    //     }
    // }

    // Sorting
    handleSort(event) {
        const field = event.currentTarget.dataset.field;
        this.handleSorting(field);
    }

    handleSortDown(event) {
        const field = event.currentTarget.dataset.field;
        if (event.key === 'Enter') {
            this.handleSorting(field);
        }
    }

    toggleSortDirection(currentDirection) {
        return currentDirection === 'desc' ? 'asc' : 'desc';
    }

    handleSorting(field) {
        const directionFields = {
            accountName: 'sortAccNameDirection',
            firstName: 'sortFirstNameDirection',
            lastName: 'sortLastNameDirection',
            emailId: 'sortEmailDirection',
            lastLoginDate: 'sotDateDirection'
        };

        const directionProp = directionFields[field];
        if (!directionProp) return;

        this[directionProp] = this.toggleSortDirection(this[directionProp]);
        const sortOrder = this[directionProp];

        this.sortRecords(field, sortOrder);
        this.setSortIcon(field, sortOrder);
        //this.updatePagination();
    }

    sortRecords(field, order) {
        const sorted = [...this.filteredCustomers].sort((a, b) => {
            let valueA = '';
            let valueB = '';

            switch (field) {
                case 'accountName':
                    valueA = a.AccountName || '';
                    valueB = b.AccountName || '';
                    return this.compareStrings(valueA, valueB, order);
                case 'firstName':
                    valueA = a.FirstName || '';
                    valueB = b.FirstName || '';
                    return this.compareStrings(valueA, valueB, order);
                case 'lastName':
                    valueA = a.LastName || '';
                    valueB = b.LastName || '';
                    return this.compareStrings(valueA, valueB, order);
                case 'emailId':
                    valueA = a.Email || '';
                    valueB = b.Email || '';
                    return this.compareStrings(valueA, valueB, order);
                case 'lastLoginDate':
                    valueA = this.parseDateString(a.CreatedDate);
                    valueB = this.parseDateString(b.CreatedDate);
                    return this.compareDates(valueA, valueB, order);
                default:
                    return 0;
            }
        });
        this.filteredCustomers = sorted;
        console.log('Filtered Sorted>>>' + JSON.stringify(this.filteredCustomers));
    }

    parseDateString(str) {
        if (!str || str.trim() === '') return null;
    
        try {
            const [datePart, timePart, meridiem] = str.split(/\s+/);
            const [month, day, year] = datePart.split('/');
            let [hour, minute] = timePart.split(':');
    
            hour = parseInt(hour, 10);
            minute = parseInt(minute, 10);
    
            if (meridiem === 'PM' && hour !== 12) hour += 12;
            if (meridiem === 'AM' && hour === 12) hour = 0;
    
            return new Date(year, month - 1, day, hour, minute);
        } catch (e) {
            console.warn('Invalid date string:', str);
            return null;
        }
    }

    compareStrings(a, b, order) {
        const isANull = !a || a.trim() === '';
        const isBNull = !b || b.trim() === '';
    
        if (isANull && isBNull) return 0;
    
        if (isANull) return order === 'asc' ? -1 : 1;
        if (isBNull) return order === 'asc' ? 1 : -1;
    
        if (order === 'asc') {
            return a.toLowerCase().localeCompare(b.toLowerCase());
        } else {
            return b.toLowerCase().localeCompare(a.toLowerCase());
        }
    }

    compareDates(a, b, order) {
        if (!a && !b) return 0;
        if (!a) return order === 'asc' ? -1 : 1;
        if (!b) return order === 'asc' ? 1 : -1;
    
        return order === 'asc' ? a - b : b - a;
    }

    setSortIcon(field, order) {
        const icon = order === 'desc' ? 'utility:arrowup' : 'utility:arrowdown';

        const iconFields = {
            accountName: 'accNameSortIcon',
            firstName: 'firstNameSortIcon',
            lastName: 'lastNameSortIcon',
            emailId: 'emailSortIcon',
            lastLoginDate: 'dateSortIcon'
        };

        const iconProp = iconFields[field];
        if (iconProp) {
            this[iconProp] = icon;
        }
    }

}