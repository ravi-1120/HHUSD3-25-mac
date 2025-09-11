import { LightningElement, track, api } from 'lwc';
import { NavigationMixin } from 'lightning/navigation';

// Apex
import getPicklist from '@salesforce/apex/MSD_CORE_HEQ_ContentVersionController.getPicklist';
import getVersionData from '@salesforce/apex/MSD_CORE_HEQ_ContentVersionController.getContentVersionData';
import getContentVersionDataHome from '@salesforce/apex/MSD_CORE_HEQ_ContentVersionController.getContentVersionDataHome';
import getHomeWidgets from '@salesforce/apex/MSD_CORE_HEQ_BannerController.getHomeWidgets';
import getSearchCategoryOptions from '@salesforce/apex/MSD_CORE_HEQ_ContentVersionController.getSearchCategoryOptions';

// Labels
import thumbURL from '@salesforce/label/c.MSD_CORE_HEQ_SandboxURL';
import ViewAll from '@salesforce/label/c.MSD_CORE_HEQ_View_All';
import sitepath from '@salesforce/label/c.MSD_CORE_HEQ_SitePath_For_Download';
import addtocollection from '@salesforce/label/c.MSD_CORE_Add_Collection';
import collectionbody from '@salesforce/label/c.MSD_CORE_HEQ_CollectionModelBody';
import cancel from '@salesforce/label/c.MSD_CORE_Cancel';
import submit from '@salesforce/label/c.MSD_CORE_Submit';
import createNew from '@salesforce/label/c.MSD_CORE_HEQ_CreateNew';
import Close from '@salesforce/label/c.MSD_CORE_Close_Btn';
import helplinks from '@salesforce/label/c.MSD_CORE_HEQ_Helpful_links';
import Proceed from '@salesforce/label/c.MSD_CORE_HEQ_Proceed';
import popupmsg from '@salesforce/label/c.MSD_CORE_HEQ_Popup_msg';
import customerProfileName from '@salesforce/label/c.MSD_CORE_HEQ_CustomerProfile';
import aeProfileName from '@salesforce/label/c.MSD_CORE_HEQ_AEProfile';
import tumorTypeParent from '@salesforce/label/c.MSD_CORE_HEQ_Tumor_Type_Parent';

//Static Resource
import noImage from '@salesforce/resourceUrl/MSD_CORE_HEQ_No_Image';

import communityPath from '@salesforce/community/basePath';

export default class MSD_CORE_HEQ_VerticalLayout extends NavigationMixin(LightningElement) {

    @track therapeuticAreaOptions = [];
    @track topicOptions = [];
    @track selectedTherapeuticArea;
    @track selectedTopic;
    @track therapeuticCards = [];
    @track topicCards = [];
    @track showSpinner = false;
    @track selectedTumorType;
    @track tumorCards = [];
    @track tumorTypeOptions = [];
    @track tumorRecords;
    @track taRecords;
    @track topicRecords;

    // scrollAmount = 350;
    scrollStep = 350;
    maxScroll = 1050;

    @track menuOptions = [
        { action: 'download', label: 'Download', downloadActive: true, isModelBox: false },
        { action: 'preview', label: 'Preview & Details', downloadActive: false, isModelBox: false },
        { action: 'email', label: 'Email to customer', downloadActive: false, isModelBox: false },
        { action: 'addToCollection', label: 'Add to collection', downloadActive: false, isModelBox: true },
        { action: 'print', label: 'Print to customer', downloadActive: false, isModelBox: false }
    ];

    @track widgets = {
        topicsWidget: { name: 'Topics', isShow: false },
        taWidget: { name: 'Therapeutic area', isShow: false },
        tumorTypeWidget: { name: 'Tumor type', isShow: false }
    };

    label = {
        ViewAll,
        addtocollection,
        collectionbody,
        cancel,
        submit,
        createNew,
        Close,
        helplinks,
        Proceed,
        popupmsg
    }

    connectedCallback() {
        console.log('connectedCallback of Vertical');
        this.getHomeWidgetConfig();
        this.getCategoryOptions();

        this.configurePicklist()
            .then(() => {
                // this.getTherapeuticAreaContent(this.selectedTherapeuticArea);
                // this.getTopicContent(this.selectedTopic);
                this.getCardsData();
            });
    } 

     get isHEQCustomerProfile() {
        return this.profileName == customerProfileName;
    }

    // Home page configuration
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

    getCategoryOptions() {
        this.showSpinner = true;
        getSearchCategoryOptions({parentCategoryName: tumorTypeParent})
            .then((data) => {
                if (data) {
                   this.tumorTypeOptions = data;
                   this.selectedTumorType = this.tumorTypeOptions[0].value;
                }
                this.showSpinner = false;
                console.log('getSearchCategoryOptions>>>', data);
            })
            .catch((error) => {
                this.showSpinner = false;
                console.error('Error fetching getSearchCategoryOptions:', error);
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
    // Home page configuration end

    // Get Picklist value
    configurePicklist() {
        const picklistFieldsConfig = [
            { objectApiName: 'ContentVersion', fieldApiName: 'MSD_CORE_Therapeutic_Area__c', propertyName: 'therapeuticAreaOptions' },
            { objectApiName: 'ContentVersion', fieldApiName: 'MSD_CORE_Topic__c', propertyName: 'topicOptions' }
        ];
        this.showSpinner = true;
        const picklistPromises = picklistFieldsConfig.map(({ objectApiName, fieldApiName, propertyName }) =>
            getPicklist({ objectApiName, fieldApiName })
                .then(result => {
                    console.log('result of getPicklist==>', result);
                    this[propertyName] = result.map(entry => ({ label: entry.label, value: entry.label }));
                    if (propertyName === 'therapeuticAreaOptions' && this.therapeuticAreaOptions.length > 0) {
                        this.selectedTherapeuticArea = this.therapeuticAreaOptions[0].value;
                    }
                    if (propertyName === 'topicOptions' && this.topicOptions.length > 0) {
                        this.selectedTopic = this.topicOptions[0].value;
                    }
                    this.showSpinner = false;
                })
                .catch(error => {
                    this.showSpinner = false;
                    console.error(`Error retrieving ${fieldApiName} picklist values`, error);
                })
        );
        return Promise.all(picklistPromises);
    }

    get limitedTherapeuticCards() {
        return this.therapeuticCards.slice(0, 5);
    }

    get isNoResources() {
        return this.limitedTherapeuticCards.length === 0;
    }

    get limitedTopics() {
        return this.topicCards.slice(0, 5);
    }

    get isNoResourcesTopics() {
        return this.limitedTopics.length === 0;
    }

    get limitedTumortype() {
        return this.tumorCards.slice(0, 5);
    }

    get isNoResourcesTumorType() {
        return this.limitedTumortype.length === 0;
    }

    get isAccountExeProfile() {
        return this.profileName != customerProfileName;
    }


    //Get Therapeutic Area Content
    getTherapeuticAreaContent(therapeutic) {
        this.showSpinner = true;
        getVersionData({ therapeuticArea: therapeutic, limitVal: 5 })
            .then(result => {
                console.log('result of getTherapeuticAreaContent==>', result);
                if (result.length > 0) {
                    this.manageLoadData(result, 'Therapeutic');
                } else {
                    this.therapeuticCards = [];
                }
                this.showSpinner = false;
            })
            .catch(error => {
                this.showSpinner = false;
                console.error('Error retrieving content of getTherapeuticAreaContent::' + error);
            });
    }

    // Get Topics Content
    getTopicContent(topic) {
        this.showSpinner = true;
        getVersionData({ topic: topic, limitVal: 5 })
            .then(result => {
                console.log('result of selectedTopic==>', result);
                if (result.length > 0) {
                    this.manageLoadData(result, 'Topic');
                } else {
                    this.topicCards = [];
                }
                this.showSpinner = false;
            })
            .catch(error => {
                this.showSpinner = false;
                console.error('Error retrieving content of getTopicContent::' + error);
            });
    }

    // Get Tumor type
    getTumorContent() {
        this.showSpinner = true;
        getVersionData({ therapeuticArea: this.selectedTumorType, limitVal: 5 })
            .then(result => {
                console.log('result of getVersionData TumorType==>', result);
                if (result.length > 0) {
                    this.manageLoadData(result, 'Tumor Type');
                } else {
                    this.topicCards = [];
                }
                this.showSpinner = false;
            })
            .catch(error => {
                this.showSpinner = false;
                console.error('Error retrieving content of TumorType::' + error);
            });
    }

    // Get Tumor type
    getCardsData() {
        this.showSpinner = true;
        let taList = this.selectedTumorType +','+this.selectedTherapeuticArea;
        console.log('TA List>>>' + taList);
        getContentVersionDataHome({ topic: this.selectedTopic, therapeuticArea: taList, orderByField: 'LastmodifiedDate', orderDirection: 'DESC'})
            .then(result => {
                console.log('result of handleTumortypeChange home==>', result);
                if (result.length > 0) {
                    const matchesSelected = (value, selectedValue) => {
                        if (!value) return false;
                        const lowerValue = value.toLowerCase();
                        const lowerSelectedValue = selectedValue.toLowerCase();

                        const values = lowerValue.includes(';') ? lowerValue.split(';').map(v => v.trim()) : [lowerValue.trim()];
                        return values.includes(lowerSelectedValue);
                    };

                    this.tumorRecords = result.filter(record => matchesSelected(record.MSD_CORE_Therapeutic_Area__c, this.selectedTumorType)).slice(0, 5);
                    this.taRecords = result.filter(record => matchesSelected(record.MSD_CORE_Therapeutic_Area__c, this.selectedTherapeuticArea)).slice(0, 5);
                    this.topicRecords = result.filter(record => matchesSelected(record.MSD_CORE_Topic__c, this.selectedTopic)).slice(0, 5);

                    this.manageLoadData(this.tumorRecords, 'Tumor Type');
                    this.manageLoadData(this.taRecords, 'Therapeutic');
                    this.manageLoadData(this.topicRecords, 'Topic');

                } else {
                    this.tumorCards = [];
                    this.topicCards = [];
                    this.therapeuticCards = [];
                }
                this.showSpinner = false;
            })
            .catch(error => {
                this.showSpinner = false;
                console.error('Error retrieving content of handleTumortypeChange::' + error.message);
            });
    }

    // Manage Load Data
    manageLoadData(result, isCard) {
        if (isCard == 'Therapeutic' || isCard == 'Tumor Type') {
            const allRecords = result.map(item => {
                let headerclassval = 2;
                if (item.FileType == 'PDF') {
                    headerclassval = 2;
                }
                if (item.MSD_CORE_Video_Resource__c || item.MSD_CORE_HEQ_Content_Type__c === "Video") {
                    headerclassval = 5;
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
                console.log('### item.MSD_CORE_Expiration_Date__c ---- '+item.MSD_CORE_Expiration_Date__c);
                if (item.MSD_CORE_Expiration_Date__c) {
                    expirationDate = this.formatDate(item.MSD_CORE_Expiration_Date__c);
                    
                }
                
                console.log('### expirationDate ---- '+expirationDate);

                let menuOptions;
                if (item.MSD_CORE_HEQ_Content_Type__c == "External link") {
                    menuOptions = [
                        { action: 'openlink', label: 'Open', downloadActive: false, externalLinkURL: item.MSD_CORE_HEQ_URL__c },
                        { action: 'email', label: 'Email to customer', downloadActive: false, isModelBox: false, externalLinkURL: '' },
                        { action: 'addToCollection', label: 'Add to collection', downloadActive: false, isModelBox: true, externalLinkURL: '' },
                    ];
                    headerclassval = 7;
                    //updatedURL = noImage;
                } else if(item.MSD_CORE_HEQ_Content_Type__c == "Artbank") {
                    headerclassval = 7;
                }
                else if (item.MSD_CORE_HEQ_Content_Type__c == "Video") {
                    // Menu options for video resources
                    if (this.profileName !== customerProfileName) {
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
                else if (item.MSD_CORE_HEQ_Content_Type__c == "Customizable") {
                    // Menu options for Customizable resources
                    if (this.profileName !== customerProfileName) {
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
                // Check for Folder or Campaign resourceType
                else if (item.MSD_CORE_HEQ_Content_Type__c === "Folder") {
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
                else if (item.MSD_CORE_HEQ_Content_Type__c == "Business review summary" || item.MSD_CORE_HEQ_Content_Type__c == "Slides" || item.MSD_CORE_HEQ_Content_Type__c == "NIA Report") {
                    headerclassval = 8;
                }
                else {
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
                    dlMethod: item.MSD_CORE_Fulfillment_Method__c,
                    normalText1: topicVal,
                    code: item.MSD_CORE_Resource_Code__c,
                    expiryDays: expirationDate,
                    headerClass: `header-color-${headerclassval}`,
                    headerClasslist: `header-color-list-${headerclassval}`,
                    showMenu: false,
                    isSelectedTile: false,
                    isSelectedList: false,
                    downloadLink: sitepath + '/sfc/servlet.shepherd/document/download/' + item.ContentDocumentId + '?operationContext=S1',
                    isNewItem: item.MSD_CORE_New_Item__c == 'true' ? true : false,
                    resourceType: item.MSD_CORE_HEQ_Content_Type__c,
                    menuOptions: menuOptions,
                    externalLinkURL: item.MSD_CORE_HEQ_URL__c,
                    s3SourceURL: item.MSD_CORE_S3_Source_Path__c
                };
            });

            if(isCard == 'Therapeutic') this.therapeuticCards = allRecords;
            if(isCard == 'Tumor Type') this.tumorCards = allRecords;

            console.log('this.therapeuticCards>>>' + JSON.stringify(this.therapeuticCards));
            console.log('this.tumorCards>>>' + JSON.stringify(this.tumorCards));

        } else if (isCard == 'Topic') {
            this.topicCards = result.map(item => {
                let headerclassval = 2;
                if (item.FileType == 'PDF') {
                    headerclassval = 2;
                }
                if (item.MSD_CORE_Video_Resource__c || item.MSD_CORE_HEQ_Content_Type__c === "Video") {
                    headerclassval = 5;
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
                console.log('### item.MSD_CORE_Expiration_Date__c ---- '+item.MSD_CORE_Expiration_Date__c);
                let expirationDate;
                if (item.MSD_CORE_Expiration_Date__c) {
                    expirationDate = this.formatDate(item.MSD_CORE_Expiration_Date__c);
                    
                }
                
                console.log('### expirationDate ---- '+expirationDate);

                let menuOptions;
                if (item.MSD_CORE_HEQ_Content_Type__c == "External link") {
                    headerclassval = 7;
                } else if (item.MSD_CORE_HEQ_Content_Type__c == "Artbank") {
                    headerclassval = 7;
                } else if (item.MSD_CORE_HEQ_Content_Type__c == "Video") {
                    headerclassval = 5;
                } else if (item.MSD_CORE_HEQ_Content_Type__c == "Customizable") {
                    headerclassval = 1;
                } else if (item.MSD_CORE_HEQ_Content_Type__c === "Folder") {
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
                if (item.MSD_CORE_HEQ_Content_Type__c == "Business review summary" || item.MSD_CORE_HEQ_Content_Type__c == "Slides" || item.MSD_CORE_HEQ_Content_Type__c == "NIA Report") {
                    headerclassval = 8;
                } else {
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
                    dlMethod: item.MSD_CORE_Fulfillment_Method__c,
                    normalText1: topicVal,
                    code: item.MSD_CORE_Resource_Code__c,
                    expiryDays: expirationDate,
                    headerClass: `header-color-${headerclassval}`,
                    headerClasslist: `header-color-list-${headerclassval}`,
                    showMenu: false,
                    isSelectedTile: false,
                    isSelectedList: false,
                    downloadLink: sitepath + '/sfc/servlet.shepherd/document/download/' + item.ContentDocumentId + '?operationContext=S1',
                    isNewItem: item.MSD_CORE_New_Item__c == 'true' ? true : false,
                    resourceType: item.MSD_CORE_HEQ_Content_Type__c,
                    menuOptions: menuOptions,
                    externalLinkURL: item.MSD_CORE_HEQ_URL__c,
                    s3SourceURL: item.MSD_CORE_S3_Source_Path__c
                };
            });
            console.log('this.topicCards>>>' + JSON.stringify(this.topicCards));
        }
    }

    // Get File Type from Resource Type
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

    // Get Thumbnail URL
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

    // Handle Show Menu
    handleShowMenu(event) {
        const { itemId, gridType, category} = event.detail;
        console.log('PARENT received → itemId:', itemId, ' gridType:', gridType, ' category:', category);

        this.therapeuticCards = this.therapeuticCards.map((item, idx) => {
            if (item.id === itemId && category === this.selectedTherapeuticArea) {
                return { ...item, showMenu: !item.showMenu };
            }
            return { ...item, showMenu: false };
        });
        this.topicCards = this.topicCards.map((item, idx) => {
            if (item.id === itemId && category === this.selectedTopic) {
                return { ...item, showMenu: !item.showMenu };
            }
            return { ...item, showMenu: false };
        });
        this.tumorCards = this.tumorCards.map((item, idx) => {
            if (item.id === itemId && category === this.selectedTumorType) {
                return { ...item, showMenu: !item.showMenu };
            }
            return { ...item, showMenu: false };
        });

    }

    closeDropdown() {
    this.therapeuticCards = this.therapeuticCards.map(item => ({ ...item, showMenu: false }));
    this.topicCards = this.topicCards.map(item => ({ ...item, showMenu: false }));
    this.tumorCards = this.tumorCards.map(item => ({ ...item, showMenu: false }));
}

    // Handle Therapeutic area change
    handleTherapeuticAreaChange(event) {
        this.selectedTherapeuticArea = event.detail.value;
        this.getTherapeuticAreaContent(this.selectedTherapeuticArea);
    }

    // Handle Topic area change
    handleTopicChange(event) {
        this.selectedTopic = event.detail.value;
        this.getTopicContent(this.selectedTopic);
    }

    // Handle Tumor type area change
    handleTumortypeChange(event) {
        this.selectedTumorType = event.detail.value;
        console.log('selectedTumorType>>>', this.selectedTumorType);
        this.getTumorContent(this.selectedTumorType);
    }

    // Mobile view Scroll functionality
    therlef = 0;
    handleForward() {
        const cardContainer = this.template.querySelector('[data-id="cardContainer"]');
        // cardContainer.scrollBy({
        //     top: 0,
        //     left: this.scrollAmount,
        //     behavior: 'smooth'
        // });
        this.therlef += this.scrollStep;
        if (this.therlef > this.maxScroll) this.therlef = this.maxScroll;
        cardContainer.scrollTo({
            top: 0,
            left: this.therlef,
            behavior: 'smooth'
        });
    }

    // Mobile view Scroll functionality
    handleBackward() {
        const cardContainer = this.template.querySelector('[data-id="cardContainer"]');
        // cardContainer.scrollBy({
        //     top: 0,
        //     left: -this.scrollAmount,
        //     behavior: 'smooth'
        // });
        this.therlef -= this.scrollStep;
        if (this.therlef < 0) this.therlef = 0;
        cardContainer.scrollTo({
            top: 0,
            left: this.therlef,
            behavior: 'smooth'
        });
    }

    // Mobile view Scroll functionality
    toplef = 0;
    handleBackwardClick() {
        const cardContainer = this.template.querySelector('[data-id="cardContainers"]');
        // cardContainer.scrollBy({
        //     top: 0,
        //     left: -this.scrollAmount,
        //     behavior: 'smooth'
        // });
        this.toplef -= this.scrollStep;
        if (this.toplef < 0) this.toplef = 0;
        cardContainer.scrollTo({
            top: 0,
            left: this.toplef,
            behavior: 'smooth'
        });
    }

    // Mobile view Scroll functionality
    handleForwardClick() {
        const cardContainer = this.template.querySelector('[data-id="cardContainers"]');
        // cardContainer.scrollBy({
        //     top: 0,
        //     left: this.scrollAmount,
        //     behavior: 'smooth'
        // });
        this.toplef += this.scrollStep;
        if (this.toplef > this.maxScroll) this.toplef = this.maxScroll;
        cardContainer.scrollTo({
            top: 0,
            left: this.toplef,
            behavior: 'smooth'
        });
    }

    // Mobile view Scroll functionality
    tumlef = 0;
    handletumorForwardClick() {
        const cardContainer = this.template.querySelector('[data-id="tumorcardContainer"]');
        // cardContainer.scrollBy({
        //     top: 0,
        //     left: this.scrollAmount,
        //     behavior: 'smooth'
        // });
        this.tumlef += this.scrollStep;
        if (this.tumlef > this.maxScroll) this.tumlef = this.maxScroll;
        cardContainer.scrollTo({
            top: 0,
            left: this.tumlef,
            behavior: 'smooth'
        });
    }

    handletumorBackwardClick() {
        const cardContainer = this.template.querySelector('[data-id="tumorcardContainer"]');
        // cardContainer.scrollBy({
        //     top: 0,
        //     left: -this.scrollAmount,
        //     behavior: 'smooth'
        // });
        this.tumlef -= this.scrollStep;
        if (this.tumlef < 0) this.tumlef = 0;
        cardContainer.scrollTo({
            top: 0,
            left: this.tumlef,
            behavior: 'smooth'
        });
    }

    // Handle View All
    handleViewAll(event) {
        const sectionTitle = event.target.dataset.title;
        const selectedTopic = event.target.dataset.category;

        window.scrollTo(0, 0);
        document.body.scrollTop = 0;
        document.documentElement.scrollTop = 0;
        
        this[NavigationMixin.Navigate]({
            type: 'standard__webPage',
            attributes: {
                url: `/resources?type=${encodeURIComponent(sectionTitle)}&category=${encodeURIComponent(selectedTopic)} `
            }
        });
    }

    formatDate(date) {
        const dtString = date.toString();
        const myArray = dtString.split("-");
        const month = myArray[1]; 
        const day = myArray[2];
        const year = myArray[0];

        // Pad month and day with leading zeros if necessary
    

        return month+'/'+day+'/'+year;
    }
}