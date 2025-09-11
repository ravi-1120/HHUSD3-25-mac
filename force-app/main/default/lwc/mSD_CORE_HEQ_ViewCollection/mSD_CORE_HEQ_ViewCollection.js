import { LightningElement, track, wire } from 'lwc';
import { CurrentPageReference } from 'lightning/navigation';
import { NavigationMixin } from 'lightning/navigation';
import USER_ID from '@salesforce/user/Id';

//Apex Classes
import getCollectionRecord from '@salesforce/apex/MSD_CORE_HEQ_CollectionController.getCollectionRecord';
// import getResources from '@salesforce/apex/MSD_CORE_HEQ_CollectionController.getResourcesFromCollection';
import getResources from '@salesforce/apex/MSD_CORE_HEQ_CollectionController.getResourcesFromCollectionData';
import removeResourceFromCollection from '@salesforce/apex/MSD_CORE_HEQ_CollectionController.removeResourceFromCollection';
import deleteCollection from '@salesforce/apex/MSD_CORE_HEQ_CollectionController.deleteCollection';
import shareCollection from '@salesforce/apex/MSD_CORE_HEQ_CollectionController.shareCollection';
import getSharedCustomer from '@salesforce/apex/MSD_CORE_HEQ_CollectionController.getSharedCustomer';
import unShareCollection from '@salesforce/apex/MSD_CORE_HEQ_CollectionController.unShareCollection';
import getUser from '@salesforce/apex/MSD_CORE_HEQ_HeaderController.getuser';
// import getCustomerCollectionList from '@salesforce/apex/MSD_CORE_HEQ_CollectionController.getCustomerCollections';
import getCustomerCollectionList from '@salesforce/apex/MSD_CORE_HEQ_CollectionController.getCustomerCollectionsRecords';
import getResourceCountsForCollections from '@salesforce/apex/MSD_CORE_HEQ_CollectionController.getResourceCountsForCollections';
import sendRegistrationInvite from '@salesforce/apex/MSD_CORE_HEQ_AuthController.sendRegistrationInvite';
import saveResourcesInCollection from '@salesforce/apex/MSD_CORE_HEQ_CollectionController.saveResourcesInCollection';
import updateLastaccessedDate from '@salesforce/apex/MSD_CORE_HEQ_CollectionController.updateLastaccessedDate';

//Static Resource
import noImage from '@salesforce/resourceUrl/MSD_CORE_HEQ_No_Image';

//Custom Labels
import isInvitedMsg from '@salesforce/label/c.MSD_CORE_HEQ_IsInvitedMsg';
import thumbURL from '@salesforce/label/c.MSD_CORE_HEQ_SandboxURL';
import sharedWith from '@salesforce/label/c.MSD_CORE_HEQ_Shared_With';
import noResults from '@salesforce/label/c.MSD_CORE_No_Results';
import addMoreResource from '@salesforce/label/c.MSD_CORE_HEQ_Add_New_Resource';
import collectionItem from '@salesforce/label/c.MSD_CORE_HEQ_Collection_Item';
import addItem from '@salesforce/label/c.MSD_CORE_HEQ_Add_Item';
import noItemsShared from '@salesforce/label/c.MSD_CORE_HEQ_No_Collection_Shared';
import customerProfileName from '@salesforce/label/c.MSD_CORE_HEQ_CustomerProfile';
import aeProfileName from '@salesforce/label/c.MSD_CORE_HEQ_AEProfile';
import home from '@salesforce/label/c.MSD_CORE_HEQ_Home';
import sitepath from '@salesforce/label/c.MSD_CORE_HEQ_SitePath_For_Download';
import collections from '@salesforce/label/c.MSD_CORE_HEQ_Collections';
import addnewcollection from '@salesforce/label/c.MSD_CORE_HEQ_AddNewCollection';
import firstname from '@salesforce/label/c.MSD_CORE_Firstname';
import lastname from '@salesforce/label/c.MSD_CORE_Lastname';
import email from '@salesforce/label/c.MSD_CORE_Email';
import last_accessed_date from '@salesforce/label/c.MSD_CORE_Last_accessed_date';
import actions from '@salesforce/label/c.MSD_CORE_HEQ_Actions';
import noshared1 from '@salesforce/label/c.MSD_CORE_HEQ_NoSharedCustomer1';
import noshared2 from '@salesforce/label/c.MSD_CORE_HEQ_NoSharedCustomer2';
import confirmcollectiontext from '@salesforce/label/c.MSD_CORE_HEQ_ConfirmCollectionText';
import removeuser from '@salesforce/label/c.MSD_CORE_HEQ_Remove_user';
import sharedby from '@salesforce/label/c.MSD_CORE_HEQ_Shared_by';
import sharedon from '@salesforce/label/c.MSD_CORE_HEQ_Shared_on';
import collectionMsg from '@salesforce/label/c.MSD_CORE_HEQ_Collection_Message';
import Close from '@salesforce/label/c.MSD_CORE_Close_Btn';
import successMsg3 from '@salesforce/label/c.MSD_CORE_HEQ_Collection_error_msg1';
import errorMsg2 from '@salesforce/label/c.MSD_CORE_HEQ_Collection_error_msg2';
import successMsg2 from '@salesforce/label/c.MSD_CORE_HEQ_Collection_error_msg3';
import errorMsg4 from '@salesforce/label/c.MSD_CORE_HEQ_Collection_error_msg4';
import successmsg1 from '@salesforce/label/c.MSD_CORE_HEQ_Collection_success_msg1';
import items from '@salesforce/label/c.MSD_CORE_HEQ_Collection_Items';
import selectCustomer from '@salesforce/label/c.MSD_CORE_HEQ_Select_customer';
import noitems from '@salesforce/label/c.MSD_CORE_HEQ_No_items';
import additems from '@salesforce/label/c.MSD_CORE_HEQ_Add_Items';
import reinvite from '@salesforce/label/c.MSD_CORE_HEQ_Reinvite';
import deleteconfirmation from '@salesforce/label/c.MSD_CORE_HEQ_DeleteConfirmationMsg';
import cancel from '@salesforce/label/c.MSD_CORE_Cancel';
import deletext from '@salesforce/label/c.MSD_CORE_Delete';
import deleteconfirm from '@salesforce/label/c.MSD_CORE_HEQ_DeleteConfirmation';

import communityPath from '@salesforce/community/basePath';

// Form Factor
import formfactor from '@salesforce/client/formFactor';

export default class MSD_CORE_HEQ_ViewCollection extends NavigationMixin(LightningElement) {

    @track activeTab = 'resources';
    @track collectionData = [];
    @track showConfirmationModal = false;
    @track collectionToDelete = null;
    @track resources = [];
    @track isModalOpen = false;
    @track recToDelete;
    @track showuser = false;
    @track sharedCustomerData = [];
    @track nosharedCustomer = false;
    @track unsharecollectionpopup = false;
    @track selectedcustomerid;
    @track unregistercustomer;
    @track isCustomer = false;
    @track isAccountExe = false;
    @track collectionRecord;
    @track showSpinner = false;
    @track selectedcustomername;
    @track selectedcustomeremail;
    @track showResourceModel = false;
    @track showPopup = false;
    @track formfactorvalMob;
    @track popupMessage = '';

    trueOrFalse = true;
    isSpinnerFalse = false;

    collectionId;
    userId = USER_ID;
    popupTitle;
    collectionItems;

    labels = {
        sharedWith,
        noResults,
        collectionItem,
        addItem,
        noItemsShared,
        addMoreResource,
        home,
        collections,
        addnewcollection,
        firstname,
        lastname,
        email,
        last_accessed_date,
        actions,
        noshared1,
        noshared2,
        removeuser,
        confirmcollectiontext,
        isInvitedMsg,
        successmsg1,
        successMsg3,
        errorMsg2,
        errorMsg4,
        successMsg2,
        sharedby,
        sharedon,
        collectionMsg,
        Close,
        items,
        selectCustomer,
        noitems,
        additems,
        reinvite,
        deleteconfirmation,
        cancel,
        deletext,
        deleteconfirm
    };

    @track menuOptions = [
        { action: 'download', label: 'Download', downloadActive: true, isModelBox: false },
        { action: 'preview', label: 'Preview & Details', downloadActive: false, isModelBox: false }
    ];

    get isResourcesEmpty() {
        return this.resources.length === 0;
    }

    @wire(CurrentPageReference)
    getStateParameters(currentPageReference) {
        if (currentPageReference) {
            this.collectionId = currentPageReference?.state?.cid;
            this.showSpinner = true;
            this.fetchResource();
            this.fetchCollectionData();
        }
    }

    connectedCallback() {
        this.showSpinner = true;
        this.getSharedCustomer();
        this.formfactorvalMob = formfactor == "Small" ? true : false;
        getUser({ userId: USER_ID })
            .then(result => {
                try{
                    if (result.Profile.Name == customerProfileName) {
                        this.isCustomer = true;
                        this.showSpinner = true;
                        this.loadCollectionRecord();
                        this.updateLastaccessedDate();
                    }
                    if (result.Profile.Name != customerProfileName) {
                        this.isAccountExe = true;
                    }
                    // this.showSpinner = false;
                } catch(error) {
                    cosole.log('error>>>',error);
                    cosole.log('error>cs>>'+error);
                }
            })
            .catch(error => {
                console.log("getUser Collection Page" ,error);
                console.log("getUser Collection Page" + JSON.stringify(error));
            }).finally(() => {
                if(this.isSpinnerFalse){
                    this.showSpinner = false;
                }
            })
    }

    getSharedCustomer() {
        this.showSpinner = true;
        getSharedCustomer({ collectionId: this.collectionId })
            .then(result => {
                console.log('result of getSharedCustomer::>', result);
                console.log('result of getSharedCustomer::>', result.length);
                if (result.length == 0) {
                    this.nosharedCustomer = true;
                    // this.showSpinner = false;
                } else {
                    this.nosharedCustomer = false;
                    // this.showSpinner = false;
                    this.sharedCustomerData = result.map(customer => {
                        return {
                            ...customer,
                            // formattedLastLoginDate: this.formatDate(customer.LastLoginDate)
                            LastAccessedDate: customer.LastAccessedDate
                        };
                    });
                }
            })
            .catch(error => {
                // this.showSpinner = false;
                console.log('error of getSharedCustomer::>>' + JSON.stringify(error));
            }).finally(() => {
                if(this.isSpinnerFalse){
                    this.showSpinner = false;
                }
            })
    }

    formatDate(dateString) {
        const formattedCreatedDate = dateString
            ? new Intl.DateTimeFormat('en-US', {
                year: 'numeric',
                month: '2-digit',
                day: '2-digit',
                hour: '2-digit',
                minute: '2-digit',
                hour12: true,
                timeZone: 'America/New_York',
            }).format(new Date(dateString))
            : '';
        return formattedCreatedDate;
    }

    async loadCollectionRecord() {
        try {
            this.showSpinner = true;
            const result = await getCustomerCollectionList({ collectionId: this.collectionId });
            if (result) {
                console.log('Collection View Record', result);
                let collRecord = result[0];
                let updatedURL = this.getThumbnailURL('THUMB');
                this.collectionRecord = {
                    ...collRecord,
                    imageUrl: collRecord.imageUrl ? updatedURL + collRecord.imageUrl : noImage,
                    resourceCount: 0
                };

                const resourceCounts = await getResourceCountsForCollections({ collectionIds: [this.collectionId] });

                if (resourceCounts && resourceCounts[this.collectionId]) {
                    this.collectionRecord.resourceCount = resourceCounts[this.collectionId];
                }
                console.log('this.collectionRecord>>>' + this.collectionRecord.resourceCount);
                console.log('this.collectionRecord>>>' + JSON.stringify(this.collectionRecord.resourceCount));
                // this.showSpinner = false;
            }
        } catch (error) {
            console.error('Error loadCollectionRecord:', error);
        } finally {
            this.showSpinner = false;
        }
    }

    updateLastaccessedDate() {
        this.showSpinner = true;
        updateLastaccessedDate({ collectionId: this.collectionId })
            .then(result => {
                console.log('result of updateLastaccessedDate::>', result);
                this.showSpinner = false;
            })
            .catch(error => {
                console.log('error of updateLastaccessedDate::>>' + JSON.stringify(error));
                this.showSpinner = false;
            });
    }

    sendInvite(event) {
        this.showSpinner = true;
        let accId = event.currentTarget.dataset.id;
        sendRegistrationInvite({ accountId: accId })
            .then(result => {
                if (result == 'Success') {
                    //this.template.querySelector('c-custom-toast').showToast('success', this.labels.isInvitedMsg);
                    this.showPopupWithMessage(this.labels.isInvitedMsg);
                    //this.showPopup = true;
                    this.sharedCustomerData = this.sharedCustomerData.map(record => {
                        if (record.Id === accId && record.isInvited === false) {
                            return { ...record, isInvited: true };
                        }
                        return record;
                    });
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

    closePopup() {
        const successMessages = [
            this.labels.successMsg2,
            this.labels.isInvitedMsg,
            this.labels.successmsg1,
            this.labels.successMsg3
        ];

        if (successMessages.includes(this.popupMessage)) {
            this.showResourceModel = false;
        } else {
            this.showResourceModel = true;
        }
        this.showPopup = false;
        this.popupMessage = '';
    }

    redirectToHome() {
        this.showSpinner = true;
        this[NavigationMixin.Navigate]({
            type: 'standard__webPage',
            attributes: {
                url: '/home'
            }
        });
    }

    redirectToHomeEvent(event) {
        if (event.keyCode === 13) {
            this.showSpinner = true;
            this[NavigationMixin.Navigate]({
                type: 'standard__webPage',
                attributes: {
                    url: '/home'
                }
            });
        }
    }

    handleShowMenu(event) {
        event.stopPropagation();
        const { itemId, gridType, category } = event.detail;
        let itemUpdate;
        if (gridType === 'grid1') itemUpdate = this.collectionItems;

        itemUpdate = itemUpdate.map(item => {
            if (item.id === itemId) {
                return { ...item, showMenu: !item.showMenu };
            }
            return { ...item, showMenu: false };
        });
        

        if (gridType === 'grid1') {
            this.collectionItems = itemUpdate;
        }

        // Manage outside click listener
            // if (this.collectionItems.some(item => item.showMenu)) {
            //     window.addEventListener("click", this.handleOutsideClick);
            // } else {
            //     window.removeEventListener("click", this.handleOutsideClick);
            // }
    }

    handleMenuClick(event) {
        const { action, itemId } = event.detail;

        switch (action) {
            case 'print':
                console.log(`Print item ${itemId}`);
                break;
            case 'preview':
                console.log(`Preview item ${itemId}`);
                break;
            case 'download':
                console.log(`Download item ${itemId}`);
                break;
            case 'email':
                console.log(`Email item ${itemId}`);
                break;
            case 'addToCollection':
                console.log(`Add item ${itemId} to collection`);
                break;
        }
        //this.handleShowMenu({ detail: { itemId, gridType: event.detail.gridType } });
        this.collectionItems = this.collectionItems.map(item => ({
        ...item,
        showMenu: false
    }));

    // window.removeEventListener("click", this.handleOutsideClick);
        
    }

//     handleOutsideClick = (event) => {
//     if (!event.target.closest(".menu-content") &&
//         !event.target.closest(".threetileDotsCls") &&
//         !event.target.closest(".dropdownicon")) {

//         // close all menus
//         this.collectionItems = this.collectionItems.map(item => ({
//             ...item,
//             showMenu: false
//         }));

//         window.removeEventListener("click", this.handleOutsideClick);
//     }
// };

    closeDropdown() {
    this.collectionItems = this.collectionItems.map(item => ({
        ...item,
        showMenu: false
    }));
}

    fetchResource() {
        this.showSpinner = true;
        if (this.collectionId) {
            getResources({ collectionId: this.collectionId })
                .then(result => {
                    console.log('Fetch Resources New result->', result);
                    result.sort((a, b) => new Date(b.CreatedDate) - new Date(a.CreatedDate));
                    this.resources = result.map(item => {
                        let headerclassval = 2;
                        let filetype;
                        if (item.FileType == 'PDF') {
                            headerclassval = 2;
                            filetype = 'Static';
                        }
                        if (item.MSD_CORE_Video_Resource__c) {
                            headerclassval = 5;
                            filetype = 'Video';
                        }
                        if (item.FileType == 'Customizable') {
                            headerclassval = 1;
                            filetype = 'Customizable';
                        }
                        if (item.FileType == 'Folder/Campaign') {
                            headerclassval = 3;
                            filetype = 'Folder/Campaign';
                        }
                        if (item.FileType == "Business review summary") {
                            //menuOptions = this.getMenuOptions("Business review summary");
                            filetype = 'Business review summary';
                            headerclassval = 8;
                        }
                        if (item.FileType == "Slides") {
                            filetype = 'Slides';
                            headerclassval = 8;
                        }
                        if (item.FileType == "NIA Report") {
                            filetype = 'NIA Report';
                            headerclassval = 8;
                        }
                        // let updatedURL = this.getThumbnailURL(item.FileType) + item.Id;

                        let updatedURL;

                        // If the Resource has Custom Thumbnail (Static Resource)

                        if(item.MSD_CORE_HEQ_Is_Custom_Thumbnail__c){
                            let resourceStaticCode = '';
                            if (item.MSD_CORE_Resource_Code__c) {
                                resourceStaticCode = item.MSD_CORE_Resource_Code__c.replace(/-/g, '_');
                            }
                            updatedURL = communityPath + '/sfsites/c/resource/' + resourceStaticCode;
                        } else {
                            updatedURL = this.getThumbnailURL(item.FileType) + item.Id;
                        }


                        let descriptionVal = item.MSD_CORE_Therapeutic_Area__c ? item.MSD_CORE_Therapeutic_Area__c.replace(/;/g, ', ') : item.MSD_CORE_Therapeutic_Area__c;
                        let topicVal = item.MSD_CORE_Topic__c ? item.MSD_CORE_Topic__c.replace(/;/g, ', ') : item.MSD_CORE_Topic__c;

                        let expirationDate;
                        if (item.MSD_CORE_Expiration_Date__c) {
                            // expirationDate = new Intl.DateTimeFormat('en-US', {
                            //     year: 'numeric',
                            //     month: '2-digit',
                            //     day: '2-digit'
                            // }).format(new Date(item.MSD_CORE_Expiration_Date__c));

                            let [year, month, day] = item.MSD_CORE_Expiration_Date__c.split("-");
                            let dateObj = new Date(year, month - 1, day);
                            expirationDate = new Intl.DateTimeFormat('en-US', {
                                year: 'numeric',
                                month: '2-digit',
                                day: '2-digit'
                            }).format(new Date(dateObj));
                            console.log('>>>expirationDate>>',expirationDate);
                        }

                        let menuOptions;
                        console.log('### item.FileType ' + item.FileType);
                        console.log('### item.MSD_CORE_HEQ_Content_Type__c ' + item.MSD_CORE_HEQ_Content_Type__c);

                        if (item.MSD_CORE_HEQ_Content_Type__c == "External link") {
                            console.log('### item.FileType 1 ' + item.FileType);
                            console.log('### item.MSD_CORE_HEQ_Content_Type__c 1 ' + item.MSD_CORE_HEQ_Content_Type__c);
                            console.log('### updatedURL ' + updatedURL);
                            if (this.profileName != customerProfileName) {
                                menuOptions = [
                                    { action: 'openlink', label: 'Open', downloadActive: false, externalLinkURL: item.MSD_CORE_HEQ_URL__c },
                                    { action: 'email', label: 'Email to customer', downloadActive: false, isModelBox: false, externalLinkURL: '' },
                                    { action: 'addToCollection', label: 'Add to collection', downloadActive: false, isModelBox: true, externalLinkURL: '' }
                                ];
                            } else if (this.profileName === customerProfileName) {
                                menuOptions = [
                                    { action: 'openlink', label: 'Open', downloadActive: false, externalLinkURL: item.MSD_CORE_HEQ_URL__c }
                                ];
                            }
                            headerclassval = 7;
                            //updatedURL = noImage;
                        } else if (item.MSD_CORE_HEQ_Content_Type__c == "Artbank") {
                            headerclassval = 7;
                        }
                        else if (item.MSD_CORE_HEQ_Content_Type__c == "Video") {
                            if (this.profileName != customerProfileName) {
                                menuOptions = [
                                    { action: 'download', label: 'Download', downloadActive: true },
                                    { action: 'preview', label: 'Preview & Details', downloadActive: false, isModelBox: false },
                                    { action: 'email', label: 'Email to customer', downloadActive: false, isModelBox: false },
                                    { action: 'addToCollection', label: 'Add to collection', downloadActive: false, isModelBox: true }
                                ];
                            } else if (this.profileName === customerProfileName) {
                                menuOptions = [
                                    { action: 'download', label: 'Download', downloadActive: true },
                                    { action: 'preview', label: 'Preview & Details', downloadActive: false, isModelBox: false }
                                ];
                            }
                            headerclassval = 5;
                        }
                        else if (item.MSD_CORE_HEQ_Content_Type__c === "Folder/Campaign") {
                            menuOptions = [
                                { action: 'open', label: 'Open', downloadActive: false }
                            ];
                            updatedURL = 'data:image/svg+xml;base64,' + btoa(`
                            <svg xmlns="http://www.w3.org/2000/svg" width="98" height="98" viewBox="0 0 98 98" fill="none">
                            <path d="M84.2188 28.5578H49.8613L38.6354 17.8199C38.4925 17.6862 38.3046 17.6111 38.109 17.6094H13.7812C12.0873 17.6094 10.7188 18.9779 10.7188 20.6719V77.3281C10.7188 79.0221 12.0873 80.3906 13.7812 80.3906H84.2188C85.9127 80.3906 87.2812 79.0221 87.2812 77.3281V31.6203C87.2812 29.9264 85.9127 28.5578 84.2188 28.5578ZM80.3906 73.5H17.6094V24.5H35.6494L47.0955 35.4484H80.3906V73.5Z" fill="black" fill-opacity="0.45"/>
                            </svg>
                        `);
                            headerclassval = 3;
                        }
                        else if (item.MSD_CORE_HEQ_Content_Type__c == "Customizable") {
                            if (this.profileName != customerProfileName) {
                                menuOptions = [
                                    { action: 'Customizable', label: 'Customize', downloadActive: false },
                                    { action: 'addToCollection', label: 'Add to collection', downloadActive: false, isModelBox: true }
                                ];
                            } else if (this.profileName === customerProfileName) {
                                menuOptions = [
                                    { action: 'addToCollection', label: 'Add to collection', downloadActive: false, isModelBox: true }
                                ];
                            }
                            headerclassval = 1;
                        }
                        else if (item.MSD_CORE_HEQ_Content_Type__c == "Business review summary" || item.MSD_CORE_HEQ_Content_Type__c == "Slides" || item.MSD_CORE_HEQ_Content_Type__c == "NIA Report") {
                            headerclassval = 8;
                        }

                        if (!menuOptions) {
                            menuOptions = this.menuOptions;
                        }
                        console.log('### updatedURL before return ' + updatedURL);
                        return {
                            id: item.Id,
                            title: item.Title,
                            subtitle: item.MSD_CORE_Topic__c,
                            imageUrl: updatedURL,
                            contentDocumentId: item.ContentDocumentId,
                            isBookmarked: item.isBookmarked == 'true' ? true : false,
                            heading: this.getFileTypeByResource(item.MSD_CORE_HEQ_Content_Type__c),
                            boldText: item.Title,
                            normalText: descriptionVal,
                            normalText1: topicVal,
                            code: item.MSD_CORE_Resource_Code__c,
                            expiryDays: expirationDate,
                            headerClass: `header-color-${headerclassval}`,
                            headerClasslist: `header-color-list-${headerclassval}`,
                            showMenu: false,
                            isSelectedTile: false,
                            isSelectedList: false,
                            dlMethod: item.MSD_CORE_Fulfillment_Method__c,
                            downloadLink: sitepath + '/sfc/servlet.shepherd/document/download/' + item.ContentDocumentId + '?operationContext=S1',
                            isNewItem: item.MSD_CORE_IsNewItem__c == 'true' ? true : false,
                            resourceType: item.MSD_CORE_HEQ_Content_Type__c,
                            menuOptions: menuOptions,
                            externalLinkURL: item.MSD_CORE_HEQ_URL__c,
                            lastmodifieddate: item.LastModifiedDate,
                            CreatedDate: item.CreatedDate,
                            s3SourceURL: item.MSD_CORE_S3_Source_Path__c
                        };
                    });

                    //New
                    console.log('Collection Items - 1');
                    this.collectionItems = result.map(item => {
                        let headerclassval = 2;
                        let filetype;
                        if (item.FileType == 'PDF') {
                            headerclassval = 2;
                            filetype = 'Static';
                        }
                        if (item.MSD_CORE_Video_Resource__c) {
                            headerclassval = 5;
                            filetype = 'Video';
                        }
                        if (item.FileType == 'Customizable') {
                            headerclassval = 1;
                            filetype = 'Customizable';
                        }
                        if (item.FileType == 'Folder/Campaign') {
                            headerclassval = 3;
                            filetype = 'Folder/Campaign';
                        }

                        // let updatedURL = this.getThumbnailURL(item.FileType) + item.Id;

                        let updatedURL;

                        // If the Resource has Custom Thumbnail (Static Resource)

                        if(item.MSD_CORE_HEQ_Is_Custom_Thumbnail__c){
                            let resourceStaticCode = '';
                            if (item.MSD_CORE_Resource_Code__c) {
                                resourceStaticCode = item.MSD_CORE_Resource_Code__c.replace(/-/g, '_');
                            }
                            updatedURL = communityPath + '/sfsites/c/resource/' + resourceStaticCode;
                        } else {
                            updatedURL = this.getThumbnailURL(item.FileType) + item.Id;
                        }

                        let descriptionVal = item.MSD_CORE_Therapeutic_Area__c ? item.MSD_CORE_Therapeutic_Area__c.replace(/;/g, ', ') : item.MSD_CORE_Therapeutic_Area__c;
                        let topicVal = item.MSD_CORE_Topic__c ? item.MSD_CORE_Topic__c.replace(/;/g, ', ') : item.MSD_CORE_Topic__c;

                        let expirationDate;
                        if (item.MSD_CORE_Expiration_Date__c) {
                            // expirationDate = new Intl.DateTimeFormat('en-US', {
                            //     year: 'numeric',
                            //     month: '2-digit',
                            //     day: '2-digit'
                            // }).format(new Date(item.MSD_CORE_Expiration_Date__c));

                            let [year, month, day] = item.MSD_CORE_Expiration_Date__c.split("-");
                            let dateObj = new Date(year, month - 1, day);
                            expirationDate = new Intl.DateTimeFormat('en-US', {
                                year: 'numeric',
                                month: '2-digit',
                                day: '2-digit'
                            }).format(new Date(dateObj));
                            console.log('>>>expirationDate>>',expirationDate);
                        }

                        let menuOptions;
                        if (item.MSD_CORE_HEQ_Content_Type__c == "External link") {
                            if (this.profileName != customerProfileName) {
                                menuOptions = [
                                    { action: 'openlink', label: 'Open', downloadActive: false, externalLinkURL: item.MSD_CORE_HEQ_URL__c },
                                    { action: 'email', label: 'Email to customer', downloadActive: false, isModelBox: false, externalLinkURL: '' },
                                    { action: 'addToCollection', label: 'Add to collection', downloadActive: false, isModelBox: true, externalLinkURL: '' }
                                ];
                            } else if (this.profileName === customerProfileName) {
                                menuOptions = [
                                    { action: 'openlink', label: 'Open', downloadActive: false, externalLinkURL: item.MSD_CORE_HEQ_URL__c }
                                ];
                            }
                            headerclassval = 7;
                            //updatedURL = noImage;
                        } else if (item.MSD_CORE_HEQ_Content_Type__c == "Artbank") {
                            headerclassval = 7;
                        }
                        else if (item.MSD_CORE_HEQ_Content_Type__c == "Video") {
                            if (this.profileName != customerProfileName) {
                                menuOptions = [
                                    { action: 'download', label: 'Download', downloadActive: true },
                                    { action: 'preview', label: 'Preview & Details', downloadActive: false, isModelBox: false },
                                    { action: 'email', label: 'Email to customer', downloadActive: false, isModelBox: false },
                                    { action: 'addToCollection', label: 'Add to collection', downloadActive: false, isModelBox: true }
                                ];
                            } else if (this.profileName === customerProfileName) {
                                menuOptions = [
                                    { action: 'download', label: 'Download', downloadActive: true },
                                    { action: 'preview', label: 'Preview & Details', downloadActive: false, isModelBox: false }
                                ];
                            }
                            headerclassval = 5;
                        }
                        else if (item.MSD_CORE_HEQ_Content_Type__c === "Folder/Campaign") {
                            menuOptions = [
                                { action: 'open', label: 'Open', downloadActive: false }
                            ];
                            updatedURL = 'data:image/svg+xml;base64,' + btoa(`
                            <svg xmlns="http://www.w3.org/2000/svg" width="98" height="98" viewBox="0 0 98 98" fill="none">
                            <path d="M84.2188 28.5578H49.8613L38.6354 17.8199C38.4925 17.6862 38.3046 17.6111 38.109 17.6094H13.7812C12.0873 17.6094 10.7188 18.9779 10.7188 20.6719V77.3281C10.7188 79.0221 12.0873 80.3906 13.7812 80.3906H84.2188C85.9127 80.3906 87.2812 79.0221 87.2812 77.3281V31.6203C87.2812 29.9264 85.9127 28.5578 84.2188 28.5578ZM80.3906 73.5H17.6094V24.5H35.6494L47.0955 35.4484H80.3906V73.5Z" fill="black" fill-opacity="0.45"/>
                            </svg>
                        `);
                            headerclassval = 3;
                        }
                        else if (item.MSD_CORE_HEQ_Content_Type__c == "Customizable") {
                            if (this.profileName != customerProfileName) {
                                menuOptions = [
                                    { action: 'Customizable', label: 'Customize', downloadActive: false },
                                    { action: 'addToCollection', label: 'Add to collection', downloadActive: false, isModelBox: true }
                                ];
                            } else if (this.profileName === customerProfileName) {
                                menuOptions = [
                                    { action: 'addToCollection', label: 'Add to collection', downloadActive: false, isModelBox: true }
                                ];
                            }
                            headerclassval = 1;
                        }
                        else if (item.MSD_CORE_HEQ_Content_Type__c == "Business review summary" || item.MSD_CORE_HEQ_Content_Type__c == "Slides" || item.MSD_CORE_HEQ_Content_Type__c == "NIA Report") {
                            headerclassval = 8;
                        }


                        if (!menuOptions) {
                            menuOptions = this.menuOptions;
                        }

                        return {
                            id: item.Id,
                            title: item.Title,
                            subtitle: item.MSD_CORE_Topic__c,
                            imageUrl: updatedURL,
                            contentDocumentId: item.ContentDocumentId,
                            isBookmarked: item.isBookmarked == 'true' ? true : false,
                            heading: this.getFileTypeByResource(item.MSD_CORE_HEQ_Content_Type__c),
                            boldText: item.Title,
                            normalText: descriptionVal,
                            normalText1: topicVal,
                            code: item.MSD_CORE_Resource_Code__c,
                            expiryDays: expirationDate,
                            headerClass: `header-color-${headerclassval}`,
                            headerClasslist: `header-color-list-${headerclassval}`,
                            showMenu: false,
                            isSelectedTile: false,
                            dlMethod: item.MSD_CORE_Fulfillment_Method__c,
                            isSelectedList: false,
                            downloadLink: sitepath + '/sfc/servlet.shepherd/document/download/' + item.ContentDocumentId + '?operationContext=S1',
                            isNewItem: item.MSD_CORE_IsNewItem__c == 'true' ? true : false,
                            resourceType: item.MSD_CORE_HEQ_Content_Type__c,
                            menuOptions: menuOptions,
                            externalLinkURL: item.MSD_CORE_HEQ_URL__c,
                            lastmodifieddate: item.LastModifiedDate,
                            CreatedDate: item.CreatedDate,
                            s3SourceURL: item.MSD_CORE_S3_Source_Path__c
                        };
                    })
                })
                .catch(error => {
                    console.log('error-->' ,error);
                    console.log('error-->' +error);
                    console.log('error-->' + JSON.stringify(error.message));
                })
                .finally(() => {
                    this.isSpinnerFalse = true;
                    this.showSpinner = false;
                });
        }
    }

    getFileTypeByResource(resourceType) {
        let resType = '';
        switch (resourceType) {
            case 'External link':
                resType = 'External link';
                break;
            case 'Customizable':
                resType = 'Customizable';
                break;
            case 'Folder/Campaign':
                resType = 'Folder/Campaign';
                break;
            case 'Video':
                resType = 'Video';
                break;
            case 'Static':
                resType = 'Static';
                break;
            case 'Business review summary':
                resType = 'Business review summary';
                break;
            case 'Slides':
                resType = 'Slides';
                break;
            case 'NIA Report':
                resType = 'Nia Report';
                break;        
            case 'Artbank':
                resType = 'Artbank';
                break;
            default:
                resType = 'Static';
                break;
        }

        return resType;
    }

    handleDeleteIcon(event) {
        const { id, name } = event.detail;
        this.recToDelete = id;
        this.popupTitle = name;
        this.isModalOpen = true;
    }

    closeModal() {
        this.isModalOpen = false;
    }

    handleDelete() {
        this.showSpinner = true;
        removeResourceFromCollection({ contentDocumentId: this.recToDelete, collectionId: this.collectionId })
            .then(result => {
                if (result) {
                    console.log('removeResource1>>' , result);
                    try{
                        this.fetchResource();
                    } catch(error) {
                        console.log('Error<<<>>>>',error);
                        console.log('Error<<<>>>>'+error);
                    }
                    this.closeModal();
                    // this.showSpinner = false;
                }
            })
            .catch((error) => {
                //console.log('error->' + JSON.stringify(error));
                this.closeModal();
                this.showSpinner = false;
                console.log('this.error----->' ,error);
            });
    }

    fetchCollectionData() {
        this.showSpinner = true;
        if (this.collectionId) {
            console.log('collection ID' + this.collectionId);
            getCollectionRecord({ collectionId: this.collectionId, userId: this.userId })
                .then(result => {
                    console.log('resultcreateddate--------> ' + JSON.stringify(result));
                    if (result) {
                        const rawDate = result.createdDate;
                        console.log('rawDate----->' + rawDate);
                        const [datePart, timePart] = rawDate.split(' '); // Split date and time
                        const [month, day, year] = datePart.split('-'); // Split date components

                        // Format the date as MM-DD-YYYY HH:MM:SS without timezone changes
                        const formattedDate = `${month}/${day}/${year} ${timePart}`;
                        console.log('formattedDate---->' + JSON.stringify(formattedDate));
                        this.collectionData = {
                            ...result,
                            createdDate: formattedDate,
                            ThumbnailUrl: result.imageUrl ? `${thumbURL}${result.imageUrl}` : noImage
                        };

                        console.log('this.collectionData----->' + JSON.stringify(this.collectionData));
                    } else {
                        this.collectionData = null;
                    }
                    this.error = null;
                    console.log('Collection Data ' + JSON.stringify(result));
                    console.log('Collection Data ' + JSON.stringify(this.collectionData));
                })
                .catch(error => {
                    console.log('error->' + JSON.stringify(error));
                    this.collectionData = null;
                    this.error = error.body ? error.body.message : 'Unknown error occurred';
                    
                    console.error('Error fetching collection record:', this.error);
                })
                .finally(() => {
                    if(this.isSpinnerFalse){
                        this.showSpinner = false;
                    }
                });
        }
    }

    handleBackClick() {
        this.showSpinner = true;
        this[NavigationMixin.Navigate]({
            type: 'standard__webPage',
            attributes: {
                url: '/resources/collections'
            }
        });
    }
    
    handleBackEvt(event) {
        if (event.keyCode === 13) {
            this.showSpinner = true;
            this[NavigationMixin.Navigate]({
                type: 'standard__webPage',
                attributes: {
                    url: '/resources/collections'
                }
            });
        }
    }

    handleEditClick(event) {
        console.log('Edit button clicked');
        let clId = event.currentTarget.dataset.id;
        this.showSpinner = true;
        this[NavigationMixin.Navigate]({
            type: 'standard__webPage',
            attributes: {
                url: '/resources/collections/edit?cid=' + clId
            }
        });
    }
    
    handleEditEvt(event) {
        console.log('Edit button clicked');
        if (event.keyCode === 13) {
            let clId = event.currentTarget.dataset.id;
            this.showSpinner = true;
            this[NavigationMixin.Navigate]({
                type: 'standard__webPage',
                attributes: {
                    url: '/resources/collections/edit?cid=' + clId
                }
            });
        }
    }

    handleDeleteClick(event) {
        this.collectionToDelete = event.currentTarget.dataset.id;
        console.log('handleDeleteClick: collectionToDelete', this.collectionToDelete);
        this.showConfirmationModal = true;
    }

    handleDeleteEvt(event) {
        if (event.keyCode === 13) {
            this.collectionToDelete = event.currentTarget.dataset.id;
            console.log('handleDeleteClick: collectionToDelete', this.collectionToDelete);
            this.showConfirmationModal = true;
        }
    }

    closeConfirmationModal() {
        this.showConfirmationModal = false;
        this.collectionToDelete = null;
    }

    handleDeleteConfirm() {
        console.log('handleDeleteConfirm: Initiating collection delete process.');
        console.log('handleDeleteConfirm: Collection ID to delete:', this.collectionToDelete);

        this.showSpinner = true;
        deleteCollection({ collectionId: this.collectionToDelete })
            .then(result => {
                console.log('handleDeleteConfirm:::>', result);
                if (result === 'Collection deleted successfully') {
                    this.collections(); // Refresh the collections list after deletion
                    this.showConfirmationModal = false;
                    //this.showNotification('success', 'Collection has been successfully deleted.');
                    this.showPopupWithMessage(this.labels.successmsg1);
                    this.collectionToDelete = null;
                } else {
                    console.error('handleDeleteConfirm: ' + result);
                    //this.showNotification('Error', 'Error deleting collection', 'error');
                    this.showPopupWithMessage(this.labels.errorMsg4);
                }
                this.showSpinner = false;
            })
            .catch(error => {
                console.error('handleDeleteConfirm: Error deleting collection:', error);
                this.showSpinner = false;
            });
    }

    collections() {
        this[NavigationMixin.Navigate]({
            type: 'standard__webPage',
            attributes: {
                url: '/resources/collections'
            }
        });
    }

    handleAddItemClick() {
        this.showResourceModel = true;
    }

    // Resource
    handleSelectedResources(event) {
        this.handleSaveResourceInCollection(event.detail.resources);
    }

    handlecloseAddItem() {
        this.showResourceModel = false;
    }

    handleSaveResourceInCollection(resourceids) {
        this.showSpinner = true;
        console.log('resourceids>>>>', resourceids);
        console.log('resourceids>>>>' + JSON.stringify(resourceids));
        console.log('this.collectionId>>>>' + JSON.stringify(this.collectionId));

        saveResourcesInCollection({ collectionId: this.collectionId, documentIds: resourceids })
            .then(result => {
                console.log('result>>>', result);
                if (result == 'Already added!') {
                    //this.showNotification('error', 'Resource is already in this collection');
                    this.showPopupWithMessage(this.labels.successMsg3);
                    this.handlecloseAddItem();
                    this.fetchResource();
                } else if (result == 'No Document Selected!') {
                    console.log('No document selected to add');
                    //this.showNotification('error', 'No item is selected. Please select a resource to add to the collection.');
                    this.handlecloseAddItem();
                    this.showPopupWithMessage(this.labels.errorMsg2);
                    this.showSpinner = false;
                    console.log('Spinner status after No Document Selected: ', this.showSpinner);
                } else {
                    this.handlecloseAddItem();
                    this.fetchResource();
                }
                // this.showSpinner = false;
            })
            .catch(error => {
                console.log('error->' + JSON.stringify(error));
                this.showSpinner = false;
            });
    }

    handleTabClick(event) {
        this.activeTab = event.target.dataset.tab;
    }

    get resourcesTabClass() {
        return `tab-button ${this.activeTab === 'resources' ? 'active' : ''}`;
    }

    get sharedWithTabClass() {
        return `tab-button ${this.activeTab === 'sharedWith' ? 'active' : ''}`;
    }

    get isResourcesActive() {
        return this.activeTab === 'resources';
    }

    get isSharedWithActive() {
        return this.activeTab === 'sharedWith';
    }

    showPopupWithMessage(message) {
        this.popupMessage = message;
        this.showPopup = true;
    }

    handleselectuserClick(event) {
        console.log('Handle Select User');
        this.showuser = true;
    }

    closeCustomerModal(event) {
        console.log('closeCustomerModal');
        this.showuser = false;
    }

    handleSaveUser(event) {
        console.log('handleSaveUser');
    }

    handlePreview(event) {
        let resourceId = event.target.dataset.id;
        resourceId = resourceId.split('-');
        this[NavigationMixin.Navigate]({
            type: 'standard__webPage',
            attributes: {
                url: `/resources/preview?recordId=${encodeURIComponent(resourceId[0])}`
            }
        });
    }

    closeCustomerModel() {
        this.showuser = false;
    }

    getSelectedCustomer(event) {
        console.log('getSelectedCustomer' + JSON.stringify(event.detail));
        this.shareCollectionToUser(event.detail.data);
    }

    shareCollectionToUser(cids) {
        this.showSpinner = true;
        console.log('JSON.stringify(cids)>>>' + JSON.stringify(cids));
        shareCollection({ customerData: JSON.stringify(cids), collectionId: this.collectionId })
            .then(result => {
                console.log('result of sharecollection::>>', result);
                if (result == 'Already Shared!') {
                    //this.showNotification('success', 'Collection is already shared with selected users!');
                    this.showPopupWithMessage(this.labels.successMsg2);
                }
                this.showSpinner = false;
                this.showuser = false;
                this.getSharedCustomer();
            })
            .catch(error => {
                console.error('error of sharecollection::>>' + JSON.stringify(error));
                this.showSpinner = false;
                this.showuser = false;
            });
    }

    handleunsharecollection(event) {
        this.showSpinner = true;
        if (event.currentTarget.dataset.isregister == 'true') {
            this.selectedcustomerid = event.currentTarget.dataset.id;
            this.unregistercustomer = null;
        } else {
            this.unregistercustomer = event.currentTarget.dataset.id;
            this.selectedcustomerid = null;
        }
        console.log('this.selectedcustomerid>>' + this.selectedcustomerid);
        console.log('this.unregistercustomer>>' + this.unregistercustomer);
        this.selectedcustomername = event.currentTarget.dataset.fname + ' ' + event.currentTarget.dataset.lname;
        this.selectedcustomeremail = event.currentTarget.dataset.email;
        this.unsharecollectionpopup = true;
        this.showSpinner = false;
    }

    unshareCollection() {
        this.showSpinner = true;
        unShareCollection({ customerId: this.selectedcustomerid, collectionId: this.collectionId, unregistercustomer: this.unregistercustomer })
            .then(result => {
                console.log('result of unsharecollection::>>', result);
                this.unsharecollectionpopup = false;
                this.getSharedCustomer();
                this.showSpinner = false;
            })
            .catch(error => {
                console.error('error of unShareCollection::>>' + JSON.stringify(error));
                this.showSpinner = false;
                this.unsharecollectionpopup = false;
            });
    }

    closeUnshareModal() {
        this.unsharecollectionpopup = false;
    }

    navigateToCollections() {
        this[NavigationMixin.Navigate]({
            type: 'standard__webPage',
            attributes: {
                url: '/resources/collections'
            }
        });
    }

    navigateToCollectionsEv(event) {
        if (event.keyCode === 13) {
            this[NavigationMixin.Navigate]({
                type: 'standard__webPage',
                attributes: {
                    url: '/resources/collections'
                }
            });
        }
    }

    navigateToNewCollections() {
        this[NavigationMixin.Navigate]({
            type: 'standard__webPage',
            attributes: {
                url: '/resources/collections/new'
            }
        });
    }

    getThumbnailURL(fileType) {
        console.log('ThumbURL Return ' + fileType);
        let updatedThumbURL;

        switch (fileType.toUpperCase()) {
            case 'JPG':
                updatedThumbURL = thumbURL.replace('rendition=ORIGINAL_png', 'rendition=THUMB720BY480');
                console.log('Updated ThumbURL for JPG:', updatedThumbURL);
                break;
            case 'PNG':
                updatedThumbURL = thumbURL.replace('rendition=ORIGINAL_png', 'rendition=THUMB720BY480');
                console.log('Updated ThumbURL for PNG:', updatedThumbURL);
                break;
            case 'PDF':
                updatedThumbURL = thumbURL.replace('rendition=ORIGINAL_png', 'rendition=THUMB720BY480');
                break;
            case 'THUMB':
                updatedThumbURL = thumbURL.replace('rendition=ORIGINAL_png', 'rendition=THUMB720BY480');
                console.log('updatedThumbURL for Thumbnail------>', updatedThumbURL);
                break;
            default:
                updatedThumbURL = thumbURL.replace('rendition=ORIGINAL_png', 'rendition=THUMB720BY480');
        }

        console.log('Updated ThumbURL:', updatedThumbURL);
        return updatedThumbURL;
    }


}