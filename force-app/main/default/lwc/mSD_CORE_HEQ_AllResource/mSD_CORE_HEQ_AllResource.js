import { LightningElement, track, api } from 'lwc';
import { NavigationMixin } from 'lightning/navigation';

// Apex Method
import fetchResources from '@salesforce/apex/MSD_CORE_HEQ_HeaderController.fetchResources';
import getUserProfileName from '@salesforce/apex/MSD_CORE_HEQ_HeaderController.getUserProfileName';
import fetchResourcesFromSavedSearch from '@salesforce/apex/MSD_CORE_HEQ_HeaderController.fetchResourcesFromSavedSearch';
import saveResourcesInCollection from '@salesforce/apex/MSD_CORE_HEQ_CollectionController.saveResourcesInCollection';
import getCollectionList from '@salesforce/apex/MSD_CORE_HEQ_CollectionController.getCollectionList';
import logUserActivity from '@salesforce/apex/MSD_CORE_HEQ_HeaderController.logUserActivity';
import getFolders from '@salesforce/apex/MSD_CORE_HEQ_ContentVersionController.getFolders';
import getFoldersResources from '@salesforce/apex/MSD_CORE_HEQ_ContentVersionController.getFoldersResources';

//Custom Labels
import thumbURL from '@salesforce/label/c.MSD_CORE_HEQ_SandboxURL';
import home from '@salesforce/label/c.MSD_CORE_HEQ_Home';
import recordsperpage from '@salesforce/label/c.MSD_CORE_HEQ_AllResourceRecordPerPage';
import recordperpageoption from '@salesforce/label/c.MSD_CORE_HEQ_AllResourcerecordsPerPageOptions';
import sitepath from '@salesforce/label/c.MSD_CORE_HEQ_SitePath_For_Download';
import noresourcefound from '@salesforce/label/c.MSD_CORE_HEQ_No_Resources_Found';
import customerProfileName from '@salesforce/label/c.MSD_CORE_HEQ_CustomerProfile';
import aeProfileName from '@salesforce/label/c.MSD_CORE_HEQ_AEProfile';
import clearall from '@salesforce/label/c.MSD_CORE_HEQ_ClearAll';
import Filter from '@salesforce/label/c.MSD_CORE_HEQ_Filter';
import noresource from '@salesforce/label/c.MSD_CORE_HEQ_NoResource';
import widgetTopics from '@salesforce/label/c.HealthEQ_Landing_Widget_Topics';

import communityPath from '@salesforce/community/basePath';

//Static Resource
import noImage from '@salesforce/resourceUrl/MSD_CORE_HEQ_No_Image';

export default class MSD_CORE_HEQ_AllResource extends NavigationMixin(LightningElement) {

    @track selectedCategories = [];
    @track keyword = '';
    @track type = '';
    @track sections = [];
    @track profileName;
    @track categoryList = [];
    @track selectedDocumentIds = [];
    @track collectionId;
    @track isListView = false;
    @track searchKeyword = '';
    @track showSpinner = false;
    @track isCollectionModel = false;
    @track isConfirmModel = false;
    @track collectionList = [];
    @track selectedCategoriesArray = [];
    @track selectedCategoriesRecievedFromChild = [];
    @track categoriesIdsUpdated = [];
    @track categoryNameAndIdMap = [];
    @track isShowClearAll = false;
    @track keywordsvalue = [];
    @track booleanvar = false;
    @track isNoResult = false;
    @track sortvalue = 'lastmodified';
    @track fileTypeLabel;
    @track folderData = [];
    @track folderid = '';
    @track isFolder = false;
    @track allData = [];
    @track folderDisplay = true;
    // @track folderkeyword = null;
    @track foldercount = 0;
    @track expirewithindays = undefined;
    @track newwithindays = undefined;
    @track paginatedTopics = [];
    @track isExpireNewwithin = false;
    @track isExpireNewwithinCount = '';
    @track isExpireNewwithinName = '';
    allRecords = [];

    get sortingOptions() {
        return [
            { label: 'Last modified', value: 'lastmodified' },
            { label: 'Name', value: 'name' }
        ];
    }

    @track aeMenuOptions = [
        { action: 'download', label: 'Download', downloadActive: true, isModelBox: false },
        { action: 'preview', label: 'Preview & Details', downloadActive: false, isModelBox: false },
        { action: 'email', label: 'Email to customer', downloadActive: false, isModelBox: false },
        { action: 'addToCollection', label: 'Add to collection', downloadActive: false, isModelBox: true },
        { action: 'print', label: 'Print to customer', downloadActive: false, isModelBox: false }
    ];

    @track customerMenuOptions = [
        { action: 'download', label: 'Download', downloadActive: true, isModelBox: false },
        { action: 'preview', label: 'Preview & Details', downloadActive: false, isModelBox: false }
    ];

    label = {
        home,
        noresourcefound,
        noresource,
        customerProfileName,
        aeProfileName,
        clearall,
        Filter
    }

    // Pagination
    @track isPagination = false;
    @track typeLabel;
    @track totalRecords = 0;
    @track totalPages = 1;
    @track currentPage = 1;
    @track recordsPerPage = recordsperpage;
    @track recordsPerPageOptions = [];
    @track searchCategory = [];
    @track mobilescreen;
    @track isSearchCategory = false;
    @api isChecked;

    get resultsText() {
        const count = this.totalRecords !== undefined ? this.totalRecords : 0;
        return `${count} ${count === 1 ? 'Result' : 'Results'} found`;
    }

    @api 
    renderPage(event) {
        this.connectedCallback();
        const childComponent = this.template.querySelector('c-m-s-d_-c-o-r-e_-h-e-q_-search-category');
        console.log('childComponent>>',childComponent);
        const SelectedFilters = {
            keyword: this.keyword,
            Filters: null,
            type: this.type
        };
        if (childComponent) {
            childComponent.renderPage();
            childComponent.handleSelectedFilters(SelectedFilters);
        }
    }

    @api
    closeMenuOption() {
        let childcmp = this.template.querySelectorAll('c-m-s-d_-c-o-r-e_-h-e-q_-generic-tiles');
        console.log('childcmp>>',childcmp);
        for(let key in childcmp){
            childcmp[key].closemodel();
        }
    }

    connectedCallback() {
        this.getUserData();
        this.getCollectionList();
        this.keyword = this.getUrlParamValue(window.location.href, 'keyword');
        this.type = this.getUrlParamValue(window.location.href, 'type');
        console.log('this.type>>',this.type);
        let categoryval = this.getUrlParamValue(window.location.href, 'category');
        console.log('categoryval>>',categoryval);
        this.categoryList = [];
        // if (categoryval != null) {
        //     this.categoryList.push(categoryval);
        // }
        console.log('this.categoryList>>'+JSON.stringify(this.categoryList));
        this.folderid = this.getUrlParamValue(window.location.href, 'folderId');
        this.keywordsvalue = [];
        this.categoryNameAndIdMap = [];
        var screenwidth = (window.innerWidth > 0) ? window.innerWidth : screen.width;
        if (screenwidth >= 768) {
            this.mobilescreen = false;
        } else {
            this.mobilescreen = true;
        }

        if (this.type == 'Browse All' && !this.keyword) {
            this.folderDisplay = true;
            this.loadSearch(null, this.type, null, null, null,'128');
        }

        if (this.getUrlParamValue(window.location.href, 'action') == 'collection') {
            this.isCollection = true;
            this.collectionId = this.getUrlParamValue(window.location.href, 'cid');
        }

        if(this.type == 'Folder') {
            this.isFolder = true;
            this.folderDisplay = false;
            this.getFoldersData();
            setTimeout(() => {
                const mainDivCls = this.template.querySelector('.tilepaginationcls');
                if (mainDivCls) {
                    mainDivCls.classList.toggle('remove-padding');
                }
            }, 500);
        } else {
            this.isFolder = false;
            if((this.type).toLowerCase() != 'business review summary' && (this.type).toLowerCase() != 'slides' && (this.type).toLowerCase() != 'nia report'){
                this.getFolders();
            }
            // console.log('this.categoryList>>'+JSON.stringify(this.categoryList));
            if (categoryval != null) {
                this.folderDisplay = false;
                // console.log('this.categoryList>>'+JSON.stringify(this.categoryList));
                this.loadSearch(null, this.type, null, null, categoryval,'137');
            }
            if (this.keyword && this.type) {
                // this.folderkeyword = this.keyword;
                this.folderDisplay = true;
                this.keywordsvalue.push(this.keyword);
                let nameCountMap = {};
                const isUnique = (keyword) => {
                    return !this.categoryNameAndIdMap.some(item => item.name === keyword);
                };
                if (this.keywordsvalue.length > 0) {
                    let keywordsArray = this.keywordsvalue[0].split(',').map(keyword => keyword.trim());
                    keywordsArray.forEach(keyword => {
                        if (isUnique(keyword)) {
                            if (!nameCountMap[keyword]) {
                                nameCountMap[keyword] = 1;
                            } else {
                                nameCountMap[keyword]++;
                            }
                            let idValue = `${keyword} ${nameCountMap[keyword]}`;
    
                            this.categoryNameAndIdMap.push({ name: keyword, idValue: '', keywordidValue: idValue, keyword: true });
                        }
                    });
                    this.keyword = this.keywordsvalue.join(', ');
                }
                this.searchKeyword = 'Search Criteria: ' + this.keyword;
                this.loadSearch(this.keyword, this.type, null, null, null,'144');
            }
            console.log('(this.type).toLowerCase()>>'+(this.type).toLowerCase());
            if (((this.type).toLowerCase() == 'recently added materials' || (this.type).toLowerCase() == 'expiring soon' || (this.type).toLowerCase() == 'health equity') && this.categoryList.length==0) {
                this.folderDisplay = false;
                this.loadSearch(null, this.type, null, null,null,'148');
            }
            if (((this.type).toLowerCase() == 'therapeutic area' || (this.type).toLowerCase() == 'topics') && this.categoryList.length==0) {
                this.folderDisplay = false;
                this.loadSearch(null, this.type, null, null,categoryval,'151');
            }
            if (((this.type).toLowerCase() == 'business review summary' || (this.type).toLowerCase() == 'slides' || (this.type).toLowerCase() == 'nia report') && this.categoryList.length==0) {
                this.folderDisplay = false;
                this.loadSearch(null, this.type, null, null,null,'148');
            }
        }

        if (this.sectionsSent != null) {
            this.sections = this.sectionsSent;
        }
        if(this.categoryNameAndIdMap.length>0){
            this.isShowClearAll = true; 
        } else {
            this.isShowClearAll = false;
        }

        this.convertToTitleCase(this.type);

        this.recordsPerPageOptions = recordperpageoption.split(',').map(option => parseInt(option.trim()));
    }

    convertToTitleCase(inputString) {
        this.fileTypeLabel = inputString.charAt(0).toUpperCase() + inputString.slice(1).toLowerCase();
        // document.title = this.fileTypeLabel;
        // console.log("Title==>>>:", document.title);
        const letGlobal = this.getUrlParamValue(window.location.href, 'search');
        if(letGlobal == 'Global') this.fileTypeLabel = 'Search results';
    }

    get menuOptions() {
        return (customerProfileName == this.profileName) ? this.customerMenuOptions : this.aeMenuOptions;
    }

    renderedCallback() {
        if (this.fileTypeLabel) {
            document.title = 'HealthEQ ' + this.fileTypeLabel;
            console.log("Title call back==>>>:", document.title);
        }
    }

    handleSortChange(event) {
        this.sortvalue = event.detail.value;
        if (this.sortvalue == 'name') {
            this.handlesorting(this.sortvalue,'asc');
        } else {
            this.handlesorting(this.sortvalue,'dsc');
        }
    }

    getCollectionList() {
        getCollectionList()
            .then(result => {
                console.log('result of getCollectionList>>', result);
                if (result.length > 0) {
                    for (let key in result) {
                        this.collectionList.push({ value: result[key].Id, label: result[key].MSD_CORE_Collection_Name__c });
                    }
                }
            })
            .catch(error => console.error('Error getCollectionList::', error));
    }

    getUrlParamValue(url, key) {
        return new URL(url).searchParams.get(key);
    }

    getUserData() {
        getUserProfileName()
            .then(profileName => {
                console.log('profileName>>', profileName);
                this.profileName = profileName;
                const category = this.getUrlParamValue(window.location.href, 'category');
                if (category) {
                    this.loadSection(category);
                }
            })
            .catch(error => console.error('Error getUserProfileName::', error));
    }

    // Get Folders
    getFolders() {
        getFolders()
            .then(result => {
                console.log('result of getFolders==>',result);
                this.folderData = result;
                this.foldercount = result.length;
            })
            .catch(error => {
                console.log('error in get Folders==>'+error);
            })
    }

    // Get Folders Resources
    getFoldersData() {
        getFoldersResources({folderId : this.folderid})
            .then(result => {
                console.log('result of getFoldersResources>>',result);
                this.manageLoadData(result, null, null, null, null );
            })
            .catch(error => {
                console.log('error of getFoldersResources>>',error);
            })
    }

    loadSearch(keyword, type, category, catName,categoryval,line) {
        console.log('line>>'+line);
        console.log('keyword>>'+keyword);
        console.log('type>>'+type);
        console.log('category>>'+category);
        console.log('catName>>'+catName);
        console.log('catName>>'+categoryval);
        console.log('this.folderDisplay>>'+this.folderDisplay);
        this.showSpinner = true;
        fetchResources({ keyword: keyword, type: type, category: category, categoryName: catName, categoryvalue: categoryval }).then(result => {
            console.log('Result of fetchResources::>>', result);
            this.showSpinner = false;
            this.manageLoadData(result, keyword, type, category, catName);
            this.logUserActivities(keyword, result.length);
        }).catch(error => {
            console.log('loadSearch error->>' + error);
            console.log('loadSearch error->>' + JSON.stringify(error));
            console.log('loadSearch error->>' + JSON.stringify(error.message));
            this.showSpinner = false;
        });
    }

    closeFilter(event) {
        const filteridvalue = event.currentTarget.dataset.id;
        const filterkeywordid = event.currentTarget.dataset.keywordid;
        const iskeyword = event.currentTarget.dataset.iskeyword;
        const filter = event.currentTarget.dataset.filter;
        if (iskeyword == 'false') {
            const childComponent = this.template.querySelector('c-m-s-d_-c-o-r-e_-h-e-q_-search-category');
            if (childComponent) {
                childComponent.updateCategories(this.categoriesIdsUpdated, filteridvalue);
            }
        } else {
            this.categoryNameAndIdMap = this.categoryNameAndIdMap.filter(item => item.keywordidValue !== filterkeywordid);
            this.categoriesIdsUpdated = this.categoryNameAndIdMap.filter(item => !item.keyword).map(item => item.idValue);
            if(this.categoryNameAndIdMap.length>0){
                this.isShowClearAll = true; 
            } else {
                this.isShowClearAll = false;
            }
            if (this.keywordsvalue.length > 0) {
                let keywordsArray = this.keywordsvalue[0].split(',').map(keyword => keyword.trim());
                keywordsArray = keywordsArray.filter(keyword => keyword !== filter);

                const childComponent = this.template.querySelector('c-m-s-d_-c-o-r-e_-h-e-q_-search-category');
                if (childComponent) {
                    childComponent.closeSingleCategory(keywordsArray);
                }

                if (keywordsArray != '') {
                    this.keywordsvalue[0] = keywordsArray.join(', ');
                    this.keyword = this.keywordsvalue.join(', ');
                    this.loadSearch(this.keyword, this.type, this.categoriesIdsUpdated, null, null,'253');
                } else {
                    this.keywordsvalue = [];
                    this.keyword = '';
                    // this.folderkeyword = null;

                    const allowedNames = ["Folder"];
                    const allAllowed = this.categoryNameAndIdMap.length>0 ? this.categoryNameAndIdMap.every(item => allowedNames.includes(item.name)) : false;

                    if (allAllowed) {
                        this.folderDisplay = true;
                        this.manageFolderData();
                    } else {
                        const containsFolder = this.categoryNameAndIdMap.some(item => item.name === "Folder");
                        const containsOtherNames = this.categoryNameAndIdMap.some(item => !allowedNames.includes(item.name));
                        const allIncluded = containsFolder && containsOtherNames;
                        if (allIncluded && !this.keyword) {
                            console.log('acdk');
                            this.folderDisplay = false;
                            this.loadSearch('F#@c(FN!)CNCOS@@FF!', this.type, null, null, null,'863');
                        } else {
                            console.log('else');
                            if (this.keyword != null  && this.keyword != '' && this.keyword != undefined) {
                                this.folderDisplay = true;
                            } else {
                                if (this.categoriesIdsUpdated.length==0) {
                                    console.log('sacacs');
                                    this.folderDisplay = true;
                                } else {
                                    this.folderDisplay = false;
                                }
                            }
                            console.log('ca');
                            this.loadSearch(this.keyword, this.type, this.categoriesIdsUpdated, null, null,'257');
                        }
                        // this.folderDisplay = true;
                        // this.loadSearch(this.keyword, this.type, this.categoriesIdsUpdated, null,'257');
                    }
                }
            }
        }
    }

    removeCategoryByName(categoryName, categories) {
        for (let i = 0; i < categories.length; i++) {
            const category = categories[i];

            if (category.name === categoryName) {
                categories.splice(i, 1);
                return true;
            }
            if (category.childCategories && category.childCategories.length > 0) {
                const removed = this.removeCategoryByName(categoryName, category.childCategories);

                if (removed && category.childCategories.length === 0) {
                    categories.splice(i, 1);
                    return true;
                }
            }
        }
        return false;
    }

    getAllChildCategories(parentCategory) {
        let allChildCategories = [];
        if (parentCategory.childCategories && parentCategory.childCategories.length > 0) {
            parentCategory.childCategories.forEach(childCategory => {
                allChildCategories.push(childCategory);
                const grandChildCategories = this.getAllChildCategories(childCategory);
                allChildCategories = allChildCategories.concat(grandChildCategories);
            });
        }
        return allChildCategories;
    }

    handleCheckboxChange(event) {
        const isChecked = event.detail.isChecked;
        const filter = event.detail.filter;
    }

    // To Manage All Data
    manageLoadData(result, keyword, type, category, catName) {
        console.log('Manage Load Data', result);
        let section;
        this.resetVariableValue();
        if (result.length > 0) {
            if (type == 'Browse All') {
                section = { title: 'Browse All', topics: [] };
            } else {
                section = { title: 'Search Results', topics: [] };
            }
            section.topics = result.map(item => {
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
                if (item.FileType == 'Folder') {
                    headerclassval = 3;
                    filetype = 'Folder';
                }
                // let updatedURL = this.getThumbnailURL(item.FileType) + item.Id;
                
                let updatedURL;

                // If the Resource has Custom Thumbnail (Static Resource)

                if(item.MSD_CORE_HEQ_Is_Custom_Thumbnail__c == 'true'){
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
                    expirationDate = new Intl.DateTimeFormat('en-US', {
                        year: 'numeric',
                        month: '2-digit',
                        day: '2-digit'
                    }).format(new Date(item.MSD_CORE_Expiration_Date__c));
                    console.log('expirationDate>>',expirationDate);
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
                } else if(item.MSD_CORE_HEQ_Content_Type__c == "Artbank") {
                    headerclassval = 7;
                }
                else if (item.MSD_CORE_HEQ_Content_Type__c == "Video") {
                    // Menu options for video resources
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
                else if (item.resourceType === "Folder") {
                    // Check for Folder or Campaign resourceType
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
                    // Menu options for Customizable resources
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
                } else if (item.MSD_CORE_HEQ_Content_Type__c == "Business review summary" || item.MSD_CORE_HEQ_Content_Type__c == "Slides" || item.MSD_CORE_HEQ_Content_Type__c == "NIA Report" ) {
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
                    dlMethod: item.MSD_CORE_Fulfillment_Method__c,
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
                    s3SourceURL: item.MSD_CORE_S3_Source_Path__c,
                    lastmodifieddate: item.LastModifiedDate,
                    createdDate: item.CreatedDate
                };
            });
            let foldersdata;
            if (this.folderData.length > 0 && this.folderDisplay) {
                foldersdata = this.folderData.map(item => {
                    let menuOptions = [];
                    let updatedURL = 'data:image/svg+xml;base64,' + btoa(`
                        <svg xmlns="http://www.w3.org/2000/svg" width="98" height="98" viewBox="0 0 98 98" fill="none">
                        <path d="M84.2188 28.5578H49.8613L38.6354 17.8199C38.4925 17.6862 38.3046 17.6111 38.109 17.6094H13.7812C12.0873 17.6094 10.7188 18.9779 10.7188 20.6719V77.3281C10.7188 79.0221 12.0873 80.3906 13.7812 80.3906H84.2188C85.9127 80.3906 87.2812 79.0221 87.2812 77.3281V31.6203C87.2812 29.9264 85.9127 28.5578 84.2188 28.5578ZM80.3906 73.5H17.6094V24.5H35.6494L47.0955 35.4484H80.3906V73.5Z" fill="black" fill-opacity="0.45"/>
                        </svg>
                    `);
                    let headerclassval = 3;
                    let dateObj = new Date(item.ContentWorkspace.LastModifiedDate);
                    let formattedDate = dateObj.getFullYear() + '-' +
                    String(dateObj.getMonth() + 1).padStart(2, '0') + '-' +
                    String(dateObj.getDate()).padStart(2, '0') + ' ' +
                    String(dateObj.getHours()).padStart(2, '0') + ':' +
                    String(dateObj.getMinutes()).padStart(2, '0') + ':' +
                    String(dateObj.getSeconds()).padStart(2, '0');

                    return {
                        id: item.ContentWorkspaceId,
                        title: item.ContentWorkspace.Name,
                        imageUrl: updatedURL,
                        heading: 'Folder',
                        boldText: item.ContentWorkspace.Name,
                        headerClass: `header-color-${headerclassval}`,
                        headerClasslist: `header-color-list-${headerclassval}`,
                        showMenu: false,
                        menuOptions: menuOptions,
                        lastmodifieddate: formattedDate
                    };
                });

                console.log('this.categoryNameAndIdMap>>'+JSON.stringify(this.categoryNameAndIdMap));
                console.log('this.keywordsvalue>>'+JSON.stringify(this.keywordsvalue));
                if (this.keywordsvalue.length>0) {
                    let keywordsArray = this.keywordsvalue[0].split(',').map(keyword => keyword.trim());
                    foldersdata = foldersdata.filter(item => {
                        if (item && item.title) {
                            return keywordsArray.every(keyword => {
                                return item.title.toLowerCase().includes(keyword.toLowerCase());
                            });
                        }
                        return false;
                    });

                    console.log('foldersdata>>'+JSON.stringify(foldersdata));
                    section.topics = [...section.topics, ...foldersdata];
                    console.log('foldersdata>>'+JSON.stringify(foldersdata));
                }   else {
                    section.topics = [...section.topics, ...foldersdata];
                }
            }
            console.log('section.topics>>'+JSON.stringify(section.topics));
            this.allRecords = section.topics;
            this.allData = this.allRecords;
            this.totalRecords = this.allRecords.length;
            if (this.totalRecords > 0) {
                this.isPagination = true;
            } else {
                this.isPagination = false;
            }
            this.totalPages = Math.ceil(this.allRecords.length / parseInt(this.recordsPerPage));
            if(this.categoryNameAndIdMap.length>0){
                this.isShowClearAll = true; 
            } else {
                this.isShowClearAll = false;
            }
            // this.handlesorting('lastmodified','dsc');
            console.log('type >> '+type);
            if(type != 'Recently added materials' && type != 'Expiring Soon') {
                console.log('type >> inside '+type);
                this.handlesorting('lastmodified','dsc');
            }

            if (type == 'Health equity') {
                console.log('AllResource>>>', type);
                let topicsString = widgetTopics;

                // const topics = topicsString ? topicsString.split(',') : [];
                // console.log('All Records 1>>>', JSON.stringify(this.allRecords));
                // this.allRecords = this.allRecords
                //     .filter(({ subtitle }) => topics.includes(subtitle));

                const topics = topicsString ? topicsString.split(';').map(t => t.trim().toLowerCase()) : [];

                const healthEQItems = this.allRecords
                    .filter(({ subtitle }) => {
                        const topicArray = subtitle ? subtitle.split(';').map(t => t.trim().toLowerCase()) : [];
                        return topics.some(t => topicArray.includes(t));
                    });

                this.allRecords = healthEQItems; 
                
                this.allData = this.allRecords;
                this.totalRecords = this.allRecords.length
                
                if (this.totalRecords > 0) {
                    this.isPagination = true;
                } else {
                    this.isPagination = false;
                }
                this.totalPages = Math.ceil(this.allRecords.length / parseInt(this.recordsPerPage));

                console.log('All Records>>>', JSON.stringify(this.allRecords));

                this.updatePagination();
            }

            this.updatePagination();
        } else {
            if (!this.booleanvar) {
                this.booleanvar = true;
                // this.isNoResult = true;
            } else {
                // this.isNoResult = false;
            }
            let foldersdata = [];
            if (this.folderData.length > 0 && this.folderDisplay) {
                if (type == 'Browse All') {
                    section = { title: 'Browse All', topics: [] };
                } else {
                    section = { title: 'Search Results', topics: [] };
                }
                section.topics = [];
                foldersdata = this.folderData.map(item => {
                    let menuOptions = [
                        { action: 'open', label: 'Open', downloadActive: false }
                    ];
                    let updatedURL = 'data:image/svg+xml;base64,' + btoa(`
                        <svg xmlns="http://www.w3.org/2000/svg" width="98" height="98" viewBox="0 0 98 98" fill="none">
                        <path d="M84.2188 28.5578H49.8613L38.6354 17.8199C38.4925 17.6862 38.3046 17.6111 38.109 17.6094H13.7812C12.0873 17.6094 10.7188 18.9779 10.7188 20.6719V77.3281C10.7188 79.0221 12.0873 80.3906 13.7812 80.3906H84.2188C85.9127 80.3906 87.2812 79.0221 87.2812 77.3281V31.6203C87.2812 29.9264 85.9127 28.5578 84.2188 28.5578ZM80.3906 73.5H17.6094V24.5H35.6494L47.0955 35.4484H80.3906V73.5Z" fill="black" fill-opacity="0.45"/>
                        </svg>
                    `);
                    let headerclassval = 3;
                    let dateObj = new Date(item.ContentWorkspace.LastModifiedDate);
                    let formattedDate = dateObj.getFullYear() + '-' +
                    String(dateObj.getMonth() + 1).padStart(2, '0') + '-' +
                    String(dateObj.getDate()).padStart(2, '0') + ' ' +
                    String(dateObj.getHours()).padStart(2, '0') + ':' +
                    String(dateObj.getMinutes()).padStart(2, '0') + ':' +
                    String(dateObj.getSeconds()).padStart(2, '0');
                    return {
                        id: item.ContentWorkspaceId,
                        title: item.ContentWorkspace.Name,
                        imageUrl: updatedURL,
                        heading: this.getFileTypeByResource('Folder'),
                        boldText: item.ContentWorkspace.Name,
                        headerClass: `header-color-${headerclassval}`,
                        headerClasslist: `header-color-list-${headerclassval}`,
                        showMenu: false,
                        menuOptions: menuOptions,
                        lastmodifieddate: formattedDate
                    };
                });
                console.log('this.keywordsvalue.length>>'+JSON.stringify(this.keywordsvalue.length));
                console.log('this.categoryNameAndIdMap>>'+JSON.stringify(this.categoryNameAndIdMap));
                console.log('foldersdata>>>'+JSON.stringify(foldersdata));
                if (this.keywordsvalue.length>0) {
                    // let keywordsArray = this.keywordsvalue[0].split(',').map(keyword => keyword.trim());
                    // console.log('keywordsArray>>'+JSON.stringify(keywordsArray.length));
                    // foldersdata = foldersdata.filter(item =>
                    //     // this.keywordsvalue.some(keyword => {
                    //     //     console.log('keywordlll>>'+JSON.stringify(keyword));
                    //     //     return item.title.toLowerCase().includes(keyword.toLowerCase())
                    //     // })
                    //     keywordsArray.some(keyword => {
                    //         console.log('keyword>>'+JSON.stringify(keyword));
                    //         return item.title.toLowerCase().includes(keyword.toLowerCase())
                    //     })
        
                    // );
                    let keywordsArray = this.keywordsvalue[0].split(',').map(keyword => keyword.trim());

                        // Log the number of keywords for confirmation
                        console.log('Number of keywords:', keywordsArray.length);

                        // Filter foldersdata based on keywordsArray
                        foldersdata = foldersdata.filter(item => {
                            // Ensure item has a title property
                            if (item && item.title) {
                                // Check if the title includes all keywords
                                return keywordsArray.every(keyword => {
                                    console.log('Checking keyword:', keyword);
                                    return item.title.toLowerCase().includes(keyword.toLowerCase());
                                });
                            }
                            return false; // If item doesn't have a title, exclude it
                        });

                    console.log('foldersdata>>'+JSON.stringify(foldersdata));
                    section.topics = [...section.topics, ...foldersdata];
                } else {
                    if (this.categoryNameAndIdMap.length>0) {
                        const allowedNames = ["Folder"];
                        const allAllowed = this.categoryNameAndIdMap.length>0 ? this.categoryNameAndIdMap.every(item => allowedNames.includes(item.name)) : false;
                        if (allAllowed) {
                            section.topics = [...section.topics, ...foldersdata];
                        } 
                    } else {
                        section.topics = [...section.topics, ...foldersdata];
                    }
                }
            }
            if (foldersdata.length>0) {
                section = { title: 'Search Results', topics: section.topics };
                this.allRecords = section.topics;
                this.allData = section.topics;
                this.totalRecords = this.allRecords.length;
            } else {
                section = { title: 'Search Results', topics: false };
                this.allRecords = section.topics;
                this.allData = section.topics;
                this.totalRecords = 0;
            }
            if (this.totalRecords > 0) {
                this.isPagination = true;
            } else {
                this.isPagination = false;
            }
            this.totalPages = Math.ceil(this.allRecords.length / parseInt(this.recordsPerPage));
            if(this.categoryNameAndIdMap.length>0){
                this.isShowClearAll = true; 
            } else {
                this.isShowClearAll = false;
            }
            this.updatePagination();
        }

        if(this.isExpireNewwithin) {
            this.isShowClearAll = true;
            this.manageExistingData(this.isExpireNewwithinCount,this.isExpireNewwithinName);
        }
    }

    // To Manage Folder Data
    manageFolderData() {
        let foldersdata = [];
        let section;
        if (this.folderData.length > 0) {
            if (this.type == 'Browse All') {
                section = { title: 'Browse All', topics: [] };
            } else {
                section = { title: 'Search Results', topics: [] };
            }
            section.topics = [];
            foldersdata = this.folderData.map(item => {
                let menuOptions = [
                    { action: 'open', label: 'Open', downloadActive: false }
                ];
                let updatedURL = 'data:image/svg+xml;base64,' + btoa(`
                    <svg xmlns="http://www.w3.org/2000/svg" width="98" height="98" viewBox="0 0 98 98" fill="none">
                    <path d="M84.2188 28.5578H49.8613L38.6354 17.8199C38.4925 17.6862 38.3046 17.6111 38.109 17.6094H13.7812C12.0873 17.6094 10.7188 18.9779 10.7188 20.6719V77.3281C10.7188 79.0221 12.0873 80.3906 13.7812 80.3906H84.2188C85.9127 80.3906 87.2812 79.0221 87.2812 77.3281V31.6203C87.2812 29.9264 85.9127 28.5578 84.2188 28.5578ZM80.3906 73.5H17.6094V24.5H35.6494L47.0955 35.4484H80.3906V73.5Z" fill="black" fill-opacity="0.45"/>
                    </svg>
                `);
                let headerclassval = 3;
                let dateObj = new Date(item.ContentWorkspace.LastModifiedDate);
                let formattedDate = dateObj.getFullYear() + '-' +
                String(dateObj.getMonth() + 1).padStart(2, '0') + '-' +
                String(dateObj.getDate()).padStart(2, '0') + ' ' +
                String(dateObj.getHours()).padStart(2, '0') + ':' +
                String(dateObj.getMinutes()).padStart(2, '0') + ':' +
                String(dateObj.getSeconds()).padStart(2, '0');
                return {
                    id: item.ContentWorkspaceId,
                    title: item.ContentWorkspace.Name,
                    imageUrl: updatedURL,
                    heading: this.getFileTypeByResource('Folder'),
                    boldText: item.ContentWorkspace.Name,
                    headerClass: `header-color-${headerclassval}`,
                    headerClasslist: `header-color-list-${headerclassval}`,
                    showMenu: false,
                    menuOptions: menuOptions,
                    lastmodifieddate: formattedDate
                };
            });
            // section.topics = [...section.topics, ...foldersdata];
            if (this.keywordsvalue.length>0) {
                let keywordsArray = this.keywordsvalue[0].split(',').map(keyword => keyword.trim());
                    foldersdata = foldersdata.filter(item => {
                        if (item && item.title) {
                            return keywordsArray.every(keyword => {
                                return item.title.toLowerCase().includes(keyword.toLowerCase());
                            });
                        }
                        return false;
                    });
                console.log('foldersdata>>'+JSON.stringify(foldersdata));
                section.topics = [...section.topics, ...foldersdata];
            } else {
                section.topics = [...section.topics, ...foldersdata];
            }
        }
        if (foldersdata.length>0) {
            section = { title: 'Search Results', topics: section.topics };
            this.allRecords = section.topics;
            this.allData = section.topics;
            this.totalRecords = this.allRecords.length;
        } else {
            section = { title: 'Search Results', topics: false };
            this.allRecords = section.topics;
            this.allData = section.topics;
            this.totalRecords = 0;
        }
        if (this.totalRecords > 0) {
            this.isPagination = true;
        } else {
            this.isPagination = false;
        }
        this.totalPages = Math.ceil(this.allRecords.length / parseInt(this.recordsPerPage));
        if(this.categoryNameAndIdMap.length>0){
            this.isShowClearAll = true; 
        } else {
            this.isShowClearAll = false;
        }
        this.updatePagination();
    }

    // To Manage the existing data with Exipiredwithin and Newwithin days
    manageExistingData(days,category) {
        console.log('days>>'+days);
        function enrichRecords(records) {
            const today = new Date();
            return records.map(record => {
                const expirationDate = new Date(record.expiryDays);
                console.log('expirationDate>>>',expirationDate);
                const noOfDaysToExpiry = Math.ceil((expirationDate - today) / (1000 * 60 * 60 * 24));
        
                const anotherDateField = new Date(record.createdDate);
                console.log('anotherDateField>>',anotherDateField);
                const noOfDaysFromToday = Math.abs(Math.ceil((anotherDateField - today) / (1000 * 60 * 60 * 24)));
        
                return {
                    ...record,
                    noOfDaysToExpiry,
                    noOfDaysFromToday
                };
            });
        }

        this.allRecords = enrichRecords(this.allData);
        console.log('this.allRecords>>'+JSON.stringify(this.allRecords));
        console.log('this.allRecords>>'+JSON.stringify(this.allRecords.length));
        console.log('days>>>>>',days);
        this.allRecords = this.allRecords.filter(item => {
            if (category === 'Expire within') { 
                this.expirewithindays = days;
                return item.noOfDaysToExpiry <= days;
            } else if (category === 'New within') {
                this.newwithindays = days;
                return item.noOfDaysFromToday <= days;
            }
        })

        this.totalRecords = this.allRecords.length;
        console.log('this.totalRecords>>>>'+JSON.stringify(this.totalRecords));
        if (this.totalRecords > 0) {
            this.isPagination = true;
        } else {
            this.isPagination = false;
        }
        this.totalPages = Math.ceil(this.allRecords.length / parseInt(this.recordsPerPage));
        this.updatePagination();
    }

    // Expiredwithin Newwithin 
    getexpirednewwithin(event) {
        console.log('event.detail.daysvalue>>>'+event.detail.daysvalue);
        console.log('event.detail.searchid>>>'+event.detail.searchid);
        this.isExpireNewwithin = true;
        this.categoriesIdsUpdated = [];
        this.categoryNameAndIdMap = [];
        this.keyword = '';
        this.isExpireNewwithinName = event.detail.searchid;
        this.isExpireNewwithinCount = event.detail.daysvalue;
        if(this.isExpireNewwithinCount != ''){
            this.loadSearch(null, this.type, null, null, null,'963');
        } else {
            this.isExpireNewwithin = false;
            this.loadSearch(this.keyword, this.type, this.categoriesIdsUpdated, null, null,'983');
        }
        // this.manageExistingData(event.detail.daysvalue,event.detail.searchid);
        this.template.querySelector('c-m-s-d_-c-o-r-e_-h-e-q_-search-category').clearAllCategory(false);
    }

    closeExpireWithinFilter(){
        this.isExpireNewwithin = false;
        this.isShowClearAll = false;
        this.template.querySelector('c-m-s-d_-c-o-r-e_-h-e-q_-search-category').clearAllCategory(false);
        this.template.querySelector('c-m-s-d_-c-o-r-e_-h-e-q_-search-category').clearExpireWithinNewWithin();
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
            case 'Artbank':
                resType = 'Artbank';
                break;
            default:
                resType = 'Static';
                break;
        }

        return resType;
    }
    

    // For the getting the keyword value
    handlegetkeyword(event) {
        console.log('this.keywordsvalue>>>'+JSON.stringify(this.keywordsvalue));
        console.log('this.>keywordsvalue>>>'+JSON.stringify(this.keywordsvalue.length));
        if (this.keywordsvalue.length > 0) {
            if (event.detail != null) {
                this.keywordsvalue[0] += `, ${event.detail}`;
            }
        } else {
            if (event.detail != null && event.detail != '') {
                this.keywordsvalue.push(event.detail);
            }
        }
        console.log('this.keywordsvalue>>>'+JSON.stringify(this.keywordsvalue));
        this.folderDisplay = true;
        this.handlekeywordmanage(null);
    }

    handlekeywordmanage(viewcategory) {
        let nameCountMap = {};
        const isUnique = (keyword) => {
            return !this.categoryNameAndIdMap.some(item => item.name === keyword);
        };
        console.log('this.keywordsvalue>>'+JSON.stringify(this.keywordsvalue));
        console.log('this.categoryNameAndIdMap>>'+JSON.stringify(this.categoryNameAndIdMap));
        
        if(this.keywordsvalue != null) {
            if (this.keywordsvalue.length > 0) {
                let keywordsArray = this.keywordsvalue[0].split(',').map(keyword => keyword.trim());
                keywordsArray.forEach(keyword => {
                    if (isUnique(keyword)) {
                        if (!nameCountMap[keyword]) {
                            nameCountMap[keyword] = 1;
                        } else {
                            nameCountMap[keyword]++;
                        }

                        let idValue = `${keyword} ${nameCountMap[keyword]}`;

                        this.categoryNameAndIdMap.push({ name: keyword, idValue: '', keywordidValue: idValue, keyword: true });
                    }
                });
                this.keyword = this.keywordsvalue.join(', ');
            }
        }

        console.log('>>this.categoryNameAndIdMap>>'+JSON.stringify(this.categoryNameAndIdMap));
        console.log('>>this.categoriesIdsUpdated>>'+JSON.stringify(this.categoriesIdsUpdated));

        const allowedNames = ["Folder"];
        console.log('categoryNameAndIdMap>>' + JSON.stringify(this.categoryNameAndIdMap));

        const hasAllowedFolderWithKeywordFalse = this.categoryNameAndIdMap.some(item => 
            item.name === "Folder" && item.keyword === false
        );

        const hasOtherNameWithKeywordFalse = this.categoryNameAndIdMap.some(item => 
            item.name !== "Folder" && item.keyword === false
        );

        const result = hasAllowedFolderWithKeywordFalse && !hasOtherNameWithKeywordFalse;

        console.log('result>>', result);


        if (result || (result && this.keyword)) {

            // Only Folder with Keyword OR Only Keyword OR Only Folder
            console.log('Only Folder and Keyword');

            this.folderDisplay = true;
            this.manageFolderData();
        } else {
            console.log('No Folder 946 ');
            this.folderDisplay = false;
            if (viewcategory != null) {

                console.log('viewcategory>>>',viewcategory);
                console.log('viewcategory>>>'+JSON.stringify(viewcategory));

                const hasAllowedFolderWithKeywordFalseVal = this.categoryNameAndIdMap.some(item => 
                    item.name === "Folder" && item.keyword === false
                );

                console.log('hasAllowedFolderWithKeywordFalseVal>>>>>'+hasAllowedFolderWithKeywordFalseVal);
        
                const hasOtherNameWithKeywordFalseVal = this.categoryNameAndIdMap.some(item => 
                    item.name !== "Folder" && item.keyword === false
                );
                console.log('hasOtherNameWithKeywordFalseVal>>>'+hasOtherNameWithKeywordFalseVal);
        
                // If keyword or other option true
                const allIncluded = hasAllowedFolderWithKeywordFalseVal && hasOtherNameWithKeywordFalseVal;
                console.log('allIncluded>>',allIncluded);

                // Category and Folder ->folderDisplay = false
                // Keyword ------------>folderDisplay = true
                // Category and Folder and Keyword -> folderDisplay = false

                if (allIncluded) {
                    // this.folderDisplay = true;
                    this.loadSearch('F#@c(FN!)CNCOS@@FF!', this.type, null, null, null,'1122');
                } else {
                    this.folderDisplay = false;
                    this.loadSearch(this.keyword, this.type, this.categoriesIdsUpdated, viewcategory, null,'541');
                }

            } else {

                console.log('956');
                
                // const containsFolder = this.categoryNameAndIdMap>0 ? this.categoryNameAndIdMap.some(item => item.name === "Folder") : false;
                // console.log('containsFolder>>',containsFolder);
                // const containsOtherNames = this.categoryNameAndIdMap>0 ? this.categoryNameAndIdMap.some(item => !allowedNames.includes(item.name)) : false;
                // console.log('containsOtherNames>>>',containsOtherNames);
                // const allIncluded = containsFolder && containsOtherNames;

                const hasAllowedFolderWithKeywordFalseVal = this.categoryNameAndIdMap.some(item => 
                    item.name === "Folder" && item.keyword === false
                );
        
                console.log('hasAllowedFolderWithKeywordFalseVal>>>'+JSON.stringify(hasAllowedFolderWithKeywordFalseVal ));
                
                const hasOtherNameWithKeywordFalseVal = this.categoryNameAndIdMap.some(item => 
                    item.name !== "Folder" && item.keyword === false
                );

                console.log('hasOtherNameWithKeywordFalseVal>>>'+JSON.stringify(hasOtherNameWithKeywordFalseVal));
        
                // If keyword or other option true
                const allIncluded = hasAllowedFolderWithKeywordFalseVal && hasOtherNameWithKeywordFalseVal;
                console.log('allIncluded>>',allIncluded);
                // if (allIncluded && !this.keyword) {
                if (allIncluded) {

                    // Category and Folder ->folderDisplay = false
                    // !Keyword ------------>folderDisplay = true
                    // Category and Folder and Keyword -> folderDisplay = false

                    console.log('Folder with Other Category');
                    // this.folderDisplay = false;
                    this.loadSearch('F#@c(FN!)CNCOS@@FF!', this.type, null, null, null,'863');
                } else {

                    // Folder & Keyword ----->folderDisplay = true -- Done

                    // Keyword -------------->folderDisplay = true -- Done
                    
                    // Category & Keyword---->folderDisplay = false

                    // Category-------------->folderDisplay = false 

                    if (this.keyword != null  && this.keyword != '' && this.keyword != undefined && this.categoriesIdsUpdated.length==0) {
                        console.log('Only keyword');
                        this.folderDisplay = true;
                    } 
                    if (!this.keyword && this.categoriesIdsUpdated.length==0) {
                        console.log('Only Category');
                        this.folderDisplay = true;
                    }
                    this.loadSearch(this.keyword, this.type, this.categoriesIdsUpdated, null, null,'868');
                }
            }
        }
    }

    resetVariableValue() {
        this.totalRecords = 0;
        this.totalPages = 1;
        this.currentPage = 1;
    }

    // Pagination
    updatePagination() {
        const startIndex = (this.currentPage - 1) * parseInt(this.recordsPerPage);
        const endIndex = startIndex + parseInt(this.recordsPerPage);
        if (this.allRecords != false) {
            this.paginatedTopics = this.allRecords.slice(startIndex, endIndex);
            this.sections = [{ title: 'Browse All', topics: this.paginatedTopics }];
        } else {
            this.sections = [{ title: 'Browse All', topics: false }];;
        }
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

    // For Search Category
    handlecategoriesid(event) {
        this.categoriesIdsUpdated = event.detail;
    }


    handleSelectedCategories(event) {
        this.isExpireNewwithin = false;
        const selectedCategories = event.detail.selectedcate;
        this.categoriesIdsUpdated = event.detail.categoriesid;
        this.selectedCategoriesRecievedFromChild = event.detail.selectedcate;
        const Filters = this.filterCategories(selectedCategories);
        this.currentFilters = Filters;

        this.categoryNameAndIdMap = [];
        const selectedCategoriesArray = [];
        const processCategory = (categoryName, categoryData) => {
            if (categoryData.isChecked) {
                selectedCategoriesArray.push(categoryName);
                this.categoryNameAndIdMap.push({ name: categoryName, idValue: categoryData.idVal, keywordidValue: '', keyword: false });
            }
            if (categoryData.childCategories) {
                Object.keys(categoryData.childCategories).forEach(childCategoryName => {
                    processCategory(childCategoryName, categoryData.childCategories[childCategoryName]);
                });
            }
        };
        
        Object.keys(Filters).forEach(parentCategoryName => {
            processCategory(parentCategoryName, Filters[parentCategoryName]);
        });
        console.log('this.categoryNameAndIdMa>>>'+JSON.stringify(this.categoryNameAndIdMap));

        this.selectedCategoriesArray = selectedCategoriesArray;
        const SelectedFilters = {
            keyword: this.keyword,
            Filters: Filters,
            type: this.type
        };
        if (selectedCategories.length == 0) {
            this.categoriesIdsUpdated = [];
            this.folderDisplay = true;
        } else {
            this.folderDisplay = false;
        }
        console.log('1022111');
        console.log('SelectedFilters>>>>>',SelectedFilters);
        console.log('SelectedFilters>>>>>'+JSON.stringify(SelectedFilters));
        
        this.template.querySelector('c-m-s-d_-c-o-r-e_-h-e-q_-search-category').handleSelectedFilters(SelectedFilters);
        this.handlekeywordmanage(null);
    }

    handleClearCategories() {
        this.selectedCategoriesArray = [];
        this.categoryNameAndIdMap = [];
        this.selectedCategoriesRecievedFromChild = [];
        this.currentFilters = {};
        this.totalRecords = 0;
        this.keyword = '';
        // this.folderkeyword = null;
        this.keywordsvalue = [];
        if(this.categoryNameAndIdMap.length>0){
            this.isShowClearAll = true; 
        } else {
            this.isShowClearAll = false;
        }
        this.folderDisplay = true;
        this.loadSearch(this.keyword, this.type, [], null, null,'640');
    }

    // For Search Category
    filterCategories(categories) {
        const result = {};
        categories.forEach(category => {
            if (category.childCategories && category.childCategories.length > 0) {
                result[category.name] = { childCategories: this.filterCategories(category.childCategories), isChecked: category.isChecked, idVal: category.id }
            } else {
                result[category.name] = { isChecked: category.isChecked, idVal: category.id };
            }
        });
        return result;
    }

    handleSavedSearch(event) {
        this.showSpinner = true;
        let data1 = JSON.parse(event.detail);
        console.log('data1', JSON.stringify(data1));
        let key = '';
        if (data1.keyword != null) {
            if (typeof data1.keyword === 'string') {
                key = data1.keyword;
            } else {
                if (data1.keyword.length > 0) {
                    key = data1.keyword[0];
                }
            }
        } else {
            key = null;
        }
        var categoryList = this.extractLabels(data1);
        this.searchKeyword = 'Search Criteria: ' + data1.keyword;
        this.categoryNameAndIdMap = [];
        this.keywordsvalue = [];
        this.keyword = null;
        if (key != null) {
            this.keywordsvalue.push(key);
        }
        if (categoryList.length>0) {
            const selectedCategoriesArray = [];
            const processCategory = (categoryName, categoryData) => {
                if (categoryData.isChecked) {
                    selectedCategoriesArray.push(categoryName);
                    this.categoryNameAndIdMap.push({ name: categoryName, idValue: categoryData.idVal, keywordidValue: '', keyword: false });
                }
                if (categoryData.childCategories) {
                    Object.keys(categoryData.childCategories).forEach(childCategoryName => {
                        processCategory(childCategoryName, categoryData.childCategories[childCategoryName]);
                    });
                }
            };

            Object.keys(data1.Filters).forEach(parentCategoryName => {
                processCategory(parentCategoryName, data1.Filters[parentCategoryName]);
            });
            // this.template.querySelector('c-m-s-d_-c-o-r-e_-h-e-q_-search-category').loadCheckedCategories(categoryList);
        }
        this.template.querySelector('c-m-s-d_-c-o-r-e_-h-e-q_-search-category').loadCheckedCategories(categoryList);
        this.folderDisplay = false;
        if (categoryList.length>0) {
            this.handlekeywordmanage(categoryList);
        } else {
            this.handlekeywordmanage(null);
        }
        this.showSpinner = false;
    }

    extractLabels(data) {
        // let labels = [];
        // function traverse(obj, parentLabel) {
        //     for (let key in obj) {
        //         if (typeof obj[key] === 'object') {
        //             traverse(obj[key], key);
        //         } else if (key === 'isChecked' && obj[key] === true) {
        //             labels.push(parentLabel);
        //         }
        //     }
        // }
        // traverse(data.Filters, null);
        let labels = [];

        function traverse(obj) {
            if (typeof obj === 'object' && obj !== null) {
                for (let key in obj) {
                    if (obj.hasOwnProperty(key)) {
                        if (typeof obj[key] === 'object') {
                            traverse(obj[key]);
                        } else if (key === 'isChecked' && obj[key] === true) {
                            if (obj['idVal']) {
                                labels.push(obj['idVal']);
                            }
                        }
                    }
                }
            }
        }

        traverse(data.Filters, null);
        return labels;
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

    handleShowMenu(event) {
        const { itemId, gridType, category } = event.detail;
        this.sections = this.sections.map((section, index) => {
            section.topics = section.topics.map((item, idx) => {
                if (item.id === itemId) {
                    return { ...item, showMenu: !item.showMenu };
                }
                return { ...item, showMenu: false };
            });
            return section;
        });
    }

    // Clear All
    handleclearall() {
        this.isExpireNewwithin = false;
        this.isShowClearAll = false;
        this.template.querySelector('c-m-s-d_-c-o-r-e_-h-e-q_-search-category').clearAllCategory(false);
        this.template.querySelector('c-m-s-d_-c-o-r-e_-h-e-q_-search-category').clearExpireWithinNewWithin();
    }

    closeDropdown() {
        this.sections = this.sections.map((section, index) => {
            section.topics = section.topics.map((item, idx) => {
                if (item.showMenu === true) {
                    return { ...item, showMenu: false };
                }
                return item;
            });
            return section;
        });

    }

    handleDocumentSelection(event) {
        const documentId = event.detail.id;
        this.sections = this.sections.map((section, index) => {
            section.topics = section.topics.map((item, idx) => {
                if (item.contentdocumentid === documentId) {
                    item.isSelectedTile = !item.isSelectedTile;
                    item.isSelectedList = !item.isSelectedList;
                    if ((item.isSelectedTile || item.isSelectedList) && !this.selectedDocumentIds.includes(item.contentdocumentid)) {
                        this.selectedDocumentIds = [...this.selectedDocumentIds, item.contentdocumentid];
                    } else if (!item.isSelectedTile || !item.isSelectedList) {
                        this.selectedDocumentIds = this.selectedDocumentIds.filter(id => id !== item.contentdocumentid);
                    }
                }
                return item;
            });
            return section;
        });
    }

    // For adding resource to the Collection
    handleAdd() {
        this.showSpinner = true;
        saveResourcesInCollection({ collectionId: this.collectionId, documentIds: this.selectedDocumentIds })
            .then(result => {
                this.handleCancel();
                this.showSpinner = false;
            })
            .catch(error => {
                console.log('error->' + JSON.stringify(error));
                this.showSpinner = false;
            });
    }

    handleCancel() {
        this[NavigationMixin.Navigate]({
            type: 'standard__webPage',
            attributes: {
                url: '/resources/collections/view?cid=' + this.collectionId,
            }
        });
    }

    // Sidebar
    handleExpandCollapsSidebar() {
        if (this.isPagination) {
            const mainDivCls = this.template.querySelector('.mainDivCls');
            if (mainDivCls) {
                mainDivCls.classList.toggle('margincls-tile');
            }
            const tilecontent = this.template.querySelector('.tileviewcls');
            if (tilecontent) {
                tilecontent.classList.toggle('margincls-tile');
            }
            const listcontent = this.template.querySelector('.listviewcls');
            if (listcontent) {
                listcontent.classList.toggle('margincls-tile');
            }
            const bottompagination = this.template.querySelector('.bottompagination');
            if (bottompagination) {
                bottompagination.classList.toggle('margincls-tile');
            }
        }
        const sidebar = this.template.querySelector('.sidebar');
        if (sidebar) {
            sidebar.classList.toggle('width-sidebar');
        }
    }

    handleSearchCategory() {
        const hideshowcategory = this.template.querySelector('.mobilecategory');
        if (hideshowcategory) {
            hideshowcategory.classList.toggle('hideshowcategory');
        }
    }

    handleViewClick(event) {
        let view = event.currentTarget.dataset.name;
        this.isListView = view == 'list' ? true : false;
    }

    handlesorting(field, order) {
        this.allRecords.sort((a, b) => {
            let valueA;
            let valueB;
            if (field == 'lastmodified') {
                valueA = new Date(a.lastmodifieddate);
                valueB = new Date(b.lastmodifieddate);
            } else if (field == 'name') {
                valueA = a.title;
                valueB = b.title;
            }
            if (order === 'asc') {
                return valueA < valueB ? -1 : valueA > valueB ? 1 : 0;
            } else if (order === 'dsc') {
                return valueA > valueB ? -1 : valueA < valueB ? 1 : 0;
            } else {
                return 0;
            }
        });
        this.updatePagination();
    }

    redirectToHome() {
        this[NavigationMixin.Navigate]({
            type: 'standard__webPage',
            attributes: {
                url: '/home'
            }
        });
    }

    logUserActivities(keyword, resultLength) {
        logUserActivity({ keyword: keyword, recReturned: resultLength })
            .then(() => {
                console.log('### Un Saved Search criteria recorded.');
            })
            .catch(error => {
                console.log('### Error Occcured while recording Un Saved Search criteria');
            });
    }

    handleViewevt(event) {
        if (event.keyCode === 13) {
            let view = event.currentTarget.dataset.name;
            this.isListView = view == 'list' ? true : false;
        }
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