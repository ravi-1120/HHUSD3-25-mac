import { LightningElement, wire, track, api } from 'lwc';
import { NavigationMixin, CurrentPageReference } from 'lightning/navigation';

import banner from '@salesforce/resourceUrl/PurpleBanner';
import searchCloseIcon from '@salesforce/resourceUrl/MSD_CORE_Search_Close';
import MHEESelectArrow from '@salesforce/resourceUrl/MHEESelectArrow';
import MHEESelectArrowUp from '@salesforce/resourceUrl/MSD_CORE_Arrow_Up';
import openarrow from '@salesforce/resourceUrl/MSD_CORE_Open_Arrow_Icon';
import rightarrowicon from '@salesforce/resourceUrl/rightarrowicon';
import closeButton from '@salesforce/resourceUrl/MSD_CORE_Publication_Close_Icon';
import leftarrowicon from '@salesforce/resourceUrl/leftarrowicon';
import mheeDiseaseSearchIcon from '@salesforce/resourceUrl/MHEEDossiersSearchIcon';
import USER_ID from '@salesforce/user/Id';

import domainurl from '@salesforce/label/c.MSD_CORE_MHEE_Domain_URL';
import DASHBOARD_LABEL from '@salesforce/label/c.MSD_CORE_MHEE_Dashboard_Label';
import MHEEDOMAIN from '@salesforce/label/c.MSD_CORE_MHEE_Domain_URL';
import ALLRESOURCESENDPOINT from '@salesforce/label/c.MSD_CORE_MHEE_All_Resources_Endpoint';
import RESOURCE_CATALOG_LABEL from '@salesforce/label/c.MSD_CORE_MHEE_Resource_Catalog';
import httpProtocol from '@salesforce/label/c.MSD_CORE_MHEE_Http_Protocol';
import MHEEDossiersSearchProductLabel from '@salesforce/label/c.MHEEDossiersSearchProductLabel';
import ALL_RESOURCES_LABEL from '@salesforce/label/c.MSD_CORE_MHEE_All_Resources_Label';
import publicationSearch from '@salesforce/label/c.MSD_CORE_Account_Search';
import publicationPeriod from '@salesforce/label/c.MSD_CORE_MHEE_Periods';
import publicationSlash from '@salesforce/label/c.MSD_CORE_MHEE_SLASH';
import publicationSortby from '@salesforce/label/c.MSD_CORE_MHEE_Sort_By';
import publicationsTitle from '@salesforce/label/c.MSD_Core_MHEE_Publications';
import publicationsHeader from '@salesforce/label/c.MSD_CORE_MHEE_Publication_Header';
import publicationsTheraputicArea from '@salesforce/label/c.MSD_CORE_MHEE_Theraputic_Area';
import publicationsResults from '@salesforce/label/c.MSD_CORE_MHEE_Results';
import publicationsOpen from '@salesforce/label/c.MSD_CORE_Open';
import publicationsNoResults from '@salesforce/label/c.MSD_CORE_MHEE_NoResults_Found';
import publicationsSearchHelp from '@salesforce/label/c.MSD_CORE_MHEE_SearchHelp';
import publicationsTrySearch from '@salesforce/label/c.MSD_CORE_MHEE_Try_Search';
import publicationsCheckSearch from '@salesforce/label/c.MSD_CORE_MHEE_Check_Search';
import publicationsLookingSearch from '@salesforce/label/c.MSD_CORE_MHEE_Looking_Search';
import publicationsPrevious from '@salesforce/label/c.MSD_CORE_MHEE_Previous';
import publicationsNext from '@salesforce/label/c.MSD_CORE_MHEE_Next';
import publicationsLinkOpen from '@salesforce/label/c.MSD_CORE_MHEE_Link_Open';
import publicationsLinkReviewLink from '@salesforce/label/c.MSD_CORE_MHEE_Review_Link';
import publicationsContinue from '@salesforce/label/c.MheeMenuContinue';
import noMatchFound from '@salesforce/label/c.MSD_CORE_NO_MATCH_FOUND';
import areaOfFocus from '@salesforce/label/c.MSD_CORE_AREA_OF_FOCUS';
import item from '@salesforce/label/c.MSD_CORE_ITEM';
import letterS from '@salesforce/label/c.MSD_CORE_S';
import selected from '@salesforce/label/c.MSD_CORE_SELECTED';
import zeroItemsSelected from '@salesforce/label/c.MSD_CORE_ZERO_ITEMS_SELECTED';
import noPublications from '@salesforce/label/c.MSD_CORE_NO_PUBLICATIONS';
import noPublicationsLastMonths from '@salesforce/label/c.MSD_CORE_MHEE_MONTHS';

import publicationsClose from '@salesforce/label/c.MSD_CORE_Close_Btn';
import getContactRole from '@salesforce/apex/MSD_CORE_ProductList.getContactRole';
import getAllSiteNameAndAPINames from '@salesforce/apex/MSD_CORE_MHEESitePageConfiguration.getAllSiteNameAndAPINames';
import getPublications from '@salesforce/apex/MSD_CORE_PublicationService.getPublications';
import getTherapeuticAreas from '@salesforce/apex/MSD_CORE_PublicationService.getTherapeuticAreas';
import getAreasOfFocus from '@salesforce/apex/MSD_CORE_PublicationService.getAreasOfFocus';
export default class Msd_CORE_CongressPresentations extends LightningElement {
    @track areaby = '';
    @track publications = [];
    @track pageItems = [];
    @track paginationcls;
    @track isMobile = false;
    @track searchKey = '';
    @track sortby = 'Alphabetically';
    @track pageSize = 6;
    @track offset = 0;
    @track currentPage = 1;
    @track showSortLabel = false;
    @track showOpenPopup = false;
    @track selectedUrl = '';
    @track showResultCount = false;
    @track isAllResources = false;
    @track conposcls = "container position_cls";
    @track boxcls = "boxshadow_cls";
    @track contactrole = '';
    @track pagetype;
    @track pagepurpose;
    @track pagetitle;
    @track therapeuticOptions = [];
    @track focusOptions = [];
    @track selectedFocus = '';
    @track selectedFocusValues = [];
    @track isFocusOpen = false;
    @track isPlural = false;
    @track showSortBy = false;
    @track showAreaOfFocus = false;
    @track hasSearched = false;
    @track hasLoadedPublications = false;
    @track showDropdown = false;
    @track selectedThera = '';
    @track filteredTherapeuticOptions = [];

    therapeuticSearchText = '';
    selectedFocusCount = 0;
    showTheraputicLabel = false;
    theraWarningMessage = '';
    bannerimg = banner;
    siteAPINames;
    siteNames;
    domainurl = domainurl;
    allResources = ALL_RESOURCES_LABEL;
    dashboard = DASHBOARD_LABEL;
    resourceCatalog = RESOURCE_CATALOG_LABEL;
    mheedomain = MHEEDOMAIN;
    leftarrowicon = leftarrowicon;
    rightarrowicon = rightarrowicon;
    mheeDossiersSearchProductLabel = MHEEDossiersSearchProductLabel;
    mheeSelectArrow = MHEESelectArrow;
    MHEESelectArrowUp = MHEESelectArrowUp;
    openarrow = openarrow;
    mheeDiseaseSearchIcon = mheeDiseaseSearchIcon;
    searchCloseIcon = searchCloseIcon;
    closeButton = closeButton;
    publicationSearch = publicationSearch;
    publicationPeriod = publicationPeriod;
    publicationSlash = publicationSlash;
    publicationSortby = publicationSortby;
    publicationsTitle = publicationsTitle;
    publicationsHeader = publicationsHeader;
    publicationsTheraputicArea = publicationsTheraputicArea;
    publicationsResults = publicationsResults;
    publicationsOpen = publicationsOpen;
    publicationsNoResults = publicationsNoResults;
    publicationsSearchHelp = publicationsSearchHelp;
    publicationsTrySearch = publicationsTrySearch;
    publicationsCheckSearch = publicationsCheckSearch;
    publicationsLookingSearch = publicationsLookingSearch;
    publicationsPrevious = publicationsPrevious;
    publicationsNext = publicationsNext;
    publicationsLinkOpen = publicationsLinkOpen;
    publicationsLinkReviewLink = publicationsLinkReviewLink;
    publicationsContinue = publicationsContinue;
    publicationsClose = publicationsClose;
    noMatchFound = noMatchFound;
    areaOfFocus = areaOfFocus;
    item = item;
    letterS = letterS;
    selected = selected;
    zeroItemsSelected = zeroItemsSelected
    noPublications = noPublications;
    noPublicationsLastMonths = noPublicationsLastMonths;

    @wire(CurrentPageReference)
    handlePageReference() {
    }

    @wire(getAllSiteNameAndAPINames)
    handleSiteNames({ error, data }) {
        if (data) {
            this.siteAPINames = data.siteAPINames;
            this.siteNames = data.siteNames;
        } else if (error) {
            console.error('Error fetching site names:', error);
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

    connectedCallback() {
        this.checkScreenSize();
        this.showSortBy = false;
        this.showAreaOfFocus = false;

        const currentUrl = window.location.href;
        if (currentUrl.includes('all-resources')) {
            this.isAllResources = true;
            this.conposcls = "containerall position_clsall";
            this.boxcls = "boxshadow_clsall";
        }
        window.addEventListener('resize', this.checkScreenSize.bind(this));
        document.addEventListener('click', this.handleOutsideClick);
        document.addEventListener('click', this.handleDocumentClick);

        getTherapeuticAreas()
            .then((result) => {
                this.therapeuticOptions = result;
            })
            .catch((err) => console.error(err));
    }

    disconnectedCallback() {
        window.removeEventListener('resize', this.checkScreenSize.bind(this));
        document.removeEventListener('click', this.handleOutsideClick);
        document.removeEventListener('click', this.handleDocumentClick);
    }

    renderedCallback() {
        this.paginationcsschange();
    }

    loadPublications() {
        this.hasSearched = true;

        getPublications({
            therapeuticArea: this.selectedThera,
            sortBy: this.sortby,
            focusCsv: this.selectedFocusValues.join(','),
            pageSize: null,
            offset: null
        })
            .then(result => {
                console.log('result:', JSON.stringify(result));
                this.hasLoadedPublications = true;
                this.publications = result.map(pub => {
                    let style = '';
                    const bg = pub.MSD_CORE_Medical_Therapeutic_Area__r?.MSD_CORE_BG_color__c;
                    const fg = pub.MSD_CORE_Medical_Therapeutic_Area__r?.MSD_CORE_Text_color__c;
                    if (bg) style += `background-color:${bg}!important;`;
                    if (fg) style += `color:${fg}!important;`;
                    return {
                        ...pub,
                        style,
                        therapeuticName: pub.MSD_CORE_Therapeutic_Area__c || '',
                        MSD_CORE_Publication_Date__c: this.formatDate(pub.MSD_CORE_Publication_Date__c)
                    };
                });

                this.renderPage(1);
                this.showAreaOfFocus = this.focusOptions.length > 0 && this.publications.length > 0;
            })
            .catch(error => {
                console.error('loadPublications error', error);
            });
    }

    handleNavigateAllResources() {
        this.navigateToUrl(ALLRESOURCESENDPOINT, false);
    }

    checkScreenSize() {
        this.isMobile = window.innerWidth < 767;
    }

    handleTherapeuticArea(event) {
        this.selectedThera = event.target.value;
        const value = event.target.value;
        this.selectedFocus = [];
        this.selectedFocusValues = [];
        this.showResultCount = true;
        this.areaby = value || '';

        if (this.areaby.trim() == '') {
            this.showTheraputicLabel = false;
        }
        else {
            this.showTheraputicLabel = true;
        }

        if (value && value.trim() !== '') {
            this.theraWarningMessage = '';
        }

        if (this.isAllResources) {
            this.fireDataLayerEvent('filter', '', value, 'publications', 'All Resources', '/all-resources', '');
        } else {
            this.fireDataLayerEvent('filter', '', value, 'publications', 'publications', '/publications', '');
        }

        // Fetch Area of Focus options
        getAreasOfFocus({ therapeuticArea: this.selectedThera })
            .then((result) => {
                this.focusOptions = result.map(opt => ({
                    ...opt,
                    checked: false
                }));

                this.showAreaOfFocus = result.length > 0;
                this.showSortBy = true;

                this.selectedFocusCount = 0;
                this.isPlural = false;

                this.loadPublications();
            })
            .catch((err) => {
                this.selectedFocus = [];
                this.selectedFocusValues = [];

                this.showAreaOfFocus = false;
                this.showSortBy = true;
                this.loadPublications();
            });
    }

    handleFocusToggle(event) {
        const value = event.target.value;
        const checked = event.target.checked;
        this.fireDataLayerEvent('filter', '', value, 'publications', 'All Resources', '/all-resources', '');
        this.focusOptions = this.focusOptions.map(opt =>
            opt.value === value ? { ...opt, checked } : opt
        );

        const selected = this.focusOptions.filter(opt => opt.checked);
        this.selectedFocus = selected.map(opt => opt.value);

        //Add this line to ensure focusCsv is populated correctly
        this.selectedFocusValues = this.selectedFocus;

        this.selectedFocusCount = selected.length;
        this.isPlural = this.selectedFocusCount > 1;

        this.loadPublications();
        this.showResultCount = true;
    }

    handleSortBy(event) {
        const value = event.target.value;
        this.sortby = value || '';
        this.showResultCount = true;

        if (this.sortby.trim() == '' || this.searchKey.trim() == 'Sort by') {
            this.showSortLabel = false;
        }
        else {
            this.showSortLabel = true;
        }

        if (this.isAllResources) {
            this.fireDataLayerEvent('sort', '', value, 'publications', 'All Resources', '/all-resources', '');
        } else {
            this.fireDataLayerEvent('sort', '', value, 'publications', 'publications', '/publications', '');
        }

        this.loadPublications();
    }

    handleOpen(event) {
        this.selectedUrl = event.currentTarget.dataset.url;
        console.log('data-url in dataset:', event.currentTarget.dataset.url);

        let conname = event.currentTarget.dataset.name;
        if (this.isAllResources) {
            this.fireDataLayerEvent('button', '', 'open', 'publications', 'All Resources', '/all-resources', conname);
        } else {
            this.fireDataLayerEvent('button', '', 'open', 'publications', 'publications', '/publications', conname);
        }
        this.showOpenPopup = true;
    }

    handleClosePopupModal(event) {
        const btnname = event.currentTarget.dataset.name;
        this.fireDataLayerEvent('button', '', btnname, 'publications', 'publications', '/publications', '');
        this.showOpenPopup = false;
        this.selectedUrl = '';
    }

    handleContinue() {
        this.fireDataLayerEvent('button', '', 'continue', 'publications', 'publications', '/publications', '');
        console.log('this.selectedUrl outside :: ' + this.selectedUrl);
        if (this.selectedUrl) {
            console.log('this.selectedUrl inside:: ' + this.selectedUrl);
            window.open(this.selectedUrl, '_blank');
            this.showOpenPopup = false;
        }
    }

    get showNoResult() { return this.hasSearched && this.publications && this.publications.length === 0; }
    get resultCount() { return this.publications.length; }
    get isAreaOfFocusSelected() { return this.selectedFocusValues && this.selectedFocusValues.length > 0; }
    get firstPage() { return this.currentPage == 1; }
    get lastpage() { return this.currentPage == this.totalPages; }
    get totalItems() { return this.publications.length; }
    get totalPages() { return Math.ceil(this.totalItems / this.pageSize); }
    get showPagination() { return this.totalPages > 1 ? true : false; }
    get isDesktop() { return !this.isMobile; }
    get selectedFocusCount() { return this.selectedFocusValues.length; }
    get resultTitle() {
        const count = this.resultCount;
        const focusSelected = this.isAreaOfFocusSelected;
        const thera = this.selectedThera;

        if (count === 0) return focusSelected || !thera ? '0 results' : `0 results in ${thera}`;
        if (count === 1) return focusSelected || !thera ? '1 result' : `1 result in ${thera}`;
        return focusSelected || !thera ? `${count} results` : `${count} results in ${thera}`;
    }

    get filteredTherapeuticOptions() {
        const key = this.searchKey?.toLowerCase() || '';
        return this.therapeuticOptions.filter(opt =>
            opt.label.toLowerCase().includes(key)
        );
    }

    get boxInlineStyle() {
        if (this.showNoResult || !this.hasLoadedPublications) {
            return this.isMobile ? 'min-height:651px;' : 'min-height:800px;';
        }
        return 'height:auto;';
    }

    get theraSelectClass() {
        return this.theraWarningMessage
            ? 'cbox cbox-therupetic input cbox-error'
            : 'cbox cbox-therupetic input';
    }

    get select2Class() {
        return this.theraWarningMessage ? 'select2 select2-error' : 'select2';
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

    get sortByOptions() {
        return [
            { label: 'Newest to oldest', value: 'Newest to oldest' },
            { label: 'Oldest to newest', value: 'Oldest to newest' },
            { label: 'Alphabetically A to Z', value: 'Alphabetically A to Z' },
            { label: 'Alphabetically Z to A', value: 'Alphabetically Z to A' },
        ];
    }

    get selectedTheraLabel() {
        const match = this.therapeuticOptions.find(opt => opt.value === this.selectedThera);
        if (!match) {
            return '';
        }
        // Remove anything in parentheses at the end, e.g. "Diabetes (0)" -> "Diabetes"
        return match.label.replace(/\s*\(\d+\)\s*$/, '').trim();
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
        this.pageItems = this.publications.slice(startIndex, endIndex);
        this.currentPage = pageNumber;
    }

    paginationcsschange() {
        if (this.totalPages > 2) {
            this.paginationcls = 'pagination';
        } else {
            this.paginationcls = 'pagination1';
        }
    }

    toggleFocusDropdown(event) {
        event.stopPropagation();
        this.isFocusOpen = !this.isFocusOpen;
        event.currentTarget.focus();
    }

    stopEventBubble(event) {
        event.stopPropagation();
    }

    formatDate(dateStr) {
        if (!dateStr) return '';
        const date = new Date(dateStr);
        const options = { year: 'numeric', month: 'long', day: 'numeric' };
        return date.toLocaleDateString('en-US', options);
    }

    navigateToUrl(endpoint, openInNewTab) {
        const url = endpoint.startsWith(httpProtocol) ? endpoint : `${this.mheedomain}${endpoint}`;

        if (openInNewTab) {
            const a = document.createElement('a');
            a.href = url;
            a.target = '_blank';
            a.rel = 'noopener noreferrer';
            a.click();
        } else {
            window.location.href = url;
        }
    }

    // Analytics Events
    fireDataLayerEvent(category, action, label, module, linkedtext, linkedurl, contentname) {

        if (this.isAllResources) {
            this.pagetype = 'all resources';
            this.pagepurpose = 'all resources';
            this.pagetitle = 'all resources';
        } else {
            this.pagetype = 'publications';
            this.pagepurpose = 'publications';
            this.pagetitle = 'publications';
        }

        this.dispatchEvent(new CustomEvent('datalayereventmodule', {

            detail: {
                data_design_category: category,
                data_design_action: action,
                data_design_label: label,
                data_design_module: module,
                page_type: this.pagetype,
                page_purpose: this.pagepurpose,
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
                page_title: this.pagetitle,
            },
            bubbles: true,
            composed: true
        }));
    }

    toggleTherapeuticDropdown() {
        this.showDropdown = !this.showDropdown;
    }

    handleTherapeuticInput(event) {
        this.therapeuticSearchText = event.target.value;
        this.showDropdown = true;
        const input = this.therapeuticSearchText?.trim().toLowerCase();

        if (!input) {
            // Reset to page load state
            getTherapeuticAreas()
                .then((result) => {
                    this.therapeuticOptions = result;
                })
                .catch((err) => console.error(err));
            this.filteredTherapeuticOptions = [...this.therapeuticOptions];

            // Set flags to trigger correct height and UI state
            this.showSortBy = false;
            this.showAreaOfFocus = false;
            this.showResultCount = false;
            this.pageItems = [];
            this.showDropdown = false;
            this.hasSearched = false;
            this.publications.length = 0;
            this.showTheraputicLabel = false;

            return;
        }

        // If user types something, filter the options
        this.filteredTherapeuticOptions = this.therapeuticOptions.filter(opt =>
            opt.label.toLowerCase().includes(input)
        );

        // Assume results are being attempted to load
        this.hasLoadedPublications = true;
    }
    
    handleTherapeuticClick() {
        // this.therapeuticSearchText = ''; // Clear previous value
        // this.filteredTherapeuticOptions = [...this.therapeuticOptions]; // Show all options
        // this.showDropdown = true;
        // this.showTheraputicLabel = true;
    }



    handleTherapeuticSelect(event) {
        const selectedValue = event.currentTarget.dataset.value;
        this.selectedTherapeuticValue = selectedValue;

        const selectedOption = this.therapeuticOptions.find(opt => opt.value === selectedValue);
        this.therapeuticSearchText = selectedOption ? selectedOption.label : '';

        this.showDropdown = false;
        // Trigger value change logic
        this.handleTherapeuticArea({ target: { value: selectedValue } });
    }

    validateTherapeuticInput() {
        if (!this.therapeuticSearchText || this.therapeuticSearchText.trim() === '') {
            this.theraWarningMessage = 'Please select a therapeutic area.';
            this.showResultCount = false;
            this.pageItems = false;
            this.showTheraputicLabel = false;
        } else {
            this.theraWarningMessage = '';
        }
    }


    handleOutsideClick = (event) => {
        const dropdown = this.template.querySelector('.search-container');
        if (dropdown && !dropdown.contains(event.target)) {
            this.showDropdown = false;

            // If input is empty and no selection was made, reset state
            if (!this.therapeuticSearchText || this.therapeuticSearchText.trim() === '') {
                this.selectedThera = '';
                this.pageItems = [];
                this.publications = [];
                this.showResultCount = false;
                this.showAreaOfFocus = false;
                this.showSortBy = false;
                this.hasSearched = false;
                this.hasLoadedPublications = false;
            }
        }
    };

    handleDocumentClick = (event) => {
        const dropdown = this.template.querySelector('.select3');
        if (dropdown && !dropdown.contains(event.target)) {
            this.isFocusOpen = false;
        }
    }

    handleDropdown(event) {
        event.preventDefault();
        event.stopPropagation();
        const evt = event.currentTarget;
        evt.classList.toggle('slds-is-open');
    }
}