import { LightningElement, wire, track, api } from 'lwc';
import getDiseaseInformations from '@salesforce/apex/MSD_CORE_DiseaseInformationController.getDiseaseInformations';
import createDiseaseLibrary from '@salesforce/apex/MSD_CORE_DiseaseInformationController.createDiseaseLibrary';
import deleteDiseaseLibrary from '@salesforce/apex/MSD_CORE_DiseaseInformationController.deleteDiseaseLibrary';

import diseaseresourceimage from '@salesforce/resourceUrl/dossierimage1';
import mheeDiseaseSearchIcon from '@salesforce/resourceUrl/MHEEDossiersSearchIcon';
import mheebookmark from '@salesforce/resourceUrl/mheebookmark';
import leftarrowicon from '@salesforce/resourceUrl/leftarrowicon';
import rightarrowicon from '@salesforce/resourceUrl/rightarrowicon';
import MHEESelectArrow from '@salesforce/resourceUrl/MHEESelectArrow';
import bookmarkremove from '@salesforce/resourceUrl/MHEE_CORE_Bookmark_Selected';

import MSD_CORE_MHEE_Domain_URL from '@salesforce/label/c.MSD_CORE_MHEE_Domain_URL';
import MSD_CORE_MHEE_Previous from '@salesforce/label/c.MSD_CORE_MHEE_Previous';
import MSD_CORE_MHEE_Next from '@salesforce/label/c.MSD_CORE_MHEE_Next';
import MSD_CORE_MHEE_Open from '@salesforce/label/c.MSD_CORE_MHEE_Open';
import MSD_CORE_MHEE_Sort_By from '@salesforce/label/c.MSD_CORE_MHEE_Sort_By';
import MHEEDiseaseSearchProductLabel from '@salesforce/label/c.MHEEDossiersSearchProductLabel';
import USER_ID from "@salesforce/user/Id";
import getContactRole from '@salesforce/apex/MSD_CORE_ProductList.getContactRole';

export default class MSD_CORE_AMCP_All_Disease extends LightningElement {
    @api allResourcePage = false;

    @track diseases = [];
    @track searchKey = '';
    @track sortby = 'Alphabetically';
    @track pageSize = 6;
    @track offset = 0; 
    @track resourceType = 'AMCP';
    @track currentPage = 1;
    @track pageItems = [];
    @track isMobile = false;
    @track pageType = 'amcp-diseases'; 
    @track paginationcls;
    @track contactrole = '';

    //@track placeholderText = 'Search';
    placeholderText = '';

    showSearchLabel = false;
    showSortLabel = false;

    domainUrl = MSD_CORE_MHEE_Domain_URL;
    previousButton = MSD_CORE_MHEE_Previous	;
    nextButton = MSD_CORE_MHEE_Next	;
    openButton = MSD_CORE_MHEE_Open;
    sortBy = MSD_CORE_MHEE_Sort_By;

    diseaseresource = diseaseresourceimage; 
    mheeDiseaseSearchIcon = mheeDiseaseSearchIcon;
    mheebookmark = mheebookmark;
    leftarrowicon = leftarrowicon; 
    rightarrowicon = rightarrowicon;
    mheeSelectArrow = MHEESelectArrow;
    bookmarkremove = bookmarkremove;
    mheeDiseaseSearchProductLabel = MHEEDiseaseSearchProductLabel;

    get showNoResult() { return this.diseases && this.diseases.length === 0; }
    get resultCount() { return this.diseases.length; }

    get firstPage() { return this.currentPage == 1; }

    get lastpage() { return this.currentPage == this.totalPages; }

    connectedCallback() {
        this.checkScreenSize();
        this.placeholderText = 'Search';

        if(this.allResourcePage) {
            this.mheeDiseaseSearchProductLabel = 'Disease information';
        }

        window.addEventListener('resize', this.checkScreenSize.bind(this));
        this.loadStudyDetails();
    }

    disconnectedCallback() {
        window.removeEventListener('resize', this.checkScreenSize.bind(this));
    }

    searchclick(){
        if (window.location.href.includes('all-resources')) {
            this.fireDataLayerEvent('search', '', 'search', 'Disease information', 'All Resources', '/all-resources', '');
        }else{
            this.fireDataLayerEvent('search', '', 'search', '', 'amcp-dossiers', '/amcp-dossiers', '');
        }
    }
    searchblur(event){
        const searchValue = event.target.value;
        if (window.location.href.includes('all-resources')) {
            this.fireDataLayerEvent('search', '', searchValue, 'Disease information', 'All Resources', '/all-resources', '');
        }else{
            this.fireDataLayerEvent('search', '', searchValue, '', 'amcp-dossiers', '/amcp-dossiers', '');
        }
    }

    @wire(getContactRole, { userId: USER_ID })
    wiredgetContactRole(value) {
        console.log({ value });
        const { data, error } = value;
        if (data) {
            console.log({ data });
            this.contactrole = data;
        }
        if (error) {
            console.log({ error });
        }
    }

    loadStudyDetails() {

        getDiseaseInformations({
            searchKey: (this.searchKey && this.searchKey.trim().length >= 2 ? this.searchKey : ''), 
            therapeuticArea: '', 
            sortBy: this.sortby, 
            pageSize: this.pageSize, 
            offset: this.offset, 
            resourceType: this.resourceType
        })
        .then(result => {
            this.diseases = result.map(disease => {
                let style = '';
                
                const bgColor = disease.MSD_CORE_Medical_Therapeutic_Area__r?.MSD_CORE_BG_color__c;
                const textColor = disease.MSD_CORE_Medical_Therapeutic_Area__r?.MSD_CORE_Text_color__c;

                if (bgColor) style += `background-color: ${bgColor} !important;`;
                if (textColor) style += `color: ${textColor} !important;`;

                return { ...disease, style };
            });

            this.renderPage(1);
        })
        .catch(error => {
            console.error('Error in loadStudyDetails:', error);
            this.error = error;
        });
    }

    handleSearch(event) {
        this.searchKey = event.target.value;
        const searchValue = event.target.value;
        if (event.type === 'blur') {
                if (window.location.href.includes('all-resources')) {
                this.fireDataLayerEvent('search', '', searchValue, 'Disease information', 'All Resources', '/all-resources', '');
            }else{
                this.fireDataLayerEvent('search', '', searchValue, '', 'amcp-dossiers', '/amcp-dossiers', '');
            }
        } 
        if (this.searchKey.trim() == '') {
            this.showSearchLabel = false;
        }
        else {
            this.showSearchLabel = true;
        }
        this.loadStudyDetails();
    }

    handleSort(event) {
        const value = event.target.value;
        this.fireDataLayerEvent('sort', '', value, 'Disease information', 'All Resources', '/all-resources', '');
        this.sortby = value || 'Alphabetically';

        if (this.sortby.trim() == '' || this.searchKey.trim() == 'Sort by') {
            this.showSortLabel = false;
        }
        else {
            this.showSortLabel = true;
        }

        this.loadStudyDetails();
    }

    resetValue() {
        this.searchKey = '';
        this.sortby = 'Alphabetically'; 
        this.pageSize = 6; 
        this.offset = 0; 
        this.loadStudyDetails();
    }

    checkScreenSize() {
        this.isMobile = window.innerWidth < 767;
    }

    get isDesktop() {
        return !this.isMobile;
    }

    get sortoptions() {
        return [
            { label: 'Alphabetical', value: 'Alphabetically' },
            { label: 'Most recent', value: 'Most Recently' }
        ];
    }

    goToPage(event) {
        
        let pageNumber = parseInt(event.currentTarget.dataset.pagenumber);
        if (pageNumber >= 1 && pageNumber <= this.totalPages) {
            this.renderPage(pageNumber);
        }

       this.paginationcsschange(); 
    }

    goToNextPage() {
        if (this.currentPage < this.totalPages) {
            this.renderPage(this.currentPage + 1);
        }
    }
    
    goToPreviousPage() {
        if (this.currentPage > 1) {
            this.renderPage(this.currentPage - 1);
        }
    }

    renderPage(pageNumber) {
        const startIndex = (pageNumber - 1) * this.pageSize;
        const endIndex = Math.min(startIndex + this.pageSize, this.totalItems);
        this.pageItems = this.diseases.slice(startIndex, endIndex);
        this.currentPage = pageNumber;
    }

    get totalItems() {
        return this.diseases.length;
    }

    get totalPages() {
        return Math.ceil(this.totalItems / this.pageSize);
    }

    get pageArray() {
        const jsonArray = Array.from({ length: this.totalPages }, (_, index) => {
            const number = index + 1;
            return {
                number: index + 1,
                css: number === this.currentPage ? `pagination-button2` : `pagination-button3`,
                text: number === this.currentPage ? `button-text3` : `button-text2`
            };
        });

        return jsonArray;
    }

    get showPagination() {
        return this.totalPages > 1 ? true : false;
    }

    openResource(event) {
        const recordId = event.currentTarget.dataset.link;
        const urllink = event.currentTarget.dataset.id;
        if (recordId && recordId.trim().length > 0) {
            const fullUrl = `${MSD_CORE_MHEE_Domain_URL}/view-resource?recordId=${recordId}&page=${this.pageType}`;

            if(this.checkIfMobile()) {
                window.open(urllink, '_blank');
            }
            else {
                window.location.href = fullUrl;
            }
        }
    }

    setPageType(pageType) {
        this.pageType = pageType;
    }

    checkIfMobile() {
        return (/Android|webOS|iPhone|iPad|iPod|BlackBerry|IEMobile|Opera Mini/i.test(navigator.userAgent));
    }

    renderedCallback(){
        this.paginationcsschange();
    }

    paginationcsschange(){
        if(this.totalPages > 2){
            this.paginationcls = 'pagination';
        }else{
            this.paginationcls = 'pagination1';
        }
    }

    // View Resource
    viewResource(event) {
        let contentname = event.currentTarget.dataset.conname;
        let disurl = event.currentTarget.dataset.url;
        if (window.location.href.includes('all-resources')) {
                this.fireDataLayerEvent('button', '', 'open', 'Disease information', 'All Resources', '/all-resources', contentname);
            }else{
                this.fireDataLayerEvent('button', '', 'open', 'Disease information', 'amcp-dossiers', '/amcp-dossiers', contentname);
            }
        window.open(disurl,'_blank');
    }

    // Handle Bookmark Remove
    handlebookmarkremove(event) {
        let dislibraryid = event.currentTarget.dataset.id;
        if (dislibraryid) {
            deleteDiseaseLibrary({ diseaseid: dislibraryid })
                .then(result => {
                    if (result === 'Success') {
                        this.diseases.forEach(disease => {
                            if (disease.Id === dislibraryid) {
                                disease.Disease_Info_Librarys__r = undefined;
                            }
                        });
                    }
                })
                .catch(error => {
                    console.error('Error deleting disease library:', error);
                });
        }
    }

    // Handle Bookmark
    handlebookmark(event) {
        let dislibraryid = event.currentTarget.dataset.id;
        if (dislibraryid) {
            createDiseaseLibrary({ diseaseid: dislibraryid })
                .then(result => {
                    if (result === 'Success') {
                         this.diseases.forEach(disease => {
                            if (disease.Id === dislibraryid) {
                                disease.Disease_Info_Librarys__r = {};
                            }
                        });
                    }
                })
                .catch(error => {
                    console.error('Error creating disease library:', error);
                });
        }
    }

    fireDataLayerEvent(category, action, label, module, linkedtext, linkedurl, contname) {
        this.dispatchEvent(new CustomEvent('datalayereventmodule', {

            detail: {
                data_design_category: category,
                data_design_action: action,
                data_design_label: label,
                data_design_module: module,
                page_type: 'all resources',
                page_purpose: 'all resources',
                page_audience: 'payor',
                page_marketname: 'united_states',
                page_region: 'us',
                page_contentclassification: 'non-commercial',
                link_text: linkedtext,
                link_url: linkedurl,
                content_count: '',
                content_saved: '',
                content_appointments: '',
                content_requests: '',
                content_name: contname,
                page_localproductname: '',
                sfmc_id: USER_ID,
                sfmc_audience: this.contactrole,
                page_url: location.href,
                page_title: 'all resources',

            },
            bubbles: true,
            composed: true
        }));
    }
}