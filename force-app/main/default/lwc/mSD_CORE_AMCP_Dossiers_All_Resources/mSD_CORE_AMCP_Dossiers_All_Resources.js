import { LightningElement, wire, track } from 'lwc';
import getStudyDetails from '@salesforce/apex/MSD_CORE_Pipeline.getStudyDetails';
import dossierresourceimage from '@salesforce/resourceUrl/dossierimage1';
import mheebookmark from '@salesforce/resourceUrl/mheebookmark';
import rightarrowicon from '@salesforce/resourceUrl/mheebookmark';
import leftarrowicon from '@salesforce/resourceUrl/mheebookmark';
import MSD_CORE_MHEE_Domain_URL from '@salesforce/label/c.MSD_CORE_MHEE_Domain_URL';
import MSD_CORE_MHEE_Sort_By from '@salesforce/label/c.MSD_CORE_MHEE_Sort_By';
import MSD_CORE_MHEE_Open from '@salesforce/label/c.MSD_CORE_MHEE_Open';
import MSD_CORE_MHEE_Previous from '@salesforce/label/c.MSD_CORE_MHEE_Previous';
import MSD_CORE_MHEE_Next from '@salesforce/label/c.MSD_CORE_MHEE_Next';

export default class MSD_CORE_AMCP_Dossiers_All_Resources extends LightningElement {
    @track dossiers = [];
    @track searchKey = '';
    @track sortby = 'Alphabetically';
    @track pageSize = 6;
    @track offset = 0; 
    @track resourceType = 'AMCP';
    @track currentPage = 1;
    @track pageItems = [];
    @track isMobile = false;
    @track resourceUrl = '';
    @track pageType = 'all-resources';
    @track placeholderText = 'Search';

    domainUrl = MSD_CORE_MHEE_Domain_URL;
    dossierresource = dossierresourceimage; 
    mheebookmark = mheebookmark;
    leftarrowicon = leftarrowicon; 
    rightarrowicon = rightarrowicon;
    previous = MSD_CORE_MHEE_Previous;
    open = MSD_CORE_MHEE_Open;
    sortBy = MSD_CORE_MHEE_Sort_By;
    next = MSD_CORE_MHEE_Next;


    connectedCallback() {
        this.checkScreenSize();
        window.addEventListener('resize', this.checkScreenSize.bind(this));
        this.loadStudyDetails();
    }

    disconnectedCallback() {
        window.removeEventListener('resize', this.checkScreenSize.bind(this));
    }

    loadStudyDetails() {
        getStudyDetails({
            searchKey: this.searchKey, 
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

            this.renderPage(1);
        })
        .catch(error => {
            console.error('Error in loadStudyDetails:', error);
            this.error = error;
        });
    }

    handleSearch(event) {
        this.searchKey = event.target.value;
        this.loadStudyDetails();
    }

    handleSort(event) {
        const value = event.target.value;
        this.sortby = value || 'Alphabetically';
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
            { label: 'Most Recent', value: 'Most Recently' }
        ];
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
        return Array.from({ length: this.totalPages }, (_, index) => index + 1);
    }

    openResource(event) {
        const recordId = event.currentTarget.dataset.link;
        if (recordId && recordId.trim().length > 0) {
            const fullUrl = `${MSD_CORE_MHEE_Domain_URL}/view-resource?recordId=${recordId}&page=${this.pageType}`;
            window.open(fullUrl, '_blank');
        }
    }

    setPageType(pageType) {
        this.pageType = pageType;
    }
    
}