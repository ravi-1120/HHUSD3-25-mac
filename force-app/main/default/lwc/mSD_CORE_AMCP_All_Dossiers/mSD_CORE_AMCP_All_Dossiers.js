import { LightningElement, wire, track, api } from 'lwc';
import getProducts from '@salesforce/apex/MSD_CORE_Pipeline.getProducts';
import getStudyDetails from '@salesforce/apex/MSD_CORE_Pipeline.getStudyDetails';
import dossierresourceimage from '@salesforce/resourceUrl/dossierimage1';
import mheeDossiersSearchIcon from '@salesforce/resourceUrl/MHEEDossiersSearchIcon';
import mheebookmark from '@salesforce/resourceUrl/mheebookmark';
import leftarrowicon from '@salesforce/resourceUrl/leftarrowicon';
import rightarrowicon from '@salesforce/resourceUrl/rightarrowicon';
import MHEESelectArrow from '@salesforce/resourceUrl/MHEESelectArrow';
import MSD_CORE_MHEE_Domain_URL from '@salesforce/label/c.MSD_CORE_MHEE_Domain_URL';
import MSD_CORE_MHEE_Previous from '@salesforce/label/c.MSD_CORE_MHEE_Previous';
import MSD_CORE_MHEE_Next from '@salesforce/label/c.MSD_CORE_MHEE_Next';
import MSD_CORE_MHEE_Open from '@salesforce/label/c.MSD_CORE_MHEE_Open';
import MSD_CORE_MHEE_Sort_By from '@salesforce/label/c.MSD_CORE_MHEE_Sort_By';
import MHEEDossiersSearchProductLabel from '@salesforce/label/c.MHEEDossiersSearchProductLabel';
import MHEEDossiersInfoicon from '@salesforce/resourceUrl/MHEEDossiersInfo';
import MHEEDossiersAdditionalInfo from '@salesforce/label/c.MHEEDossiersAdditionalInfo';
import MHEEDossiersContactNumber from '@salesforce/label/c.MHEEDossiersContactNumber';
import HEADER_DESCRIPTION from '@salesforce/label/c.MSD_CORE_MHEE_AMCP_Header_Description';
import MHEEDossiersInfomatr from '@salesforce/label/c.MHEEDossiersInfo';
import getContactRole from '@salesforce/apex/MSD_CORE_ProductList.getContactRole';
import USER_ID from "@salesforce/user/Id";
// import HEADER_DESCRIPTION from '@salesforce/label/c.MSD_CORE_MHEE_AMCP_Header_Description';
import dossiersInfo from '@salesforce/resourceUrl/MHEEDossiersInfo';
import MHEEDossiersInfo from '@salesforce/label/c.MHEEDossiersInfo';
// import MHEEDossiersAdditionalInfo from '@salesforce/label/c.MHEEDossiersAdditionalInfo';

export default class MSD_CORE_AMCP_All_Dossiers extends LightningElement {
    @api allResourcePage = false;

    @track dossiers = [];
    @track searchKey = '';
    @track resultscount = false;
    @track sortby = 'Alphabetically';
    @track pageSize = 6;
    @track offset = 0; 
    @track resourceType = 'AMCP';
    @track currentPage = 1;
    @track pageItems = [];
    @track products = [];
    @track searchItems = [];
    @track isMobile = false;
    @track pageType = 'amcp-dossiers'; 
    @track paginationcls;
    @track contactrole = '';
    keyName = '';

    //@track placeholderText = 'Search';
    placeholderText = '';

    showSearchLabel = false;

    dossiersInfoImg = dossiersInfo;
    mheeDossiersContactNumber = MHEEDossiersContactNumber;
    mheeDossiersAdditionalInfo = MHEEDossiersAdditionalInfo;
    mheeDossiersInfo = MHEEDossiersInfo;
    // amcpheaderdescription = HEADER_DESCRIPTION;
    domainUrl = MSD_CORE_MHEE_Domain_URL;
    previousButton = MSD_CORE_MHEE_Previous	;
    nextButton = MSD_CORE_MHEE_Next	;
    openButton = MSD_CORE_MHEE_Open;
    sortBy = MSD_CORE_MHEE_Sort_By;
    MHEEDossiersInfomatr = MHEEDossiersInfomatr;
    MHEEDossiersAdditionalInfo = MHEEDossiersAdditionalInfo;
    MHEEDossiersContactNumber = MHEEDossiersContactNumber;
    HEADER_DESCRIPTION = HEADER_DESCRIPTION;
    MHEEDossiersInfoicon = MHEEDossiersInfoicon;

    dossierresource = dossierresourceimage; 
    mheeDossiersSearchIcon = mheeDossiersSearchIcon;
    mheebookmark = mheebookmark;
    leftarrowicon = leftarrowicon; 
    rightarrowicon = rightarrowicon;
    mheeSelectArrow = MHEESelectArrow;
    mheeDossiersSearchProductLabel = MHEEDossiersSearchProductLabel;

    get showNoResult() { return this.products && this.products.length === 0; }
    get showNoResultDossier() { return this.dossiers && this.dossiers.length === 0; }
    get resultCount() { return this.dossiers.length; }
    get showList() { return this.searchKey && this.searchKey.trim().length >= 2 && this.keyName !== 'Enter'; }
    get firstPage() { return this.currentPage == 1; }
    get showData() { return this.searchKey && this.searchKey.trim().length >= 2 && this.keyName === 'Enter'; }
    get lastpage() { return this.currentPage == this.totalPages; }

    connectedCallback() {
        this.checkScreenSize();
        this.placeholderText = 'Search';

        if(this.allResourcePage) {
            this.mheeDossiersSearchProductLabel = 'AMCP dossiers request';
        }

        window.addEventListener('resize', this.checkScreenSize.bind(this));
        this.keyName = '';
        this.loadStudyDetails();
    }

    @wire(getContactRole, { userId: USER_ID })
    wiredgetContactRole(value) {
        const { data, error } = value;
        if (data) {
        
            this.contactrole = data;
           
        }
        else{
            this.contactrole = '';
           
        }
        if (error) {
            console.log({ error });
        }
    }

    disconnectedCallback() {
        window.removeEventListener('resize', this.checkScreenSize.bind(this));
    }

    loadStudyDetails() {
        getProducts({
            searchKey: (this.searchKey && this.searchKey.trim().length >= 2 ? this.searchKey : '')
        })
        .then(result => {
            this.products = result;
        })
        .catch(error => {
            console.error('Error in products:', error);
            this.error = error;
        });

        getStudyDetails({
            searchKey: (this.searchKey && this.searchKey.trim().length >= 2 ? this.searchKey : ''), 
            therapeuticArea: '', 
            sortBy: this.sortby, 
            pageSize: this.pageSize, 
            offset: this.offset, 
            resourceType: this.resourceType
        })
        .then(result => {
            this.dossiers = result.map(dossier => {
                let style = '';
                const bgColor = dossier.MSD_CORE_Medical_Therapeutic_Area__r?.MSD_CORE_BG_color__c;
                const textColor = dossier.MSD_CORE_Medical_Therapeutic_Area__r?.MSD_CORE_Text_color__c;

                if (bgColor) style += `background-color: ${bgColor} !important;`;
                if (textColor) style += `color: ${textColor} !important;`;

                return { ...dossier, style };
            });
            this.resultscount = this.dossiers.length > 1;
            if(this.keyName === 'Enter') {
                if (window.location.href.includes('all-resources')) {
                    this.fireDataLayerEvent('search', '', this.searchKey, 'AMCP Dossiers Request', 'All Resources', '/all-resources', '');
                }else{
                    this.fireDataLayerEvent('search', '', this.searchKey, 'AMCP Dossiers Request', 'amcp-dossiers', '/amcp-dossiers', '');
                }
                this.renderPage(1);
            }
            else {

            }
        })
        .catch(error => {
            console.error('Error in loadStudyDetails:', error);
            this.error = error;
        });
    }

    handleSearch(event) {
        this.searchKey = event.target.value;

        if (this.searchKey.trim() == '') {
            this.showSearchLabel = false;
        }
        else {
            this.showSearchLabel = true;
        }
        
        this.loadStudyDetails();  
    }

    handleKeyDown(event) {
        if(event.key !== undefined) {
            this.keyName = event.key;
        }
    }

    searchclick(){
        if (window.location.href.includes('all-resources')) {
            this.fireDataLayerEvent('search', '', 'search', 'AMCP Dossiers Request', 'All Resources', '/all-resources', '');
        }else{
            this.fireDataLayerEvent('search', '', 'search', 'AMCP Dossiers Request', 'amcp-dossiers', '/amcp-dossiers', '');
        }
    }

    handleDossier(event) {
        // alert('dossiesralert');
        this.searchKey = event.currentTarget.dataset.id;
        // const searchValue = event.currentTarget.value;
        // const searchValue = event.currentTarget?.value || '';
        
        this.keyName = 'Enter';
        this.pageItems = [];
        this.loadStudyDetails();
        
    }

    handleSort(event) {
        const value = event.target.value;
        this.sortby = value || 'Alphabetically';
        this.keyName = '';
        this.loadStudyDetails();
    }

    resetValue() {
        this.searchKey = '';
        this.sortby = 'Alphabetically'; 
        this.pageSize = 6; 
        this.offset = 0; 
        this.keyName = '';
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
        this.pageItems = this.dossiers.slice(startIndex, endIndex);
        this.currentPage = pageNumber;
    }

    get totalItems() {
        return this.dossiers.length;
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
        const cname = event.currentTarget.dataset.name;
        if (window.location.href.includes('all-resources')) {
            // this.fireDataLayerEvent('search', '', searchValue, 'AMCP Dossiers Request', 'All Resources', '/all-resources', '');
            this.fireDataLayerEvent('button', '', 'Request and open', 'AMCP Dossiers Request', 'All Resources', '/all-resources', cname);
        }else{
            // this.fireDataLayerEvent('search', '', searchValue, '', 'amcp-dossiers', '/amcp-dossiers', '');
            this.fireDataLayerEvent('button', '', 'Request and open', 'AMCP Dossiers Request', 'amcp-dossiers', '/amcp-dossiers', cname);
        }
        // this.fireDataLayerEvent('button', '', 'Request and open', '', 'amcp-dossiers', '/amcp-dossiers', cname);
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

        // Analytics Events
    fireDataLayerEvent(category, action, label, module, linkedtext, linkedurl, contentname) {
        this.dispatchEvent(new CustomEvent('datalayereventmodule', {

            detail: {
                data_design_category: category,
                data_design_action: action,
                data_design_label: label,
                data_design_module: module,
                page_type: 'resources',
                page_purpose: 'product resources',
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
                content_name: contentname,
                page_localproductname: '',
                sfmc_id: USER_ID,
                sfmc_audience: this.contactrole,
                page_url: location.href,
                page_title: 'AMCP',

            },
            bubbles: true,
            composed: true
        }));
    }
}