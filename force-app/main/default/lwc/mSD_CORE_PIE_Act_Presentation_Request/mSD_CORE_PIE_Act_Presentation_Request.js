import { LightningElement, wire, track, api } from 'lwc';
import { NavigationMixin } from 'lightning/navigation';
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
import MSD_CORE_MHEE_Open from '@salesforce/label/c.MSD_CORE_MHEE_Request_Presentation';
import MSD_CORE_MHEE_Sort_By from '@salesforce/label/c.MSD_CORE_MHEE_Sort_By';
import MHEEDossiersSearchProductLabel from '@salesforce/label/c.MHEEDossiersSearchProductLabel';
import MHEEDossiersInfoicon from '@salesforce/resourceUrl/MHEEDossiersInfo';
import MHEEDossiersAdditionalInfo from '@salesforce/label/c.MHEEDossiersAdditionalInfo';
import MHEEDossiersContactNumber from '@salesforce/label/c.MHEEDossiersContactNumber';
import HEADER_DESCRIPTION from '@salesforce/label/c.MSD_CORE_MHEE_Pipeline_Header_Description';
import MHEEDossiersInfomatr from '@salesforce/label/c.MHEEDossiersInfo';
import getContactRole from '@salesforce/apex/MSD_CORE_ProductList.getContactRole';
import USER_ID from "@salesforce/user/Id";
import pipelineForwardLooking from '@salesforce/label/c.MSD_CORE_MHEE_Forward_Looking';
import pipelineMerckForward from '@salesforce/label/c.MSD_CORE_MHEE_Merck_Forward';
import pipelineDescLn1 from '@salesforce/label/c.MSD_CORE_MHEE_Pipeline_Desc_Ln1';
import pipelineDescLn2 from '@salesforce/label/c.MSD_CORE_MHEE_Pipeline_Desc_Ln2';
import pipelineDescLn3 from '@salesforce/label/c.MSD_CORE_MHEE_Pipeline_Desc_Ln3';
import pipelineContinue from '@salesforce/label/c.MheeMenuContinue';
import MHEE_blue_cross_icon from '@salesforce/resourceUrl/MHEE_blue_cross_icon';
import pipelineLi1 from '@salesforce/label/c.MSD_CORE_MHEE_Pipeline_Li1';
import pipelineLi2 from '@salesforce/label/c.MSD_CORE_MHEE_Pipeline_Li2';
import pipelineLi3 from '@salesforce/label/c.MSD_CORE_MHEE_Pipeline_Li3';
import pipelineLi4 from '@salesforce/label/c.MSD_CORE_MHEE_Pipeline_Li4';
import pipelineLi5 from '@salesforce/label/c.MSD_CORE_MHEE_Pipeline_Li5';
import pipelineLiHref from '@salesforce/label/c.MSD_CORE_MHEE_Pipeline_Li_Href';
import hint from '@salesforce/resourceUrl/hint';
import pipelineText from '@salesforce/label/c.MSD_CORE_MHEE_Pipeline_Text';
import minize from '@salesforce/resourceUrl/minimize';
import max from '@salesforce/resourceUrl/max';
import getAllSiteNameAndAPINames from '@salesforce/apex/MSD_CORE_MHEESitePageConfiguration.getAllSiteNameAndAPINames';

export default class MSD_CORE_PIE_Act_Presentation_Request extends LightningElement {

    @api allResourcePage = false;

    @track dossiers = [];
    @track searchKey = '';
    @track sortby = 'Alphabetically';
    @track phaseby = '';
    @track areaby = '';
    @track pageSize = 6;
    @track offset = 0; 
    @track resourceType = 'Pipeline';
    @track currentPage = 1;
    @track pageItems = [];
    @track isMobile = false;
    @track pageType = 'amcp-dossiers'; 
    @track paginationcls;
    @track contactrole = '';
    @track schedulepageapi;
    @track schedulepage;

    //@track placeholderText = 'Search';
    placeholderText = '';

    showSearchLabel = false;
    isShowModal = false;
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
    MHEE_blue_cross_icon = MHEE_blue_cross_icon;
    dossierresource = dossierresourceimage; 
    mheeDossiersSearchIcon = mheeDossiersSearchIcon;
    mheebookmark = mheebookmark;
    leftarrowicon = leftarrowicon; 
    rightarrowicon = rightarrowicon;
    mheeSelectArrow = MHEESelectArrow;
    mheeDossiersSearchProductLabel = MHEEDossiersSearchProductLabel;
    pipelineForwardLooking = pipelineForwardLooking;
    pipelineDescLn1 = pipelineDescLn1;
    pipelineDescLn2 = pipelineDescLn2;
    pipelineDescLn3 = pipelineDescLn3;
    pipelineContinue = pipelineContinue;
    pipelineMerckForward = pipelineMerckForward;
    pipelineLi1 = pipelineLi1;
    pipelineLi2 = pipelineLi2;
    pipelineLi3 = pipelineLi3;
    pipelineLi4 = pipelineLi4;
    pipelineLi5 = pipelineLi5;
    pipelineLiHref = pipelineLiHref;
    pipelineText = pipelineText;
    minize = minize;
    hint = hint;
    max = max;
    isVisibaleGrayList = true;
    isMaxVisible = false;
    isMinVisible = true;
    isShowModal = false;

    get showNoResult() { return this.dossiers && this.dossiers.length === 0; }
    get resultCount() { return this.dossiers.length; }

    get firstPage() { return this.currentPage == 1; }

    get lastpage() { return this.currentPage == this.totalPages; }

    connectedCallback() {
        this.checkScreenSize();
        this.placeholderText = 'Search';

        if(this.allResourcePage) {
            this.mheeDossiersSearchProductLabel = 'PIE Act Presentation Request';
        }

        window.addEventListener('resize', this.checkScreenSize.bind(this));
        this.loadStudyDetails();
    }

    @wire(getContactRole, { userId: USER_ID })
    wiredgetContactRole(value) {
        console.log({ value });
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

       //this.fireOnLoadEvent();
    }

    @wire(getAllSiteNameAndAPINames)
    WiredgetSiteNameAndAPIName({ error, data }) {
        console.log({ data });
        console.log({ error });
        if (data) {
            this.schedulepageapi = data.siteAPINames.Schedule;
            this.schedulepage = data.siteNames.Schedule;
        }
        if (error) {
            console.log({ error });
        }
    }

    disconnectedCallback() {
        window.removeEventListener('resize', this.checkScreenSize.bind(this));
    }

    loadStudyDetails() {
        console.log('this.searchKey :: '+this.searchKey);
        getStudyDetails({
            searchKey: (this.searchKey && this.searchKey.trim().length >= 2 ? this.searchKey : ''), 
            therapeuticArea: '', 
            sortBy: this.sortby,
            phaseBy: this.phaseby,
            areaBy: this.areaby, 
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
                // let phasevalue = dossier.MSD_CORE_Phase__c;
        
                // // Ensure there's a space after "phase" if it's present
                // if (phasevalue && /phase/i.test(phasevalue)) {
                //     phasevalue = phasevalue.replace(/phase\s*/i, 'Phase '); 
                // }

                return { ...dossier, 
                        style , 
                        therapeuticName: dossier.MSD_CORE_Medical_Therapeutic_Area__r?.Name || '',
                        phasevalue: (dossier.MSD_CORE_Phase__c === 'Phase2') ? 'Phase 2' : (dossier.MSD_CORE_Phase__c === 'Phase3') ? 'Phase 3' : dossier.MSD_CORE_Phase__c
                       };
            });
            console.log('dosslist>>' + JSON.stringify(this.dossiers));

            this.renderPage(1);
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

        if (event.type === 'blur') {
        this.fireDataLayerEvent('search', '', this.searchKey, 'PIE Act Presentation Request', 'all-resources', '/all-resources', '');
        }
        // this.fireDataLayerEvent('search', '', 'search', '', 'amcp-dossiers', '/amcp-dossiers', '');
    }

    searchclick(){
        this.fireDataLayerEvent('search', '', 'search', 'PIE Act Presentation Request', 'all-resources', '/all-resources', '');
    }

    handleSort(event) {
        const value = event.target.value;
        this.sortby = value || 'Alphabetically';
        this.loadStudyDetails();
    }
    handlephase(event){
        const value = event.target.value;
        this.phaseby = value === 'Phase 2' ? 'phase2' : value === 'Phase 3' ? 'phase3' : value || '';
        this.loadStudyDetails();
        this.fireDataLayerEvent('filter', '', value, 'PIE Act Presentation Request', 'all-resources', '/all-resources', '');
    }
    
    handleImageClick() {
        const selectElement = this.template.querySelector('.phase-select');
        if (selectElement) {
            // Get the currently selected value
            selectElement.focus(); // Focus on the select box
            selectElement.click(); // Open the dropdown (for some browsers)
        }
    }

    handletheraputicarea(event){
        const value = event.target.value;
        this.areaby = value || '';
        this.loadStudyDetails();
        this.fireDataLayerEvent('filter', '', value, 'PIE Act Presentation Request', 'all-resources', '/all-resources', '');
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

    showModal(event) {
        if (window.location.href.includes('all-resources')) {
            this.fireDataLayerEvent('button', '', 'forward looking statement', 'PIE Act Presentation Request', 'all-resources', '/all-resources', '');
        } else {
            this.fireDataClickEvent("button", '', "forward looking statement", '', 'pipeline__c', '/pipeline');
        }
        event.stopPropagation();
        this.isShowModal = true;
        sessionStorage.setItem(LAST_INTERACTION_KEY, String(Date.now()));

       
    }

    closeModal(event) {
        event.stopPropagation();
        this.isShowModal = false;
        var btnlabel = event.currentTarget.dataset.label;
        this.fireDataClickEvent("button", '', btnlabel, 'modal', 'pipeline__c', '/pipeline');//RT-N-1053
    }

    showList(event) {
        this.isMaxVisible = false;
        this.isVisibaleGrayList = true;
        this.isMinVisible = true;
    }
    hideList(event) {
        this.isMaxVisible = true;
        this.isVisibaleGrayList = false;
        this.isMinVisible = false;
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
    
    get phaseoptions() {
        return [ 
            { label: 'Phase 2', value: 'Phase 2' },
            { label: 'Phase 3', value: 'Phase 3' },
            { label: 'In Review', value: 'In Review' }
        ];
    }

    get theraputicoptions() {
        return [
            { label: 'View All', value: '' },
            { label: 'Cardiovascular disease', value: 'Cardiovascular disease' },
            { label: 'Diabetes and endocrinology', value: 'Diabetes and endocrinology' },
            { label: 'Infectious disease', value: 'Infectious disease' },
            { label: 'Neurosciences', value: 'Neurosciences' },
            { label: 'Oncology', value: 'Oncology' },
            { label: 'Respiratory and immunology', value: 'Respiratory and immunology' },
            { label: 'Vaccines', value: 'Vaccines' },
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
        let cname = event.currentTarget.dataset.name;
        cname = cname ?? '';
        this.fireDataLayerEvent('button', '', 'Request and open', '', 'all-resources', '/all-resources', cname);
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

    viewRequest(event) {
        let resid = event.currentTarget.dataset.id;
        let typeget = event.currentTarget.dataset.type;
        let phaseType = event.currentTarget.dataset.phase; // Get phase from dataset
        let contname = event.currentTarget.dataset.name;
        let typeval = '';
        let diseaseval = '';
        this.fireDataLayerEvent('button', '', 'Request a presentation', 'PIE Act Presentation Request', 'all-resources', '/all-resources', contname);
        if (typeget == 'Oncology') {
            typeval = 'Oncology';
            diseaseval = event.currentTarget.dataset.value;
        } else {
            typeval = 'NonOncology';
            diseaseval = event.currentTarget.dataset.value;
        }
        const encodedDiseaseval = encodeURIComponent(diseaseval);
        const params = [
            'recordId=' + resid,
            'type=' + typeval,
            'disease=' + encodedDiseaseval,
            'ptype=' + phaseType, 
            'prevPage=allresources',
        ];
        const url = this.domainUrl + '/scheduleappointment?' + params.join('&');
        window.location.href = url;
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
                page_title: 'All resources',

            },
            bubbles: true,
            composed: true
        }));
    }
}