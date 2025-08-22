import { LightningElement, track } from 'lwc';
import { NavigationMixin } from 'lightning/navigation';

//Apex Classes
import getContentVersionData from '@salesforce/apex/MSD_CORE_HEQ_ContentVersionController.getContentVersionData';
import getUserProfileName from '@salesforce/apex/MSD_CORE_HEQ_HeaderController.getUserProfileName';

//Static Resource
import noImage from '@salesforce/resourceUrl/MSD_CORE_HEQ_No_Image';

//Custom Labels
import thumbURL from '@salesforce/label/c.MSD_CORE_HEQ_SandboxURL';
import sitepath from '@salesforce/label/c.MSD_CORE_HEQ_SitePath_For_Download';
import home from '@salesforce/label/c.MSD_CORE_HEQ_Home';
import aeProfileName from '@salesforce/label/c.MSD_CORE_HEQ_AEProfile';
import customerProfileName from '@salesforce/label/c.MSD_CORE_HEQ_CustomerProfile';
import customizedTemplates from '@salesforce/label/c.MSD_CORE_HEQ_Customized_templates';

import communityPath from '@salesforce/community/basePath';


export default class MSD_CORE_HEQ_MySavedItems extends NavigationMixin(LightningElement) {

    @track savedItems = [];
    @track status = 'Draft';
    @track deleteConfirmation = false;
    @track currentItemToDelete;
    @track profileName;
    @track isCustomer = false;
    @track showSpinner = false;

    label = {
        customizedTemplates,
        home
    }

    connectedCallback() {
        this.getUserData();
    }

    renderedCallback() {
        this.savedItems = this.savedItems?.length ? this.savedItems : undefined;
    }

    fetchContentVersionsByStatus() {
        this.showSpinner = true;
        getContentVersionData({ status: this.status, orderByField: 'LastModifiedDate',  orderDirection: 'DESC'})
            .then((result) => {
                this.savedItems = result;
                console.log('### fetchContentVersionsByStatus: ', result);
                this.manageLoadData();
                this.showSpinner = false;
            })
            .catch((error) => {
                this.showSpinner = false;
                console.error('Error fetching content versions: ', error);
                console.error('Error fetching content versions: '+ error);
                console.error('Error fetching content versions: '+JSON.stringify(error));
                console.error('Error fetching content versions: '+JSON.stringify(error.message));
            });
    }

    getUserData() {
        getUserProfileName()
            .then(profileName => {
                this.profileName = profileName;
                this.fetchContentVersionsByStatus();
            })
            .catch(error => console.error('Error getUserProfileName::', error.message));
    }

    handleRefreshSavedItems(){
        this.fetchContentVersionsByStatus();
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

    manageLoadData() {
        this.showSpinner = true;
        console.log('Manage Load Data');
        if (this.savedItems.length > 0) {
            this.savedItems = this.savedItems.map(item => {
                // let updatedURL = this.getThumbnailURL(item.FileType);
                
                let updatedURL;

                // If the Resource has Custom Thumbnail (Static Resource)

                if(item.MSD_CORE_HEQ_Is_Custom_Thumbnail__c){
                    let resourceStaticCode = '';
                    if (item.MSD_CORE_Resource_Code__c) {
                        resourceStaticCode = item.MSD_CORE_Resource_Code__c.replace(/-/g, '_');
                    }
                    updatedURL = communityPath + '/sfsites/c/resource/' + resourceStaticCode;
                } else {
                    updatedURL = this.getThumbnailURL(item.FileType);
                }

                let docId = item.Id;

                const lastSavedDate = item.LastModifiedDate
                    ? new Intl.DateTimeFormat('en-US', {
                        year: 'numeric',
                        month: '2-digit',
                        day: '2-digit',
                        hour: '2-digit',
                        minute: '2-digit',
                        hour12: true,
                        timeZone: 'America/New_York',
                    }).format(new Date(item.LastModifiedDate))
                    : '';

                let menuOptions;
                if (item.MSD_CORE_Status__c == "Completed") {
                    if(this.profileName != customerProfileName){
                        menuOptions = [
                            { action: 'download', label: 'Download', downloadActive: true, externalLinkURL: '' },
                            { action: 'email', label: 'Email to customer', downloadActive: false, isModelBox: false, externalLinkURL: '' },
                            { action: 'addToCollection', label: 'Add to collection', downloadActive: false, isModelBox: true, externalLinkURL: '' },
                            { action: 'print', label: 'Print to customer', downloadActive: false, isModelBox: false, externalLinkURL: '' },
                        ];
                    }else{
                        this.isCustomer = true;
                        menuOptions = undefined;
                    }
                } else {
                    menuOptions = undefined;
                    if(this.profileName == customerProfileName){
                        this.isCustomer = true;
                    }
                }

                return {
                    id: item.Id,
                    title: item.Title,
                    heading: 'Personalized',
                    isEditIcon: (menuOptions) ? false : true,
                    isSavedItem: true,
                    imageUrl: (item.Id) ? updatedURL + docId : noImage,
                    contentDocumentId: item.ContentDocumentId,
                    boldText: item.Title,
                    dlMethod: item.MSD_CORE_Fulfillment_Method__c,
                    code: item.MSD_CORE_Resource_Code__c,
                    customizationId : item.MSD_CORE_HEQ_Customization_Id__c,
                    lastSaved: lastSavedDate,
                    status: item.MSD_CORE_Status__c,
                    isDraftItem: (item.MSD_CORE_Status__c == 'Draft') ? true : false,
                    showMenu: false,
                    isCustomer: this.isCustomer,
                    isSelectedTile: false,
                    isSelectedList: false,
                    templateId: item.MSD_CORE_HEQ_Associated_Template__c,
                    batchType: (item.MSD_CORE_Status__c == 'Draft') ? 'draft-batch' : 'completed-batch',
                    downloadLink: sitepath + '/sfc/servlet.shepherd/document/download/' + item.ContentDocumentId + '?operationContext=S1',
                    resourceType: item.MSD_CORE_HEQ_Content_Type__c,
                    menuOptions: menuOptions,
                };

            });

        }
        this.showSpinner = false;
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
                updatedThumbURL = thumbURL.replace('rendition=ORIGINAL_png', 'rendition=THUMB720BY480');
                break;
            default:
                updatedThumbURL = thumbURL.replace('rendition=ORIGINAL_png', 'rendition=THUMB720BY480');
        }
        return updatedThumbURL;
    }

    handleShowMenu(event) {
        const { itemId } = event.detail;
        this.savedItems = this.savedItems.map((item) => {
            if (item.id === itemId) {
                return { ...item, showMenu: !item.showMenu };
            }
            return { ...item, showMenu: false };
        });
        console.log('>>this.savedItems>>>' + JSON.stringify(this.savedItems));
    }

    handleMenuClick(){
        console.log('Menu click');
    }

    closeDropdown() {
        this.savedItems = this.savedItems.map((item) => {
            if (item.showMenu === true) {
                return { ...item, showMenu: false };
            }
            return item;
        });
    }

    handleDeleteItem(event) {
        this.currentItemToDelete = '';
        this.currentItemToDelete = event.currentTarget.dataset.id;
        this.deleteConfirmation = true;
    }

    handleClosePopup() {
        this.deleteConfirmation = false;
    }

    redirectToHomeEvent(event) {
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