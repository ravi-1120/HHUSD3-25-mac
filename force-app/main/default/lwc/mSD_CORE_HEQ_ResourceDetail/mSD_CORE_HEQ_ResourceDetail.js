import { LightningElement, api, wire, track } from 'lwc';
import { NavigationMixin } from 'lightning/navigation';

//Apex Class
import getResourceData from '@salesforce/apex/MSD_CORE_HEQ_PreviewController.getResourceData';
import getDocumentToken from '@salesforce/apex/MSD_CORE_HEQ_PreviewController.getDocumentToken';
import customerProfileName from '@salesforce/label/c.MSD_CORE_HEQ_CustomerProfile';
import saveDownloadHistory from '@salesforce/apex/MSD_CORE_HEQ_DownloadHistory.saveDownloadHistory';
import getResourceDetails from '@salesforce/apex/MSD_CORE_HEQ_ResourceController.getResourceDetails';
import getUserProfileName from '@salesforce/apex/MSD_CORE_HEQ_HeaderController.getUserProfileName';
import getFileDetails from '@salesforce/apex/MSD_CORE_HEQ_ResourceController.FileDetails';
import getSessionId from '@salesforce/apex/MSD_CORE_HEQ_TBT_RedirectionHandler.getSessionId';
import getMenuOption from '@salesforce/apex/MSD_CORE_HEQ_BusinessRuleHandler.getMenuOption';
import sendEmailNotification from '@salesforce/apex/MSD_CORE_HEQ_ResourceController.sendEmailNotification';
import addOrUpdateCartRecords from '@salesforce/apex/MSD_CORE_HEQ_CartController.addOrUpdateCartRecords';
import addResourceToCollection from '@salesforce/apex/MSD_CORE_HEQ_CollectionController.addResourceToCollection';
import getUser from '@salesforce/apex/MSD_CORE_HEQ_HeaderController.getuser';
import getTBTredirectValues from '@salesforce/apex/MSD_CORE_HEQ_BusinessRuleHandler.getTBTredirectValues';
import getCollectionList from '@salesforce/apex/MSD_CORE_HEQ_CollectionController.getCollectionList';
import recordDownloadAndPreview from '@salesforce/apex/MSD_CORE_HEQ_CollectionController.recordDownloadAndPreview';

//Custom Labels
import thumbURL from '@salesforce/label/c.MSD_CORE_HEQ_SandboxURL';
import home from '@salesforce/label/c.MSD_CORE_HEQ_Home';
import sitepath from '@salesforce/label/c.MSD_CORE_HEQ_SitePath';
import vvpmURL from '@salesforce/label/c.MSD_CORE_VVPM_File_Viewer';
import awsPreSignedURL from '@salesforce/label/c.MSD_CORE_HEQ_Video_Presigned_URL';
import awsPreSignedKey from '@salesforce/label/c.MSD_CORE_HEQ_AWS_Presigned_Key';
import addtocollection from '@salesforce/label/c.MSD_CORE_Add_Collection';
import collectionbody from '@salesforce/label/c.MSD_CORE_HEQ_CollectionModelBody';
import createNew from '@salesforce/label/c.MSD_CORE_HEQ_CreateNew';
import cancel from '@salesforce/label/c.MSD_CORE_Cancel';
import submit from '@salesforce/label/c.MSD_CORE_Submit';
import Close from '@salesforce/label/c.MSD_CORE_Close_Btn';
import formfactor from '@salesforce/client/formFactor';
import customizedTemplates from '@salesforce/label/c.MSD_CORE_HEQ_Customized_templates';
import more from '@salesforce/label/c.MSD_CORE_HEQ_More';
import details from '@salesforce/label/c.MSD_CORE_HEQ_Details';
import nodetails from '@salesforce/label/c.MSD_CORE_HEQ_No_details_available';
import addedto from '@salesforce/label/c.MSD_CORE_HEQ_Added_to';
import menuOptionsMapping from '@salesforce/label/c.MSD_CORE_HEQ_Menu_Options';
import allowedTypes from '@salesforce/label/c.MSD_CORE_HEQ_Allowed_Src_Download_Types';

//Static Resource
import noImage from '@salesforce/resourceUrl/MSD_CORE_HEQ_No_Image';

export default class MSD_CORE_HEQ_ResourceDetail extends NavigationMixin(LightningElement) {

    @api item;
    @track profileName;
    @track resourceDetails = {};
    @track fieldNames = [];
    @track displayedFields = [];
    @track zoomLevel = 100;
    @track imageUrl;
    @track showSpinner = false;
    @track iframeurl;
    @track downloadURL;
    @track resourceName;
    @track videoResource = false;
    @track isVideoResource = false;
    @track cid;
    @track videoSourcePath;
    @track isSavedItems;
    @track browseLabel;
    @track hideDownload = false;
    @track allMenuOption = [];
    @track returnedoptions = [];
    @track isMenuVisible = false;
    @track showuser = false;
    @track showPrintUser = false;
    @track formfactorvalMob;
    @track showPopup = false;
    @track isCollectionModel = false;
    @track itemId;
    @track selecteddocCollectionId;
    @track collectionList = [];
    @track isConfirmModel = false;
    @track popupMessage = '';
    @track isVideoFile = false;
    @track isDownload = false;
    @track dlMethod;
    @track currentContentType;

    topicId;
    retUrl;
    label = {
        home,
        addtocollection,
        collectionbody,
        createNew,
        cancel,
        submit,
        Close,
        customizedTemplates,
        more,
        details,
        nodetails,
        addedto
    };

    /**
     * Lifecycle hook that executes when component is inserted into the DOM
     * Initializes component by:
     * - Setting up form factor for mobile/desktop
     * - Parsing URL parameters for topic ID and return URL
     * - Setting breadcrumb labels based on return URL
     * - Fetching user data, file details, resource data, and collection list
     * - Getting current user information
     */

    connectedCallback() {
        this.showSpinner = true;
        this.formfactorvalMob = formfactor == "Small" ? true : false;
        const urlParams = new URLSearchParams(window.location.search);
        let topicIdval = urlParams.get('topicId');
        this.topicId = topicIdval.split('-');
        this.retUrl = urlParams.has('ret_URL') ? urlParams.get('ret_URL') : null;
        console.log('this.retUrlurl-------->' + JSON.stringify(this.retUrl));

        if (this.retUrl === '/customized-templates') {
            this.browseLabel = this.label.customizedTemplates;
        }
        else if (this.retUrl && this.retUrl.includes('/resources/collections/view')) {
            const urlParams = new URLSearchParams(this.retUrl.split('?')[1]);
            const cid = urlParams.get('cid');
            if (cid) {
                this.browseLabel = `Collections`;
            }
        }
        else {
            this.browseLabel = 'Browse all';   // Default breadcrumb
        }


        let type = urlParams.has('type') ? urlParams.get('type') : null;
        console.log('type-------->' + JSON.stringify(type));
        this.retUrl += '&type=' + type;
        console.log('this.retUrl' + JSON.stringify(this.retUrl));

        this.getUserData();
        this.fetchFileDetails();
        this.resourceData();
        this.getCollectionList();

        const decodedRetUrl = decodeURIComponent(window.location.href);
        console.log('decodedRetUrl------->' + decodedRetUrl);
        this.cid = this.getUrlParamValue(decodedRetUrl, 'cid');
        console.log('this.cid---->' + JSON.stringify(this.cid));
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

    }
    /**
        * Extracts a specific parameter value from a URL string
        * @param {string} url - The complete URL to parse
        * @param {string} key - The parameter key to extract
        * @returns {string} The value of the specified parameter
        */

    getUrlParamValue(url, key) {
        return new URL(url).searchParams.get(key);
    }
    /**
     * Retrieves the user's profile name from the server
     * and stores it in the component's state
     */


    getUserData() {
        getUserProfileName()
            .then(profileName => {
                this.profileName = profileName;
            })
            .catch(error => console.error('Error getting profile name:', error));
    }
    /**
        * Displays a popup modal with a specified message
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
        this.showPopup = false;
        this.popupMessage = '';
    }
    /**
        * Fetches file details from the server for a given topic ID
        * Processes the response to format dates, file sizes, and handle video resources
        * Updates the component's state with the processed information
        */

    fetchFileDetails() {
        this.showSpinner = true;
        getFileDetails({ recordId: this.topicId[0] })
            .then(result => {
                console.log('result>>>', result);
                if (result && result.length > 0) {
                    this.showSpinner = true;
                    const detail = result[0];
                    let fileTypedata = {
                        fileType: detail["File Type"]
                    };
                    let updatedURL = this.getThumbnailURL(fileTypedata.fileType);
                    let videoThumbURL = this.topicId[0];
                    if (detail.MSD_CORE_Video_Resource__c) {
                        videoThumbURL = detail.ThumbnailURL__c;
                    }
                    this.imageUrl = (this.topicId) ? updatedURL + videoThumbURL : noImage;
                    console.log('detail["Expiry date"]>>>>>',detail["Expiry date"]);
                    console.log('detail["Expiry date"]>>>>>'+detail["Expiry date"]);
                    // if(detail["Expiry date"] != null) {
                    //     detail["Expiry date"] = this.formatExpiryDate(detail["Expiry date"]);
                    // }

                    this.displayedFields = detail;
                    this.currentContentType = detail["Content type"];
                    this.isVideoResource = Object.entries(this.displayedFields).some(([key, value]) =>
                        ['content type', 'resource type'].some(type =>
                            key.toLowerCase().trim().includes(type)
                        ) && value.trim() === 'Video'
                    );
                    this.displayedFields = Object.entries(this.displayedFields).map(([key, value]) => {
                        let formattedValue = value;

                        if (key.toLowerCase().includes('date')) {
                            if (key.toLowerCase().includes('expiry')) {
                                console.log('Here');
                                console.log('value>>',value);
                                console.log('value>>'+value);
                                formattedValue = this.formatExpiryDate(value);
                            } else {
                                console.log('HERE ELSE')
                                console.log('value>>>',value);
                                console.log('value>>>'+value);
                                formattedValue = this.formatDate(value);
                            }
                        } else if (key.toLowerCase().includes('size')) {
                            if (this.isVideoResource) {
                                formattedValue = 'N/A';
                            } else {
                                formattedValue = this.formatFileSize(value);
                            }
                        } else if (key.toLowerCase().includes('file type') && this.isVideoResource) {
                            formattedValue = 'N/A';
                        } else {
                            formattedValue = this.addSpaceAfterSemicolon(value);
                        }
                        return { key, value: formattedValue };
                    });
                    console.log('this.displayedFields>>' + JSON.stringify(this.displayedFields));
                }
                this.showSpinner = false;
            })
            .catch(error => {
                this.showSpinner = false;
                console.error('Error fetching topic details==>', error.message);
            });
    }

    formatExpiryDate(date) {
       
        // return  new Intl.DateTimeFormat('en-US', {
        //             year: 'numeric',
        //             month: '2-digit',
        //             day: '2-digit'
        //         }).format(new Date(date));

        if (!date) return null;
    
        const d = new Date(date);
        if (isNaN(d.getTime())) return null;
        
        const year = d.getUTCFullYear();
        const month = String(d.getUTCMonth() + 1).padStart(2, '0');
        const day = String(d.getUTCDate()).padStart(2, '0');
        
        return `${month}/${day}/${year}`;
    }

    /**
         * Retrieves a list of collections from the server
         * and formats them for display in a dropdown or list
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
                console.error('Error getCollectionList::', error.message);
                this.showSpinner = false;
            });
    }
    /**
        * Generates the appropriate thumbnail URL based on file type
        * @param {string} fileType - The type of file (JPG, PNG, PDF, etc.)
        * @returns {string} The formatted thumbnail URL
        */

    getThumbnailURL(fileType) {
        if (!fileType) {
            return thumbURL.replace('rendition=ORIGINAL_png', 'rendition=THUMB720BY480');
        }

        let updatedThumbURL;

        switch (fileType.toUpperCase()) {
            case 'JPG':
                updatedThumbURL = thumbURL.replace('rendition=ORIGINAL_png', 'rendition=ORIGINAL_JPG');
                break;
            case 'PNG':
                updatedThumbURL = thumbURL.replace('rendition=ORIGINAL_png', 'rendition=ORIGINAL_PNG');
                break;
            case 'PDF':
                updatedThumbURL = thumbURL.replace('rendition=ORIGINAL_png', 'rendition=SVGZ');
                break;
            default:
                updatedThumbURL = thumbURL.replace('rendition=ORIGINAL_png', 'rendition=THUMB720BY480');
        }
        return updatedThumbURL;
    }

    /**
         * Adds a space after each semicolon in a string value
         * @param {string} value - The string to format
         * @returns {string} The formatted string with spaces after semicolons
         */

    addSpaceAfterSemicolon(value) {
        if (value && typeof value === 'string') {
            return value.replace(/;/g, '; ');
        }
        return value;
    }
    /**
         * Formats a date string into MM/DD/YYYY format
         * @param {string} value - The date string to format
         * @returns {string} The formatted date string
         */

    formatDate(value) {
        const date = new Date(value);
        if (!isNaN(date.getTime())) {
            const month = String(date.getMonth() + 1).padStart(2, '0');
            const day = String(date.getDate()).padStart(2, '0');
            const year = date.getFullYear();
            return `${month}/${day}/${year}`;
        }
        return value;
    }
    /**
        * Converts a file size from bytes to megabytes
        * @param {number} value - The file size in bytes
        * @returns {string} The formatted file size in MB
        */

    formatFileSize(value) {
        if (typeof value === 'number') {
            return (value / (1024 * 1024)).toFixed(2) + ' MB'; // Convert bytes to MB
        }
        return value;
    }
    /**
         * Redirects the user to the home page or a specified return URL
         * Cleans up 'type=null' parameters from the URL if present
         */

    // redirectToHome() {
    //     let redirectURL = (this.retUrl != null || this.retUrl != undefined) ? this.retUrl : '/home';
    //     console.log('redirectURL----->' + JSON.stringify(redirectURL));

    //     if (redirectURL.includes('type=null')) {
    //         // Remove 'type=null' from the URL
    //         redirectURL = redirectURL.replace('&type=null', '').replace('?type=null', '');
    //     }
    //     this[NavigationMixin.Navigate]({
    //         type: 'standard__webPage',
    //         attributes: {
    //             url: redirectURL
    //         }
    //     });
    // }

    redirectToHome() {
        let redirectURL = (this.retUrl && this.retUrl !== 'undefined') ? this.retUrl : '/home';
        console.log('redirectURL----->' + JSON.stringify(redirectURL));

        if (redirectURL.includes('type=null')) {
            redirectURL = redirectURL.replace('&type=null', '').replace('?type=null', '');
        }

        this[NavigationMixin.Navigate]({
            type: 'standard__webPage',
            attributes: {
                url: redirectURL
            }
        });
    }

    handleShowMenuclick(event){
        if(event.key === 'Enter'){
            this.handleShowMenu(event);
        }
    }


    /**
         * Toggles the visibility of the menu and fetches resource options
         */

    @track isMenuVisible = false;

    handleShowMenu() {
        event.stopPropagation();
        console.log('handleShowMenu event triggered');
        this.fetchResourceOptions();
        console.log('@@@ -> Here fetchResourceOptions ' + JSON.stringify(this.returnedoptions));
        // const showMenuEvent = new CustomEvent('showmenu', {
        //     detail: { itemId: this.itemId , gridType: this.contentType }
        // });
        // this.dispatchEvent(showMenuEvent);
        // this.isMenuVisible = !this.isMenuVisible;
        if (this.isMenuVisible) {
        // Menu is already open → close it
        this.isMenuVisible = false;
        window.removeEventListener("click", this.handleOutsideClick);
    } else {
        // Open the menu
        this.isMenuVisible = true;
        // Attach outside click listener
        window.addEventListener("click", this.handleOutsideClick);
    }
    }

    handleOutsideClick = (event) => {
    if (!event.target.closest(".dropdown-menu") &&
        !event.target.closest(".button-cls")) {
        // Clicked outside → close menu
        this.isMenuVisible = false;
        window.removeEventListener("click", this.handleOutsideClick);
    }
};
    /**
         * Retrieves menu options from the server
         */

    fetchResourceOptions() {
        console.log('Fetching menu options...');
        getMenuOption()
            .then(result => {
                console.log('Result of getMenuOption:', result);
                this.allMenuOption = result;
                this.assignMenuOption();
            })
            .catch(error => {
                console.error('Error in fetchResourceOptions:', error);
            });
    }
    /**
         * Filters and assigns menu options based on content type
         * Removes preview options from the returned options
         */


    assignMenuOption() {
        console.log('Assigning menu options based on content type:', this.contentType);
        this.returnedoptions = [];
        console.log('Initial returned options:', this.returnedoptions);

        // Log the length of allMenuOption to verify if it has any items
        console.log('All menu options length:', this.allMenuOption.length);
        console.log('All menu options content:', this.allMenuOption);

        for (const option of this.allMenuOption) {
            if (this.contentType.toLowerCase() === option.resourceType.toLowerCase()) {
                this.returnedoptions.push(option);
            }
        }

        this.returnedoptions = this.returnedoptions.filter(option => option.action !== 'preview');

        // if (this.dlMethod) {
        //     const printListArray = this.dlMethod.includes(';') ? this.dlMethod.split(';').map(item => item.trim().toLowerCase()) : [this.dlMethod.trim().toLowerCase()];
        //     if (!printListArray.includes('print')) {
        //         this.returnedoptions = this.returnedoptions.filter(option => option.label !== 'Print to customer');
        //     }
        // }else{
        //     this.returnedoptions = this.returnedoptions.filter(option => option.label !== 'Print to customer');
        // }

        const mapping = this.parseOptionsMapping(menuOptionsMapping);

        if (this.dlMethod) {
            const printListArray = this.processDlMethod(this.dlMethod);

            Object.keys(mapping).forEach(key => {
                if (!printListArray.includes(key.toLowerCase())) {
                    this.returnedoptions = this.returnedoptions.filter(option => option.label !== mapping[key]);
                }
            });
        } else {
            Object.values(mapping).forEach(optionToRemove => {
                this.returnedoptions = this.returnedoptions.filter(option => option.label !== optionToRemove);
            });
        }

        console.log('Final returned options:', JSON.stringify(this.returnedoptions));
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

    handleMenuItemEnterClick(event){
        if(event.key === 'Enter'){
            this.handleMenuItemClick(event);
        }
    }
    /**
        * Handles clicks on menu items and executes appropriate actions
        * Supports multiple actions: print, preview, download, open, email, 
        * add to collection, open link, and customizable options
        * @param {Event} event - The click event object
        */

    handleMenuItemClick(event) {
        try {
            const action = event.target.dataset.action;
            console.log(`Menu item clicked: ${action}`);
            const itemId = this.itemId;
            const externalLinkURL = event.target.dataset.externalLink;
            if (externalLinkURL != undefined) {
                this.externalLinkURLValue = externalLinkURL;
            } else {
                this.externalLinkURLValue = null;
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
            switch (action) {
                case 'print':
                    this.showPrintUser = true;
                    console.log(`Print item ${itemId}`);
                    break;
                case 'preview':
                    this.handlePreview(itemId);
                    break;
                case 'download':
                    this.handleDownload(itemId);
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
                    this.addToCollection();
                    break;
                case 'openlink':
                    console.log(`Add item openlink ${itemId} ${this.contentType} to collection`);
                    if (this.contentType == 'Collections') {
                        this[NavigationMixin.Navigate]({
                            type: 'standard__webPage',
                            attributes: {
                                url: '/resources/collections/view?cid=' + itemId
                            }
                        });
                    }
                    if (this.contentType == 'Folder') {
                        window.open('/healtheq/resources?folderId=' + itemId + '&type=Folder', '_self');
                    }
                    if (this.contentType == 'External link') {
                        console.log('External link');
                        this.handleOpenExternal(externalLinkURL);
                    }
                    if (this.contentType == 'Artbank') {
                        console.log('Artbank');
                        this.handleOpenExternal(externalLinkURL);
                    }
                    break;
                case 'Customizable':
                    console.log(`Add item Customizable ${itemId} to collection`);
                    this.redirectToTBT(itemId);
                    break;
            }
        } catch (error) {
            console.log('Error in handleMenuClick>>>', error);
            console.log('Error in handleMenuClick##>>>' + error.message);
        }
    }

    /**
         * Navigates to the Browse All resources page
         */


    handleBrowseAll() {
        this[NavigationMixin.Navigate]({
            type: 'standard__webPage',
            attributes: {
                url: '/resources?type=Browse%20All'
            }
        });
    }
    /**
        * Handles resource download based on resource type
        * Saves download activity for customer profiles
        * Uses different download methods for video vs non-video resources
        */

    handleDownload() {
        this.isDownload = true;
        // if (this.profileName == customerProfileName) {
            this.saveDownloadActivity();
        // }

        const videoTypes = allowedTypes.split(';').map(type => type.trim());

        if (videoTypes.includes(this.currentContentType) && this.videoSourcePath?.trim()) {
            this.handleVideoDownload();
        } else {
            const anchor = document.createElement('a');
            anchor.href = this.downloadURL;
            anchor.target = '_self';
            anchor.download = this.resourceName;
            document.body.appendChild(anchor);
            anchor.click();
            document.body.removeChild(anchor);
        }
    }
    /**
         * Handles video resource downloads using AWS pre-signed URLs
         * Makes authenticated requests to fetch and download video content
         */

    async handleVideoDownload() {

        console.log('IsVideo>>> ' + this.isVideoResource);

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

                let s3URL = awsPreSignedURL + this.videoSourcePath;
                console.log('AWS Video Download>>>', s3URL);
                this.showSpinner = true;

                fetch(s3URL, requestOptions)
                    .then((response) => response.text())
                    .then((result) => {
                        const parsedResult = JSON.parse(result);
                        console.log('AWS Video Download parsedResult >>>', parsedResult);
                        if (parsedResult.statusCode === 200 && parsedResult.body) {
                            this.preSignedUrl = parsedResult.body["Preview URL"];
                        }
                        if (this.isVideoResource) {
                            this.iframeurl = this.preSignedUrl;
                            this.downloadURL = this.preSignedUrl;
                            this.showSpinner = false;
                        }
                        if (this.preSignedUrl && this.isDownload) {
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
            console.log('e--->>' + JSON.stringify(e.message));
        }
    }
    /**
         * Handles the actual download process using a pre-signed URL
         * Creates a temporary link to download the file with proper extension
         */

    /**handlePresignedDownload() {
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

                // Use the inferred file extension
                link.download = this.resourceName + '.' + fileExtension;
                link.click();

                URL.revokeObjectURL(blobUrl);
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

    /**
         * Fetches resource-specific data including content type, document ID, 
         * and file information. Handles different types of resources (PDF, Video)
         * and sets up appropriate URLs and tokens for viewing
         */
    resourceData() {
        this.showSpinner = true;
        getResourceData({ recordId: this.topicId[0] })
            .then((result) => {
                if (result.message) {
                    this[NavigationMixin.Navigate]({
                        type: 'standard__webPage',
                        attributes: {
                            url: `/error`
                        }
                    });
                }

                console.log('result of getResourceData>>', result);
                this.contentDocumentId = result.contentVersion.ContentDocumentId;
                this.resourceCode = result.contentVersion.MSD_CORE_Resource_Code__c;
                this.contentType = result.contentVersion.MSD_CORE_HEQ_Content_Type__c;
                this.dlMethod = result.contentVersion.MSD_CORE_Fulfillment_Method__c;
                this.itemId = result.contentVersion.Id;
                console.log('Content Type:', this.contentType);
                //Shravan- For the title namein preview
                // document.getElementById("document-title").textContent = contentVersion.Title;
                // console.log('document.getElementById("document-title")==>>>', document-title);
                /**
                 * Change made for issue with manual upload
                 */
                this.resourceName = result.contentVersion.Title;
                this.videoSourcePath = result.contentVersion.MSD_CORE_S3_Source_Path__c;
                if (result.contentVersion.MSD_CORE_HEQ_Content_Type__c !== 'Video' && result.contentVersion.FileType == 'PDF') {
                    this.iframeurl = sitepath + '/sfc/servlet.shepherd/document/download/' + result.contentVersion.ContentDocumentId + '?operationContext=S1#toolbar=0';
                    this.downloadURL = sitepath + '/sfc/servlet.shepherd/document/download/' + result.contentVersion.ContentDocumentId + '?operationContext=S1#toolbar=0';
                }
                if(result.contentVersion.MSD_CORE_HEQ_Content_Type__c !== 'Video' && result.contentVersion.FileType != 'PDF'){
                    this.iframeurl = '';
                    this.downloadURL = sitepath + '/sfc/servlet.shepherd/document/download/' + result.contentVersion.ContentDocumentId + '?operationContext=S1#toolbar=0';
                }
                if (result.contentVersion.MSD_CORE_HEQ_Content_Type__c == 'Video') {
                    this.videoResource = true;
                    console.log('DocId>>> ' + result.contentVersion.MSD_CORE_Doc_Id__c);
                    this.showSpinner = true;

                    this.handleVideoDownload();

                    // getDocumentToken({ documentId: result.contentVersion.MSD_CORE_Doc_Id__c })
                    //     .then((result) => {
                    //         if (result) {
                    //             this.iframeurl = vvpmURL + '/ui/approved_viewer?api=true&token=' + result + '&email=undefined&orgid=undefined&width=10000';
                    //             this.isVideoFile = true;
                    //         }
                    //         console.log('Token>>>', result);
                    //         this.showSpinner = false;
                    //     })
                    //     .catch((error) => {
                    //         console.log('error in getResourceData>>>', error);
                    //         this.showSpinner = false;
                    //     })

                }

                if (result.contentVersion.MSD_CORE_Status__c == 'Draft') {
                    this.hideDownload = true;
                } else {
                    this.hideDownload = false;
                }
                this.showSpinner = false;
            })
            .catch((error) => {
                console.log('error in getResourceData>>>', error.message.body);
                this.showSpinner = false;
            })
    }

    /**
         * Records download activity for a resource
         * Saves download history and records user activity
         * Handles both regular downloads and collection-specific downloads
         */
    saveDownloadActivity() {
        console.log('saveDownloadActivity Called');
        saveDownloadHistory({ resourceId: this.topicId[0], cid: this.cid })
            .then((result) => {
                console.log('saveDownloadHistory ', result);
            })
            .catch((error) => {
                console.log('Error in saveDownloadActivity>>>', error);
            })

        let currentURL = window.location.href;
        let urlArr = [];
        if (typeof currentURL !== "undefined") {
            console.log("currentURL is not undefined");
            urlArr = currentURL.split('cid=');
            console.log('### urlArr ' + urlArr);
            if (urlArr.length <= 1) {
                urlArr = currentURL.split('cid%3D');
                console.log('### urlArr ' + urlArr);
            }
        }
        let collectionIdParam = '';
        if (urlArr.length > 1) {
            collectionIdParam = urlArr[1];
        }
        console.log('$$$ Preview collectionIdParam ' + collectionIdParam);
        recordDownloadAndPreview({ resourceId: this.topicId[0], isDownload: true, collectionIdParam: collectionIdParam })
            .then(() => {
                console.log('### User Activity Recorded');
            })
            .catch(error => {
                console.log('### Error Occcured while recording User Activity');
            });
    }
    /**
         * Redirects to the Template Builder Tool (TBT) with appropriate parameters
         * @param {string} itemId - The ID of the template to be customized
         */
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
         * Handles sending email notifications about resources
         * @param {Array} arr - Array of user information for email recipients
         * Sends emails with resource details and handles success/error states
         */
    handleSendEmail(arr) {
        this.showSpinner = true;
        console.log('Send Email>>>', arr);
        sendEmailNotification({
            userInfoMapList: arr,
            orderNum: this.itemId,
            resourceName: this.resourceName,
            resourceID: this.resourceCode,
            username: this.fullName,
            recordID: this.itemId,
            userId: this.userId,
            externallink: this.externalLinkURLValue,
            videoLink: this.contentType
        }).then((result) => {
            console.log('result of sendEmailNotification>>', result);
            // this.showPopup = true;
            this.showPopupWithMessage('Successfully sent.');
            console.log('successpopup', this.showPopup);
            this.showSpinner = false;
        }).catch(error => {
            console.log('Error in sendEmailNotification: ' + JSON.stringify(error));
            this.showSpinner = false;
        });

        this.showuser = false;
    }
    /**
        * Adds selected resources to the shopping cart
        * @param {Array} data - Array of selected customers
        * @param {boolean} selfprint - Flag indicating if this is a self-print request
        */
    handleAddToCart(data, selfprint) {
        this.showSpinner = true;
        let idList = data.map(item => item.id);
        let resourceId = [this.itemId];
        // resourceId.push(this.item.id);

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
     * Closes the email modal dialog
     */
    closeEmailModal() {
        this.showuser = false;
    }
    /**
         * Closes the print modal dialog
         */
    closeModal() {
        this.showPrintUser = false;
    }
    /**
         * Closes the customer selection modal
         */
    closeCustomerModel(event) {
        this.showPrintUser = false;
    }
    /**
        * Handles customer selection event from the customer picker component
        * Processes selected customers for either print or email delivery
        * @param {Event} event - The customer selection event
        */
    getSelectedCustomer(event) {
        const getSelectedCustomer = event.detail;
        console.log('getSelectedCustomer:', JSON.stringify(event.detail));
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
    }
    /**
         * Handles collection dropdown change event
         * Validates the selection and updates the selected collection ID
         * @param {Event} event - The change event from the collection dropdown
         */
    handleCollectionChange(event) {
        const inputField = this.template.querySelector('[data-id="collectioncombo"]');
        const value = inputField.value.trim();
        if (value === '') {
            inputField.setCustomValidity('Please pick from the drop-down or create new');
            inputField.reportValidity();
        } else {
            this.selecteddocCollectionId = event.detail.value;
            console.log('this.selecteddocCollectionId', this.selecteddocCollectionId);
            inputField.setCustomValidity('');
        }
    }
    /**
        * Processes the collection submission
        * Validates selection and adds resource to the selected collection
        * Handles duplicate resource cases and shows appropriate messages
        * @param {Event} event - The submission event
        */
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
            console.log('this.selecteddocRecordId###', this.contentDocumentId);
            console.log('this.selecteddocCollectionId###', this.selecteddocCollectionId);
            addResourceToCollection({
                "collectionId": this.selecteddocCollectionId,
                "resourceId": this.contentDocumentId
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
    /**
        * Closes the collection confirmation modal
        * @param {Event} event - The close event
        */
    handleCloseConfirmModel(event) {
        this.isConfirmModel = false;
    }

    // Toast Message
    showNotification(type, message) {
        this.template.querySelector('c-custom-toast').showToast(type, message);
    }

    // Close icon click on Resource 
    /**
    * Handles resource close action
    * Dispatches a custom event with resource details
    */
    closeResource() {
        const closeresource = new CustomEvent('closeresourceclick', {
            detail: { id: this.contentDocumentId, name: this.resourceName }
        })
        this.dispatchEvent(closeresource);
    }

    // For Model Open(Add to Collection)
    /**
     * Opens the Add to Collection modal
     * Sets up selected resource information for collection addition
     */
    addToCollection(event) {
        this.selectedResourceName = this.resourceName;
        this.selecteddocRecordId = this.contentDocumentId;
        this.isCollectionModel = true;
    }
    /**
         * Closes the Add to Collection modal
         */
    handleCloseCollectionModel() {
        this.isCollectionModel = false;
    }
    /**
         * Navigates to the new collection creation page
         * Passes the current resource ID as a parameter
         */
    handleCreateNew(event) {
        let resourceId = this.itemId;
        this[NavigationMixin.Navigate]({
            type: 'standard__webPage',
            attributes: {
                url: `/resources/collections/new?resourceId=${encodeURIComponent(resourceId)}`
            }
        });
    }
}