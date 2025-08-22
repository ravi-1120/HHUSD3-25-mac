import { LightningElement, track, api } from 'lwc';

// Apex Method
import fetchResources from '@salesforce/apex/MSD_CORE_HEQ_HeaderController.fetchResources';
import fetchResourcesFromSavedSearch from '@salesforce/apex/MSD_CORE_HEQ_HeaderController.fetchResourcesFromSavedSearch';

//Custom Labels
import thumbURL from '@salesforce/label/c.MSD_CORE_HEQ_SandboxURL';
import noresourcefound from '@salesforce/label/c.MSD_CORE_HEQ_No_Resources_Found';
import clearall from '@salesforce/label/c.MSD_CORE_HEQ_ClearAll';

//Static Resource
import noImage from '@salesforce/resourceUrl/MSD_CORE_HEQ_No_Image';

import communityPath from '@salesforce/community/basePath';

export default class MSD_CORE_HEQ_ResourcePopup extends LightningElement {

    @track selectedCategories = [];
    @track keyword = '';
    @track type = '';
    @track sections = [];
    @track showSpinner = false;
    @track showResourcePopup = true;
    @track totalRecords = 0;
    @track lengthofResourcesSelected = 0;
    @track allRecords = [];
    @track menuOptions = [];
    @track selectedDocumentIds = [];
    @track selectedItemIds = [];
    @track selectedCategoriesArray = [];
    @track selectedCategoriesRecievedFromChild = [];
    @track categoriesIdsUpdated = [];
    @track categoryNameAndIdMap = [];
    @track isShowClearAll = false;
    @track keywordsvalue = [];
    @track foldercount=0;
    @track mobilescreen;
    @track calledfromcart = true;
    @track allData = [];
    @track expirewithindays = undefined;
    @track newwithindays = undefined;
    @track isExpireNewwithin = false;
    @track isExpireNewwithinCount = '';
    @track isExpireNewwithinName = '';
    isFilterVisible = false;
    hideSaveSearch = true;
    showSaveButton = false;
    
    label = {
        noresourcefound,
        clearall
    }


    @api type = "Browse All";
    @api submitButton;
    @api page;

    get resultsText() {
        const count = this.totalRecords !== undefined ? this.totalRecords : 0;
        return `${count} ${count === 1 ? 'Result' : 'Results'} found`;
    }

    connectedCallback() {
        this.showSpinner = true;

        var screenwidth = (window.innerWidth > 0) ? window.innerWidth : screen.width;
        if (screenwidth > 768) {
            this.mobilescreen = false;
        } else {
            this.mobilescreen = true;
        }

        if (this.type == 'Browse All') {
            this.loadSearch(null, this.type, null, null);
        }

        if(this.categoryNameAndIdMap.length>0){
            this.isShowClearAll = true; 
        } else {
            this.isShowClearAll = false;
        }
    }

     get limitedsections() {
        // Only return the first three items
        return this.sections.slice(0, 3);
    }

    handleFilterClick() {
        this.isFilterVisible = !this.isFilterVisible;
    }

    handleSearchCategory(){
        this.isFilterVisible= false;
    }

    closeModal() {
        // this.showResourcePopup = !this.showResourcePopup;
        const closemodelpopup = new CustomEvent('closemodelpopup', {
            detail: true
        });
        this.dispatchEvent(closemodelpopup);
    }

    loadSearch(keyword, type, category, catName) {
        this.showSpinner = true;

        fetchResources({ keyword: keyword, type: type, category: category, categoryName: catName }).then(result => {
            console.log('Result of fetchResources::>>', result);
            this.showSpinner = false;
            this.manageLoadData(result, keyword, type, category, catName);
        }).catch(error => {
            console.log('loadSearch error->>' + error.message);
            this.showSpinner = false;
        });
    }

    manageLoadData(result, keyword, type, category, catName) {
        try{
            let section = { title: 'Browse All', topics: [] };
            if (result.length > 0) {
                section.topics = result.map(item => {
                    let headerclassval = 2;
                    let filetype;
                    if (item.FileType == 'PDF') {
                        headerclassval = 2;
                        filetype = 'Static';
                    }
                    // if (item.MSD_CORE_Video_Resource__c) {
                    //     headerclassval = 5;
                    //     filetype = 'Video';
                    // }
                    if (item.MSD_CORE_Video_Resource__c || item.MSD_CORE_HEQ_Content_Type__c === "Video") {
                        headerclassval = 5;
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
                    }

                    let menuOptions;
                    if (item.MSD_CORE_HEQ_Content_Type__c == "External link") {
                        menuOptions = [
                            { action: 'openlink', label: 'Open', downloadActive: false, externalLinkURL: item.MSD_CORE_HEQ_URL__c },
                            { action: 'email', label: 'Email to customer', downloadActive: false, isModelBox: false, externalLinkURL: '' },
                            { action: 'addToCollection', label: 'Add to collection', downloadActive: false, isModelBox: true, externalLinkURL: '' },
                        ];
                        //updatedURL = noImage;
                        headerclassval = 7;
                    } else if (item.MSD_CORE_HEQ_Content_Type__c == "Artbank") {
                        headerclassval = 7;
                    } else if (item.MSD_CORE_HEQ_Content_Type__c == "Business review summary" || item.MSD_CORE_HEQ_Content_Type__c == "Slides" || item.MSD_CORE_HEQ_Content_Type__c == "NIA Report") {
                        headerclassval = 8;
                    } else if (item.MSD_CORE_HEQ_Content_Type__c == "Customizable") {
                        headerclassval = 1;
                    }else {
                        menuOptions = this.menuOptions;
                    }

                    return {
                        id: item.Id,
                        title: item.Title,
                        subtitle: item.MSD_CORE_Topic__c,
                        imageUrl: updatedURL,
                        contentdocumentid: item.ContentDocumentId,
                        isBookmarked: item.isBookmarked == 'true' ? true : false,
                        heading: this.getFileTypeByResource(item.MSD_CORE_HEQ_Content_Type__c),
                        boldText: item.Title,
                        dlMethod: item.MSD_CORE_Fulfillment_Method__c,
                        normalText: descriptionVal,
                        normalText1: topicVal,
                        code: item.MSD_CORE_Resource_Code__c,
                        expiryDays: expirationDate,
                        showSelector: true,
                        isSelectedTile: false,
                        headerClass: `header-color-${headerclassval}`,
                        headerClasslist: `header-color-list-${headerclassval}`,
                        showMenu: false,
                        showCheckbox: true,
                        isNewItem: item.MSD_CORE_IsNewItem__c == 'true' ? true : false,
                        resourceType: item.MSD_CORE_HEQ_Content_Type__c,
                        menuOptions: menuOptions,
                        externalLinkURL: item.MSD_CORE_HEQ_URL__c,
                        lastmodifieddate: item.LastModifiedDate,
                        createdDate: item.CreatedDate
                    };

                });
                this.allRecords = section.topics;
                this.allData = this.allRecords;
                if(this.page == 'Print') {
                    console.log('All print records before>>>' + JSON.stringify(this.allRecords));
                    this.allRecords = this.allRecords.filter(item =>
                        item.resourceType == 'Static' && item.dlMethod?.includes('Print')
                    );

                    console.log('All print records>>>' + JSON.stringify(this.allRecords));
                }
                if(this.categoryNameAndIdMap.length>0){
                    this.isShowClearAll = true; 
                } else {
                    this.isShowClearAll = false;
                }
                this.totalRecords = this.allRecords.length;
                this.sections = [{ title: 'Browse All', topics: this.allRecords }];
            } else {
                section = { title: 'Search Results', topics: false };
                if(this.categoryNameAndIdMap.length>0){
                    this.isShowClearAll = true; 
                } else {
                    this.isShowClearAll = false;
                }
                this.allRecords = section.topics;
                this.totalRecords = 0;
                this.sections = [{ title: 'Browse All', topics: this.allRecords }];
            }

            if(this.isExpireNewwithin) {
                this.isShowClearAll = true;
                this.manageExistingData(this.isExpireNewwithinCount,this.isExpireNewwithinName);
            }
        }catch(e){
            console.error('Error in Merging ', e.message ,e.stack);
            console.log('error in Merging ',  JSON.stringify(e)  );
            
        }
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
        this.allRecords = this.allRecords.filter(item => {
            if (category === 'Expire within') { 
                this.expirewithindays = days;
                return item.noOfDaysToExpiry <= days;
            } else if (category === 'New within') {
                this.newwithindays = days;
                return item.noOfDaysFromToday <= days;
            }
        })

        if(this.page == 'Print') {
            this.allRecords = this.allRecords.filter(item =>
                item.resourceType == 'Static' && item.dlMethod?.includes('Print')
            );
        }

        this.totalRecords = this.allRecords.length;

        if (this.allRecords != false) {
            this.sections = [{ title: 'Browse All', topics: this.allRecords }];
        } else {
            this.sections = [{ title: 'Browse All', topics: false }];;
        }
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
            this.loadSearch(null, this.type, null, null, null,'307');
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
            case 'Video':
                resType = 'Video';
                break;
            case 'Static':
                resType = 'Static';
                break;
            case 'Customizable':
                resType = 'Customizable';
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
                updatedThumbURL = thumbURL.replace('rendition=ORIGINAL_png', 'rendition=THUMB720BY480');
        }
        return updatedThumbURL;
    }

    handleDocumentSelection(event) {
        const documentId = event.detail.id;
        const updatedDocumentIds = new Set(this.selectedDocumentIds);
        const updatedItemIds = new Set(this.selectedItemIds);

        this.sections = this.sections.map(section => {
            section.topics = section.topics.map(item => {
                console.log('Each section item >>>' , JSON.stringify(item) );
                console.log('Each section DocID >>>' , documentId );
                if (item.contentdocumentid === documentId) {
                    item.isSelectedTile = !item.isSelectedTile;
                    item.isSelectedList = !item.isSelectedList;

                    if (item.isSelectedTile || item.isSelectedList) {
                        updatedDocumentIds.add(item.contentdocumentid);
                        updatedItemIds.add(item.id);
                    } else {
                        updatedDocumentIds.delete(item.contentdocumentid);
                        updatedItemIds.delete(item.id);
                    }
                }
                return item;
            });
            return section;
        });

        this.selectedDocumentIds = [...updatedDocumentIds];
        this.selectedItemIds = [...updatedItemIds];
        console.log('selected IDs>>>' , JSON.stringify(this.selectedItemIds));
        this.lengthofResourcesSelected = this.selectedDocumentIds.length;
    }

    handleExpandCollapsSidebar(){
        const filterSection = this.template.querySelector('.filter-screen');
        filterSection.classList.toggle('filter-hide');
    }

    handleClearCategories() {
        this.selectedCategoriesArray = [];
        this.categoryNameAndIdMap = [];
        this.selectedCategoriesRecievedFromChild = [];
        this.currentFilters = {};
        this.totalRecords = 0;
        this.keyword = '';
        this.keywordsvalue = [];
        if(this.categoryNameAndIdMap.length>0){
            this.isShowClearAll = true; 
        } else {
            this.isShowClearAll = false;
        }
        this.loadSearch(this.keyword, this.type, [], null);
    }

    // Clear All
    handleclearall() {
        this.template.querySelector('c-m-s-d_-c-o-r-e_-h-e-q_-search-category').clearAllCategory(false);
    }

    // For the getting the keyword value
    handlegetkeyword(event) {
        console.log('this.keywordsvalue??>???>' + JSON.stringify(this.keywordsvalue));

        if (this.keywordsvalue.length > 0) {
            this.keywordsvalue[0] += `, ${event.detail}`;
        } else {
            this.keywordsvalue.push(event.detail);
        }

        this.handlekeywordmanage();
    }

    handleSelectedCategories(event){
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

        this.selectedCategoriesArray = selectedCategoriesArray;
        const SelectedFilters = {
            keyword: this.keyword,
            Filters: Filters,
            type: this.type
        };
        if (selectedCategories.length == 0) {
            this.categoriesIdsUpdated = [];
        }
        this.handlekeywordmanage();

        this.template.querySelector('c-m-s-d_-c-o-r-e_-h-e-q_-search-category').handleSelectedFilters(SelectedFilters);
    }

    handlekeywordmanage() {
        let nameCountMap = {};

        const isUnique = (keyword) => {
            return !this.categoryNameAndIdMap.some(item => item.name === keyword);
        };

        if (this.keywordsvalue.length > 0) {
            let keywordsArray = this.keywordsvalue[0].split(',').map(keyword => keyword.trim()); // Split by commas and trim spaces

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
        this.loadSearch(this.keyword, this.type, this.categoriesIdsUpdated, null);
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
            if(this.categoryNameAndIdMap.length>0){
                this.isShowClearAll = true; 
            } else {
                this.isShowClearAll = false;
            }
            if (this.keywordsvalue.length > 0) {
                let keywordsArray = this.keywordsvalue[0].split(',').map(keyword => keyword.trim());
                keywordsArray = keywordsArray.filter(keyword => keyword !== filter);

                if (keywordsArray != '') {
                    this.keywordsvalue[0] = keywordsArray.join(', ');
                    this.keyword = this.keywordsvalue.join(', ');
                    this.loadSearch(this.keyword, this.type, null, null);
                } else {
                    this.keywordsvalue = [];
                    this.keyword = '';
                    this.loadSearch(this.keyword, this.type, this.categoriesIdsUpdated, null);
                }
            }
        }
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

    handleCheckboxChange(event){
        console.log('handleCheckboxChange', event.detail);
    }

    handleSelectedFilters(event){
        console.log('handleSelectedFilters>',event.detail);
    }
    
    handleCategoriesUpdate(event){
        console.log('handleCategoriesUpdate', event.detail);
    }
       
    handlecategoriesid(event){
        console.log('handlecategoriesid', event.detail);
        this.categoriesIdsUpdated = event.detail;
    }

    handleSavedSearch(event) {
        this.showSpinner = true;
        let data1 = JSON.parse(event.detail);
        var categoryList = this.extractLabels(data1);
        this.searchKeyword = 'Search Criteria: ' + data1.keyword;
        this.template.querySelector('c-m-s-d_-c-o-r-e_-h-e-q_-search-category').loadCheckedCategories(categoryList);
        fetchResourcesFromSavedSearch({ keyword: this.keyword, type: this.type, category: categoryList }).then(result => {
            console.log('Result of fetchResourcesFromSavedSearch:', result);
            this.showSpinner = false;
            this.manageLoadData(result, this.keyword, this.type, categoryList, null);
        }).catch(error => {
            this.showSpinner = false;
            console.log('error in fetchResourcesFromSavedSearch->>' + JSON.stringify(error));
        });
    }

    extractLabels(data) {
        let labels = [];
        function traverse(obj, parentLabel) {
            for (let key in obj) {
                if (typeof obj[key] === 'object') {
                    traverse(obj[key], key);
                } else if (key === 'isChecked' && obj[key] === true) {
                    labels.push(parentLabel);
                }
            }
        }
        traverse(data.Filters, null);
        return labels;
    }

   handleShareClick() {
        console.log('### this.selectedDocumentIds '+this.selectedDocumentIds);
        console.log('### this.selectedItemIds '+this.selectedItemIds);
        this.showSpinner = true;
        
        const selectedEvent = new CustomEvent('selectedresources', {
            detail: {
                resources: this.selectedDocumentIds,
                itemIds: this.selectedItemIds
            }
        });
         this.showSpinner = false;
        this.dispatchEvent(selectedEvent);
    }
    
}