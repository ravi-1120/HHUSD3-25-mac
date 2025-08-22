import { LightningElement, wire, track } from 'lwc';
import { CurrentPageReference } from 'lightning/navigation';
import isguest from '@salesforce/user/isGuest';
import LearnMoreWorkingRemoteImage from '@salesforce/resourceUrl/LearnMoreWorkingRemoteImage';
import LearnMoreRelentlessImage from '@salesforce/resourceUrl/LearnMoreRelentlessImage';
import LearnMoreBackgroundGreenIcon from '@salesforce/resourceUrl/LearnMoreBackgroundGreenIcon';
import LearnMoreUserIcon from '@salesforce/resourceUrl/LearnMoreUserIcon';
import LearnMoreDesktopIcon from '@salesforce/resourceUrl/LearnMoreDesktopIcon';
import LearnMoreInfoIcon from '@salesforce/resourceUrl/LearnMoreInfoIcon';
import LearnMorePlusIcon from '@salesforce/resourceUrl/LearnMorePlusIcon';
import LearnMoreMinusIcon from '@salesforce/resourceUrl/LearnMoreMinusIcon';  
import domainurl from '@salesforce/label/c.MSD_CORE_Domain_URL';  
import MSD_CORE_MHEE_Domain_URL from '@salesforce/label/c.MSD_CORE_MHEE_Domain_URL';
//labels   
import MSD_Core_MHEE_Learnmorehead from '@salesforce/label/c.MSD_Core_MHEE_Learnmorehead';
import Mheepipelineimg from '@salesforce/resourceUrl/Mheepipelineimg';   
import Mheepersonalisedimg from '@salesforce/resourceUrl/Mheepersonalisedimg';  
import Mheerequestinfo from '@salesforce/resourceUrl/Mheerequestinfo';
import Mheeprupplusimg from '@salesforce/resourceUrl/Mheeprupplusimg';
import Mheepurpminusimg from '@salesforce/resourceUrl/Mheepurpminusimg';
import MSD_CORE_MHEE_LOGIN	 from '@salesforce/label/c.MSD_CORE_MHEE_LOGIN';
import MSD_CORE_MHEE_LEARN_MORE	from '@salesforce/label/c.MSD_CORE_MHEE_LEARN_MORE';
import MSD_CORE_MHEE_DESCRIPTION from '@salesforce/label/c.MSD_CORE_MHEE_DESCRIPTION';
import MSD_CORE_MHEE_SLASH from '@salesforce/label/c.MSD_CORE_MHEE_SLASH';
import MSD_CORE_MHEE_DESCRIPTION1 from '@salesforce/label/c.MSD_CORE_MHEE_DESCRIPTION1';
import MSD_CORE_MHEE_SIGNUP from '@salesforce/label/c.MSD_CORE_MHEE_SIGNUP';
import MSD_CORE_MHEE_TILE1 from '@salesforce/label/c.MSD_CORE_MHEE_TILE1';
import MSD_CORE_MHEE_TILE1_DESCR from '@salesforce/label/c.MSD_CORE_MHEE_TILE1_DESCR';
import MSD_CORE_MHEE_TILE2 from '@salesforce/label/c.MSD_CORE_MHEE_TILE2';
import MSD_CORE_MHEE_TILE2_DESC1 from '@salesforce/label/c.MSD_CORE_MHEE_TILE2_DESC1';
import MSD_CORE_MHEE_TILE2_DESC2 from '@salesforce/label/c.MSD_CORE_MHEE_TILE2_DESC2';
import MSD_CORE_MHEE_TILE3 from '@salesforce/label/c.MSD_CORE_MHEE_TILE3';
import MSD_CORE_MHEE_TILE3_DESCR1 from '@salesforce/label/c.MSD_CORE_MHEE_TILE3_DESCR1';
import MSD_CORE_MHEE_TILE3_DESCR2 from '@salesforce/label/c.MSD_CORE_MHEE_TILE3_DESCR2';
import MSD_CORE_MHEE_HOW_IT_WORKS from '@salesforce/label/c.MSD_CORE_MHEE_HOW_IT_WORKS';
import MSD_CORE_MHEE_HOW_IT_WORKS_DESR from '@salesforce/label/c.MSD_CORE_MHEE_HOW_IT_WORKS_DESR';
import MSD_CORE_MHEE_HOW_IT_WORKS_SIGNUP_DESCR1 from '@salesforce/label/c.MSD_CORE_MHEE_HOW_IT_WORKS_SIGNUP_DESCR1';
import MSD_CORE_MHEE_HOW_IT_WORKS_BROWSE from '@salesforce/label/c.MSD_CORE_MHEE_HOW_IT_WORKS_BROWSE';
import MSD_CORE_MHEE_HOW_IT_WORKS_BROWSE_DESCR from '@salesforce/label/c.MSD_CORE_MHEE_HOW_IT_WORKS_BROWSE_DESCR';
import MSD_CORE_MHEE_HOW_IT_WORKS_REQUEST from '@salesforce/label/c.MSD_CORE_MHEE_HOW_IT_WORKS_REQUEST';
import MSD_CORE_MHEE_HOW_IT_WORKS_REQUEST_DESCR from '@salesforce/label/c.MSD_CORE_MHEE_HOW_IT_WORKS_REQUEST_DESCR';
import MSD_CORE_MHEE_GET_STARTED from '@salesforce/label/c.MSD_CORE_MHEE_GET_STARTED';
import MSD_CORE_MHEE_SIGNUP_NOW from '@salesforce/label/c.MSD_CORE_MHEE_SIGNUP_NOW';

export default class MSD_CORE_Learn_More extends LightningElement {

    @track accountId;
    @track portalType;
    @track brandId;
    @track mheescreen = false;
    @track breadcrumb2 = 'breadcrumb2grn';
    @track breadcrumb3 = 'breadcrumb3grn';
    @track loginnavgtn = '/merckportal/login';
    @track primarybutton2 = 'primary-button2grn';
    
    signupLinkHref = '';
    learnMoreWorkingRemote = LearnMoreWorkingRemoteImage;
    learnMoreRelentless = LearnMoreRelentlessImage;
    learnMoreBackgroundGreen = LearnMoreBackgroundGreenIcon;
    learnMoreUser = LearnMoreUserIcon;
    learnMoreDesktop = LearnMoreDesktopIcon;
    learnMoreInfo = LearnMoreInfoIcon;
    learnMorePlus = LearnMorePlusIcon;
    learnMoreMinus = LearnMoreMinusIcon;
    domainurl = domainurl;
    showBenefits = false;
    showAddResources = false;
    showPortal = false;
    showFormularyResources = false;

    MSD_CORE_MHEE_LOGIN	 = MSD_CORE_MHEE_LOGIN;
    MSD_CORE_MHEE_LEARN_MORE = MSD_CORE_MHEE_LEARN_MORE;
    MSD_CORE_MHEE_DESCRIPTION = MSD_CORE_MHEE_DESCRIPTION;
    MSD_CORE_MHEE_SLASH = MSD_CORE_MHEE_SLASH;
    MSD_CORE_MHEE_DESCRIPTION1 = MSD_CORE_MHEE_DESCRIPTION1;
    MSD_CORE_MHEE_SIGNUP = MSD_CORE_MHEE_SIGNUP;
    MSD_CORE_MHEE_TILE1 = MSD_CORE_MHEE_TILE1;
    MSD_CORE_MHEE_TILE1_DESCR = MSD_CORE_MHEE_TILE1_DESCR;
    MSD_CORE_MHEE_TILE2 = MSD_CORE_MHEE_TILE2;
    MSD_CORE_MHEE_TILE2_DESC1 = MSD_CORE_MHEE_TILE2_DESC1;
    MSD_CORE_MHEE_TILE2_DESC2 = MSD_CORE_MHEE_TILE2_DESC2;
    MSD_CORE_MHEE_TILE3 = MSD_CORE_MHEE_TILE3;
    MSD_CORE_MHEE_TILE3_DESCR1 = MSD_CORE_MHEE_TILE3_DESCR1;
    MSD_CORE_MHEE_TILE3_DESCR2 = MSD_CORE_MHEE_TILE3_DESCR2;
    MSD_CORE_MHEE_HOW_IT_WORKS = MSD_CORE_MHEE_HOW_IT_WORKS;
    MSD_CORE_MHEE_HOW_IT_WORKS_DESR = MSD_CORE_MHEE_HOW_IT_WORKS_DESR;
    MSD_CORE_MHEE_HOW_IT_WORKS_SIGNUP_DESCR1 = MSD_CORE_MHEE_HOW_IT_WORKS_SIGNUP_DESCR1;
    MSD_CORE_MHEE_HOW_IT_WORKS_BROWSE = MSD_CORE_MHEE_HOW_IT_WORKS_BROWSE;
    MSD_CORE_MHEE_HOW_IT_WORKS_BROWSE_DESCR = MSD_CORE_MHEE_HOW_IT_WORKS_BROWSE_DESCR;
    MSD_CORE_MHEE_HOW_IT_WORKS_REQUEST = MSD_CORE_MHEE_HOW_IT_WORKS_REQUEST;
    MSD_CORE_MHEE_HOW_IT_WORKS_REQUEST_DESCR = MSD_CORE_MHEE_HOW_IT_WORKS_REQUEST_DESCR;
    MSD_CORE_MHEE_GET_STARTED = MSD_CORE_MHEE_GET_STARTED;
    MSD_CORE_MHEE_SIGNUP_NOW = MSD_CORE_MHEE_SIGNUP_NOW;
    MSD_CORE_MHEE_Domain_URL = MSD_CORE_MHEE_Domain_URL;
    MSD_Core_MHEE_Learnmorehead = MSD_Core_MHEE_Learnmorehead;
    Mheepipelineimg = Mheepipelineimg;
    Mheepersonalisedimg = Mheepersonalisedimg;
    Mheerequestinfo = Mheerequestinfo;
    Mheeprupplusimg = Mheeprupplusimg;
    Mheepurpminusimg = Mheepurpminusimg;

    @wire(CurrentPageReference)
    WiredgetStateParameters(currentPageReference) {
        if (currentPageReference) {
            this.emailReceivedFromSignup = currentPageReference.state.email;
            this.accountId = currentPageReference.state.recordId;
            this.portalType = currentPageReference.state.pType;
            this.brandId = currentPageReference.state.brandId;
            
            // Call method to set href dynamically
            this.setSignupLinkHref();
        }
    }

    connectedCallback() {
        this.fireOnLoadEvent();
        const currentUrl = window.location.href;
        if (currentUrl.includes(MSD_CORE_MHEE_Domain_URL)) {
            this.mheescreen = true;
            this.breadcrumb2 = 'breadcrumb2prp';
            this.breadcrumb3 = 'breadcrumb3prp';
            this.loginnavgtn = '/merckmhee/mhee-organic-login';
            this.primarybutton2 = 'primary-button2prp';
        } 
        console.log('mheescreenn>>' + this.mheescreen);

        if(!this.isGuestUser) {
            const currentPageUrl = window.location.href;
            console.log('Previous Page URL:', previousPageUrl);
            console.log('Previous Page URL:', currentPageUrl);
            if (this.currentPageUrl.includes('dashboard=no')){
                console.log('organicpageurl');
                return;
            }else{
                window.location.href = this.domainurl+'/dashboard';
                console.log('dashboardpageurl'); 
            }
        }
        this.setSignupLinkHref();
    }

    // Method to set the href dynamically
    setSignupLinkHref() {
        var url = this.domainurl+'/organic-attestation' + this.addParameters();
        
        this.signupLinkHref = url;
    }

    singnupclick(event) {
        let btnname = event.currentTarget.dataset.id;
        if (btnname === 'signupnow') {
            this.fireDataLayerEvent('button', '', 'signup now', '', 'MHEE_Organic_Learn_More__c', '/mhee-organic-learn-more');
        } else if (btnname === 'signup'){
            this.fireDataLayerEvent('button', '', 'signup', '', 'MHEE_Organic_Learn_More__c', '/mhee-organic-learn-more');
        }
       window.location.href = this.signupLinkHref;
    }

    loginclick(){
        if(this.mheescreen){
            this.fireDataLayerEvent("top_nav_breadcrumb", '', 'login', '', 'MHEE_Organic_Learn_More__c', '/mhee-organic-learn-more');
            window.location.href = this.MSD_CORE_MHEE_Domain_URL+'/mhee-organic-login';
        }else{
            window.location.href = this.domainurl+'/organic-login';  
        }
    }
    get isGuestUser() {
        return isguest;  
    }

    toggleBenefits() {
        this.showBenefits = (this.showBenefits ? false : true);
    }

    toggleAddResources() {
        this.showAddResources = (this.showAddResources ? false : true);
    }

    togglePortal() {
        this.showPortal = (this.showPortal ? false : true);
    }

    toggleFormularyResources() {
        this.showFormularyResources = (this.showFormularyResources ? false : true);
    }

    reloadPage() {
        if(!this.mheescreen){
             var url = this.domainurl+'/organic-learn-more' + this.addParameters();
             window.location.href = url;
        }
        
    }

    onmerckclick(){
       window.open("https://www.merck.com", "_blank");
    }

    addParameters() {
        var parameters = '';

        if (typeof this.portalType !== 'undefined' && this.portalType !== null) {
            parameters += '?pType=' + this.portalType;
        } 
        else {
            parameters += '?pType=MFR';
        } 

        if (typeof this.accountId !== 'undefined' && this.accountId !== null) {
            parameters += '&recordId=' + this.accountId;
        }

        if (typeof this.brandId !== 'undefined' && this.brandId !== null) {
            parameters += '&brandId=' + this.brandId;
        }

        return parameters;
    }

    fireDataLayerEvent(category, action, label, module, linkedtext, linkedurl) {
        
        this.dispatchEvent(new CustomEvent('datalayereventmodule', {

            detail: {
                data_design_category: category,
                data_design_action: action,
                data_design_label: label,
                data_design_module: module,
                page_type: 'registration',
                page_purpose: 'learnmore',
                page_audience: 'payor',
                page_marketname: 'united_states',
                page_region: 'us',
                page_contentclassification: 'non-commercial',
                link_text: linkedtext,
                link_url: location.href,
                content_count: '',
                content_saved: '',
                content_appointments: '',
                content_requests: '',
                content_name: '',
                page_localproductname: '',
                sfmc_id: '',
                sfmc_audience: '',
                page_url: location.href,
                page_title: 'learnmore',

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
                page_type: 'registration',
                page_purpose: 'learn more',
                page_audience: 'payor',
                page_marketname: 'united_states',
                page_region: 'us',
                page_contentclassification: 'non-commercial',
                link_text: 'Learn More',           
                link_url: '/mhee-organic-learn-more',
                content_saved: '',
                content_appointments: '',
                content_requests: '',
                content_name: '',
                page_localproductname: '',
                content_count: '',
                sfmc_id: '',
                sfmc_audience:'',
                page_url: location.href,
                page_title: 'learnmore',
            },
            bubbles: true,
            composed: true
        }));
    }
}