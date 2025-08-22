import { LightningElement, track, wire, api } from 'lwc';
import { getRecord } from 'lightning/uiRecordApi';
import { loadStyle } from 'lightning/platformResourceLoader';

// 
import USER_ID from '@salesforce/user/Id';
import USERPROFILE_Name from '@salesforce/schema/User.Profile.Name';

// Custom Label
import ViewSaved from '@salesforce/label/c.MSD_CORE_HEQ_View_Saved';
import Close from '@salesforce/label/c.MSD_CORE_Close_Btn';
import SavedSearch from '@salesforce/label/c.MSD_CORE_HEQ_Saved_Search';
import SaveSearch from '@salesforce/label/c.MSD_CORE_HEQ_Save_Search';
import Rename from '@salesforce/label/c.MSD_CORE_HEQ_Rename';
import ConfirmDelete from '@salesforce/label/c.MSD_CORE_Confirm_Delete';
import warningmsg1 from '@salesforce/label/c.MSD_CORE_HEQ_Warning_msg1';
import NewName from '@salesforce/label/c.MSD_CORE_HEQ_New_Name';
import EnterNewName from '@salesforce/label/c.MSD_CORE_HEQ_Enter_New_Name';
import cancel from '@salesforce/label/c.MSD_CORE_Cancel';
import closeButton from '@salesforce/label/c.MSD_CORE_HEQ_Close';
import Save from '@salesforce/label/c.MSD_CORE_Save';
import Filter from '@salesforce/label/c.MSD_CORE_HEQ_Filter';
import editName from '@salesforce/label/c.MSD_CORE_HEQ_Edit_Name';
import errormsg from '@salesforce/label/c.MSD_CORE_Name_already_used';
import keywordsearch from '@salesforce/label/c.MSD_CORE_HEQ_KeywordSearch';
import submit from '@salesforce/label/c.MSD_CORE_Submit';
import clearall from '@salesforce/label/c.MSD_CORE_HEQ_ClearAll';
import noresultfound from '@salesforce/label/c.MSD_CORE_HEQ_NoRecordFound';

//Static Resource
import doublelefticon from '@salesforce/resourceUrl/MSD_CORE_HEQ_DoubleLeftOutlined';
import doublerightticon from '@salesforce/resourceUrl/MSD_CORE_HEQ_DoubleRightOutlined';
import editIcon from '@salesforce/resourceUrl/MSD_CORE_HEQ_Edit_icon';
import deleteIcon from '@salesforce/resourceUrl/MSD_CORE_HEQ_Delete_Icon';
import Fontstyle from '@salesforce/resourceUrl/MSD_CORE_HEQ_Save';

// For Testing purpose
import getSearchCategoryStructure from '@salesforce/apex/MSD_CORE_HEQ_SearchCategoryController.getSearchCategoryStructure';
import getSearchCategoryDocumentCounts from '@salesforce/apex/MSD_CORE_HEQ_SearchCategoryController.getSearchCategoryDocumentCounts';

// Apex
import getSearchCategory from '@salesforce/apex/MSD_CORE_HEQ_SearchCategoryController.getSearchCategory';
import getSavedSearches from '@salesforce/apex/MSD_CORE_HEQ_SearchCategoryController.getSavedSearches';
import renameSavedSearch from '@salesforce/apex/MSD_CORE_HEQ_SearchCategoryController.renameSavedSearch';
import deleteSavedSearch from '@salesforce/apex/MSD_CORE_HEQ_SearchCategoryController.deleteSavedSearch';
import saveSearch from '@salesforce/apex/MSD_CORE_HEQ_SearchCategoryController.saveSearch';

export default class mSD_CORE_HEQ_SearchCategory extends LightningElement {

    @track searchCategory;
    @track searchCategoryTest;
    @track savedSearches = [];
    @track currentSearchId = null;
    @track newSearchName = '';
    @track isRenameModalOpen = false;
    @track isSaveButtonDisabled = true;
    @track newSearchName = '';
    @track errorMessage = '';
    @track isViewSavedModalOpen = false;
    @track isDeleteModalOpen = false;
    @track isSaveModalOpen = false
    @track searchToDeleteId;
    @track searchName = '';
    @track isSaveButtonDisabled = true;
    @track selectedFilters = {};
    @track isSidebar = true;
    @track showSpinner = false;
    @track keyword = '';
    @track keyword1 = '';
    @track type = '';
    @track errorMessage = '';
    @track categoryNames = [];
    @api selectedCategoriesArray;
    @api showSaveSearch = false;
    @api showSaveButton = false;
    @api foldercount;
    @track mobilescreen;
    @track searchKey = '';
    @track keywordsvalue = [];
    @track isExpireNewWithin = false;
    @track isExpireNewWithinCount = '';
    @track isExpireNewWithinName = '';

    @track isDotsSpinner = true;

    currentUserProfileId;

    lefticon = doublelefticon;
    righticon = doublerightticon;
    editIcon = editIcon;
    deleteIcon = deleteIcon;

    label = {
        ViewSaved,
        Close,
        SavedSearch,
        Rename,
        ConfirmDelete,
        warningmsg1,
        SaveSearch,
        NewName,
        EnterNewName,
        Save,
        cancel,
        Filter,
        editName,
        errormsg,
        keywordsearch,
        submit,
        clearall,
        noresultfound,
        closeButton
    }

    @api 
    renderPage() {
        console.log('renderPage from allresource');
        this.connectedCallback();
    }

    connectedCallback() {
        this.selectedFilters = [];
        this.keyword = this.getUrlParamValue(window.location.href, 'keyword');
        this.keywordsvalue = [];
        if (this.keyword) {
            this.keywordsvalue.push(this.keyword);
        }
        this.type = this.getUrlParamValue(window.location.href, 'type');
        this.categoryList = [];
        this.categoryList = this.getUrlParamValue(window.location.href, 'category');
        this.loadSavedSearches();

        var screenwidth = (window.innerWidth > 0) ? window.innerWidth : screen.width;
        if (screenwidth > 768) {
            this.mobilescreen = false;
        } else {
            this.mobilescreen = true;
        }

        // this.getSearchCategory();

        this.getSearchCategoryTest();

        // loadStyle(this, Fontstyle)
        //     .then(() => {
        //         console.log('Styles loaded successfully');
        //     })
        //     .catch(error => {
        //         console.error('Error loading styles', error);
        //     });
        // this.addEventListener('selectedfiltersupdate', this.handleSelectedFiltersUpdate);
    }

    @api updateCategories(categoriesIdsUpdated, filteridvalue) {
        console.log('***updateCategories***');
        this.updatechildCheckbox(filteridvalue, false, this.searchCategory);
        this.updateParentCheckboxes(this.searchCategory);
        let selectedCategories = this.extractChilds(this.searchCategory);
        let selectedcategoriesid = this.extractCheckedCategoryNames(this.searchCategory);
        // this.isExpireNewWithin = false;
        let exallinput = this.template.querySelector('[data-id="Expire within"]');
        if (exallinput) {
            exallinput.value = '';
        }
        let newallinput = this.template.querySelector('[data-id="New within"]');
        if (newallinput) {
            newallinput.value = '';
        }
        this.dispatchEvent(new CustomEvent('selectedcategories', {
            detail: { selectedcate: selectedCategories, categoriesid: selectedcategoriesid },
            bubbles: true,
            composed: true
        }));
    }

    @api closeSingleCategory(keywordsArray) {
        console.log('closeSingleCategory>>', keywordsArray);
        this.keywordsvalue = keywordsArray;
        console.log('this.keywordsvalue>>>' + JSON.stringify(this.keywordsvalue));
    }

    @api
    clearAllCategory(isclosemodel) {
        this.handleClear(isclosemodel);
        this.selectedFilters = {};
    }

    @api
    loadCheckedCategories(categories) {
        this.updateIsChecked(this.searchCategory, categories);
    }

    @api
    handleSelectedFilters(SelectedFilters) {
        this.selectedFilters = SelectedFilters;
    }

    // // Get logged in User Profile
    // @wire(getRecord, { recordId: USER_ID, fields: [USERPROFILE_Name] })
    // userDetails({ error, data }) {
    //     if (data) {
    //         console.log('userDetails data>>', data);
    //         this.currentUserProfileId = data.fields.Profile.displayValue;
    //         this.getSearchCategory();
    //     } else if (error) {
    //         console.log('error>>>', error);
    //     }
    // }

    // Get Search Category Metadata
    getSearchCategory() {
        this.showSpinner = true;
        getSearchCategory()
            .then(result => {
                console.log('getSearchCategory result>>', result);
                this.searchCategory = result.map(category => {
                    const calculateTotalContentDocumentCount = (category) => {
                        let totalCount = category.contentDocumentCount || 0;
                        if (category.name === "Folder") {
                            totalCount += this.foldercount;
                        } else if (category.childCategories && category.childCategories.length > 0) {
                            category.childCategories.forEach(child => {
                                totalCount += calculateTotalContentDocumentCount(child);
                            });
                        }
                        if (category.name === 'Expire within' || category.name === 'New within') {
                            category.isExpireNewWithin = true;
                        } else {
                            category.isExpireNewWithin = false;
                        }
                        category.totalContentDocumentCount = totalCount;
                        return totalCount;
                    };
                    calculateTotalContentDocumentCount(category);
                    return {
                        ...category,
                        isOpen: false,
                        selectedcategorycls: 'folder-item ',
                        isChecked: false,
                        isIconVisible: category.childCategories.length == 0 ? false : true,
                        iconName: this.getIconName(category.isOpen),
                        childCategories: category.childCategories.map(child => ({
                            ...child,
                            isOpen: false,
                            isChecked: false,
                            selectedcategorycls: 'folder-item ',
                            iconName: this.getIconName(child.isOpen),
                            isIconVisible: child.childCategories.length == 0 ? false : true,
                            childCategories: child.childCategories.map(grandChild => ({
                                ...grandChild,
                                isOpen: false,
                                selectedcategorycls: 'folder-item ',
                                isChecked: false,
                                isIconVisible: grandChild.childCategories.length == 0 ? false : true,
                                iconName: this.getIconName(grandChild.isOpen)
                            }))
                        }))
                    };
                });
                console.log('this.searchCategory>>' + JSON.stringify(this.searchCategory));

                this.showSpinner = false;
            })
            .catch(error => {
                console.log('error>>', JSON.stringify(error));
                this.showSpinner = false;
            })
    }






    


    // For testing purpose
    getSearchCategoryTest() {
        
        getSearchCategoryStructure()
            .then(result => {
                console.log('getSearchCategoryStructure >>>>', result);
                this.initializeCategoryStructure(result);
                
                // Then get document counts asynchronously
                this.showSpinner = false;
                return getSearchCategoryDocumentCounts();
            })
            .then(counts => {
                console.log('Counts >>>>>>>>>', counts);
                this.isDotsSpinner = false;
                this.updateCategoryCounts(counts);
            })
            .catch(error => {
                console.error('Error loading search categories', error);
                this.showSpinner = false;
            });
    }

    initializeCategoryStructure(categories) {
        this.searchCategory = categories.map(category => {
            return this.processCategory(category, false);
        });
    }

    updateCategoryCounts(counts) {
        // Update the counts in the existing structure
        const updatedCategories = JSON.parse(JSON.stringify(this.searchCategory));  // ← NEW
        this.searchCategory = updatedCategories.map(category => {
            return this.updateCategoryWithCounts(category, counts);
        });
    }

    processCategory(category, includeCounts) {
        const processedCategory = {
            ...category,
            isOpen: false,
            selectedcategorycls: 'folder-item',
            isChecked: false,
            isIconVisible: category.childCategories && category.childCategories.length > 0,
            iconName: this.getIconName(false),
            childCategories: category.childCategories 
                ? category.childCategories.map(child => this.processCategory(child, includeCounts)) 
                : [],
            contentDocumentCount: 0,
            totalContentDocumentCount: 0

        };

        if (includeCounts && counts) {
            processedCategory.contentDocumentCount = counts[category.id] || 0;
            this.calculateTotalCount(processedCategory);
        }

        return processedCategory;
    }

    updateCategoryWithCounts(category, counts) {
        const updatedCategory = {
            ...category,
            contentDocumentCount: counts[category.id] || 0
        };
        
        this.calculateTotalCount(updatedCategory);
        
        if (updatedCategory.childCategories && updatedCategory.childCategories.length > 0) {
            updatedCategory.childCategories = updatedCategory.childCategories.map(child => 
                this.updateCategoryWithCounts(child, counts)
            );
        }
        updatedCategory.totalContentDocumentCount = this.calculateTotalCount(updatedCategory);

        return updatedCategory;
    }

    calculateTotalCount(category) {
        let totalCount = category.contentDocumentCount || 0;
        
        if (category.name === "Folder") {
            totalCount += this.foldercount;
        }
        
        if (category.childCategories && category.childCategories.length > 0) {
            category.childCategories.forEach(child => {
                totalCount += child.totalContentDocumentCount || 0;
            });
        }
        
        category.isExpireNewWithin = (category.name === 'Expire within' || category.name === 'New within');
        
        return totalCount;
    }








    // End

    loadSavedSearches() {
        // Get Save Search
        getSavedSearches()
            .then(result => {
                console.log('result of SavedSearches::>>', result);
                this.savedSearches = result;
            })
            .catch(error => {
                console.error('Error retrieving saved searches', error);
            });
    }

    handlesearch(event) {
        this.keyword = event.target.value;
        this.keyword1 = event.target.value;
        if (event.key == 'Enter' && this.keyword != '') {
            if (this.keywordsvalue.length > 0) {
                this.keywordsvalue[0] += `, ${this.keyword}`;
            } else {
                this.keywordsvalue.push(this.keyword);
            }
            this.resetvariable();
            const keywordvalue = new CustomEvent('getkeywordvalue', {
                detail: this.keyword
            });
            this.dispatchEvent(keywordvalue);
        }
    }

    searchKeyword() {
        if (this.keyword != '') {
            if (this.keywordsvalue.length > 0) {
                this.keywordsvalue[0] += `, ${this.keyword}`;
            } else {
                this.keywordsvalue.push(this.keyword);
            }
            this.resetvariable();
            const keywordvalue = new CustomEvent('getkeywordvalue', {
                detail: this.keyword
            });
            this.dispatchEvent(keywordvalue);
        }
    }

    @api
    clearExpireWithinNewWithin() {
        this.isExpireNewWithin = false;
        let exallinput = this.template.querySelector('[data-id="Expire within"]');
        if (exallinput) {
            exallinput.value = '';
        }
        let newallinput = this.template.querySelector('[data-id="New within"]');
        if (newallinput) {
            newallinput.value = '';
        }
        this.selectedFilters = {};
    }

    handleChange(event) {
        let dataname = '';
        if (event.currentTarget.dataset.id == 'Expire within') {
            dataname = 'New within';
        } else if (event.currentTarget.dataset.id == 'New within') {
            dataname = 'Expire within';
        }
        let allinput = this.template.querySelector('[data-id="' + dataname + '"]');
        if (allinput) {
            allinput.value = '';
        }
        this.isExpireNewWithin = true;
        this.isExpireNewWithinCount = event.target.value;
        this.isExpireNewWithinName = event.currentTarget.dataset.id;
        this.dispatchEvent(new CustomEvent('expirednewwithin', {
            detail: {
                daysvalue: event.target.value,
                searchid: event.currentTarget.dataset.id
            }
        }));
    }

    resetvariable() {
        let inputbox = this.template.querySelector('.custom-search-input');
        if (inputbox) {
            inputbox.value = '';
        }
        this.searchKey = '';
    }

    confirmDelete() {
        // delete Save search
        deleteSavedSearch({ searchId: this.searchToDeleteId })
            .then(() => {
                this.savedSearches = this.savedSearches.filter(search => search.Id !== this.searchToDeleteId);
                this.closeDeleteModal();
            })
            .catch(error => {
                console.error('Error deleting saved search', error);
            });
    }

    saveNewName() {
        renameSavedSearch({ searchId: this.currentSearchId, newName: this.newSearchName })
            .then(result => {
                if (result === "Name already used.") {
                    this.errorMessage = result;
                } else {
                    // Find the index of the search to update
                    const searchIndex = this.savedSearches.findIndex(search => search.Id === this.currentSearchId);
                    if (searchIndex !== -1) {
                        this.savedSearches[searchIndex].MSD_CORE_Search_Name__c = this.newSearchName;
                        this.savedSearches = [...this.savedSearches];
                    }
                    this.closeRenameModal();
                    this.loadSavedSearches();
                    this.errorMessage = null;
                }
            })
            .catch(error => {
                this.errorMessage = error.body.message || 'An unexpected error occurred.'; // Set the error message
                console.error('Error renaming saved search:', error);
            });
    }


    handleSaveSearch() {
        if (this.isSaveSearchDisabled) {
            this.errorMessage = 'Please apply filters or enter a search keyword before saving.';
            return;
        }
        let keywordd;
        console.log('this.keywordsvalue>>>>>><<<>' + JSON.stringify(this.keywordsvalue));
        console.log('keyword1>>>>>><<<>' + JSON.stringify(this.keyword1));
        if (this.keywordsvalue?.length) {
            keywordd = this.keywordsvalue;
        } else {
            keywordd = null;
        }
        let jsonObject = JSON.parse(JSON.stringify(this.selectedFilters));
        console.log('jsonObject>>>', jsonObject);
        console.log('keyeoedd>>>>', keywordd);
        console.log('keyeoedd>>>>' + JSON.stringify(keywordd));
        console.log('jsonObject.keyword>>>' + JSON.stringify(jsonObject.keyword));
        // if (jsonObject.keyword == null || jsonObject.keyword == '') {
        jsonObject.keyword = keywordd;
        // }
        this.selectedFilters = jsonObject;
        console.log('this.selectedFilters>>' + JSON.stringify(this.selectedFilters));
        let filters = (this.selectedFilters && Object.keys(this.selectedFilters).length > 0)
            ? JSON.stringify(this.selectedFilters)
            : JSON.stringify({
                keyword: keywordd,
                type: this.type || null
            });
            
        if (filters?.length && filters && keywordd) {
            let structure = {
                keyword: keywordd,
                Filters: this.selectedFilters.Filters,
                type: "Browse All",
            };
            filters = JSON.stringify(structure);
        }

        saveSearch({ searchName: this.searchName, selectedFilters: filters })
            .then(result => {
                console.log('Save Search Result:', result);
                if (result == "Name already used.") {
                    this.errorMessage = errormsg;
                } else {
                    this.loadSavedSearches();
                    this.closeSaveModal();
                    this.errorMessage = null;
                }
            })
            .catch(error => {
                // Extract and display error message
                this.errorMessage = error.body.message || 'An unexpected error occurred.';
                console.error('Error Saving Search:', error);
                console.log('Error Message:', this.errorMessage);
                // Do not close the modal on error
            });
    }

    updateIsChecked(categories, ref) {
        for (let category of categories) {
            if (ref.includes(category.id)) {
                category.isChecked = true;
            } else {
                category.isChecked = false;
            }
            if (category.childCategories.length > 0) {
                this.updateIsChecked(category.childCategories, ref);
            }
        }
        this.updateParentCheckboxes(categories);
    }

    toggleChildCategories(sectionName, categories) {
        for (let category of categories) {
            if (category.id === sectionName) {
                category.isOpen = !category.isOpen;
                category.selectedcategorycls = category.isOpen ? 'folder-item highlightcls' : 'folder-item';
                category.iconName = this.getIconName(category.isOpen);
            } else if (category.childCategories) {
                this.toggleChildCategories(sectionName, category.childCategories);
            }
        }
    }

    handleCheck(event) {
        console.log('****handleCheck****');
        this.isExpireNewWithin = false;
        const categoryName = event.currentTarget.dataset.id;
        const isChecked = event.currentTarget.dataset.checked == 'true' ? true : false;
        this.updatechildCheckbox(categoryName, isChecked, this.searchCategory);
        this.updateParentCheckboxes(this.searchCategory);
        if (!this.mobilescreen) {
            const selectedEvent = new CustomEvent('checkboxchange', {
                detail: { isChecked: isChecked },
                bubbles: true,
            });
            this.dispatchEvent(selectedEvent);
            this.handleFetchData();
        }
    }

    handlegetcheck(event) {
        console.log('*****handlegetcheck*****');
        this.isExpireNewWithin = false;
        this.updatechildCheckbox(event.detail.categoryName, event.detail.isChecked, this.searchCategory);
        this.updateParentCheckboxes(this.searchCategory);
        if (!this.mobilescreen) {
            const selectedEvent = new CustomEvent('checkboxchange', {
                detail: { isChecked: event.detail.isChecked },
                bubbles: true,
            });
            this.dispatchEvent(selectedEvent);
            this.handleFetchData();
        }
        
    }

    handleFetchData() {
        console.log('***handleFetchData***');
        let selectedcategoriesid = this.extractCheckedCategoryNames(this.searchCategory);
        let selectedCategories = this.extractChilds(this.searchCategory);
        // this.isExpireNewWithin = false;
        let exallinput = this.template.querySelector('[data-id="Expire within"]');
        if (exallinput) {
            exallinput.value = '';
        }
        let newallinput = this.template.querySelector('[data-id="New within"]');
        if (newallinput) {
            newallinput.value = '';
        }
        this.dispatchEvent(new CustomEvent('selectedcategories', {
            detail: { selectedcate: selectedCategories, categoriesid: selectedcategoriesid },
            bubbles: true,
            composed: true
        }));
    }

    handleSubmit() {
        console.log('***handleSubmit***');        
        if(this.isExpireNewWithin) {
            this.dispatchEvent(new CustomEvent('expirednewwithin', {
                detail: {
                    daysvalue: this.isExpireNewWithinCount,
                    searchid: this.isExpireNewWithinName
                }
            }));
        } else {
            this.handleFetchData();
            const keywordvalue = new CustomEvent('getkeywordvalue', {
                detail: this.keyword
            });
            this.dispatchEvent(keywordvalue);
        }
        this.dispatchEvent(new CustomEvent('closecategorymodel', {
            detail: true,
            bubbles: true,
            composed: true
        }));
    }

    // Select child category Checkbox if user click on parent 
    updatechildCheckbox(categoryName, isChecked, categories) {
        for (let category of categories) {
            if (category.id === categoryName) {
                category.isChecked = isChecked;
                category.isPartial = false;
                if (category.childCategories && category.childCategories.length > 0) {
                    this.updateChildCategories(isChecked, category.childCategories);
                }
            } else if (category.childCategories && category.childCategories.length > 0) {
                this.updatechildCheckbox(categoryName, isChecked, category.childCategories);
            }
        }

        this.searchCategory = [...this.searchCategory];
    }
    
    // Recursive function to update check status of all child categories
    updateChildCategories(isChecked, childCategories) {
        for (let child of childCategories) {
            child.isChecked = isChecked;
            child.isPartial = false;
            if (child.childCategories && child.childCategories.length > 0) {
                // Recursive call for deeper levels
                this.updateChildCategories(isChecked, child.childCategories);
            }
        }
    }

    // Use for deselect the parent category checkbox
    updateParentCheckboxes(categories) {
        for (let category of categories) {
            if (category.childCategories && category.childCategories.length > 0) {
                this.updateParentCheckboxes(category.childCategories);
                const allChildrenChecked = category.childCategories.every((child) => child.isChecked);
                const noChildrenChecked = category.childCategories.every((child) => !child.isChecked);
                const someChildrenChecked = category.childCategories.some((child) => child.isChecked);
                if (allChildrenChecked) {
                    category.isChecked = true;
                    category.isPartial = false;
                } else if (noChildrenChecked) {
                    category.isChecked = false;
                    category.isPartial = false;
                } else if (someChildrenChecked) {
                    category.isChecked = false;
                    category.isPartial = true;
                }
            }
        }
        this.searchCategory = [...this.searchCategory]; 
    }

    handleClearClick() {
        this.handleClear(true);
    }

    handleClear(isclosemodel) {
        console.log('Clear All');
        function traverse(categoryList) {
            categoryList.forEach(category => {
                category.isChecked = false;
                if (category.childCategories && category.childCategories.length > 0) {
                    traverse(category.childCategories);
                }
            });
        }
        traverse(this.searchCategory);

        // this.template.querySelectorAll('lightning-input').forEach(inputField => {
        //     inputField.value = '';
        // });
        this.keyword = '';
        this.keywordsvalue = [];
        this.updateParentCheckboxes(this.searchCategory);
        let selectedcategoriesid = this.extractCheckedCategoryNames(this.searchCategory);

        this.dispatchEvent(new CustomEvent('categoriesid', {
            detail: selectedcategoriesid,
            bubbles: true,
            composed: true
        }));
        this.dispatchEvent(new CustomEvent('clearcategories', {
            bubbles: true,
            composed: true
        }));
        if (isclosemodel) {
            this.dispatchEvent(new CustomEvent('closecategorymodel', {
                detail: true,
                bubbles: true,
                composed: true
            }));
        }
         // Reset search name and disable save button
        this.newSearchName = '';
        this.isSaveButtonDisabled = true;
    }

    extractChilds(categories) {
        return categories
            .filter(category => category.isChecked || (category.childCategories && category.childCategories.some(child => this.isAnyChildChecked(child))))
            .map(category => ({
                name: category.name,
                isChecked: category.isChecked,
                id: category.id,
                childCategories: this.extractChilds(category.childCategories)
            }));
    }

    isAnyChildChecked(category) {
        if (category.isChecked) {
            return true;
        }
        if (category.childCategories && category.childCategories.length > 0) {
            return category.childCategories.some(child => this.isAnyChildChecked(child));
        }
        return false;
    }

    extractCheckedCategoryNames(categories) {
        let names = [];
        function traverse(categoryList) {
            categoryList.forEach(category => {
                if (category.isChecked) {
                    names.push(category.id);
                }

                if (category.childCategories && category.childCategories.length > 0) {
                    traverse(category.childCategories);
                }
            });
        }

        traverse(categories);
        return names;
    }

    handleViewSavedSearch(event) {
        //this.selectedFilters= null;
        const searchId = event.currentTarget.dataset.id;
        const selectedSearch = this.savedSearches.find(search => search.Id === searchId);

        if (selectedSearch && selectedSearch.MSD_CORE_Selected_Filters__c) {
            const filters = JSON.parse(selectedSearch.MSD_CORE_Selected_Filters__c);
            this.keyword = filters.keyword;
            this.type = filters.type;
        }

        if (selectedSearch) {
            const selectedFilters = selectedSearch.MSD_CORE_Selected_Filters__c;
            this.dispatchEvent(new CustomEvent('getsavedsearch', {
                detail: selectedFilters
            }));
            this.isViewSavedModalOpen = false;

            if (selectedFilters) {
                const parsedFilters = JSON.parse(selectedFilters);
                if (parsedFilters.Filters && Object.keys(parsedFilters.Filters).length > 0) {
                    // this.handleSubmit();
                    this.dispatchEvent(new CustomEvent('closecategorymodel', {
                        detail: true,
                        bubbles: true,
                        composed: true
                    }));
                } else {
                    // this.handleClear();
                    this.dispatchEvent(new CustomEvent('closecategorymodel', {
                        detail: true,
                        bubbles: true,
                        composed: true
                    }));
                }
            }
        }
    }

    handleRenameSavedSearch(event) {
        this.currentSearchId = event.currentTarget.dataset.id;
        this.newSearchName = this.savedSearches.find(search => search.Id === this.currentSearchId).MSD_CORE_Search_Name__c;
        this.isSaveButtonDisabled = !this.newSearchName || this.newSearchName.trim() === '';
        this.openRenameModal();
    }

    toggleSection(event) {
        const sectionName = event.currentTarget.dataset.id;
        this.toggleChildCategories(sectionName, this.searchCategory);
    }

    toggleSectionevt(event) {
        if (event.keyCode === 13) {
            const sectionName = event.currentTarget.dataset.id;
            this.toggleChildCategories(sectionName, this.searchCategory);
        }
    }

    handlecategory(event) {
        this.toggleChildCategories(event.detail, this.searchCategory);
    }

    getUrlParamValue(url, key) {
        return new URL(url).searchParams.get(key);
    }

    getIconName(isOpen) {
        return isOpen ? 'utility:up' : 'utility:down';
    }

    // Saved Search
    openViewSavedModal() {
        this.isViewSavedModalOpen = true;
        this.loadSavedSearches();
    }

    closeViewSavedModal() {
        this.isViewSavedModalOpen = false;
    }

    closeViewSavedModalevt(event) {
        if (event.keyCode === 13) {
            this.isViewSavedModalOpen = false;
        }
    }

    openSaveSearchModal() {
        console.log('isSaveSearchDisabled at modal open:', this.isSaveSearchDisabled);
        if (this.isSaveSearchDisabled) {
            console.log('Save Search disabled — modal will not open.');
            return; // do nothing if no filters/keywords
        }
        this.isSaveModalOpen = true;
        this.errorMessage = null;
        this.searchName = '';
        this.isSaveButtonDisabled = !this.searchName || this.searchName.trim() === '';
    }

    get isSaveSearchDisabled() {
        console.log('DEBUG: Checking if Save Search should be disabled...');
        const hasKeyword = Array.isArray(this.keywordsvalue) && this.keywordsvalue.length > 0;
        const hasFilters = this.selectedFilters &&
        this.selectedFilters.Filters &&
        Object.keys(this.selectedFilters.Filters).length > 0;
        return !(hasKeyword || hasFilters);
    }


    closeSaveModal() {
        this.isSaveModalOpen = false;
        this.searchName = '';
    }

    closeSaveModalEvt(event) {
        if (event.keyCode === 13) {
            this.isSaveModalOpen = false;
            this.searchName = '';
        }
    }

    handleNameChange(event) {
        this.searchName = event.target.value;
        this.errorMessage = '';
        this.isSaveButtonDisabled = !this.searchName || this.searchName.trim() === '';
    }

    openRenameModal() {
        this.isRenameModalOpen = true;
        this.isViewSavedModalOpen = false;
    }

    handleDeleteSavedSearch(event) {
        const searchId = event.currentTarget.dataset.id;
        this.openDeleteModal(searchId);
    }

    openDeleteModal(searchId) {
        this.searchToDeleteId = searchId;
        this.isDeleteModalOpen = true;
        this.isViewSavedModalOpen = false;
    }

    closeRenameModal() {
        this.isRenameModalOpen = false;
        this.newSearchName = '';
        this.isViewSavedModalOpen = true;
        this.isSaveButtonDisabled = true;
    }

    closeRenameModalevt(event) {
        if (event.keyCode === 13) {
            this.isRenameModalOpen = false;
            this.newSearchName = '';
            this.isViewSavedModalOpen = true;
            this.isSaveButtonDisabled = true;
        }
    }

    handleNewNameChange(event) {
        this.newSearchName = event.target.value;
        this.isSaveButtonDisabled = !this.newSearchName || this.newSearchName.trim() === '';
        this.errorMessage = '';

    }

    closeDeleteModal() {
        this.isDeleteModalOpen = false;
        this.isViewSavedModalOpen = true;
    }

    closeDeleteModalevt(event) {
        if (event.keyCode === 13) {
            this.isDeleteModalOpen = false;
            this.isViewSavedModalOpen = true;
        }
    }

    closesidebar() {
        this.isSidebar = false;
        this.sidebarevent();
    }

    closesidebarevt(event) {
        if (event.keyCode === 13) {
            this.isSidebar = false;
            this.sidebarevent();
        }
    }

    opensidebar() {
        this.isSidebar = true;
        this.sidebarevent();
    }

    opensidebarevt(event) {
        if (event.keyCode === 13) {
            this.isSidebar = true;
            this.sidebarevent();
        }
    }

    sidebarevent() {
        this.dispatchEvent(new CustomEvent('expandcollapssidebar', {
            detail: this.isSidebar
        }));
    }
}