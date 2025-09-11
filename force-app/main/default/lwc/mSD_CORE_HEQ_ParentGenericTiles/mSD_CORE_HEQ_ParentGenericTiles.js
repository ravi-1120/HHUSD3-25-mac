import { LightningElement, track, wire } from 'lwc';
import { NavigationMixin } from 'lightning/navigation';
import USER_ID from '@salesforce/user/Id';

//Apex Classes
import getUserProfileName from '@salesforce/apex/MSD_CORE_HEQ_HeaderController.getUserProfileName';
//import getContentRecords from '@salesforce/apex/MSD_CORE_HEQ_ContentVersionController.getContentRecords';
import getRecentlyAddedRecords from '@salesforce/apex/MSD_CORE_HEQ_ContentVersionController.getRecentlyAddedRecords';
import getExpiringSoonRecords from '@salesforce/apex/MSD_CORE_HEQ_ContentVersionController.getExpiringSoonRecords';
import getHEQRecords from '@salesforce/apex/MSD_CORE_HEQ_ContentVersionController.getHEQRecords';
import getBRSRecords from '@salesforce/apex/MSD_CORE_HEQ_ContentVersionController.getBRSRecords';
import getPicklist from '@salesforce/apex/MSD_CORE_HEQ_ContentVersionController.getPicklist';
// import getCustomerCollectionList from '@salesforce/apex/MSD_CORE_HEQ_CollectionController.getCustomerCollections';
import getCustomerCollectionList from '@salesforce/apex/MSD_CORE_HEQ_CollectionController.getCustomerCollectionsRecords';
import getResourceOptions from '@salesforce/apex/MSD_CORE_HEQ_BusinessRuleHandler.getResourceOptions';
import getHomeWidgets from '@salesforce/apex/MSD_CORE_HEQ_BannerController.getHomeWidgets';
import callsyncAddressfuture from '@salesforce/apex/MSD_CORE_HEQ_CustomerController.callsyncAddressfuture';

//Custom Labels 
import thumbURL from '@salesforce/label/c.MSD_CORE_HEQ_SandboxURL';
import ExpiringSoon from '@salesforce/label/c.MSD_CORE_HEQ_Expiring_Soon';
import New from '@salesforce/label/c.MSD_CORE_HEQ_New';
import ViewAll from '@salesforce/label/c.MSD_CORE_HEQ_View_All';
import sitepath from '@salesforce/label/c.MSD_CORE_HEQ_SitePath_For_Download';
import aeProfileName from '@salesforce/label/c.MSD_CORE_HEQ_AEProfile';
import customerProfileName from '@salesforce/label/c.MSD_CORE_HEQ_CustomerProfile';
import widgetTopics from '@salesforce/label/c.HealthEQ_Landing_Widget_Topics';
import collections from '@salesforce/label/c.MSD_CORE_HEQ_Collection_Title';
import healthEquity from '@salesforce/label/c.MSD_CORE_HEQ_Health_Equity';
import noResources from '@salesforce/label/c.MSD_CORE_HEQ_No_Resources_home';
import businessReview from '@salesforce/label/c.MSD_CORE_HEQ_Business_review_summary';

//Static Resource
import noImage from '@salesforce/resourceUrl/MSD_CORE_HEQ_No_Image';

import communityPath from '@salesforce/community/basePath';


export default class mSD_CORE_HEQ_ParentGenericTiles extends NavigationMixin(LightningElement) {

    @track sections = [];
    @track savedCategories = [];
    @track gridItems = [];
    @track soonToExpireItems = [];
    @track therapeuticAreaOptions = [];
    @track topicOptions = [];
    @track showMenu = false;
    @track profileName;
    @track imageUrl;
    @track recordId;
    @track collectionItems;
    @track returnedOptions = [];
    @track businessSummaryTop5;
    @track healthEqTop5 = [];
    scrollStep = 350;
    maxScroll = 1050;

    @track menuOptions = [
        { action: 'download', label: 'Download', downloadActive: true },
        { action: 'preview', label: 'Preview & details', downloadActive: false, isModelBox: false },
        { action: 'email', label: 'Email to customer', downloadActive: false, isModelBox: false },
        { action: 'addToCollection', label: 'Add to collection', downloadActive: false, isModelBox: true },
        { action: 'print', label: 'Print to customer', downloadActive: false, isModelBox: false }
    ];

    @track collectionOptions = [
        { action: 'Open', label: 'Open', downloadActive: false },
    ];

    @track widgets = {
        expiringSoonWidget: { name: 'Expiring soon', isShow: false },
        newMaterialsWidget: { name: 'New materials', isShow: false },
        bsrWidget: { name: 'Business review summary', isShow: false },
        slidesWidget: { name: 'Slides', isShow: false },
        niaReportWidget: { name: 'NIA Report', isShow: false },
        heqWidget: { name: 'Health equity', isShow: false }
    };

    currentItemId;
    showSpinner = false;
    showCustomerSpinner = false;
    label = {
        New,
        ExpiringSoon,
        ViewAll,
        collections,
        healthEquity,
        noResources,
        businessReview
    };

    // constructor() {
    //     super();
    //     this.fetchResourceOptions();
    // }

    connectedCallback() {
        this.showSpinner = true;
        this.getUserData();
        this.syncAddress();
    }

    renderedCallback() {
        this.businessSummaryTop5 = this.businessSummaryTop5?.length ? this.businessSummaryTop5 : undefined;
        this.soonToExpireItems = this.soonToExpireItems?.length ? this.soonToExpireItems : undefined;
        this.gridItems = this.gridItems?.length ? this.gridItems : undefined;
    }

    addclickEventOutside() {
        document.addEventListener('click', function (event) {
            try {
                let itemUpdate = this.gridItems;
                let itemUpdate1 = this.soonToExpireItems;
                let itemUpdate2 = this.collectionItems;
                let itemUpdate3 = this.businessSummaryTop5;
                itemUpdate1 = itemUpdate1.forEach(item => {
                    return { ...item, showMenu: false };
                });
                itemUpdate2 = itemUpdate2.forEach(item => {
                    return { ...item, showMenu: false };
                });
                itemUpdate3 = itemUpdate3.forEach(item => {
                    return { ...item, showMenu: false };
                });
                this.soonToExpireItems = itemUpdate1;
                this.businessSummaryTop5 = itemUpdate3;
                this.collectionItems = itemUpdate2;
                this.gridItems = itemUpdate;
            } catch (ex) {
                console.log('clicked outer div... error ' + ex);
            }
        })
    }

    closeDropdown() {
    // Reset all lists used in this parent
    this.gridItems = this.gridItems?.map(item => ({ ...item, showMenu: false })) || [];
    this.healthEqTop5 = this.healthEqTop5?.map(item => ({ ...item, showMenu: false })) || [];
    this.soonToExpireItems = this.soonToExpireItems?.map(item => ({ ...item, showMenu: false })) || [];
    this.businessSummaryTop5 = this.businessSummaryTop5?.map(item => ({ ...item, showMenu: false })) || [];
    this.slidesTop5 = this.slidesTop5?.map(item => ({ ...item, showMenu: false })) || [];
    this.niaReportTop5 = this.niaReportTop5?.map(item => ({ ...item, showMenu: false })) || [];
    this.collectionItems = this.collectionItems?.map(item => ({ ...item, showMenu: false })) || [];
}

    // Homepage widget configuration
    getHomeWidgetConfig() {
        this.showSpinner = true;
        getHomeWidgets()
            .then((data) => {
                if (data) {
                    this.updateWidgetVisibility(data);
                }
                this.showSpinner = false;
                console.log('Widget Data>>>', data);
            })
            .catch((error) => {
                this.showSpinner = false;
                console.error('Error fetching widget data:', error);
            });
    }

    updateWidgetVisibility(widgetData) {
        this.widgets = Object.fromEntries(
            Object.entries(this.widgets).map(([key, widget]) => [
                key,
                { ...widget, isShow: widgetData.includes(widget.name) }
            ])
        );
    }
    // Homepage widget configuration

    getUserData() {
        getUserProfileName()
            .then(profileName => {
                this.profileName = profileName;
                if (profileName != customerProfileName) {
                    this.getHomeWidgetConfig();
                    this.configurePicklist();
                } else {
                    this.loadCollectionData();
                }
                this.showSpinner = false;
            })
            .catch((error) => {
                this.showSpinner = false;
                console.error('Error getUserProfileName data:', error);
            });
    }

    get isAccountExeProfile() {
        return this.profileName != customerProfileName;
    }

    get isHEQCustomerProfile() {
        return this.profileName == customerProfileName;
    }

    async fetchResourceOptions() {
        try {
            // this.returnedOptions = await getResourceOptions();
            // console.log('this.returnedOptions>>>'+JSON.stringify(this.returnedOptions));
            // this.loadContentRecords();
            this.loadCollectionData();
        }
        catch (error) {
            console.error('Error fetching content:', error.message);
        }
    }

    handleDocumentClick(event) {
        console.log('Cold Play is here');
    }


    syncAddress() {
        callsyncAddressfuture()
            .then(() => {
                console.log('Address sync completed successfully.');
            })
            .catch((error) => {
                console.error('Error during address sync:', error);
            });
    }

    // async loadContentRecords() {
    //     try {
    //         const data = await getContentRecords();
    //         console.log('Data fetched:', data);

    //         // New Materials
    //         const sortedByCreatedDate = data.sort((a, b) => new Date(b.CreatedDate) - new Date(a.CreatedDate));
    //         this.gridItems = sortedByCreatedDate.slice(0, 5).map(item => {

    //             // let updatedURL = this.getThumbnailURL(item.FileType) + item.id;

    //             let updatedURL;

    //             // If the Resource has Custom Thumbnail (Static Resource)

    //             if(item.isCustomThumbnail){
    //                 let resourceStaticCode = '';
    //                 if (item.resourceCode) {
    //                     resourceStaticCode = item.resourceCode.replace(/-/g, '_');
    //                 }
    //                 updatedURL = communityPath + '/sfsites/c/resource/' + resourceStaticCode;
    //             } else {
    //                 updatedURL = this.getThumbnailURL(item.FileType) + item.id;
    //             }

    //             let headerclassval = 2;
    //             let descriptionVal = item.normalText ? item.normalText.replace(/;/g, ', ') : item.normalText;
    //             let topicVal = item.topic ? item.topic.replace(/;/g, ', ') : item.topic;


    //             let menuOptions;

    //             console.log('### Here item.resourceType ' + item.resourceType);
    //             console.log('### updatedURL ' + updatedURL);

    //             if (item.resourceType == "Static") {
    //                 //menuOptions = this.getMenuOptions("Static");
    //             }
    //             else if (item.resourceType == "External link") {
    //                 menuOptions = this.getMenuOptions("External link");
    //                 console.log('%%% I am 1 ' + JSON.stringify(menuOptions));
    //                 console.log('%%% I am 1.a ' + item.externalLinkURL);
    //                 for (var i = 0, l = menuOptions.length; i < l; i++) {
    //                     var obj = menuOptions[i];
    //                     console.log('%%% I am 2 ' + obj);
    //                     if (obj.label == 'Open') {
    //                         console.log('%%% I am 3 ' + obj.label);
    //                         obj.externalLinkURL = item.externalLinkURL;
    //                     }
    //                 }
    //                 console.log('%%% I am 4 ' + JSON.stringify(menuOptions));
    //                 headerclassval = 7;
    //                 //updatedURL = noImage;
    //             }
    //             else if (item.resourceType == "Video") {
    //                 //menuOptions = this.getMenuOptions("Video");
    //                 headerclassval = 5;
    //             }
    //             else if (item.resourceType == "Customizable") {
    //                 //menuOptions = this.getMenuOptions("Customizable");
    //                 headerclassval = 1;
    //             }
    //             else if (item.resourceType == "Business review summary") {
    //                 //menuOptions = this.getMenuOptions("Business Review Summary");
    //                 headerclassval = 8;
    //             } else if (item.resourceType == "Artbank") {
    //                 //menuOptions = this.getMenuOptions("Business Review Summary");
    //                 headerclassval = 7;
    //             }
    //             // Check for Folder or Campaign resourceType
    //             if (item.resourceType === "Folder") {
    //                 //menuOptions = this.getMenuOptions("Folder/Campaign");
    //                 updatedURL = 'data:image/svg+xml;base64,' + btoa(`
    //                 <svg xmlns="http://www.w3.org/2000/svg" width="98" height="98" viewBox="0 0 98 98" fill="none">
    //                   <path d="M84.2188 28.5578H49.8613L38.6354 17.8199C38.4925 17.6862 38.3046 17.6111 38.109 17.6094H13.7812C12.0873 17.6094 10.7188 18.9779 10.7188 20.6719V77.3281C10.7188 79.0221 12.0873 80.3906 13.7812 80.3906H84.2188C85.9127 80.3906 87.2812 79.0221 87.2812 77.3281V31.6203C87.2812 29.9264 85.9127 28.5578 84.2188 28.5578ZM80.3906 73.5H17.6094V24.5H35.6494L47.0955 35.4484H80.3906V73.5Z" fill="black" fill-opacity="0.45"/>
    //                 </svg>
    //             `);
    //                 headerclassval = 3;
    //             }

    //             if (!menuOptions) {
    //                 console.log('### Here Final 3 Inside ');
    //                 menuOptions = this.menuOptions || [];
    //             }

    //             console.log('### Here Final 123 resourceType ' + JSON.stringify(item.resourceType));
    //             console.log('### Here Final 123 menuOptions ' + JSON.stringify(menuOptions));

    //             return {
    //                 id: item.id,
    //                 heading: this.getFileTypeByResource(item.resourceType),
    //                 imageUrl: updatedURL,
    //                 boldText: item.boldText,
    //                 normalText: descriptionVal,
    //                 normalText1: topicVal,
    //                 code: item.resourceCode,
    //                 dlMethod: item.dlMethod,
    //                 expiryDays: item.expiryDays,
    //                 headerClass: `header-color-${headerclassval}`,
    //                 showMenu: false,
    //                 contentDocumentId: item.contentDocumentId,
    //                 downloadLink: sitepath + '/sfc/servlet.shepherd/document/download/' + item.contentDocumentId + '?operationContext=S1',
    //                 isNewItem: item.isNewItem,
    //                 resourceType: item.resourceType,
    //                 menuOptions: menuOptions,
    //                 externalLinkURL: item.externalLinkURL,
    //                 s3SourceURL: item.s3SourceURL
    //             }
    //         })
    //         // New Materials End

    //         // Expiring Soon
    //         const currentDate = new Date();
    //         const soonToExpire = data.filter(item => {
    //             const expirationDate = new Date(item.expiryDays);
    //             const timeDiff = expirationDate - currentDate;
    //             const daysDiff = timeDiff / (1000 * 60 * 60 * 24);
    //             return daysDiff > 0;
    //         }).sort((a, b) => {
    //             const expirationDateA = new Date(a.expiryDays);
    //             const expirationDateB = new Date(b.expiryDays);
    //             return expirationDateA - expirationDateB;
    //         });

    //         this.soonToExpireItems = soonToExpire.slice(0, 5).map(item => {

    //             // let updatedURL = this.getThumbnailURL(item.FileType) + item.id;

    //             let updatedURL;

    //             // If the Resource has Custom Thumbnail (Static Resource)

    //             if(item.isCustomThumbnail){
    //                 let resourceStaticCode = '';
    //                 if (item.resourceCode) {
    //                     resourceStaticCode = item.resourceCode.replace(/-/g, '_');
    //                 }
    //                 updatedURL = communityPath + '/sfsites/c/resource/' + resourceStaticCode;
    //             } else {
    //                 updatedURL = this.getThumbnailURL(item.FileType) + item.id;
    //             }

    //             let descriptionVal = item.normalText ? item.normalText.replace(/;/g, ', ') : item.normalText;
    //             let topicVal = item.topic ? item.topic.replace(/;/g, ', ') : item.topic;

    //             let headerclassval = 2;
    //             let menuOptions;
    //             if (item.resourceType == "Static") {
    //                 menuOptions = this.getMenuOptions("Static");
    //             }
    //             else if (item.resourceType === 'External link') {
    //                 menuOptions = this.getMenuOptions("External link");
    //                 headerclassval = 7;
    //                 //updatedURL = noImage;
    //             } else if (item.resourceType == "Artbank") {
    //                 //menuOptions = this.getMenuOptions("Business Review Summary");
    //                 headerclassval = 7;
    //             }
    //             else if (item.resourceType == "Video") {
    //                 // Menu options for video resources
    //                 menuOptions = this.getMenuOptions("Video");
    //                 headerclassval = 5;
    //             }
    //             else if (item.resourceType == "Customizable") {
    //                 menuOptions = this.getMenuOptions("Customizable");
    //                 headerclassval = 1;
    //             } else if (item.resourceType == "Business review summary") {
    //                 menuOptions = this.getMenuOptions("Business review summary");
    //                 headerclassval = 8;
    //             }
    //             // Check for Folder or Campaign resourceType
    //             if (item.resourceType === "Folder") {
    //                 menuOptions = this.getMenuOptions("Folder");
    //                 updatedURL = 'data:image/svg+xml;base64,' + btoa(`
    //                 <svg xmlns="http://www.w3.org/2000/svg" width="98" height="98" viewBox="0 0 98 98" fill="none">
    //                   <path d="M84.2188 28.5578H49.8613L38.6354 17.8199C38.4925 17.6862 38.3046 17.6111 38.109 17.6094H13.7812C12.0873 17.6094 10.7188 18.9779 10.7188 20.6719V77.3281C10.7188 79.0221 12.0873 80.3906 13.7812 80.3906H84.2188C85.9127 80.3906 87.2812 79.0221 87.2812 77.3281V31.6203C87.2812 29.9264 85.9127 28.5578 84.2188 28.5578ZM80.3906 73.5H17.6094V24.5H35.6494L47.0955 35.4484H80.3906V73.5Z" fill="black" fill-opacity="0.45"/>
    //                 </svg>
    //             `);
    //                 headerclassval = 3;
    //             }


    //             if (!menuOptions) {
    //                 menuOptions = this.menuOptions;
    //             }

    //             return {
    //                 id: item.id,
    //                 heading: this.getFileTypeByResource(item.resourceType),
    //                 imageUrl: updatedURL,
    //                 boldText: item.boldText,
    //                 normalText: descriptionVal,
    //                 normalText1: topicVal,
    //                 code: item.resourceCode,
    //                 expiryDays: item.expiryDays,
    //                 dlMethod: item.dlMethod,
    //                 headerClass: `header-color-${headerclassval}`,
    //                 showMenu: false,
    //                 contentDocumentId: item.contentDocumentId,
    //                 downloadLink: sitepath + '/sfc/servlet.shepherd/document/download/' + item.contentDocumentId + '?operationContext=S1',
    //                 isNewItem: item.isNewItem,
    //                 menuOptions: menuOptions,
    //                 externalLinkURL: item.externalLinkURL,
    //                 s3SourceURL: item.s3SourceURL
    //             }
    //         })
    //         // Expiring Soon End

    //         //Business Review Summary Section
    //         const businessSummaryItems = data
    //             .filter(item => item.resourceType === "Business review summary")
    //             .sort((a, b) => new Date(b.lastModifiedDate) - new Date(a.lastModifiedDate));

    //         this.businessSummaryTop5 = businessSummaryItems.slice(0, 5).map(item => {

    //             // let updatedURL = this.getThumbnailURL(item.FileType) + item.id;

    //             let updatedURL;

    //             // If the Resource has Custom Thumbnail (Static Resource)

    //             if(item.isCustomThumbnail){
    //                 let resourceStaticCode = '';
    //                 if (item.resourceCode) {
    //                     resourceStaticCode = item.resourceCode.replace(/-/g, '_');
    //                 }
    //                 updatedURL = communityPath + '/sfsites/c/resource/' + resourceStaticCode;
    //             } else {
    //                 updatedURL = this.getThumbnailURL(item.FileType) + item.id;
    //             }

    //             let descriptionVal = item.normalText ? item.normalText.replace(/;/g, ', ') : item.normalText;
    //             let topicVal = item.topic ? item.topic.replace(/;/g, ', ') : item.topic;

    //             const menuOptions = '';
    //             const headerclassval = 8;

    //             return {
    //                 id: item.id,
    //                 heading: this.getFileTypeByResource(item.resourceType),
    //                 imageUrl: updatedURL,
    //                 boldText: item.boldText,
    //                 normalText: descriptionVal,
    //                 normalText1: topicVal,
    //                 code: item.resourceCode,
    //                 dlMethod: item.dlMethod,
    //                 expiryDays: item.expiryDays,
    //                 headerClass: `header-color-${headerclassval}`,
    //                 showMenu: false,
    //                 contentDocumentId: item.contentDocumentId,
    //                 downloadLink: `${sitepath}/sfc/servlet.shepherd/document/download/${item.contentDocumentId}?operationContext=S1`,
    //                 isNewItem: item.isNewItem,
    //                 menuOptions: menuOptions,
    //                 externalLinkURL: item.externalLinkURL,
    //                 s3SourceURL: item.s3SourceURL
    //             };
    //         });
    //         //Business Review Summary Section End


    //         //Health Equity Section
    //         // let topicsString = widgetTopics;
    //         // const topics = topicsString ? topicsString.split(',') : [];

    //         // const healthEQItems = data
    //         //     .filter(({ topic }) => topics.includes(topic))
    //         //     .sort((a, b) => new Date(b.lastModifiedDate) - new Date(a.lastModifiedDate));


    //         // Health Equity Section
    //         // let topicsString = widgetTopics;
    //         // const topics = topicsString ? topicsString.split(',') : [];

    //         // const healthEQItems = data
    //         //     .filter(({ topic }) => {
    //         //         const topicArray = topic ? topic.split(',') : [];
    //         //         return topics.some(t => topicArray.includes(t.trim()));
    //         //     })
    //         //     .sort((a, b) => new Date(b.lastModifiedDate) - new Date(a.lastModifiedDate));

    //         let topicsString = widgetTopics;
    //         // Split by semicolons, trim, and convert to lowercase
    //         const topics = topicsString ? topicsString.split(';').map(t => t.trim().toLowerCase()) : [];

    //         const healthEQItems = data
    //             .filter(({ topic }) => {
    //                 const topicArray = topic ? topic.split(';').map(t => t.trim().toLowerCase()) : [];
    //                 return topicArray.some(t => topics.includes(t));
    //             })
    //             .sort((a, b) => new Date(b.lastModifiedDate) - new Date(a.lastModifiedDate));


    //         this.healthEqTop5 = healthEQItems.slice(0, 5).map(item => {

    //             // let updatedURL = this.getThumbnailURL(item.FileType) + item.id;

    //             let updatedURL;

    //             // If the Resource has Custom Thumbnail (Static Resource)

    //             if(item.isCustomThumbnail){
    //                 let resourceStaticCode = '';
    //                 if (item.resourceCode) {
    //                     resourceStaticCode = item.resourceCode.replace(/-/g, '_');
    //                 }
    //                 updatedURL = communityPath + '/sfsites/c/resource/' + resourceStaticCode;
    //             } else {
    //                 updatedURL = this.getThumbnailURL(item.FileType) + item.id;
    //             }

    //             let descriptionVal = item.normalText ? item.normalText.replace(/;/g, ', ') : item.normalText;
    //             let topicVal = item.topic ? item.topic.replace(/;/g, ', ') : item.topic;

    //             let headerclassval = 2;
    //             let menuOptions;
    //             if (item.resourceType == "Static") {
    //                 menuOptions = this.getMenuOptions("Static");
    //             }
    //             else if (item.resourceType === 'External link') {
    //                 menuOptions = this.getMenuOptions("External link");
    //                 headerclassval = 7;
    //                 //updatedURL = noImage;
    //             } else if (item.resourceType == "Artbank") {
    //                 //menuOptions = this.getMenuOptions("Business Review Summary");
    //                 headerclassval = 7;
    //             }
    //             else if (item.resourceType == "Video") {
    //                 // Menu options for video resources
    //                 menuOptions = this.getMenuOptions("Video");
    //                 headerclassval = 5;
    //             }
    //             else if (item.resourceType == "Customizable") {
    //                 menuOptions = this.getMenuOptions("Customizable");
    //                 headerclassval = 1;
    //             } else if (item.resourceType == "Business review summary") {
    //                 menuOptions = this.getMenuOptions("Business review summary");
    //                 headerclassval = 8;
    //             }
    //             // Check for Folder or Campaign resourceType
    //             if (item.resourceType === "Folder") {
    //                 menuOptions = this.getMenuOptions("Folder");
    //                 updatedURL = 'data:image/svg+xml;base64,' + btoa(`
    //                 <svg xmlns="http://www.w3.org/2000/svg" width="98" height="98" viewBox="0 0 98 98" fill="none">
    //                   <path d="M84.2188 28.5578H49.8613L38.6354 17.8199C38.4925 17.6862 38.3046 17.6111 38.109 17.6094H13.7812C12.0873 17.6094 10.7188 18.9779 10.7188 20.6719V77.3281C10.7188 79.0221 12.0873 80.3906 13.7812 80.3906H84.2188C85.9127 80.3906 87.2812 79.0221 87.2812 77.3281V31.6203C87.2812 29.9264 85.9127 28.5578 84.2188 28.5578ZM80.3906 73.5H17.6094V24.5H35.6494L47.0955 35.4484H80.3906V73.5Z" fill="black" fill-opacity="0.45"/>
    //                 </svg>
    //             `);
    //                 headerclassval = 3;
    //             }


    //             if (!menuOptions) {
    //                 menuOptions = this.menuOptions;
    //             }

    //             return {
    //                 id: item.id,
    //                 heading: this.getFileTypeByResource(item.resourceType),
    //                 imageUrl: updatedURL,
    //                 boldText: item.boldText,
    //                 normalText: descriptionVal,
    //                 normalText1: topicVal,
    //                 code: item.resourceCode,
    //                 dlMethod: item.dlMethod,
    //                 expiryDays: item.expiryDays,
    //                 headerClass: `header-color-${headerclassval}`,
    //                 showMenu: false,
    //                 contentDocumentId: item.contentDocumentId,
    //                 downloadLink: sitepath + '/sfc/servlet.shepherd/document/download/' + item.contentDocumentId + '?operationContext=S1',
    //                 isNewItem: item.isNewItem,
    //                 menuOptions: menuOptions,
    //                 externalLinkURL: item.externalLinkURL,
    //                 s3SourceURL: item.s3SourceURL
    //             }
    //         })
    //         //Health Equity End

    //         console.log(' ### 1' + this.gridItems);
    //         console.log(' ### 2' + this.soonToExpireItems);
    //         console.log(' ### 3' + this.businessSummaryTop5);
    //         console.log(' ### 4' + JSON.stringify(this.healthEqTop5));

    //         //this.addclickEventOutside();
    //     } catch (error) {
    //         console.error('Error fetching content:', error.message);
    //     }
    // }

    @wire(getRecentlyAddedRecords, {})
    recentlyAddedRecords({ error, data }) {
        if (data) {
            console.log('Data of getRecentlyAddedRecords>>', data);
            this.gridItems = data.map(item => {
                let updatedURL;
                if (item.isCustomThumbnail) {
                    let resourceStaticCode = '';
                    if (item.resourceCode) {
                        resourceStaticCode = item.resourceCode.replace(/-/g, '_');
                    }
                    updatedURL = communityPath + '/sfsites/c/resource/' + resourceStaticCode;
                } else {
                    updatedURL = this.getThumbnailURL(item.FileType) + item.id;
                }

                let headerclassval = 2;
                let descriptionVal = item.normalText ? item.normalText.replace(/;/g, ', ') : item.normalText;
                let topicVal = item.topic ? item.topic.replace(/;/g, ', ') : item.topic;
                if (item.resourceType == "Static") {
                }
                else if (item.resourceType == "External link") {
                    headerclassval = 7;
                }
                else if (item.resourceType == "Video") {
                    headerclassval = 5;
                }
                else if (item.resourceType == "Customizable") {
                    headerclassval = 1;
                }
                else if (item.resourceType == "Business review summary" || item.resourceType == "Slides" || item.resourceType == "NIA Report") {
                    headerclassval = 8;
                } else if (item.resourceType == "Artbank") {
                    headerclassval = 7;
                }
                if (item.resourceType === "Folder") {
                    updatedURL = 'data:image/svg+xml;base64,' + btoa(`
                    <svg xmlns="http://www.w3.org/2000/svg" width="98" height="98" viewBox="0 0 98 98" fill="none">
                      <path d="M84.2188 28.5578H49.8613L38.6354 17.8199C38.4925 17.6862 38.3046 17.6111 38.109 17.6094H13.7812C12.0873 17.6094 10.7188 18.9779 10.7188 20.6719V77.3281C10.7188 79.0221 12.0873 80.3906 13.7812 80.3906H84.2188C85.9127 80.3906 87.2812 79.0221 87.2812 77.3281V31.6203C87.2812 29.9264 85.9127 28.5578 84.2188 28.5578ZM80.3906 73.5H17.6094V24.5H35.6494L47.0955 35.4484H80.3906V73.5Z" fill="black" fill-opacity="0.45"/>
                    </svg>
                `);
                    headerclassval = 3;
                }
                return {
                    id: item.id,
                    heading: this.getFileTypeByResource(item.resourceType),
                    imageUrl: updatedURL,
                    boldText: item.boldText,
                    normalText: descriptionVal,
                    normalText1: topicVal,
                    code: item.resourceCode,
                    dlMethod: item.dlMethod,
                    expiryDays: item.expiryDays,
                    headerClass: `header-color-${headerclassval}`,
                    showMenu: false,
                    contentDocumentId: item.contentDocumentId,
                    downloadLink: sitepath + '/sfc/servlet.shepherd/document/download/' + item.contentDocumentId + '?operationContext=S1',
                    isNewItem: item.isNewItem,
                    resourceType: item.resourceType,
                    externalLinkURL: item.externalLinkURL,
                    s3SourceURL: item.s3SourceURL
                }
            })
        } else if (error) {
            console.log('Error of getRecentlyAddedRecords>>', error);
        }
    }

    @wire(getExpiringSoonRecords, {})
    expiringSoonRecords({ error, data }) {
        if (data) {
            console.log('Data of getExpiringSoonRecords>>', data);
            this.soonToExpireItems = data.map(item => {
                let updatedURL;
                 if(item.isCustomThumbnail){
                    let resourceStaticCode = '';
                    if (item.resourceCode) {
                        resourceStaticCode = item.resourceCode.replace(/-/g, '_');
                    }
                    updatedURL = communityPath + '/sfsites/c/resource/' + resourceStaticCode;
                } else {
                    updatedURL = this.getThumbnailURL(item.FileType) + item.id;
                }
                let descriptionVal = item.normalText ? item.normalText.replace(/;/g, ', ') : item.normalText;
                let topicVal = item.topic ? item.topic.replace(/;/g, ', ') : item.topic;
                let headerclassval = 2;
                if (item.resourceType == "Static") {
                }
                else if (item.resourceType === 'External link') {
                    headerclassval = 7;
                } else if (item.resourceType == "Artbank") {
                    headerclassval = 7;
                }
                else if (item.resourceType == "Video") {
                    headerclassval = 5;
                }
                else if (item.resourceType == "Customizable") {
                    headerclassval = 1;
                } else if (item.resourceType == "Business review summary" || item.resourceType == "Slides" || item.resourceType == "NIA Report") {
                    headerclassval = 8;
                }
                // Check for Folder or Campaign resourceType
                if (item.resourceType === "Folder") {
                    updatedURL = 'data:image/svg+xml;base64,' + btoa(`
                    <svg xmlns="http://www.w3.org/2000/svg" width="98" height="98" viewBox="0 0 98 98" fill="none">
                      <path d="M84.2188 28.5578H49.8613L38.6354 17.8199C38.4925 17.6862 38.3046 17.6111 38.109 17.6094H13.7812C12.0873 17.6094 10.7188 18.9779 10.7188 20.6719V77.3281C10.7188 79.0221 12.0873 80.3906 13.7812 80.3906H84.2188C85.9127 80.3906 87.2812 79.0221 87.2812 77.3281V31.6203C87.2812 29.9264 85.9127 28.5578 84.2188 28.5578ZM80.3906 73.5H17.6094V24.5H35.6494L47.0955 35.4484H80.3906V73.5Z" fill="black" fill-opacity="0.45"/>
                    </svg>
                `);
                    headerclassval = 3;
                }
                return {
                    id: item.id,
                    heading: this.getFileTypeByResource(item.resourceType),
                    imageUrl: updatedURL,
                    boldText: item.boldText,
                    normalText: descriptionVal,
                    normalText1: topicVal,
                    code: item.resourceCode,
                    expiryDays: item.expiryDays,
                    dlMethod: item.dlMethod,
                    headerClass: `header-color-${headerclassval}`,
                    showMenu: false,
                    contentDocumentId: item.contentDocumentId,
                    downloadLink: sitepath + '/sfc/servlet.shepherd/document/download/' + item.contentDocumentId + '?operationContext=S1',
                    isNewItem: item.isNewItem,
                    externalLinkURL: item.externalLinkURL,
                    s3SourceURL: item.s3SourceURL
                }
            })
        } else if (error) {
            console.log('Error of getExpiringSoonRecords>>', error);
        }
    }

    @wire(getHEQRecords, {})
    hEQRecords({ error, data }) {
        if (data) {
            console.log('Data of getHEQRecords>>', data);
            this.healthEqTop5 = data.map(item => {
                let updatedURL;
                if(item.isCustomThumbnail){
                    let resourceStaticCode = '';
                    if (item.resourceCode) {
                        resourceStaticCode = item.resourceCode.replace(/-/g, '_');
                    }
                    updatedURL = communityPath + '/sfsites/c/resource/' + resourceStaticCode;
                } else {
                    updatedURL = this.getThumbnailURL(item.FileType) + item.id;
                }

                let descriptionVal = item.normalText ? item.normalText.replace(/;/g, ', ') : item.normalText;
                let topicVal = item.topic ? item.topic.replace(/;/g, ', ') : item.topic;

                let headerclassval = 2;
                if (item.resourceType == "Static") {
                }
                else if (item.resourceType === 'External link') {
                    headerclassval = 7;
                } else if (item.resourceType == "Artbank") {
                    headerclassval = 7;
                }
                else if (item.resourceType == "Video") {
                    headerclassval = 5;
                }
                else if (item.resourceType == "Customizable") {
                    headerclassval = 1;
                } else if (item.resourceType == "Business review summary" || item.resourceType == "Slides" || item.resourceType == "NIA Report") {
                    headerclassval = 8;
                }
                // Check for Folder or Campaign resourceType
                if (item.resourceType === "Folder") {
                    menuOptions = this.getMenuOptions("Folder");
                    updatedURL = 'data:image/svg+xml;base64,' + btoa(`
                    <svg xmlns="http://www.w3.org/2000/svg" width="98" height="98" viewBox="0 0 98 98" fill="none">
                      <path d="M84.2188 28.5578H49.8613L38.6354 17.8199C38.4925 17.6862 38.3046 17.6111 38.109 17.6094H13.7812C12.0873 17.6094 10.7188 18.9779 10.7188 20.6719V77.3281C10.7188 79.0221 12.0873 80.3906 13.7812 80.3906H84.2188C85.9127 80.3906 87.2812 79.0221 87.2812 77.3281V31.6203C87.2812 29.9264 85.9127 28.5578 84.2188 28.5578ZM80.3906 73.5H17.6094V24.5H35.6494L47.0955 35.4484H80.3906V73.5Z" fill="black" fill-opacity="0.45"/>
                    </svg>
                `);
                    headerclassval = 3;
                }
                return {
                    id: item.id,
                    heading: this.getFileTypeByResource(item.resourceType),
                    imageUrl: updatedURL,
                    boldText: item.boldText,
                    normalText: descriptionVal,
                    normalText1: topicVal,
                    code: item.resourceCode,
                    dlMethod: item.dlMethod,
                    expiryDays: item.expiryDays,
                    headerClass: `header-color-${headerclassval}`,
                    showMenu: false,
                    contentDocumentId: item.contentDocumentId,
                    downloadLink: sitepath + '/sfc/servlet.shepherd/document/download/' + item.contentDocumentId + '?operationContext=S1',
                    isNewItem: item.isNewItem,
                    externalLinkURL: item.externalLinkURL,
                    s3SourceURL: item.s3SourceURL
                }
            })
        } else if (error) {
            console.log('Error of getHEQRecords>>', error);
        }
    }

    @wire(getBRSRecords, {})
    bRSRecords({ error, data }) {
        if (data) {
            console.log('Data of getBRSRecords>>', data);
            this.businessSummaryTop5 = data.map(item => {
                let updatedURL;
                if(item.isCustomThumbnail){
                    let resourceStaticCode = '';
                    if (item.resourceCode) {
                        resourceStaticCode = item.resourceCode.replace(/-/g, '_');
                    }
                    updatedURL = communityPath + '/sfsites/c/resource/' + resourceStaticCode;
                } else {
                    updatedURL = this.getThumbnailURL(item.FileType) + item.id;
                }

                let descriptionVal = item.normalText ? item.normalText.replace(/;/g, ', ') : item.normalText;
                let topicVal = item.topic ? item.topic.replace(/;/g, ', ') : item.topic;
                const headerclassval = 8;
                return {
                    id: item.id,
                    heading: this.getFileTypeByResource(item.resourceType),
                    imageUrl: updatedURL,
                    boldText: item.boldText,
                    normalText: descriptionVal,
                    normalText1: topicVal,
                    code: item.resourceCode,
                    dlMethod: item.dlMethod,
                    expiryDays: item.expiryDays,
                    headerClass: `header-color-${headerclassval}`,
                    showMenu: false,
                    contentDocumentId: item.contentDocumentId,
                    downloadLink: `${sitepath}/sfc/servlet.shepherd/document/download/${item.contentDocumentId}?operationContext=S1`,
                    isNewItem: item.isNewItem,
                    externalLinkURL: item.externalLinkURL,
                    s3SourceURL: item.s3SourceURL
                };
            });
        } else if (error) {
            console.log('Error of getBRSRecords>>', error);
        }
    }


    getMenuOptions(resourceType) {
        const resultVal = this.returnedOptions.filter((optionVal) => optionVal.resourceType == resourceType);
        const menuOptionsReturned = resultVal[0].lstOfBusinessRuleOptions;
        return menuOptionsReturned;
    }

    getFileTypeByResource(resourceType) {
        let resType = '';
        switch (resourceType) {
            case 'External link':
                resType = 'External link';
                break;
            case 'Video':
                resType = 'Video';
                break;
            case 'Static':
                resType = 'Static';
                break;
            case 'Customizable':
                resType = 'Customizable';
                break;
            case 'Folder':
                resType = 'Folder';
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

    async loadCollectionData() {
        try {
            this.showCustomerSpinner = true;
            const data = await getCustomerCollectionList();
            if (data) {
                console.log('CollectionData>> ', data);

                // **Ensure that if collUpdate is missing, empty, or invalid, treat it as null**
                const updatedData = data.map(item => {
                    if (!item.hasOwnProperty('collUpdate') || !item.collUpdate || isNaN(new Date(item.collUpdate).getTime())) {
                        item.collUpdate = null;
                    }
                    return item;
                });

                // **Sort by collUpdate, considering null as a valid value (null will come last in sorting)**
                const sortedByModifiedDate = updatedData.sort((a, b) => {
                    if (a.collUpdate === null) return 1;
                    if (b.collUpdate === null) return -1;
                    return new Date(b.collUpdate) - new Date(a.collUpdate);
                });

                this.collectionItems = sortedByModifiedDate.slice(0, 5).map(item => {
                    let updatedURL = this.getThumbnailURL('Thumb');
                    return {
                        id: item.id,
                        heading: 'Collections',
                        imageUrl: (item.latestFileId) ? updatedURL + item.latestFileId : noImage,
                        boldText: item.name,
                        normalText: 'Shared on: ' + this.getFormattedDate(item.collUpdate),
                        normalText1: 'Shared by: ' + item.sharedBy,
                        expiryDays: false,
                        headerClass: 'header-color-6',
                        showMenu: false,
                        notTruncated: true
                    }
                });
                this.showCustomerSpinner = false;
            }
        } catch (error) {
            console.error('Error loadCollectionData:', error);
            this.showCustomerSpinner = false;
        }
    }

    // **Date Conversion Method with Handling for Null or Invalid Dates**
    getFormattedDate(dateval) {
        if (!dateval || isNaN(new Date(dateval).getTime())) {
            return '';
        }

        // **Return only the date (without time)**
        const parsedDate = new Date(dateval);
        return new Intl.DateTimeFormat('en-US', {
            year: 'numeric',
            month: '2-digit',
            day: '2-digit'
        }).format(parsedDate);
    }

    getThumbnailURL(fileType) {
        let updatedThumbURL;

        switch (fileType.toUpperCase()) {
            case 'JPG':
                updatedThumbURL = thumbURL.replace('rendition=ORIGINAL_png', 'rendition=THUMB720BY480');
                break;
            case 'PNG':
                updatedThumbURL = thumbURL.replace('rendition=ORIGINAL_png', 'rendition=THUMB720BY480');
                break;
            case 'PDF':
                updatedThumbURL = thumbURL.replace('rendition=ORIGINAL_png', 'rendition=THUMB720BY480');
                break;
            default:
                updatedThumbURL = thumbURL.replace('rendition=ORIGINAL_png', 'rendition=THUMB720BY480');
        }
        return updatedThumbURL;
    }

    configurePicklist() {
        const picklistFieldsConfig = [
            { objectApiName: 'ContentVersion', fieldApiName: 'MSD_CORE_Therapeutic_Area__c', propertyName: 'therapeuticAreaOptions' },
            { objectApiName: 'ContentVersion', fieldApiName: 'MSD_CORE_Topic__c', propertyName: 'topicOptions' }
        ];

        picklistFieldsConfig.forEach(({ objectApiName, fieldApiName, propertyName }) => {
            getPicklist({ objectApiName, fieldApiName })
                .then(result => {
                    console.log('resultpicklist==>', result);
                    this[propertyName] = result.map(entry => ({ label: entry.label, value: entry.value }));
                    if (propertyName === 'therapeuticAreaOptions' && this.therapeuticAreaOptions.length > 0) {
                        this.selectedTherapeuticArea = this.therapeuticAreaOptions[0].value;
                    }
                    if (propertyName === 'topicOptions' && this.topicOptions.length > 0) {
                        this.selectedTopic = this.topicOptions[0].value;
                    }
                })
                .catch(error => {
                    console.error(`Error retrieving ${fieldApiName} picklist values`, error);
                });
        });
    }

    newlef = 0;
    handleForward() {
        const container = this.template.querySelector('.grid-container');
        this.newlef += this.scrollStep;
        if (this.newlef > this.maxScroll) this.newlef = this.maxScroll;
        container.scrollTo({
            top: 0,
            left: this.newlef,
            behavior: 'smooth'
        });
    }


    handleBackward() {
        const container = this.template.querySelector('.grid-container');
        this.newlef -= this.scrollStep;
        if (this.newlef < 0) this.newlef = 0;
        container.scrollTo({
            top: 0,
            left: this.newlef,
            behavior: 'smooth'
        });
    }

    exlef = 0;
    handleBackwardClick() {
        const container = this.template.querySelector('.grid-containers');
        this.exlef -= this.scrollStep;
        if (this.exlef < 0) this.exlef = 0;
        container.scrollTo({
            top: 0,
            left: this.exlef,
            behavior: 'smooth'
        });
    }

    handleForwardClick() {
        const container = this.template.querySelector('.grid-containers');
        this.exlef += this.scrollStep;
        if (this.exlef > this.maxScroll) this.exlef = this.maxScroll;
        container.scrollTo({
            top: 0,
            left: this.exlef,
            behavior: 'smooth'
        });
    }

    colllef = 0;
    handleForwardSelection() {
        const cardContainer = this.template.querySelector('[data-id="scroll-grid"]');
        this.colllef += this.scrollStep;
        if (this.colllef > this.maxScroll) this.colllef = this.maxScroll;
        cardContainer.scrollTo({
            top: 0,
            left: this.colllef,
            behavior: 'smooth'
        });
    }

    handleBackSelection() {
        const cardContainer = this.template.querySelector('[data-id="scroll-grid"]');
        this.colllef -= this.scrollStep;
        if (this.colllef < 0) this.colllef = 0;
        cardContainer.scrollTo({
            top: 0,
            left: this.colllef,
            behavior: 'smooth'
        });
    }


    bsflef = 0;
    handleBusinessForwardClick() {
        const cardContainer = this.template.querySelector('[data-id="businessContainer"]');
        this.bsflef += this.scrollStep;
        if (this.bsflef > this.maxScroll) this.bsflef = this.maxScroll;
        cardContainer.scrollTo({
            top: 0,
            left: this.bsflef,
            behavior: 'smooth'
        });
    }

    handleBusinessBackwardClick() {
        const cardContainer = this.template.querySelector('[data-id="businessContainer"]');
        this.bsflef -= this.scrollStep;
        if (this.bsflef < 0) this.bsflef = 0;
        cardContainer.scrollTo({
            top: 0,
            left: this.bsflef,
            behavior: 'smooth'
        });
    }

    heqlef = 0;
    handleHealtheqForwardClick() {
        const cardContainer = this.template.querySelector('[data-id="healtheq"]');
        this.heqlef += this.scrollStep;
        if (this.heqlef > this.maxScroll) this.heqlef = this.maxScroll;
        cardContainer.scrollTo({
            top: 0,
            left: this.heqlef,
            behavior: 'smooth'
        });
    }

    handleHealtheqBackwardClick() {
        const cardContainer = this.template.querySelector('[data-id="healtheq"]');
        this.heqlef -= this.scrollStep;
        if (this.heqlef < 0) this.heqlef = 0;
        cardContainer.scrollTo({
            top: 0,
            left: this.heqlef,
            behavior: 'smooth'
        });
    }

    handleShowMenu(event) {
        const { itemId, gridType, category } = event.detail;
        let itemUpdate = gridType === 'grid1' ? this.gridItems : this.soonToExpireItems;
        if (gridType === 'grid3') itemUpdate = this.collectionItems;
        if (gridType === 'grid4') itemUpdate = this.businessSummaryTop5;
        if (gridType === 'grid5') itemUpdate = this.healthEqTop5;

        itemUpdate = itemUpdate.map(item => {
            if (item.id === itemId) {
                return { ...item, showMenu: !item.showMenu };
            }
            return { ...item, showMenu: false };
        });

        if (gridType === 'grid1') {
            this.gridItems = itemUpdate;
        } else if (gridType === 'grid3') {
            this.collectionItems = itemUpdate;
        } else if (gridType === 'grid4') {
            this.businessSummaryTop5 = itemUpdate;
        } else if (gridType === 'grid5') {
            this.healthEqTop5 = itemUpdate;
        } else {
            this.soonToExpireItems = itemUpdate;
        }

        console.log(`Category for item ${itemId}: ${category}`);
    }

    handleCloseMenu() {
        this.showMenu = false;
    }

    handleMenuClick(event) {
        const { action, itemId, category } = event.detail;

        switch (action) {
            case 'print':
                break;
            case 'preview':
                break;
            case 'download':
                break;
            case 'email':
                break;
            case 'addToCollection':
                break;
            case 'Customizable':
                break;
        }
        this.handleShowMenu({ detail: { itemId, gridType: event.detail.gridType, category } });
    }

    ViewDetails(event) {
        const topicId = event.target.dataset.id;
        this[NavigationMixin.Navigate]({
            type: 'standard__webPage',
            attributes: {
                url: `/resources/detailed?topicId=${encodeURIComponent(topicId)}`
            }
        });
    }


    handleViewAll(event) {
        const sectionTitle = event.target.dataset.title;

        // First reset scroll
        window.scrollTo(0, 0);
        document.body.scrollTop = 0;
        document.documentElement.scrollTop = 0;

        // Then navigate
        this[NavigationMixin.Navigate]({
            type: 'standard__webPage',
            attributes: {
                url: `/resources?type=${encodeURIComponent(sectionTitle)}`
            }
        });
    }

    handleCollectionViewAll() {
        this[NavigationMixin.Navigate]({
            type: 'standard__webPage',
            attributes: {
                url: `/resources/collections`
            }
        });
    }

    MoreOptions() {
        console.log('More Options link clicked');
    }
}