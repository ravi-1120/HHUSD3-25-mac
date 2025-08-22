import { LightningElement, track, wire } from 'lwc';
import { NavigationMixin } from 'lightning/navigation';
import { CurrentPageReference } from 'lightning/navigation';

import USER_ID from '@salesforce/user/Id';

//Apex Classes
import getImages from '@salesforce/apex/MSD_CORE_HEQ_CollectionController.getImages';
import createCollection from '@salesforce/apex/MSD_CORE_HEQ_CollectionController.createCollection';
import updateCollection from '@salesforce/apex/MSD_CORE_HEQ_CollectionController.updateCollection';
import getCollectionRecord from '@salesforce/apex/MSD_CORE_HEQ_CollectionController.getCollectionRecord';
import getResourceData from '@salesforce/apex/MSD_CORE_HEQ_CollectionController.getResourceData';

//Custom Labels
import thumbURL from '@salesforce/label/c.MSD_CORE_HEQ_SandboxURL';
import newCollection from '@salesforce/label/c.MSD_CORE_HEQ_New_Collection';
import createBtn from '@salesforce/label/c.MSD_CORE_Create';
import cancelBtn from '@salesforce/label/c.MSD_CORE_Cancel';
import cllName from '@salesforce/label/c.MSD_CORE_HEQ_Collection_Name';
import pleaseEnterCLName from '@salesforce/label/c.MSD_CORE_HEQ_Please_Enter_CLName';
import collectionplaceholder from '@salesforce/label/c.MSD_CORE_HEQ_CollectionName_Placeholder';
import bannderHeader from '@salesforce/label/c.MSD_CORE_HEQ_Banner_Header_Title';
import browseBtn from '@salesforce/label/c.MSD_CORE_Browse';
import removeBtn from '@salesforce/label/c.MSD_CORE_Remove';
import closeBtn from '@salesforce/label/c.MSD_CORE_Close_Btn';
import activeLabel from '@salesforce/label/c.MSD_CORE_HEQ_Active_Label';
import save from '@salesforce/label/c.MSD_CORE_Save';
import editcollection from '@salesforce/label/c.MSD_CORE_HEQ_EditCollection';
import home from '@salesforce/label/c.MSD_CORE_HEQ_Home';
import sitepath from '@salesforce/label/c.MSD_CORE_HEQ_SitePath_For_Download';
import collectionbannerheader from '@salesforce/label/c.MSD_CORE_HEQ_CollectionModelHeader';
import addnewcollection from '@salesforce/label/c.MSD_CORE_HEQ_AddNewCollection';
import collections from '@salesforce/label/c.MSD_CORE_HEQ_Collections';
import newcollection from '@salesforce/label/c.MSD_CORE_HEQ_NewCollection';
import itemselected from '@salesforce/label/c.MSD_CORE_HEQ_itemselected';
import formfactor from '@salesforce/client/formFactor';
import aeProfileName from '@salesforce/label/c.MSD_CORE_HEQ_AEProfile';
import customerProfileName from '@salesforce/label/c.MSD_CORE_HEQ_CustomerProfile';
import selectBanner from '@salesforce/label/c.MSD_CORE_HEQ_Select_Banner';

//Static Resource
import noImage from '@salesforce/resourceUrl/MSD_CORE_HEQ_No_Image';

import communityPath from '@salesforce/community/basePath';

export default class mSD_CORE_HEQ_UserCollections extends NavigationMixin(LightningElement) {

    @track collectionName = '';
    @track selectedImageUrl = '';
    @track collectionData = {};
    @track images = [];
    @track isModalOpen = false;
    @track isSelectedImage = false;
    @track isThumbnailUrl = false;
    @track isEdit = false;
    @track resourceId;
    @track resource = [];
    @track showSpinner = false;
    @track showresource = false;
    @track containerclass = '';
    @track containerclass2 = '';
    @track bannerRequired = false;

    collectionId;
    userId = USER_ID;
    resId;
    nameError;
    allValid;

    labels = {
        newCollection,
        createBtn,
        cancelBtn,
        cllName,
        pleaseEnterCLName,
        bannderHeader,
        browseBtn,
        removeBtn,
        closeBtn,
        activeLabel,
        save,
        editcollection,
        home,
        collectionplaceholder,
        collectionbannerheader,
        collections,
        addnewcollection,
        newcollection,
        itemselected,
        selectBanner
    };

    connectedCallback() {
        this.containerclass = formfactor == "Small" ? "maincontainermobile" : "maincontainer";
        this.containerclass2 = formfactor == "Small" ? "slds-modal__container modelwidthmob" : "slds-modal__container modelwidth";
        this.editUrl();
        this.loadImages();
        if (this.resourceId) {
            this.showresource = true;
            this.getResourceData();
        }
    }

    renderedCallback() {
        this.isSelectedImage = this.selectedImageUrl ? true : false;
    }

    @wire(CurrentPageReference)
    getStateParameters(currentPageReference) {
        if (currentPageReference) {
            this.collectionId = currentPageReference.state?.cid;
            this.resourceId = currentPageReference.state?.resourceId;
            this.fetchCollectionData();
        }
    }

    fetchCollectionData() {
        this.showSpinner = true;
        if (this.collectionId) {
            getCollectionRecord({ collectionId: this.collectionId, userId: this.userId })
                .then(result => {
                    console.log('Result from getCollectionRecord:', result);
                    if (result) {
                        this.collectionData = {
                            ...result,
                            ThumbnailUrl: result.imageUrl !== '' ? `${thumbURL}${result.imageUrl}` : 'noImage'
                        };
                        const versionId = this.extractVersionId(this.collectionData.ThumbnailUrl);
                        this.isThumbnailUrl = !!versionId;
                    } else {
                        this.collectionData = {};
                        this.isThumbnailUrl = false;
                    }
                    this.error = null;
                    this.showSpinner = false;
                })
                .catch(error => {
                    this.collectionData = {};
                    this.isThumbnailUrl = false;
                    this.error = error.body ? error.body.message : 'Unknown error occurred';
                    this.showSpinner = false;
                    console.error('Error fetching collection record:', this.error);
                });
        }
    }

    getResourceData() {
        this.showSpinner = true;
        getResourceData({ resourceId: this.resourceId })
            .then(result => {
                console.log('result of getResourceData>>', result);
                let headerclassval = 2;
                let filetype;
                if (result.FileType == 'PDF') {
                    headerclassval = 2;
                    filetype = 'Static';
                }
                if (result.MSD_CORE_Video_Resource__c) {
                    headerclassval = 5;
                    filetype = 'Video';
                }
                if (result.FileType == 'Customizable') {
                    headerclassval = 1;
                    filetype = 'Customizable';
                }
                if (result.FileType == 'Folder/Campaign') {
                    headerclassval = 3;
                    filetype = 'Folder/Campaign';
                }
                // let updatedURL = this.getThumbnailURL(result.FileType) + result.Id;

                let updatedURL;

                // If the Resource has Custom Thumbnail (Static Resource)

                if(result.MSD_CORE_HEQ_Is_Custom_Thumbnail__c){
                    let resourceStaticCode = '';
                    if (result.MSD_CORE_Resource_Code__c) {
                        resourceStaticCode = result.MSD_CORE_Resource_Code__c.replace(/-/g, '_');
                    }
                    updatedURL = communityPath + '/sfsites/c/resource/' + resourceStaticCode;
                } else {
                    updatedURL = this.getThumbnailURL(result.FileType) + result.Id;
                }

                let descriptionVal = result.MSD_CORE_Therapeutic_Area__c ? result.MSD_CORE_Therapeutic_Area__c.replace(/;/g, ', ') : result.MSD_CORE_Therapeutic_Area__c;
                let topicVal = result.MSD_CORE_Topic__c ? result.MSD_CORE_Topic__c.replace(/;/g, ', ') : result.MSD_CORE_Topic__c;

                let expirationDate;
                if (result.MSD_CORE_Expiration_Date__c) {
                    expirationDate = new Intl.DateTimeFormat('en-US', {
                        year: 'numeric',
                        month: '2-digit',
                        day: '2-digit'
                    }).format(new Date(result.MSD_CORE_Expiration_Date__c));
                }

                let menuOptions;
                if (result.MSD_CORE_HEQ_Content_Type__c == "External link") {
                    if (this.profileName != customerProfileName) {
                        menuOptions = [
                            { action: 'openlink', label: 'Open', downloadActive: false, externalLinkURL: result.MSD_CORE_HEQ_URL__c },
                            { action: 'email', label: 'Email to customer', downloadActive: false, isModelBox: false, externalLinkURL: '' },
                            { action: 'addToCollection', label: 'Add to collection', downloadActive: false, isModelBox: true, externalLinkURL: '' }
                        ];
                    } else if (this.profileName === customerProfileName) {
                        menuOptions = [
                            { action: 'openlink', label: 'Open', downloadActive: false, externalLinkURL: result.MSD_CORE_HEQ_URL__c }
                        ];
                    }
                    headerclassval = 7;
                    // updatedURL = noImage;
                }
                else if (result.MSD_CORE_HEQ_Content_Type__c == "Video") {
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
                else if (result.MSD_CORE_HEQ_Content_Type__c === "Folder") {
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
                else if (result.MSD_CORE_HEQ_Content_Type__c == "Customizable") {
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
                else if (result.MSD_CORE_HEQ_Content_Type__c == "Business review summary" || result.MSD_CORE_HEQ_Content_Type__c == "Slides" || result.MSD_CORE_HEQ_Content_Type__c == "NIA Report") {
                    headerclassval = 8;
                }

                if (!menuOptions) {
                    menuOptions = this.menuOptions;
                }
                this.resource = {
                    id: result.Id,
                    title: result.Title,
                    subtitle: result.MSD_CORE_Topic__c,
                    imageUrl: updatedURL,
                    contentDocumentId: result.ContentDocumentId,
                    isBookmarked: result.isBookmarked == 'true' ? true : false,
                    heading: this.getFileTypeByResource(result.MSD_CORE_HEQ_Content_Type__c),
                    boldText: result.Title,
                    normalText: descriptionVal,
                    normalText1: topicVal,
                    code: result.MSD_CORE_Resource_Code__c,
                    expiryDays: expirationDate,
                    headerClass: `header-color-${headerclassval}`,
                    headerClasslist: `header-color-list-${headerclassval}`,
                    showMenu: false,
                    isSelectedTile: false,
                    isSelectedList: false,
                    downloadLink: sitepath + '/sfc/servlet.shepherd/document/download/' + result.ContentDocumentId + '?operationContext=S1',
                    isNewItem: result.MSD_CORE_IsNewItem__c == 'true' ? true : false,
                    resourceType: result.MSD_CORE_HEQ_Content_Type__c,
                    menuOptions: menuOptions,
                    externalLinkURL: result.MSD_CORE_HEQ_URL__c,
                    lastmodifieddate: result.LastModifiedDate
                }

                console.log('this.resource>>' + JSON.stringify(this.resource));

                this.showSpinner = false;
            })
            .catch(error => {
                console.error('Error getting resource data:', error);
                console.error('Error getting resource data:' + error.message);
                console.error('Error getting resource data:' + JSON.stringify(error.message));
                this.showSpinner = false;
            });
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
            case 'Folder':
                resType = 'Folder';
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
            default:
                resType = 'Static';
                break;
        }

        return resType;
    }

    getThumbnailURL(fileType) {
        let updatedThumbURL;
        switch (fileType.toUpperCase()) {
            case 'JPG':
                updatedThumbURL = thumbURL.replace('rendition=ORIGINAL_png', 'rendition=ORIGINAL_Jpg');
                break;
            case 'PNG':
                updatedThumbURL = thumbURL.replace('rendition=ORIGINAL_png', 'rendition=ORIGINAL_Png');
                break;
            case 'PDF':
                updatedThumbURL = thumbURL.replace('rendition=ORIGINAL_png', 'rendition=SVGZ');
                break;
            default:
                updatedThumbURL = thumbURL.replace('rendition=ORIGINAL_png', 'rendition=SVGZ');
        }
        return updatedThumbURL;
    }

    handleSubmit() {
        console.log('handleSubmit Called>>>', this.allValid + ' ' + this.isSelectedImage + ' ' + this.collectionName);
        this.validateInput();
        this.allValid = [
            ...this.template.querySelectorAll('lightning-input')
        ].reduce((validSoFar, inputCmp) => {
            inputCmp.reportValidity();
            return validSoFar && inputCmp.checkValidity();
        }, true);

        if (this.allValid && this.isSelectedImage) {
            const imageUrls = this.resId || this.extractVersionId(this.collectionData.ThumbnailUrl) || '';
            // create collection
            this.createCollection(imageUrls, null);
        } else {
            const firstInvalidInput = [...this.template.querySelectorAll('lightning-input, lightning-combobox, lightning-textarea, lightning-radio-group')]
                .find(inputCmp => !inputCmp.checkValidity());
            if (firstInvalidInput) {
                firstInvalidInput.focus();
            }
            if (this.isSelectedImage == false) {
                this.bannerRequired = true;
            } else {
                this.bannerRequired = false;
            }
        }
    }

    // Create Collection
    createCollection(imageUrls, resourceId) {
        this.showSpinner = true;
        createCollection({ name: this.collectionName.trim(), imageUrls: imageUrls, resourceId: resourceId })
            .then((result) => {
                console.log('createCollection result>>', result);
                if (result === 'Name already used.') {
                    this.nameError = 'Collection with the same name already exists';
                } else if (result === 'Success') {
                    this.nameError = false;
                    this.resetFields();
                    this.navigateToCollections();
                }
                this.showSpinner = false;
            })
            .catch(error => {
                console.error('Error:', error);
                this.showSpinner = false;
            });
    }

    handleUpdate() {
        const name = this.collectionName || this.collectionData.name || '';
        const imageUrls = this.resId || this.extractVersionId(this.collectionData.ThumbnailUrl) || '';

        this.validateInput();
        this.allValid = [
            ...this.template.querySelectorAll('lightning-input')
        ].reduce((validSoFar, inputCmp) => {
            inputCmp.reportValidity();
            return validSoFar && inputCmp.checkValidity();
        }, true);

        if (this.allValid && (this.isSelectedImage || imageUrls)) {
            // Update Collection record
            updateCollection({ collectionId: this.collectionId, name, imageUrls })
                .then((result) => {
                    if (result === 'Repeated Name') {
                        this.nameError = 'Collection with the same name already exists';
                    } else if (result === 'Success') {
                        this.nameError = false;
                        this.resetFields();
                        this.navigateToCollections();
                    }
                })
                .catch(error => {
                    console.error('Error:', error);
                    this.dispatchEvent(new CustomEvent('showtoast', {
                        detail: {
                            title: 'Error',
                            message: 'An error occurred while updating the collection. Please try again.',
                            variant: 'error'
                        }
                    }));
                });
        } else {
            const firstInvalidInput = [...this.template.querySelectorAll('lightning-input, lightning-combobox, lightning-textarea, lightning-radio-group')]
                .find(inputCmp => !inputCmp.checkValidity());
            if (firstInvalidInput) {
                firstInvalidInput.focus();
            }

            // if (this.isSelectedImage == false && !this.isEdit) {
            //     this.bannerRequired = true;
            // } else {
            //     this.bannerRequired = false;
            // }
        }
    }

    // Handle Create Collection with Resource
    handleCreatewithResource() {
        this.validateInput();
        this.allValid = [
            ...this.template.querySelectorAll('lightning-input')
        ].reduce((validSoFar, inputCmp) => {
            inputCmp.reportValidity();
            return validSoFar && inputCmp.checkValidity();
        }, true);

        if (this.allValid && this.isSelectedImage) {
            const imageUrls = this.resId || this.extractVersionId(this.collectionData.ThumbnailUrl) || '';
            // create collection with Resource
            this.createCollection(imageUrls, this.resourceId);
        } else {
            const firstInvalidInput = [...this.template.querySelectorAll('lightning-input, lightning-combobox, lightning-textarea, lightning-radio-group')]
                .find(inputCmp => !inputCmp.checkValidity());
            if (firstInvalidInput) {
                firstInvalidInput.focus();
            }

            if (this.isSelectedImage == false) {
                this.bannerRequired = true;
            } else {
                this.bannerRequired = false;
            }
        }
    }

    validateInput() {
        const inputField = this.template.querySelector('[data-id="clName"]');
        const value = inputField.value.trim();

        if (value === '') {
            inputField.setCustomValidity('Please enter a valid collection name');
        } else {
            inputField.setCustomValidity('');
        }

        inputField.reportValidity();
    }

    loadImages() {
        this.showSpinner = true;
        getImages()
            .then(result => {
                this.images = result.map(img => {
                    let updatedThumbURL = thumbURL;

                    if (img.fileType === 'JPG') {
                        updatedThumbURL = thumbURL.replace('ORIGINAL_Png', 'ORIGINAL_Jpg');
                    }
                    this.showSpinner = false;
                    return {
                        Id: img.id,
                        Title: img.title,
                        FileType: img.fileType,
                        ThumbnailUrl: `${updatedThumbURL}${img.id}`
                    };
                });
            })
            .catch(error => {
                console.error('Error loading images:', error);
                this.showSpinner = false;
            });
    }

    handlecloseresourceclick(event) {
        console.log('handlecloseresourceclick:::', event.detail);
        this.showresource = false;
        this.resourceId = null;
    }

    extractVersionId(url) {
        if (url == undefined || url == '') {
            return '';
        }
        const match = url.match(/versionId=([^&]+)/);
        const versionId = match ? match[1] : '';
        return (versionId && versionId !== 'undefined') ? versionId : '';
    }

    editUrl() {
        const currentUrl = window.location.href;
        this.isEdit = currentUrl.includes('/resources/collections/edit');
    }

    handleNameChange(event) {
        this.collectionName = event.target.value;
    }

    openImageModal() {
        this.isModalOpen = true;
    }

    closeImageModal() {
        this.isModalOpen = false;
    }

    handleImageSelect(event) {
        const imageUrl = event.currentTarget.dataset.imagepreview;
        this.resId = event.currentTarget.dataset.id;
        this.isSelectedImage = true;
        if (this.isSelectedImage) this.bannerRequired = false;
        this.selectedImageUrl = imageUrl;
        this.isModalOpen = false;
        this.isThumbnailUrl = false;
    }

    handleDeletePreview() {
        this.isSelectedImage = false;
        if (!this.isSelectedImage) this.bannerRequired = true;
        this.selectedImageUrl = '';
        this.isThumbnailUrl = false;
        this.collectionData.ThumbnailUrl = '';
    }

    handleDeletePreviewevt(event) {
        if (event.keyCode === 13) {
            this.isSelectedImage = false;
            if (!this.isSelectedImage) this.bannerRequired = true;
            this.selectedImageUrl = '';
            this.isThumbnailUrl = false;
            this.collectionData.ThumbnailUrl = '';
        }
    }

    handleCancel() {
        window.history.back();
        // this.navigateToCollections();
    }

    resetFields() {
        this.collectionName = '';
        this.selectedImageUrl = '';
        this.isSelectedImage = false;
        this.isThumbnailUrl = false;
        this.collectionData = {};
    }

    navigateToCollections() {
        this[NavigationMixin.Navigate]({
            type: 'standard__webPage',
            attributes: {
                url: '/resources/collections'
            }
        });
    }

    navigateToCollectionsevt() {
        if (event.keyCode === 13) {
            this[NavigationMixin.Navigate]({
                type: 'standard__webPage',
                attributes: {
                    url: '/resources/collections'
                }
            });
        }
    }

    redirectToHome() {
        this[NavigationMixin.Navigate]({
            type: 'standard__webPage',
            attributes: {
                url: '/home'
            }
        });
    }

    redirectToHomeevt(event) {
        if (event.keyCode === 13) {
            this[NavigationMixin.Navigate]({
                type: 'standard__webPage',
                attributes: {
                    url: '/home'
                }
            });
        }
    }
}