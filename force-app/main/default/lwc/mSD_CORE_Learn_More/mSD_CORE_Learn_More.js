import { LightningElement, wire, track } from 'lwc';
import { CurrentPageReference } from 'lightning/navigation';
import LearnMoreWorkingRemoteImage from '@salesforce/resourceUrl/LearnMoreWorkingRemoteImage';
import LearnMoreRelentlessImage from '@salesforce/resourceUrl/LearnMoreRelentlessImage';
import LearnMoreBackgroundGreenIcon from '@salesforce/resourceUrl/LearnMoreBackgroundGreenIcon';
import LearnMoreUserIcon from '@salesforce/resourceUrl/LearnMoreUserIcon';
import LearnMoreDesktopIcon from '@salesforce/resourceUrl/LearnMoreDesktopIcon';
import LearnMoreInfoIcon from '@salesforce/resourceUrl/LearnMoreInfoIcon';
import LearnMorePlusIcon from '@salesforce/resourceUrl/LearnMorePlusIcon';
import LearnMoreMinusIcon from '@salesforce/resourceUrl/LearnMoreMinusIcon'; 
import MSD_CORE_MHEE_Domain_URL from '@salesforce/label/c.MSD_CORE_MHEE_Domain_URL'; 
import domainurl from '@salesforce/label/c.MSD_CORE_Domain_URL';  
import isguest from '@salesforce/user/isGuest';
//labels   
import MSD_Core_MHEE_Learnmorehead from '@salesforce/label/c.MSD_Core_MHEE_Learnmorehead';
import Mheepipelineimg from '@salesforce/resourceUrl/Mheepipelineimg';   
import Mheepersonalisedimg from '@salesforce/resourceUrl/Mheepersonalisedimg';  
import Mheerequestinfo from '@salesforce/resourceUrl/Mheerequestinfo';
import Mheeprupplusimg from '@salesforce/resourceUrl/Mheeprupplusimg';
import Mheepurpminusimg from '@salesforce/resourceUrl/Mheepurpminusimg';

export default class MSD_CORE_Learn_More extends LightningElement {

    @track accountId;
    @track portalType;
    @track brandId;
    signupLinkHref = '';
    @track mheescreen = false;
    @track breadcrumb2 = 'breadcrumb2grn';
    @track breadcrumb3 = 'breadcrumb3grn';
    @track loginnavgtn = '/merckportal/login';
    @track primarybutton2 = 'primary-button2grn';
    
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

    setSignupLinkHref() {
        var url = this.domainurl+'/organic-attestation' + this.addParameters();
        
        this.signupLinkHref = url;
    }

    singnupclick(event) {

        let inputis = event.currentTarget.dataset.id;
        if(inputis == 'signupnow'){
            this.fireDataLayerEvent('button', '', 'sign up now', '', 'MSD_CORE_Learn_More', '/organic-learn-more');
        } else {
            this.fireDataLayerEvent('button', '', 'sign up', '', 'MSD_CORE_Learn_More', '/organic-learn-more');
        }
        
        window.location.href = this.signupLinkHref;
    }
    loginclick(){
        if(this.mheescreen){
            window.location.href = this.MSD_CORE_MHEE_Domain_URL+'/mhee-organic-login';
        }else{
            this.fireDataLayerEvent("top_nav_breadcrumb", '', 'log in', '', 'MSD_CORE_Learn_More', '/organic-learn-more');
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
        this.fireDataLayerEvent("top_nav_breadcrumb", '', 'learn more', '', 'MSD_CORE_Learn_More', '/organic-learn-more');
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
        console.log('event triggered');
        this.dispatchEvent(new CustomEvent('datalayereventmodule', {

            detail: {
                data_design_category: category,
                data_design_action: action,
                data_design_label: label,
                data_design_module: module,
                page_type: 'login',
                page_purpose: 'learn more',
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
                content_name: '',
                page_localproductname: '',
                sfmc_id: '',
                sfmc_audience: '',
                page_url: location.href,
                page_title: 'Learn More',
            },
            bubbles: true,
            composed: true
        }));
    }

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
                link_url: '/organic-learn-more',
                content_saved: '',
                content_appointments: '',
                content_requests: '',
                content_name: '',
                page_localproductname: '',
                content_count: '',
                sfmc_id: '',
                sfmc_audience: '',
                page_url: location.href,
                page_title: 'Learn More',
            },
            bubbles: true,
            composed: true
        }));
    }
}