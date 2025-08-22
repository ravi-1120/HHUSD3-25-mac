import { LightningElement, track, wire } from 'lwc';
import banner from '@salesforce/resourceUrl/PurpleBanner';

import Dashboard from '@salesforce/label/c.MSD_CORE_MIRDashboard';
import rcatalog from '@salesforce/label/c.MSD_CORE_MIRResource';
import mInformation from '@salesforce/label/c.MSD_CORE_Medical_information';
import sInformation from '@salesforce/label/c.MSD_CORE_MIRSinformation';
import MIRlabel from '@salesforce/label/c.MSD_CORE_MIR_label';
import SNotice from '@salesforce/label/c.MSD_CORE_MIR_Search_Notice';
import contactinfo from '@salesforce/label/c.MSD_CORE_Contact_Info';
import mnscphone from '@salesforce/label/c.MSD_CORE_Contact_Info';
import fdaURL from '@salesforce/label/c.MSD_CORE_MIR_fdaurl';
import searchlabel from '@salesforce/label/c.MSD_CORE_MIR_searchlabel';
import searchproduct from '@salesforce/label/c.MSD_CORE_Search_Product';
import keyword from '@salesforce/label/c.MSD_CORE_MIR_Keywords';
import search from '@salesforce/label/c.MSD_CORE_MIR_Search';
import medicalguide from '@salesforce/label/c.MSD_CORE_MIR_mguide';

import showMIRTest from '@salesforce/label/c.MSD_CORE_ShowMIRTest';

// import 
import documentimage from '@salesforce/resourceUrl/MSD_CORE_MIR_Document';
import closeicon from '@salesforce/resourceUrl/MSD_CORE_MIR_CloseIcon';
import closeButton from '@salesforce/resourceUrl/MSD_CORE_Secondary_Close';
import successModal from '@salesforce/resourceUrl/MSD_CORE_MircaseSuccessModal';
import getProductList from '@salesforce/apex/MSD_CORE_MHEEProductList.getProductList';
import getProductFormList from '@salesforce/apex/MSD_CORE_MHEEProductList.getProductFormDetails';
import searchMedcomms from '@salesforce/apex/MSD_CORE_MIRSearchController.searchMedcomms';
import submitUncodedCase from '@salesforce/apex/MSD_CORE_MIRSearchController.submitUncodedCase';
import openDocument from '@salesforce/apex/MSD_CORE_MIRSearchController.openDocument';
import generateCoverLetter from '@salesforce/apex/MSD_CORE_MIRSearchController.generateCoverLetter';
import leftarrowicon from '@salesforce/resourceUrl/leftarrowicon';
import rightarrowicon from '@salesforce/resourceUrl/rightarrowicon';
import mheedomain from '@salesforce/label/c.MSD_CORE_MHEE_Domain_URL';
import USER_ID from "@salesforce/user/Id";
import getContactRole from '@salesforce/apex/MSD_CORE_ProductList.getContactRole';

export default class MSD_CORE_MFRMedicalInformationDropdown extends LightningElement {
    bannerimg = banner;
    docimg = documentimage;
    closeicon = closeicon;
    closeButton = closeButton;
    successModal = successModal;
    @track showModal = false;
    @track showMirCaseSuccessModal = false;
    @track requestText = '';
    @track filteredProducts = [];
    @track filteredProductsinModal = [];
    @track showDropdown = false;
    @track showDropdowninModal = false;
    @track selectedProduct = '';
    @track selectedProductinModal = '';
    @track selectedProductGenericName = '';
    @track productFullName;
    @track keywords = '';
    @track productError = '';
    @track productErrorinModal = '';
    @track keywordError = '';
    @track requestError = '';
    allProducts = [];
    allProductsinModal = [];
    allDocuments = [];
    @track issearchResultEsixt = false;
    @track noResultsfound = false;
    @track isdocumentsExit = false;
    @track viewportWidth;
    @track isMobile410pxD = false;
    @track isMobile343pxD = false;
    @track showProductLabel = false;
    @track showProductLabelinModel = false;
    @track showTextareaLabelinModel = false;
    @track showKeywordLabel = false;
    @track resultCount = 0;
    @track currentPageResultCount = 0;
    @track results = [];
    @track pageItems = [];
    @track currentPage = 1;
    @track itemsPerPage = 6;
    @track selectedProductCode;
    @track selectedProductCodeinModal;
    @track contactrole = '';
    leftarrowicon = leftarrowicon;
    rightarrowicon = rightarrowicon;
    mheedomain = mheedomain;
    allResourcesurl;
    inpKeyWord;
    stopWords = ["a", "an", "the", "and", "of", "or", "but", "for", "nor", "so", "yet", "of", "off", "on", "onto", "out", "from", "in", "by", "at", "if", "to"];
    forbiddenPattern = /[!@#\$%\^\&\*\(\)\+=\._,:"';™©®]/;
    codedCaseResponse = '';

    get showMIRTestResult() {
        return showMIRTest.toLowerCase() === 'true';
    }


    @wire(getProductList)
    wiredProducts({ error, data }) {
        if (data) {
            this.allProducts = [...data];
            this.allProducts = this.allProducts.sort((a, b) => {
                const nameA = (a.Product_Name__c || '').trim().toLowerCase();
                const nameB = (b.Product_Name__c || '').trim().toLowerCase();

                if (nameA < nameB) return -1;
                if (nameA > nameB) return 1;
                return 0;
            });
            this.allProductsinModal = [...this.allProducts];
            this.filteredProducts = [...this.allProducts];
            this.filteredProductsinModal = [...this.allProducts];
        } else if (error) {
            console.error('Error fetching product list', error);
        }
    }

    connectedCallback() {
        //this.fireOnLoadEvent();
        this.allResourcesurl = this.mheedomain + '/all-resources';
        this.viewportWidth = window.innerWidth;
        document.addEventListener('keydown', this.handleKeyPress.bind(this));
        // Create a new ResizeObserver
        this.resizeObserver = new ResizeObserver(() => {
            this.viewportWidth = window.innerWidth;
            console.log('Viewport resized, new width: ', this.viewportWidth);
            if (parseInt(this.viewportWidth, 10) <= 425) {
                this.isMobile410pxD = true;
            } else {
                this.isMobile410pxD = false;
            }
            if (parseInt(this.viewportWidth, 10) <= 343) {
                this.isMobile343pxD = true;
            } else {
                this.isMobile343pxD = false;
            }
        });
        // Observe the body or another element if necessary
        this.resizeObserver.observe(document.body);
        window.addEventListener('click', this.closeDropdown);
    }

    handleKeyPress(event) {
        if (event.key === 'Enter') {
            this.handleSearch(event);
        }
    }

    closeDropdown = (event) => {
        const targetElement = this.template.querySelector('.slds-is-open');
        if (targetElement && !targetElement.contains(event.target)) {
            targetElement.classList.remove('slds-is-open');
        }
    }

    disconnectedCallback() {
        if (this.resizeObserver) {
            this.resizeObserver.disconnect();
        }
        window.removeEventListener('click', this.closeDropdown);
    }

    openModal() {
        this.showModal = true;
        document.body.classList.add('no-scroll');
        this.fireDataLayerEvent('link', '', 'medical information request', '', 'mir', '/mir', '', '');
    }

    closeModal(event) {
        this.showModal = false;
        this.resetForm();
        this.showTextareaLabelinModel = false;
        this.showProductLabelinModel = false;

        if (event && event.type === 'click') {
            this.fireDataLayerEvent('button', '', 'cross', '', 'mir', '/mir', '', '');
        }
       
        document.body.classList.remove('no-scroll');
    }

    closeMirCaseModal() {
        this.showMirCaseSuccessModal = false;
    }

    goToDashboard() {
        this.showMirCaseSuccessModal = false;
        window.location.href = this.mheedomain;
    }

    resetForm() {
        this.selectedProductinModal = '';
        this.requestText = '';
        this.requestError = '';
        this.productErrorinModal = '';
    }

    handleRequestInput(event) {
        this.requestText = event.target.value;
        this.showTextareaLabelinModel = true;
        event.target.placeholder = '';
        if (!this.selectedProductinModal) {
            this.productErrorinModal = 'Please select a product.';
        } else {
            this.productErrorinModal = false;
        }
        if (this.requestText.length >= 10) {
            this.requestError = '';
            this.showTextareaLabelinModel = true;
        }
    }
    setplaceholder(event) {
        if (event.target.value === '' || event.target.value === undefined) {
            event.target.placeholder = 'Enter your question or request';
            this.showTextareaLabelinModel = false;
        }
    }
    handleSubmit() {
        let isValid = true;
        this.productErrorinModal = '';
        this.codedCaseResponse = '';
        this.requestError = '';
        this.fireDataLayerEvent('button', '', 'submit', "Medical Information Request", 'mir', '/mir', this.requestText, this.selectedProductinModal);
        if (!this.selectedProductinModal) {
            this.productErrorinModal = 'Please select a product.';
            isValid = false;
        }
        if (!this.requestText || this.requestText.length < 10) {
            this.requestError = 'Please enter a question or request.';
            isValid = false;
        }
        if (isValid) {
            submitUncodedCase({ productCode: this.selectedProductCodeinModal, requestQuestion: this.requestText }).then(result => {
                console.log('137', result);
                this.showMirCaseSuccessModal = true;
                this.codedCaseResponse = result;
                this.selectedProductinModal = '';
                this.closeModal();
            }).catch(error => {
                this.showMirCaseSuccessModal = false;
                console.log('139', JSON.stringify(error));
            });
        }
    }

    handleProductSearch(event) {
        this.selectedProduct = event.target.value;
        console.log('199', this.selectedProduct);
        const searchTerm = event.target.value.toLowerCase();
        this.filteredProducts = this.allProducts.filter((product) =>
            product.Product_Name__c.toLowerCase().includes(searchTerm)
        );
    }

    dashclick() {
        this.fireDataLayerEvent('top_nav_breadcrumb', '', 'dashboard', 'navigation', 'mir', '/mir', '', '');
    }

    resourceclick() {
        this.fireDataLayerEvent('top_nav_breadcrumb', '', 'resource catalog', 'navigation', 'mir', '/mir', '', '');
    }

    contactclick() {
        this.fireDataLayerEvent('link', '', '1-800-672-6372', "", 'mir', '/mir', '', '');
    }

    contactclick1() {
        this.fireDataLayerEvent('link', '', '1-800-FDA-1088', "", 'mir', '/mir', '', '');
    }

    linkclick() {
        this.fireDataLayerEvent('link', '', 'http://www.fda.gov/medwatch', "", 'mir', '/mir', '', '');
    }
    pdflinkclick(event) {
        let pdfname = event.currentTarget.dataset.record;
        let productName = event.currentTarget.dataset.productname;
        let pdflabel;
        let linkurl = event.currentTarget.dataset.href;
        let linktext = event.currentTarget.dataset.record;

        if (pdfname == "Prescribing Information") {
            pdflabel = "pi.pdf";
        } else if (pdfname == "Medication guide") {
            pdflabel = "mg.pdf";
        } else {
            pdflabel = "ppi.pdf";
        }

        this.fireDataLayerEvent('link', '', pdflabel, "Medical Information Request", linktext, linkurl, pdfname, productName)
    }

    linkclick1() {
        this.fireDataLayerEvent('link', '', 'https://www.msdprivacy.com/', "", 'mir', '/mir', '', '');
    }
    poplinkclick() {
        this.fireDataLayerEvent('link', '', 'https://www.msdprivacy.com/', "", 'mir', '/mir', '', '');
    }
    handleProductSearchinModal(event) {
        const searchTerm = event.target.value.toLowerCase();
        this.selectedProductinModal = event.target.value;
        this.filteredProductsinModal = this.allProductsinModal.filter((product) =>
            product.Product_Name__c.toLowerCase().includes(searchTerm)
        );
    }

    handleKeywordChange(event) {
        this.keywords = event.target.value;
        if (!this.selectedProduct) {
            this.productError = 'Please select a product.';
        } else {
            this.productError = false;
        }
        const keywordArray = this.keywords.trim().split(' ').filter(Boolean);
        if (keywordArray.length >= 2) {
            this.keywordError = '';
        }
        if (this.keywords === undefined) {
            this.showKeywordLabel = false;
        } else {
            this.showKeywordLabel = true;
        }
    }
    get productClass() {
        return this.productError ? 'slds-input_faux slds-combobox__input product-input elig-placeholder widthset combo elig-org input-txt validate error-border' : 'slds-input_faux slds-combobox__input product-input elig-placeholder widthset combo elig-org input-txt validate';
    }

    get productClassinModal() {
        return this.productErrorinModal ? 'slds-input_faux slds-combobox__input product-input elig-placeholder widthset combo elig-org input-txt validate error-border' : 'slds-input_faux slds-combobox__input product-input elig-placeholder widthset combo elig-org input-txt validate';
    }

    get keywordClass() {
        return this.keywordError ? 'keyword-input error-border' : 'keyword-input';
    }

    get requestClassinModal() {
        return this.requestError ? 'error-border' : '';
    }

    handleSearch() {
        this.fireDataLayerEvent('search', '', this.keywords, "Medical Information Request", 'mir', '/mir', '', this.selectedProductGenericName);
        let isValid = true;
        this.productError = '';
        this.keywordError = '';
        this.results = [];
        this.resultCount = 0;

        console.log('254', this.selectedProduct);
        if (!this.selectedProduct) {
            this.productError = 'Please select a product.';
            isValid = false;
        }

        const keywordArray = this.keywords.trim().split(' ').filter(Boolean);
        console.log('259', keywordArray.length);
        if (keywordArray.length < 2) {
            this.keywordError = 'Please enter 2 unique search terms. Articles and conjunctions (such as "and" or "the") are not considered unique terms.';
            isValid = false;
            return;
        }

        isValid = this.validateKeyword(this.keywords);
        console.log('263', isValid);

        if (isValid) {
            console.log('Search initiated with:', this.selectedProductCode, this.keywords);

            /*if(this.keywords === 'lung cancer'){
                this.resultCount = 8;
                this.pageItems = [{"id":"LC-001","title":"Lung Cancer - Diagnosis & Treatment","uri":"/docs/lung-cancer-diagnosis.pdf","document_number__v":"DOC-LC-001"},{"id":"LC-002","title":"Lung Cancer Stages & Symptoms","uri":"/docs/lung-cancer-stages.pdf","document_number__v":"DOC-LC-002"},{"id":"LC-003","title":"Advancements in Lung Cancer Research","uri":"/docs/lung-cancer-research.pdf","document_number__v":"DOC-LC-003"},{"id":"LC-004","title":"Lung Cancer Risk Factors","uri":"/docs/lung-cancer-risks.pdf","document_number__v":"DOC-LC-004"},{"id":"LC-005","title":"Lung Cancer Treatment Options","uri":"/docs/lung-cancer-treatment.pdf","document_number__v":"DOC-LC-005"},{"id":"LC-006","title":"Managing Side Effects of Lung Cancer Therapy","uri":"/docs/lung-cancer-side-effects.pdf","document_number__v":"DOC-LC-006"},{"id":"LC-007","title":"Early Detection Strategies for Lung Cancer","uri":"/docs/lung-cancer-early-detection.pdf","document_number__v":"DOC-LC-007"},{"id":"LC-008","title":"Survival Rates & Prognosis of Lung Cancer","uri":"/docs/lung-cancer-survival.pdf","document_number__v":"DOC-LC-008"}];
                this.renderPage(1);
                this.resetForm();
            }
            else{
                this.pageItems = [];
                this.issearchResultEsixt = false;
                this.noResultsfound = true;
                this.resetForm();
            }
            else {*/
            searchMedcomms({ productName: this.selectedProductCode, keyword: this.keywords }).then(result => {
                console.log('242', result);
                let response = JSON.parse(result);

                if (result !== null && response?.hits?.hits?.length > 0) {
                    console.log('243', result, JSON.stringify(result));
                    console.log('response?.hits?.hits?.length; :::::' + response?.hits?.hits?.length);
                    const allItems = response?.hits?.hits || [];
                    const externalItems = allItems.filter(item => !item._source.external_medical_affairs_portal__c)
                        .sort((a, b) => b._score - a._score) // optional: sort by score
                        .slice(0, 3); // keep only top 3
                    const nonExternalItems = allItems.filter(item => item._source.external_medical_affairs_portal__c);

                    this.pageItems = [...externalItems, ...nonExternalItems].slice(0, 9);

                    this.resultCount = this.pageItems.length;

                    this.renderPage(1);
                    this.resetForm();
                }
                else {
                    this.issearchResultEsixt = false;
                    this.noResultsfound = true;
                    this.resetForm();
                }
            }).catch(error => {
                console.log('132', JSON.stringify(error));
            });
            //}
        }
    }
    validateKeyword(keyword) {
        const inpKeyWord = keyword.split(" ");
        const hasStopWord = inpKeyWord.some(word => this.stopWords.includes(word));
        if (this.forbiddenPattern.test(keyword)) {
            this.keywordError = 'Special Characters are not allowed';
            return false;
        } else if (hasStopWord) {
            this.keywordError = 'Articles and conjunctions (such as, "and" or "the") are not considered as unique terms';
            return false;
        } else {
            this.keywordError = '';
            return true;
        }
    }
    get firstPage() { return this.currentPage == 1; }
    get lastPage() { return this.currentPage == this.totalPages(); }
    totalPages() {
        return Math.ceil(this.resultCount / this.itemsPerPage);
    }
    get pageArray() {
        const jsonArray = Array.from({ length: this.totalPages() }, (_, index) => {
            const number = index + 1;
            return {
                number: number,
                css: number === this.currentPage ? `pagination-button2` : `pagination-button3`,
                text: number === this.currentPage ? `button-text3` : `button-text2`
            };
        });
        return jsonArray;
    }
    get showPagination() {
        return this.totalPages() > 1 ? true : false;
    }
    goToPage(event) {
        console.log('254', event.currentTarget.dataset.pagenumber);
        let pageNumber = parseInt(event.currentTarget.dataset.pagenumber);
        console.log('254', pageNumber, this.totalPages(), '-->', pageNumber >= 1 && pageNumber <= this.totalPages())
        if (pageNumber >= 1 && pageNumber <= this.totalPages()) {
            this.renderPage(pageNumber);
        }
    }

    goToNextPage() {
        if (this.currentPage < this.totalPages()) {
            this.renderPage(this.currentPage + 1);
        }
    }

    goToPreviousPage() {
        if (this.currentPage > 1) {
            this.renderPage(this.currentPage - 1);
        }
    }

    renderPage(pageNumber) {
        // Calculate the start and end index for slicing the resources array
        const startIndex = (pageNumber - 1) * this.itemsPerPage;
        const endIndex = Math.min(startIndex + this.itemsPerPage, this.resultCount);
        // Get the items for the current page        
        this.results = this.pageItems.slice(startIndex, endIndex);
        this.issearchResultEsixt = true;
        this.isdocumentsExit = true;
        this.noResultsfound = false;
        // this.results.forEach((data)=>{
        //     console.log('306', data?._source?.product_code[0]);
        // });  
        this.currentPageResultCount = this.results.length;
        // Update the current page
        this.currentPage = pageNumber;
    }

    get pageRangeText() {
        const startIndex = (this.currentPage - 1) * this.itemsPerPage + 1;
        const endIndex = Math.min(this.currentPage * this.itemsPerPage, this.resultCount);
        return `${startIndex}-${endIndex} of ${this.resultCount} results`;
    }

    handleOpen(event) {
        let titlename = event.currentTarget.dataset.title;
        titlename = titlename.replace(/[\r\n]+/g, ' ').trim();
        console.log('224', 'Product', this.selectedProductCode, 'question', this.keywords, 'URI', event.target.dataset.uri, '---> Doc Numbr -->', event.target.dataset.docnum);
        const docnum = event.target.dataset.docnum;
        const docid = event.target.dataset.docid;
        const majorver = event.target.dataset.majorver;
        const minorver = event.target.dataset.minorver;

        this.fireDataLayerEvent('button', '', 'open', "Medical Information Request", 'mir', '/mir', titlename, this.selectedProductGenericName);

        generateCoverLetter({ productCode: this.selectedProductCode, requestQuestion: this.keywords, uri: event.target.dataset.uri, docnum: event.target.dataset.docnum, docid: event.target.dataset.docid }).then(result => {
            console.log('137', result);
            var contentList = result.split('~~~~~');

            this.openSelectedDocument(contentList[1], docnum, docid, majorver, minorver, contentList[0]);
        }).catch(error => {
            this.showMirCaseSuccessModal = false;
            console.log('139', JSON.stringify(error));
        });
    }

    openSelectedDocument(uri, docnum, docid, majorver, minorver, contentDocumentId) {
        this.codedCaseResponse = '';

        openDocument({ productCode: this.selectedProductCode, requestQuestion: this.keywords, uri: uri, docnum: docnum, docid: docid, majorver: majorver, minorver: minorver, contentDocumentId: contentDocumentId }).then(result => {
            console.log('137', result);
            //this.showMirCaseSuccessModal = true;
            if (result.documentURL.indexOf('https://') == 0) {
                window.open(result.documentURL);
                this.codedCaseResponse = result.codedCaseResponse;
            }
            else {
                console.log(result.documentURL);
            }

            this.closeModal();
        }).catch(error => {
            this.showMirCaseSuccessModal = false;
            console.log('139', JSON.stringify(error));
        });
    }

    handleFocusOut() {
        console.log('332')
        this.handleDefaults();
    }

    handleDefaults() {
        let dropdownitems = this.template.querySelectorAll('.slds-dropdown-trigger');
        console.log('333 called');
        dropdownitems.forEach((el) => {
            el.classList.remove('slds-is-open');
        });
    }
    handleDefaultsinModal() {
        let dropdownitems = this.template.querySelectorAll('.slds-dropdown-trigger');
        dropdownitems.forEach((el) => {
            el.classList.remove('slds-is-open');
        });
    }
    handleDropdown(event) {
        event.preventDefault();
        event.stopPropagation();
        const evt = event.currentTarget;
        evt.classList.toggle('slds-is-open');
    }
    handleDropdowninModal(event) {
        event.preventDefault();
        event.stopPropagation();
        const evt = event.currentTarget;
        evt.classList.toggle('slds-is-open');
    }
    handleOrg(event) {
        const inputElement = this.template.querySelector('[data-id="Product"]');
        if (inputElement) {
            inputElement.value = event.currentTarget.attributes.value.value;
        }
    }
    handleProductSelection(event) {
        this.selectedProductCode = event.currentTarget.dataset.id;
        this.selectedProductGenericName = event.currentTarget.dataset.productName;
        
        let productId = event.currentTarget.dataset.productId;
        
        if (productId !== undefined) {
            getProductFormList({ productId: productId }).then(result => {
                this.isdocumentsExit = true;
                this.allDocuments = result;
            }).catch(error => {
                console.log('362', JSON.stringify(error));
            });
        }
        this.selectedProduct = event.currentTarget.attributes.value.value;
        this.fireDataLayerEvent('filter', '', this.selectedProduct, "Medical Information Request", 'mir', '/mir', '', this.selectedProductGenericName);
        this.productFullName = this.selectedProduct + ' ' + this.selectedProductGenericName;
        
        this.issearchResultEsixt = false;
        this.showKeywordLabel = false;
        this.noResultsfound = false;

        if (this.selectedProduct !== '' && this.selectedProduct !== undefined) {
            this.productError = false;
            this.showProductLabel = true;
        } else {
            this.productError = 'Please select a product.';
            this.showProductLabel = false;
        }

        this.template.querySelector('.keyword-input').forEach(f => {
            f.value = '';
        });
    }

    onProductClick(event) {
        this.fireDataLayerEvent('product', '', 'product', "Medical Information Request", 'mir', '/mir', '', '');
        this.showProductLabel = true;
        event.target.placeholder = '';
    }
    onKeywordClick(event) {
        this.fireDataLayerEvent('keywords', '', 'keywords', "Medical Information Request", 'mir', '/mir', '', '');
        this.showKeywordLabel = true;
        event.target.placeholder = '';
    }

    onProductClickinModal(event) {
        this.fireDataLayerEvent('product', '', 'product', "Medical Information Request", 'mir', '/mir', '', '');
        this.showProductLabelinModel = true;
        event.target.placeholder = '';
    }

    handleProductSelectioninModal(event) {
        this.selectedProductinModal = event.currentTarget.attributes.value.value;
        this.selectedProductCodeinModal = event.currentTarget.dataset.id;
        this.fireDataLayerEvent('filter', '', this.selectedProductinModal, "Medical Information Request", 'mir', '/mir', '', this.selectedProductinModal);
        if (this.selectedProductinModal) {
            this.productErrorinModal = false;
        }
        if (this.selectedProductCodeinModal != '' && this.selectedProductCodeinModal != undefined) {
            this.showProductLabelinModel = true;
        } else {
            this.showProductLabelinModel = false;
        }
    }

    @wire(getContactRole, { userId: USER_ID })
    wiredgetContactRole(value) {
        console.log({ value });
        const { data, error } = value;
        if (data) {

            this.contactrole = data;

        }
        else {
            this.contactrole = '';

        }
        if (error) {
            console.log({ error });
        }

        this.fireOnLoadEvent();
    }


    // Analytics Events
    fireDataLayerEvent(category, action, label, module, linkedtext, linkedurl, contentname, productname) {
        this.dispatchEvent(new CustomEvent('datalayereventmodule', {

            detail: {
                data_design_category: category,
                data_design_action: action,
                data_design_label: label,
                data_design_module: module,
                page_type: 'mir',
                page_purpose: 'mir',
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
                page_localproductname: productname,
                sfmc_id: USER_ID,
                sfmc_audience: this.contactrole,
                page_url: location.href,
                page_title: 'mir',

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
                page_title: 'MIR',
            },
            bubbles: true,
            composed: true
        }));
    } //  <!-- Mukesh -->
}