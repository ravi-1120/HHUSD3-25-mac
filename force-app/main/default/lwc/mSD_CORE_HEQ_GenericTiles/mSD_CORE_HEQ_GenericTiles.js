import { api, LightningElement, track } from 'lwc';
import { NavigationMixin } from 'lightning/navigation';
import USER_ID from '@salesforce/user/Id';

// Apex Method
import getCollectionList from '@salesforce/apex/MSD_CORE_HEQ_CollectionController.getCollectionList';
import addResourceToCollection from '@salesforce/apex/MSD_CORE_HEQ_CollectionController.addResourceToCollection';
import getUserProfileName from '@salesforce/apex/MSD_CORE_HEQ_HeaderController.getUserProfileName';
import getUser from '@salesforce/apex/MSD_CORE_HEQ_HeaderController.getuser';
import saveDownloadHistory from '@salesforce/apex/MSD_CORE_HEQ_DownloadHistory.saveDownloadHistory';
import recordDownloadAndPreview from '@salesforce/apex/MSD_CORE_HEQ_CollectionController.recordDownloadAndPreview';
import sendEmailNotification from '@salesforce/apex/MSD_CORE_HEQ_ResourceController.sendEmailNotification';
import addOrUpdateCartRecords from '@salesforce/apex/MSD_CORE_HEQ_CartController.addOrUpdateCartRecords';
import updateContentVersionStatus from '@salesforce/apex/MSD_CORE_HEQ_ContentVersionController.updateContentVersionStatus';
import getTBTredirectValues from '@salesforce/apex/MSD_CORE_HEQ_BusinessRuleHandler.getTBTredirectValues';
import getMenuOption from '@salesforce/apex/MSD_CORE_HEQ_BusinessRuleHandler.getMenuOption';
import getSessionId from '@salesforce/apex/MSD_CORE_HEQ_TBT_RedirectionHandler.getSessionId';

// Custom Labels
import sitepath from '@salesforce/label/c.MSD_CORE_HEQ_SitePath_For_Download';
import NewItem from '@salesforce/label/c.MSD_CORE_HEQ_New_Item';
import addtocollection from '@salesforce/label/c.MSD_CORE_Add_Collection';
import collectionbody from '@salesforce/label/c.MSD_CORE_HEQ_CollectionModelBody';
import createNew from '@salesforce/label/c.MSD_CORE_HEQ_CreateNew';
import cancel from '@salesforce/label/c.MSD_CORE_Cancel';
import submit from '@salesforce/label/c.MSD_CORE_Submit';
import customerProfileName from '@salesforce/label/c.MSD_CORE_HEQ_CustomerProfile';
import Close from '@salesforce/label/c.MSD_CORE_Close_Btn';
import helplinks from '@salesforce/label/c.MSD_CORE_HEQ_Helpful_links';
import Proceed from '@salesforce/label/c.MSD_CORE_HEQ_Proceed';
import popupmsg from '@salesforce/label/c.MSD_CORE_HEQ_Popup_msg';
import formfactor from '@salesforce/client/formFactor';
import awsPreSignedURL from '@salesforce/label/c.MSD_CORE_HEQ_Video_Presigned_URL';
import awsPreSignedKey from '@salesforce/label/c.MSD_CORE_HEQ_AWS_Presigned_Key';
import resourceCode from '@salesforce/label/c.MSD_CORE_HEQ_Resource_code';
import customizationId from '@salesforce/label/c.MSD_CORE_HEQ_Customization_ID';
import lastSaved from '@salesforce/label/c.MSD_CORE_HEQ_Last_saved';
import addedto from '@salesforce/label/c.MSD_CORE_HEQ_Added_to';
import download from '@salesforce/label/c.MSD_CORE_HEQ_Download';
import expires from '@salesforce/label/c.MSD_CORE_HEQ_Expires';
import leaveHeq from '@salesforce/label/c.MSD_CORE_HEQ_Leave_HEQ';
import deleteConfirmation from '@salesforce/label/c.MSD_CORE_HEQ_Delete_confirmation_home';
import deleteCustomizated from '@salesforce/label/c.MSD_CORE_HEQ_Delete_customized_template';
import menuOptionsMapping from '@salesforce/label/c.MSD_CORE_HEQ_Menu_Options';
import allowedTypes from '@salesforce/label/c.MSD_CORE_HEQ_Allowed_Src_Download_Types';

//Static Resource
import tileImage from '@salesforce/resourceUrl/MSD_CORE_HealthEQ_tile';

export default class mSD_CORE_HEQ_GenericTiles extends NavigationMixin(LightningElement) {

    @api id;
    @api title;
    @api subtitle;
    @api jobcode;
    @api description;
    @api fulfillment;
    @api contentdocumentid;
    @api iscollection;
    @api category;
    @api item;
    @api index;
    @api gridType;
    @api menuOptions;
    @api genericview;
    @api iscloseicon;
    @track isBookmarked;
    @track sectionsDetails;
    @track isCollectionModel = false;
    @track isConfirmModel = false;
    @track collectionList = [];
    @track selecteddocRecordId;
    @track selectedCollectionName;
    @track selecteddocCollectionId;
    @track selectedResourceName;
    @track showSpinner = false;
    @track showPrintUser = false;
    @track showuser = false;
    @track showPopup = false;
    @track profileName;
    @track cid;
    @track resId;
    @track showexternalpopup;
    @api feature;
    @track externalLinkURLValue = '';
    @track deleteConfirmation = false;
    @track currentItemToDelete;
    @track currentItemName;
    @track returnedoptions = [];
    @track formfactorvalMob;
    @track showMenu;
    @track allMenuOption = [];
    @api calledfromcart = false;
    @track showmenutrack = false;
    @track downloadResourceName;
    urlParams;
    @track selectedCustomerName;
    @track popupMessage = '';
    @track imageSpinner = true;
    @track isClosePopup = true;

    label = {
        NewItem,
        addtocollection,
        collectionbody,
        createNew,
        cancel,
        submit,
        Close,
        helplinks,
        Proceed,
        popupmsg,
        resourceCode,
        customizationId,
        lastSaved,
        addedto,
        download,
        expires,
        leaveHeq,
        deleteConfirmation,
        deleteCustomizated
    }

    connectedCallback() {
        //this.showmenutrack = item.showMenu;
        this.formfactorvalMob = formfactor == "Small" ? true : false;
        console.log('connected callback of tile detail ' + JSON.stringify(this.sections));
        console.log('@api items in generic tiles==>', JSON.stringify(this.item));
        this.fetchResourceOptions();
        console.log('@@@ -> Here fetchResourceOptions ' + JSON.stringify(this.returnedoptions));
        // this.getCollectionList();
        this.getUserData();

        const url = window.location.href;
        const parts = url.includes('/healtheq') ? url.split('/healtheq') : null;
        // if (parts && parts.length > 1) {
        //     this.urlParams = parts[1].trim();
        // }
        const fullUrl = `${window.location.pathname}${window.location.search}`;
        this.urlParams = (fullUrl === '/' || fullUrl === '') ? '/home' : fullUrl;

        const decodedRetUrl = decodeURIComponent(url);
        this.cid = this.getUrlParamValue(decodedRetUrl, 'cid');
        console.log('cid >>' + this.cid);

        const paramValue = this.getUrlParamValue(window.location.href, 'Id');
        getUser({ userId: paramValue })
            .then(result => {
                this.userVar = result;
                this.userId = paramValue;
                const firstName = this.userVar.FirstName || '';
                const lastName = this.userVar.LastName || '';
                this.fullName = `${firstName} ${lastName}`.trim();
                console.log("getUser generic tiles==>: " + JSON.stringify(this.fullName));
            })
            .catch(error => {
                console.log("getUser error==>: " + JSON.stringify(error));
            });

        console.log('### Here Final 4 menuOptions ' + JSON.stringify(this.menuOptions));

    }

    /**
 * Displays a popup modal with a given message
 * @param {string} message - The message to display in the popup
 */

    showPopupWithMessage(message) {
        this.popupMessage = message;
        this.showPopup = true;
    }
    /**
     * Closes the popup modal and clears its message
     */

    closePopup() {
        if(this.isClosePopup){
            this.showPopup = false;
            this.popupMessage = '';
            this.showuser = true;
        }else{
            this.showPopup = false;
            this.popupMessage = '';
        }
    }
    /**
     * Fetches menu options from the server and updates component state
     */
    fetchResourceOptions() {
        getMenuOption()
            .then(result => {
                console.log('result of getMenuoption>>', result);
                this.allMenuOption = result;
                this.assignMenuOption();
            })
            .catch(error => {
                console.error('Error getResourceOptions1::', error);
            });

    }
    /**
     * Filters menu options based on the item heading and updates returnedoptions
     */


    // assignMenuOption() {
    //     this.returnedoptions = [];
    //     for (const option of this.allMenuOption) {
    //         if (this.item.heading === option.resourceType) {
    //             this.returnedoptions.push(option);
    //         }
    //     }
    //     console.log('### returnedoptions ', JSON.stringify(this.returnedoptions));
    // }

    assignMenuOption() {
        if (!this.item || !this.item.heading || !this.allMenuOption) {
            console.error("Missing necessary data");
            return;
        }
        console.log('heading>>' + this.item.heading);
        this.returnedoptions = this.allMenuOption.filter(option => this.item.heading.toLowerCase() === option.resourceType.toLowerCase());
        let custm = [];
        custm = this.allMenuOption.filter(option => this.item.heading === option.resourceType);
        console.log('Returned Options>>>' + JSON.stringify(this.returnedoptions));
        console.log('dlMethod>>>' + this.item.dlMethod);

        // if (this.item.dlMethod) {
        //     const printListArray = this.item.dlMethod.includes(';')
        //         ? this.item.dlMethod.split(';').map(item => item.trim().toLowerCase())
        //         : [this.item.dlMethod.trim().toLowerCase()];
        //     if (!printListArray.includes('print')) {
        //         this.returnedoptions = this.returnedoptions.filter(option => option.label !== 'Print to customer');
        //     }
        //     console.log('Returned Options after>>>' + this.returnedoptions);
        // }else{
        //     this.returnedoptions = this.returnedoptions.filter(option => option.label !== 'Print to customer');
        // }

        const mapping = this.parseOptionsMapping(menuOptionsMapping);

        if (this.item.dlMethod) {
            const printListArray = this.processDlMethod(this.item.dlMethod);

            console.log('DL Print List>>>' + printListArray);
            console.log('DL Print mapping>>>' + JSON.stringify(mapping));

            Object.keys(mapping).forEach(key => {
                if (!printListArray.includes(key.toLowerCase())) {
                    console.log('DL printListArray Key>>>' + key.toLowerCase());
                    this.returnedoptions = this.returnedoptions.filter(option => option.label !== mapping[key]);
                }
            });
        } else {
            Object.values(mapping).forEach(optionToRemove => {
                this.returnedoptions = this.returnedoptions.filter(option => option.label !== optionToRemove);
            });
        }

        // if (this.item.heading != 'Static') {
        //     this.returnedoptions = custm;
        // }
        
        console.log('### returnedoptions ', JSON.stringify(this.returnedoptions));
    }

    processDlMethod(dlMethod) {
        if (dlMethod.includes(';')) {
            return dlMethod.split(';').map(item => item.trim().toLowerCase());
        } else {
            return [dlMethod.trim().toLowerCase()];
        }
    }

    parseOptionsMapping(mappingString) {
        const mapping = {};
        const pairs = mappingString.split(';');

        pairs.forEach(pair => {
            const [key, value] = pair.split(':');
            if (key && value) {
                mapping[key.trim().toLowerCase()] = value.trim();
            }
        });

        return mapping;
    }

    /**
     * Extracts a specific parameter value from a URL
     * @param {string} url - The URL to parse
     * @param {string} key - The parameter key to look for
     * @returns {string|null} The value of the parameter if found, null otherwise
     */
    getUrlParamValue(url, key) {
        return new URL(url).searchParams.get(key);
    }
    /**
     * Fetches and sets the user's profile name from the server
     */
    getUserData() {
        getUserProfileName()
            .then(profileName => {
                this.profileName = profileName;
                console.log('Profile Name:', this.profileName);
                if (profileName != customerProfileName) {
                    this.getCollectionList();
                }
            })
            .catch(error => console.error('Error getting profile name:', error));
    }

    /**
     * Returns the CSS class for a grid item based on its checked status
     * @param {Object} item - The item to check
     * @returns {string} The CSS class name to apply
     */
    getItemClass(item) {
        return item.isChecked ? 'grid-item grey-background' : 'grid-item';
    }
    /**
     * Fetches the collection list from the server and updates component state
     */
    getCollectionList() {
        this.showSpinner = true;
        getCollectionList()
            .then(result => {
                console.log('result of getCollectionList>>', result);
                if (result.length > 0) {
                    for (let key in result) {
                        this.collectionList.push({ value: result[key].Id, label: result[key].MSD_CORE_Collection_Name__c });
                    }
                } else {
                    this.collectionList.push({ value: '', label: 'No Collection found!' });
                }
                console.log('>collectionList>>' + JSON.stringify(this.collectionList));
                this.showSpinner = false;
            })
            .catch(error => {
                console.error('Error getCollectionList::', error);
                this.showSpinner = false;
            });
    }
    /**
     * Getter that determines if the view should be displayed as a list
     * @returns {boolean} True if generic view is 'list', false otherwise
     */
    get getListView() {
        return this.genericview == 'list' ? true : false;
    }
    /**
     * Handles the show menu event and dispatches it to parent component
     * @param {Event} event - The event object containing item details
     */

    // handleShowMenu(event) {
    //     event.stopPropagation(); 
        
    //     this.assignMenuOption();
    //     const itemId = event.currentTarget.dataset.id;
        
    //     this.dispatchEvent(new CustomEvent('globalcloseallmenus', { bubbles: true, composed: true }));

    //     const showMenuEvent = new CustomEvent('showmenu', {
    //         composed: true,
    //         detail: { itemId, gridType: this.gridType, category: this.category }
    //     });
    //     this.dispatchEvent(showMenuEvent);

    //     window.addEventListener("click", this.handleOutsideClick);
    // }

    @track openMenuId = null;

handleShowMenu(event) {
    event.stopPropagation(); 
    this.assignMenuOption();
    const itemId = event.currentTarget.dataset.id;

    // If same 3 dots clicked → close menu
    if (this.openMenuId === itemId) {
        this.dispatchEvent(new CustomEvent('closedropdown', { composed: true }));
        this.openMenuId = null;
        window.removeEventListener("click", this.handleOutsideClick);
        return;
    }

    // Close all others first
    this.dispatchEvent(new CustomEvent('globalcloseallmenus', { bubbles: true, composed: true }));

    // Open this menu
    this.openMenuId = itemId;
    this.dispatchEvent(new CustomEvent('showmenu', {
        composed: true,
        detail: { itemId, gridType: this.gridType, category: this.category }
    }));

    // Add outside click listener
    window.addEventListener("click", this.handleOutsideClick);
}

    handleOutsideClick = (event) => {
    if (!event.target.closest(".menu-content") &&
        !event.target.closest(".threetileDotsCls") &&
        !event.target.closest(".dropdownicon")) {
        
        // Tell parent to close dropdown
        this.dispatchEvent(new CustomEvent('closedropdown', { composed: true }));
        this.openMenuId = null;
        // Remove listener
        window.removeEventListener("click", this.handleOutsideClick);
    }
};

    /**
     * Handles resource download functionality
     * @param {Event} event - The event object containing download details
     */


    handleDownload(event) {
        event.preventDefault();
        let { link, resourcename, id } = event.currentTarget.dataset;
        this.downloadResourceName = resourcename;
        // if (this.profileName == customerProfileName) {
            this.saveDownloadActivity(id);
        // }

        console.log('@api items in generic tiles==>', JSON.stringify(this.item.heading));

        const videoTypes = allowedTypes.split(';').map(type => type.trim());

        if (videoTypes.includes(this.item.heading) && this.item?.s3SourceURL?.trim()) {
            this.handleVideoDownload();
        } else {
            const anchor = document.createElement('a');
            anchor.href = link;
            anchor.target = '_self';
            anchor.download = resourcename;
            document.body.appendChild(anchor);
            anchor.click();
            document.body.removeChild(anchor);

        }
    }
    /**
     * Saves download history for a resource
     * @param {string} id - The ID of the downloaded resource
     */
    saveDownloadActivity(id) {
        saveDownloadHistory({ resourceId: id, cid: this.cid })
            .then((result) => {
                console.log('saveDownloadHistory ', result);
            })
            .catch((error) => {
                console.log('Error in saveDownloadActivity>>>', error);
            })
    }

    handleMenuEnterclick(event) {
        if (event.key === 'Enter') {
            this.handleMenuClick(event);
        }
    }
    /**
     * Handles various menu click actions (print, preview, download, open, email, etc.)
     * @param {Event} event - The event object containing action details
     */
    handleMenuClick(event) {
        try {
            const action = event.target.dataset.action;
            const itemId = event.target.dataset.id;
            const externalLinkURL = event.target.dataset.externalLink;
            if (externalLinkURL != undefined) {
                this.externalLinkURLValue = externalLinkURL;
            } else {
                this.externalLinkURLValue = null;
            }

            if (action !== 'Open' && this.item.heading !== 'External link' && this.item.heading !== 'Artbank') {
                window.scrollTo(0, 0);
                document.body.scrollTop = 0;
                document.documentElement.scrollTop = 0;
            }

            console.log('clicked outer div... itemId' + itemId);
            const showMenuEvent = new CustomEvent('showmenu', {
                detail: { itemId, gridType: this.gridType }
            });
            this.dispatchEvent(showMenuEvent);

            this.resId = itemId;
            console.log('### 3 action ' + action);
            console.log('### 4 action ' + itemId);
            console.log('### External Link URL: ' + externalLinkURL);
            let currentURL = window.location.href;
            let urlArr = [];
            if (typeof currentURL !== "undefined") {
                console.log("currentURL is not undefined");
                urlArr = currentURL.split('cid=');
                console.log('### urlArr ' + urlArr);
            }
            let collectionIdParam = '';
            if (urlArr.length > 1) {
                collectionIdParam = urlArr[1];
            }
            console.log('$$$ Preview collectionIdParam ' + collectionIdParam);

            switch (action) {
                case 'print':
                    this.showPrintUser = true;
                    console.log(`Print item ${itemId}`);
                    break;
                case 'preview':
                    this.handlePreview(itemId);
                    recordDownloadAndPreview({ resourceId: itemId, isDownload: false, collectionIdParam: collectionIdParam })
                        .then(() => {
                            console.log('### User Activity Recorded');
                        })
                        .catch(error => {
                            console.log('### Error Occcured while recording User Activity');
                        });
                    break;
                case 'download':
                    recordDownloadAndPreview({ resourceId: itemId, isDownload: true, collectionIdParam: collectionIdParam })
                        .then(() => {
                            console.log('### User Activity Recorded');
                        })
                        .catch(error => {
                            console.log('### Error Occcured while recording User Activity');
                        });

                    if(this.item.heading == 'Personalized'){
                        this.saveDownloadActivity(itemId);
                    }
                    break;
                case 'Open':
                    this.handleOpen(itemId, externalLinkURL);
                    break;
                case 'email':
                    this.showuser = true;
                    console.log(`Email item ${itemId}`);
                    break;
                case 'addToCollection':
                    console.log(`Add item ${itemId} to collection`);
                    break;
                case 'openlink':
                    console.log(`Add item openlink ${itemId} ${this.item.heading} to collection`);
                    if (this.item.heading == 'Collections') {
                        this[NavigationMixin.Navigate]({
                            type: 'standard__webPage',
                            attributes: {
                                url: '/resources/collections/view?cid=' + itemId
                            }
                        });
                    }
                    if (this.item.heading == 'Folder') {
                        window.open('/healtheq/resources?folderId=' + itemId + '&type=Folder', '_self');
                    }
                    if (this.item.heading == 'External link') {
                        console.log('External link');
                        this.handleOpenExternal(externalLinkURL);
                    }
                    if (this.item.heading == 'Artbank') {
                        console.log('Artbank');
                        this.handleOpenExternal(externalLinkURL);
                    }
                    break;
                case 'Customizable':
                    // Added for redirecting to TBT - RD
                    console.log(`Add item Customizable ${itemId} to collection`);
                    this.redirectToTBT(itemId);
                    break;
            }
        } catch (error) {
            console.log('Error in handleMenuClick>>>', error);
            console.log('Error in handleMenuClick>>>' + error);
            console.log('Error in handleMenuClick>>>' + error.message);
        }
    }
    /**
     * Redirects to Template Builder Tool with appropriate parameters
     * @param {string} itemId - The ID of the template to redirect to
     */
    // Added for redirecting to TBT - RD
    redirectToTBT(itemId) {
        console.log('itemId::::' + itemId);
        getTBTredirectValues({ cvId: itemId })
            .then((result) => {
                console.log('### result 1 ' + JSON.stringify(result));
                const tempId = result.clonedTemplateId;
                const jc = result.jobCode;
                const userRole = result.userRole;
                const urlVal = '/template-builder/?job_code=' + jc + '&template_id=' + tempId + '&user_role=' + userRole;
                console.log('### tempId ' + tempId);
                console.log('### jc ' + jc);
                console.log('### urlVal ' + urlVal);

                this[NavigationMixin.Navigate]({
                    type: 'standard__webPage',
                    attributes: {
                        url: urlVal
                    }
                });
            })
            .catch((error) => {
                console.log('Error in redirectToTBT >>>', JSON.stringify(error));
            })
    }
    /**
         * Sends an email notification using provided user information and resource details.
         * Displays a success popup or logs an error upon completion.
         */
    handleSendEmail(arr) {
        this.showSpinner = true;
        console.log('Send Email>>>', arr);

        const userInfoMapList = arr.map((user) => ({
            ...user,
            self: user.self
        }));

        if (arr && arr.length > 0) {
            sendEmailNotification({
                userInfoMapList: arr,
                orderNum: this.item.id,
                resourceName: this.item.boldText,
                resourceID: this.item.code,
                username: this.fullName,
                recordID: this.item.id,
                userId: this.userId,
                externallink: this.externalLinkURLValue,
                videoLink: this.item.heading
            }).then((result) => {
                console.log('result of sendEmailNotification>>', result);
                if (result.includes("Please update the email address")) {
                    // If it's the specific error, display a popup with the full message.
                    this.isClosePopup = true;
                    this.showPopupWithMessage(result); // result now contains the full error message
                } else {
                    // Otherwise, it was a success message from Apex.
                    this.isClosePopup = false;
                    this.showPopupWithMessage('Successfully sent.');
                }
                //this.isClosePopup = false;
                //this.showPopupWithMessage('Successfully sent.');
                console.log('successpopup', this.showPopup);
                this.showSpinner = false;
            }).catch(error => {
                console.log('Error in sendEmailNotification: ' + JSON.stringify(error));
                this.showSpinner = false;
            });

            this.showuser = false;
        } else {
            // Handle case when no user selected
            this.isClosePopup = true;
            this.showPopupWithMessage('No customer selected. Please select a customer to continue.');
            this.showuser = false;
            console.log('Popup should show, value of showPopup:', this.showPopup);
            console.log('No User Selected');
            this.showSpinner = false;
        }
    }
    
    /**
         * Retrieves the external link URL from the event and opens it.
         */
    handleOpenExternalFromLink(event) {
        const externalLinkURL = event.target.dataset.externalLink1;
        if (externalLinkURL != undefined) {
            this.externalLinkURLValue = externalLinkURL;
        } else {
            this.externalLinkURLValue = null;
        }
        console.log('External link ' + this.externalLinkURLValue);
        this.handleOpenExternal(this.externalLinkURLValue);
    }

    /**
        * Handles opening an external link popup.
        */
    handleOpenExternal(externalLinkURL) {
        console.log('handleOpenExternal method called.' + externalLinkURL);
        this.showexternalpopup = true;
    }
    /**
         * Closes the external link popup.
         */
    handleCancelExternal() {
        this.showexternalpopup = false;
    }
    /**
     * Opens the external link in a new tab and closes the popup.
     */
    handleProceed() {
        window.open(this.externalLinkURLValue, '_blank');
        this.showexternalpopup = false;
    }
    /**
         * Adds selected items to the cart by calling an Apex method.
         * Navigates to the cart page upon success.
         */
    handleAddToCart(data, selfprint) {
        this.showSpinner = true;
        let idList = data.map(item => item.id);
        let resourceId = [];
        resourceId.push(this.item.id);

        console.log('Ids>>', resourceId);
        console.log('Customers>>', idList);
        addOrUpdateCartRecords({
            customerIds: idList,
            resourceIds: resourceId,
            selfPrint: selfprint,
            addmore: false
        }).then((result) => {
            if (result === 'Success') {
                this[NavigationMixin.Navigate]({
                    type: 'standard__webPage',
                    attributes: {
                        url: `/cart`
                    }
                });
            }
            console.log('result of updateCartRecords>>', result);
            this.showSpinner = false;
        }).catch(error => {
            console.log('Error in updateCartRecords: ' + JSON.stringify(error));
            this.showSpinner = false;
        });

        this.showuser = false;
    }
    /**
        * Closes the modal for printing user options.
        */
    closeModal() {
        this.showPrintUser = false;
    }

    /**
     * Closes the email modal popup.
     */
    closeEmailModal() {
        this.showuser = false;
    }
    /**
         * Closes the customer selection model.
         */
    closeCustomerModel(event) {
        this.showPrintUser = false;
    }
    /**
        * Retrieves the selected customer details from the event and processes based on the feature type.
        */


    getSelectedCustomer(event) {
        const getSelectedCustomer = event.detail;
        try{
            //console.log('getSelectedCustomer count:'+ JSON.stringify(getSelectedCustomer));
            console.log('getSelectedCustomer data:'+ JSON.stringify(getSelectedCustomer.data));
            console.log('getSelectedCustomer data:'+ getSelectedCustomer.data);
            if (getSelectedCustomer) {
                if (event.detail.feature === 'print') {
                    this.handleAddToCart(getSelectedCustomer.data, getSelectedCustomer.selfprint);
                } else if (event.detail.feature === 'edeliver') {
                    this.handleSendEmail(getSelectedCustomer.data);
                }

                // Extract and set the selected customer's name
                const customerData = getSelectedCustomer.data?.[0];
                this.selectedCustomerName = customerData?.name || '';
            }
            this.showPrintUser = false;
        }catch(e){
            console.log('getSelectedCustomer count error:', e.message);
        }
    }

    /**
         * Dispatches a custom event to notify a document has been selected.
         */
    handleCheck(event) {
        console.log('handleCheck');
        console.log('this.contentdocumentid>>', this.contentdocumentid);
        const selectedEvent = new CustomEvent('selectdocument', {
            detail: { id: this.contentdocumentid, isSelected: true }
        });
        this.dispatchEvent(selectedEvent);
    }
    /**
         * Determines the CSS class to be applied based on item properties.
         */
    get tileListView() {
        return (this.item.isSavedItem) ? 'listcontent' : 'list-tile-content'
    }

    @api
    get bookmarked() {
        return this.isBookmarked;
    }

    set bookmarked(value) {
        this.isBookmarked = value;
        console.log('isBookMarked ' + this.isBookmarked);
    }
    tileImageUrl = tileImage;

    /**
        * Handles keyboard events to trigger element clicks on Enter key press.
        */
    handleKeystroke(event) {
        let bkId = event.target.dataset.aid;
        if (event.key === 'Enter') {
            event.preventDefault();
            const element = this.template.querySelector(`[data-aid="${bkId}"]`);
            if (element) {
                element.click();
            }
        }
    }

    handleViewDetailsClick(event) {

        if (event.key === 'Enter') {
            this.handleViewDetails(event);
        }

    }
    /**
         * Handles viewing resource details and redirects based on item properties.
         */
    handleViewDetails(event) {

        console.log('click');
        const topicTitle = 'Test';
        const contDocId = event.currentTarget.dataset.id;
        console.log('Content Document ID:', contDocId);
        //const externalLinkURL = event.target.dataset.externalLink;
        if (this.item.heading !== 'External link' && this.item.heading !== 'Artbank') {
            // Scroll to the top only for non-external link items
            window.scrollTo(0, 0);
            document.body.scrollTop = 0;
            document.documentElement.scrollTop = 0;
        }
        if (!this.calledfromcart) {
            if (this.category == 'Collections') {
                this.handleOpen(contDocId);
            } else {
                if (this.item.heading == 'Folder') {
                    window.open('/healtheq/resources?folderId=' + contDocId + '&type=Folder', '_self');
                } else if (this.item.heading == 'Customizable') {
                    this.redirectToTBT(this.item.id);

                }

                else if (this.item.heading == 'External link' || this.item.heading == 'Artbank') {
                    const externalLinkURL = event.currentTarget.dataset.externalLink1;
                    if (externalLinkURL != undefined) {
                        this.externalLinkURLValue = externalLinkURL;
                    } else {
                        this.externalLinkURLValue = null;
                    }
                    console.log('External link ' + this.externalLinkURLValue);
                    this.handleOpenExternal(this.externalLinkURLValue);
                } else {
                    let currentURL = window.location.href;
                    let urlArr = [];
                    if (typeof currentURL !== "undefined") {
                        console.log("currentURL is not undefined");
                        urlArr = currentURL.split('cid=');
                        console.log('### urlArr ' + urlArr);
                    }
                    let collectionIdParam = '';
                    if (urlArr.length > 1) {
                        collectionIdParam = urlArr[1];
                    }
                    console.log('$$$ Preview collectionIdParam ' + collectionIdParam);
                    recordDownloadAndPreview({ resourceId: contDocId, isDownload: false, collectionIdParam: collectionIdParam })
                        .then(() => {
                            console.log('### User Activity Recorded');
                        })
                        .catch(error => {
                            console.log('### Error Occcured while recording User Activity');
                        });
                    this[NavigationMixin.Navigate]({
                        type: 'standard__webPage',
                        attributes: {
                            url: `/resources/detailed?topicId=${encodeURIComponent(contDocId)}&ret_URL=${this.urlParams}`
                        }
                    });
                }
            }
        }

    }
    /**
         * Redirects to customizable resource view based on item ID.
         */
    handleCustomizeResource(event) {

        this.redirectToTBT(this.item.id);
    }
    /**
         * Deletes a saved item by calling an Apex method and refreshes the list.
         */
    handleDeleteSavedItem(event) {
        this.showSpinner = true;
        console.log('Delete clicked');
        updateContentVersionStatus({ contentVersionId: this.currentItemToDelete })
            .then((result) => {
                console.log('### updateContentVersionStatus: ', result);

                this.deleteConfirmation = false;
                this.showSpinner = false;
                const refreshSavedItems = new CustomEvent('refreshsaveditems', { detail: {} })
                this.dispatchEvent(refreshSavedItems);
            })
            .catch((error) => {
                this.showSpinner = false;
                console.error('Error updateContentVersionStatus: ', JSON.stringify(error.message));
            });
    }
    /**
        * Handles bookmarking of a resource and dispatches a custom event.
        */
    handleBookmark(event) {
        const customBookmarkEvent = new CustomEvent('handlebookmark', {
            detail: {
                id: this.id
            }
        })
        this.dispatchEvent(customBookmarkEvent);
    }


    // Unbookmarks a resource by dispatching a custom event with the resource's ID.

    handleUnBookmark(event) {
        const customUnBookmarkEvent = new CustomEvent('handleunbookmark', {
            detail: {
                id: this.id
            }
        })
        this.dispatchEvent(customUnBookmarkEvent);
    }

    handleDownloadclick(event) {
        if (event.key === 'Enter') {
            this.handleDownload(event);
        }
    }

    handleModelclick(event) {
        if (event.key === 'Enter') {
            this.modelClick(event);
        }
    }

    // Handles click event for opening the 'Add to Collection' modal. Sets selected resource data.
    // For Model Open(Add to Collection)
    modelClick(event) {
        this.selectedResourceName = event.currentTarget.dataset.resourcename;
        this.selecteddocRecordId = event.currentTarget.dataset.contentdocumentid;
        this.isCollectionModel = true;
    }

    // Closes the collection modal when triggered.

    handleCloseCollectionModel() {
        this.isCollectionModel = false;
    }

    // Handles changes in the collection combo box input, validates if a valid collection is selected.

    handleCollectionChange(event) {
        const inputField = this.template.querySelector('[data-id="collectioncombo"]');
        const value = inputField.value.trim();
        if (value === '') {
            inputField.setCustomValidity('Please pick from the drop-down or create new');
            inputField.reportValidity();
        } else {
            this.selecteddocCollectionId = event.detail.value;
            inputField.setCustomValidity('');
        }
    }

    // Submits the collection changes and adds a resource to a collection after validation.

    handlecollectionsubmit(event) {
        if (this.selecteddocCollectionId == undefined || this.selecteddocCollectionId == '') {
            const inputField = this.template.querySelector('[data-id="collectioncombo"]');
            const value = inputField.value.trim();
            if (value === '') {
                inputField.setCustomValidity('Please pick from the drop-down or create new');
                inputField.reportValidity();
            } else {
                inputField.setCustomValidity('');
            }
        } else {
            this.showSpinner = true;
            addResourceToCollection({
                "collectionId": this.selecteddocCollectionId,
                "resourceId": this.selecteddocRecordId
            }).then((result) => {
                console.log('result of addResourceToCollection>>', result);
                if (result == 'Resource already mapped!') {
                    this.showSpinner = false;
                    this.isCollectionModel = false;
                    //this.showNotification('error', 'Resource is already in this collection');
                    this.showPopupWithMessage('Resource is already in this collection.');
                    this.selecteddocCollectionId = '';
                } else {
                    this.isCollectionModel = false;
                    this.selectedCollectionName = result;
                    this.showSpinner = false;
                    this.isConfirmModel = true;
                    this.selecteddocCollectionId = '';
                }
            }).catch(error => {
                console.log('Error in addResourceToCollection: ' + JSON.stringify(error));
                this.showSpinner = false;
            });
        }
    }

    // Closes the confirmation modal after a resource has been added to the collection.

    handleCloseConfirmModel(event) {
        this.isConfirmModel = false;
    }

    // Toast Message
    showNotification(type, message) {
        this.template.querySelector('c-custom-toast').showToast(type, message);
    }

    // Close icon click on Resource 
    // Dispatches a custom event to close the resource by passing its ID and name.

    closeResource() {
        const closeresource = new CustomEvent('closeresourceclick', {
            detail: { id: this.item.contentDocumentId, name: this.item.title }
        })
        this.dispatchEvent(closeresource);
    }

    closeResourceevt(event) {
        if (event.keyCode === 13) {
            const closeresource = new CustomEvent('closeresourceclick', {
                detail: { id: this.item.contentDocumentId, name: this.item.title }
            })
            this.dispatchEvent(closeresource);
        }
    }

    // Preview
    // Handles the preview action for a resource, navigating to the detailed page for the given resource ID.

    handlePreview(resourceId) {
        console.log('### 5 resourceId>>', resourceId);
        this[NavigationMixin.Navigate]({
            type: 'standard__webPage',
            attributes: {
                url: `/resources/detailed?topicId=${encodeURIComponent(resourceId)}&ret_URL=${encodeURIComponent(this.urlParams)}`
            }
        });
    }

    // Handles creation of a new collection for a resource, navigating to the creation page.

    handleCreateNew(event) {
        let resourceId = event.currentTarget.dataset.id;
        this[NavigationMixin.Navigate]({
            type: 'standard__webPage',
            attributes: {
                url: `/resources/collections/new?resourceId=${encodeURIComponent(resourceId)}`
            }
        });
    }

    // Handles opening of a resource, navigating to the resource's collection view or external link if available.

    handleOpen(contDocId, externalLinkURL) {
        if (contDocId) {
            this[NavigationMixin.Navigate]({
                type: 'standard__webPage',
                attributes: {
                    url: '/resources/collections/view?cid=' + contDocId
                }
            });
        } else if (externalLinkURL) {
            this.showPopup = true;
            console.log('### Opening External Link: ' + externalLinkURL);
        }


    }

    // Handles checkbox click events (functionality currently not defined).

    handleCheckbox() {
        console.log('Checkbox');
    }

    // Sets the selected resource name and record ID based on the clicked resource.

    handleResourceName(event) {
        this.selectedResourceName = event.currentTarget.dataset.resourcename;
        this.selecteddocRecordId = event.currentTarget.dataset.contentdocumentid;
    }

    // Initiates the deletion process for a resource, storing the item details for confirmation.

    handleDeleteItem(event) {
        this.currentItemToDelete = '';
        this.currentItemToDelete = event.currentTarget.dataset.id;
        this.currentItemName = event.currentTarget.dataset.resname;
        this.deleteConfirmation = true;
    }

    // Closes the delete confirmation popup.

    handleClosePopup() {
        this.deleteConfirmation = false;
    }

    // Handles the video download process, including fetching the pre-signed URL for downloading the video.

    async handleVideoDownload() {

        try {
            this.showSpinner = true;
            let session_id = await getSessionId();

            if (session_id) {
                const myHeaders = new Headers();
                myHeaders.append("Authorization", session_id);
                myHeaders.append("idp", "SF");
                myHeaders.append("X-Merck-APIKey", awsPreSignedKey);

                const requestOptions = {
                    method: "GET",
                    headers: myHeaders,
                };

                let s3URL = awsPreSignedURL + this.item.s3SourceURL;
                console.log('AWS Video Download>>>', s3URL);

                fetch(s3URL, requestOptions)
                    .then((response) => response.text())
                    .then((result) => {
                        const parsedResult = JSON.parse(result);
                        if (parsedResult.statusCode === 200 && parsedResult.body) {
                            this.preSignedUrl = parsedResult.body["Preview URL"];
                        }
                        if (this.preSignedUrl) {
                            this.handlePresignedDownload();
                        }
                        console.log(this.preSignedUrl)
                    })
                    .catch((error) => {
                        console.error(error.message);
                        this.showSpinner = false;
                    });
            }
        }
        catch (e) {
            this.showSpinner = false;
            console.log('e--->>' + JSON.stringify(e));
        }
    }

    // Handles the download of a file from the pre-signed URL, triggering the download process.

    /**handlePresignedDownload2() {
        this.showSpinner = true;
        const dmURL = this.preSignedUrl;

        fetch(dmURL)
            .then(response => {
                if (!response.ok) {
                    throw new Error('Network response was not ok');
                }
                const fileExtension = dmURL.split('.').pop().split('?')[0];
                return response.blob().then(blob => ({ blob, fileExtension }));
            })
            .then(({ blob, fileExtension }) => {
                const blobUrl = URL.createObjectURL(blob);
                const link = document.createElement('a');
                link.href = blobUrl;
                link.setAttribute(`download`, blobUrl);
                //link.download = this.downloadResourceName + '.' + fileExtension;
                link.click();

                //URL.revokeObjectURL(blobUrl);
                this.showSpinner = false;
            })
            .catch(error => {
                this.showSpinner = false;
                console.error('Error downloading file:', error);
            });
    }*/

    handlePresignedDownload() {
        this.showSpinner = true;

        try {
            const link = document.createElement('a');
            link.href = this.preSignedUrl;

            const urlParts = this.preSignedUrl.split('?')[0].split('/');
            const fileExtension = this.preSignedUrl.split('.').pop().split('?')[0];
            const fileName = 'download-file.'+fileExtension;

            link.setAttribute('download', fileName);
            link.setAttribute('target', '_self');
            link.setAttribute('rel', 'noopener noreferrer');

            document.body.appendChild(link);
            link.click();
            document.body.removeChild(link);
        } catch (error) {
            console.error('Error triggering download:', error);
        } finally {
            this.showSpinner = false;
        }
    }

    // Handles the image load event, hiding the spinner once the image has loaded.

    handleImageLoad() {
        this.imageSpinner = false;
    }

    // Handles image load errors by retrying the image load after a delay.

    handleImageError(event) {
        this.imageSpinner = true;
        const { url, cid } = event.currentTarget.dataset;
        setTimeout(() => {
            console.log('Retrying...');
            const imgElement = this.template.querySelector(`[data-cid="${cid}"]`);
            if (imgElement) {
                imgElement.src = url;
            }
        }, 3000);
    }
}