import { LightningElement, track, wire } from 'lwc';
import mheebookmark from '@salesforce/resourceUrl/MHEE_CORE_Bookmark_Default';
import leftarrowicon from '@salesforce/resourceUrl/leftarrowicon';
import rightarrowicon from '@salesforce/resourceUrl/rightarrowicon';
import MHEESelectArrow from '@salesforce/resourceUrl/MHEESelectArrow';
import allResources from '@salesforce/label/c.MSD_CORE_MHEE_All_Resources';
import sortBy from '@salesforce/label/c.MSD_CORE_MHEE_Sort_By';
import all from '@salesforce/label/c.MSD_CORE_MHEE_All';
import MSD_CORE_MHEE_Domain_URL from '@salesforce/label/c.MSD_CORE_MHEE_Domain_URL';
import getAllResources from '@salesforce/apex/MSD_CORE_Pipeline.getAllResources';
import createDiseaseLibrary from '@salesforce/apex/MSD_CORE_DiseaseInformationController.createDiseaseLibrary';
import createPipelineLibrary from '@salesforce/apex/MSD_CORE_Pipeline.createPipelineLibrary';
import deleteDiseaseLibrary from '@salesforce/apex/MSD_CORE_DiseaseInformationController.deleteDiseaseLibrary';
import deletePipelineLibrary from '@salesforce/apex/MSD_CORE_Pipeline.deletePipelineLibrary';
import bookmarkselect from '@salesforce/resourceUrl/like';
import bookmarkremove from '@salesforce/resourceUrl/MHEE_CORE_Bookmark_Selected';
import USER_ID from "@salesforce/user/Id";
import getContactRole from '@salesforce/apex/MSD_CORE_ProductList.getContactRole';

export default class MSD_CORE_ALL_Resources extends LightningElement {
    @track allresources = [];
    @track resources = [];
    @track pageItems = [];
    @track paginationcls;
    @track contactrole = '';
    @track resourcename;
    // @track totalItems = 7;
    placeholderText = '';

    @track searchKey = '';
    @track sortby = 'resourceTitle';
    @track typeValue = 'All';
    // @track typeValue = 'PDF';
    applyTypeValue = false;
    showSearchLabel = false;

    amcpDossiers = false;
    // diseaseStateDecks = false;
    diseaseStateDecks = true;
    pipelineInformation = false;
    bookmarkselect = bookmarkselect;
    bookmarkremove = bookmarkremove;
    @track currentPage = 1;
    @track itemsPerPage = 5;
    
    mheebookmark = mheebookmark;
    leftarrowicon = leftarrowicon;
    rightarrowicon = rightarrowicon;
    mheeSelectArrow = MHEESelectArrow;

    domainUrl = MSD_CORE_MHEE_Domain_URL;

    label = {
        allResources,
        sortBy,
        all
    };

    get firstPage() { return this.currentPage == 1; }

    get lastpage() { return this.currentPage == this.totalPages; }


    get sortoptions() {
        return [
            { label: 'Alphabetical', value: 'resourceTitle' },
            /*{ label: 'Therapeutic', value: 'therapeuticArea' },*/
            { label: 'Most recent', value: 'lastModifiedDate' }
        ];
    }

    get typeoptions() {
        return [
            // { label: 'All', value: 'All' },
            // { label: 'AMCP dossiers', value: 'AMCP' },
            { label: 'Disease state decks', value: 'PDF' }//,
            //{ label: 'Pipeline information', value: 'Pipeline' }
        ];
    }

    get totalItems() {
        return this.resources.length;
    }

    get totalPages() {
        return Math.ceil(this.totalItems / this.itemsPerPage);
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

    get allCss() {
        return (this.amcpDossiers || this.diseaseStateDecks || this.pipelineInformation ) ? 'select5' : 'select5 select4';
    }

    get amcpDossiersCss() {
        return this.amcpDossiers ? 'select5 select4' : 'select5';
    }

    get diseaseStateDecksCss() {
        return this.diseaseStateDecks ? 'select5 select4' : 'select5';
        // return (this.diseaseStateDecks || this.pipelineInformation ) ? 'select5' : 'select5 select4';
    }

    get pipelineInformationCss() {
        return this.pipelineInformation ? 'select5 select4' : 'select5';
    }

    connectedCallback() {
        this.placeholderText = 'Search';

        this.loadPhaseDetail();
        
        this.resetValue();
        this.fireOnLoadEvent();
        // this.paginationcsschange();
        // console.log('totalpages>>'+ this.totalPages);
        // if(this.totalPages > 2){
        //     this.paginationcls = 'pagination';
        // }else{
        //     this.paginationcls = 'pagination1';
        // }
    }
    renderedCallback(){
        this.paginationcsschange();
        console.log('totalpages>>'+ this.totalPages);
    }

    paginationcsschange(){
        // this.totalPages = 2;
        if(this.totalPages > 2){
            this.paginationcls = 'pagination';
        }else{
            this.paginationcls = 'pagination1';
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

    searchclick(){
        this.fireDataLayerEvent('search', '', 'search', '', 'all-resources', '/all-resources', '');
    }
    sortclick(){
        this.fireDataLayerEvent('sort by ', '', 'sort by', '', 'all-resources', '/all-resources', '');
    }
    loadPhaseDetail() {

        getAllResources({ searchKey: this.searchKey, sortby: this.sortby, filterType: 'All' })
            .then(result => {
                this.resources = this.sortResources(result, this.sortby);
                this.allresources = this.sortResources(result, this.sortby);
                
                this.resources.forEach(resource => {
                    let style = '';
                    const bgColor = resource.bgColor;
                    if (bgColor !== undefined && bgColor !== null) {
                        style += 'background-color : ' + bgColor + ' !important;';
                    } 

                    const textColor = resource.textColor;
                    if (textColor !== undefined && textColor !== null) {
                        style += 'color : ' + textColor + ' !important;';
                    } 
                    
                    resource['style'] = style;
                    resource['showImage'] = resource.isPipeline || resource.isDisease;
                });

                this.renderPage(1);
                this.handlediseaseStateDecks();
            })
            .catch(error => {

            });
    }

    sortResources(resources, sortBy) {
        return resources.sort((a, b) => {
            let aValue = a[sortBy] ? a[sortBy].toLowerCase() : "";
            let bValue = b[sortBy] ? b[sortBy].toLowerCase() : "";

            if (aValue < bValue) {
                return -1;
            }
            if (aValue > bValue) {
                return 1;
            }
            return 0;
        });
    }

    handleBlurSearch(event) {
        this.searchKey = event.target.value;
        this.fireDataLayerEvent('search', '', this.searchKey, '', 'all-resources', '/all-resources', '');
        if (this.searchKey.trim() == '') {
            this.showSearchLabel = false;
        }
        else {
            this.showSearchLabel = true;
        }
        this.resetValue();
    }

    handleSearch(event) {
        this.searchKey = event.target.value;
        if (this.searchKey.trim() == '') {
            this.showSearchLabel = false;
        }
        else {
            this.showSearchLabel = true;
        }
        this.resetValue();
    }

    searchResources(resources, searchTerm) {
        return resources.filter(resource => {
            return resource.resourceName.toLowerCase().includes(searchTerm.toLowerCase());
        });
    }

    handleAllClick() {
        this.applyTypeValue = false;
        this.amcpDossiers = false;
        this.diseaseStateDecks = false;
        this.pipelineInformation = false;
        this.resetValue();
    }

    handleAmcpDossiers() {
        this.applyTypeValue = false;
        if (!this.amcpDossiers) {
            this.amcpDossiers = true;
            this.diseaseStateDecks = false;
            this.pipelineInformation = false;
        } else {
            this.amcpDossiers = false;
        }
        this.resetValue();
    }
    
    handlediseaseStateDecks(event) {
        let clickbtn = event.currentTarget.dataset.id;
        if(clickbtn == 'clickbtn'){
            this.fireDataLayerEvent('button', '', 'Disease state decks', '', 'all-resources', '/all-resources', '');
        }
        
        this.applyTypeValue = false;
        this.pipelineInformation = false;
        this.diseaseStateDecks = true;
        // if (!this.diseaseStateDecks) { 
        //     // this.diseaseStateDecks = true;
        //     // this.amcpDossiers = false;
        //     // this.pipelineInformation = false;
        //     // this.pipelineInformation = true;
        // } else {
        //     // this.diseaseStateDecks = false;
        // }
        this.resetValue();
    }
    
    handlePipelineInformation() {
        this.applyTypeValue = false;
         this.diseaseStateDecks = false;
         this.pipelineInformation = true;
        // if (!this.pipelineInformation) { 
        //     this.pipelineInformation = true;
        //     this.amcpDossiers = false;
        //     this.diseaseStateDecks = false;
        // } else {
        //     this.pipelineInformation = false;
        // }
        this.resetValue();
    }

    fillResourceTypeArray() {
        let resourceTypes = [];
        if(this.amcpDossiers) {
            resourceTypes.push('AMCP');
        }
        if(this.diseaseStateDecks) {
            resourceTypes.push('PDF');
        }
        if(this.pipelineInformation) {
            resourceTypes.push('Pipeline');
        }

        if(resourceTypes.length === 0) {
            resourceTypes.push('AMCP');
            resourceTypes.push('PDF');
            resourceTypes.push('Pipeline');
        }

        return resourceTypes;
    }

    filterByResourceType(resources, resourceTypes) {
        return resources.filter(resource => {
            return resourceTypes.includes(resource.resourceType);
        });
    }

    resetValue() {
        this.resources = this.sortResources(this.allresources, this.sortby);
        this.allresources = this.sortResources(this.allresources, this.sortby);

        let resourceTypes = this.fillResourceTypeArray();

        if(this.applyTypeValue && this.typeValue != 'All') {
            resourceTypes = [];
            resourceTypes.push(this.typeValue);
        }

        this.resources = this.filterByResourceType(this.allresources, resourceTypes);
        this.resources = this.searchResources(this.resources, this.searchKey);

        this.renderPage(1);
    }

    handleSort(event) {
        this.sortby = event.target.value;
        this.resetValue();
    }

    handleType(event) {
        this.applyTypeValue = true;
        this.typeValue = event.target.value;
        this.resetValue();
    }

    openResource(event) {
        let link = event.currentTarget.dataset.link;

        if(link && link.trim().length > 0) {
            window.location.href = `${MSD_CORE_MHEE_Domain_URL}/view-resource?recordId=${link}&page=all-resources`;
        }
    }

    openRequestAppointment(event) {
        let link = event.currentTarget.dataset.link;
        console.log('link :: '+link);
        if(link && link.trim().length > 0) {
            //window.open(`${MSD_CORE_MHEE_Domain_URL}${link}`, '_blank');
            window.location.href = `${MSD_CORE_MHEE_Domain_URL}${link}`;
        }
    }

    openDisease(event) {
        let resourcename = event.currentTarget.dataset.resource;
        console.log('resourcename>>' + resourcename);
        let link = event.currentTarget.dataset.link;
        this.fireDataLayerEvent('button', '', 'open', '', 'all-resources', '/all-resources', resourcename);
        if(link && link.trim().length > 0) {
            window.open(link, '_blank');
        }
    }

    goToPage(event) {
        
        let pageNumber = parseInt(event.currentTarget.dataset.pagenumber);
        this.fireDataLayerEvent('button', '', pageNumber, '', 'all-resources', '/all-resources', '');
        if (pageNumber >= 1 && pageNumber <= this.totalPages) {
            this.renderPage(pageNumber);
        }

       this.paginationcsschange(); 
    }

    goToNextPage() {
        this.fireDataLayerEvent('button', '', 'next', '', 'all-resources', '/all-resources', '');
        if (this.currentPage < this.totalPages) {
            this.renderPage(this.currentPage + 1);
        }
    }
    
    goToPreviousPage() {
        this.fireDataLayerEvent('button', '', 'previous', '', 'all-resources', '/all-resources', '');
        if (this.currentPage > 1) {
            this.renderPage(this.currentPage - 1);
        }
    }

    renderPage(pageNumber) {
        // Calculate the start and end index for slicing the resources array
        const startIndex = (pageNumber - 1) * this.itemsPerPage;
        const endIndex = Math.min(startIndex + this.itemsPerPage, this.totalItems);
    
        // Get the items for the current page
        this.pageItems = this.resources.slice(startIndex, endIndex);
    
        // Update the current page
        this.currentPage = pageNumber;
    }

    // Handle Bookmark Remove
    handlebookmarkremove(event) {
        let conname = event.currentTarget.dataset.conname;
        this.fireDataLayerEvent('button', '', 'bookmark', '', 'all-resources', '/all-resources', conname);
        let dislibraryid = event.currentTarget.dataset.id;
        let isPipeline = false;
        if (dislibraryid) {
            deleteDiseaseLibrary({ diseaseid: dislibraryid })
                .then(result => {
                    if (result === 'Success') {
                        this.updateResourceLibraryFlag(dislibraryid, false, isPipeline);
                    }
                })
                .catch(error => {
                    console.error('Error deleting disease library:', error);
                });
        }
    }

    // Handle Bookmark
    handlebookmark(event) {
        let conname = event.currentTarget.dataset.conname;
        this.fireDataLayerEvent('button', '', 'bookmark', '', 'all-resources', '/all-resources', conname);
        let dislibraryid = event.currentTarget.dataset.id;
        let isPipeline = false;
        if (dislibraryid) {
            createDiseaseLibrary({ diseaseid: dislibraryid })
                .then(result => {
                    if (result === 'Success') {
                         this.updateResourceLibraryFlag(dislibraryid, true, isPipeline);
                    }
                })
                .catch(error => {
                    console.error('Error creating disease library:', error);
                });
        }
    }

    handlepipelinebookmarkremove(event) {
        let conname = event.currentTarget.dataset.conname;
        this.fireDataLayerEvent('button', '', 'bookmark', '', 'all-resources', '/all-resources', conname);
        let pipelineRecId = event.currentTarget.dataset.id;
        let isPipeline = true;
        if (pipelineRecId) {
            deletePipelineLibrary({ pipelineid: pipelineRecId })
                .then(result => {
                    if (result === 'Success') {
                        this.updateResourceLibraryFlag(pipelineRecId, false, isPipeline);
                    }
                })
                .catch(error => {
                    console.error('Error deleting pipeline library:', error);
                });
        }
    }

    // Handle Bookmark
    handlepipelinebookmark(event) {
        let conname = event.currentTarget.dataset.conname;
        this.fireDataLayerEvent('button', '', 'bookmark', '', 'all-resources', '/all-resources', conname);
        let pipelineRecId = event.currentTarget.dataset.id;
        let isPipeline = true;
        if (pipelineRecId) {
            createPipelineLibrary({ pipelineid: pipelineRecId })
                .then(result => {
                    if (result === 'Success') {
                        this.updateResourceLibraryFlag(pipelineRecId, true, isPipeline);
                    }
                })
                .catch(error => {
                    console.error('Error creating pipeline library:', error);
                });
        }
    }

    updateResourceLibraryFlag(resourceId, hasLibrary, isPipeline) {
        let resource = this.resources.find(res => res.recID === resourceId);
        if (resource && isPipeline) {
            resource.hasRelatedPipelineLibraries = hasLibrary;
        }
        else 
        {
            resource.hasRelatedLibraries = hasLibrary;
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
                content_name: contentname,
                page_localproductname: '',
                sfmc_id: USER_ID,
                sfmc_audience: this.contactrole,
                page_url: location.href,
                page_title: 'dashboard',

            },
            bubbles: true,
            composed: true
        }));
    }

    //Google Analytics Event
    fireOnLoadEvent() {
        console.log('EVENT TRIGGERED');
        this.dispatchEvent(new CustomEvent('fireOnLoadEvent', {
            detail: {
                data_design_category: '',
                data_design_action: '',
                data_design_label: '',
                data_design_module: '',
                page_type: 'resources',
                page_purpose: 'product resources',
                page_audience: 'payor',
                page_marketname: 'united_states',
                page_region: 'us',
                page_contentclassification: 'non-commercial',
                link_text: 'all-resources',
                link_url: '/all-resources',
                content_saved: '',
                content_appointments: '',
                content_requests: '',
                content_name: '',
                page_localproductname: '',
                content_count: '',
                sfmc_id: USER_ID,
                sfmc_audience: this.contactrole,
                page_url: location.href,
                page_title: 'Resource catalog',
            },
            bubbles: true,
            composed: true
        }));
    } //  <!-- Mukesh -->


}