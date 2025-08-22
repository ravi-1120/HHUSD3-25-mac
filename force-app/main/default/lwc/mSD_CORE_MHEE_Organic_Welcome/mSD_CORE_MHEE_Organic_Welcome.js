import { LightningElement, wire, track } from 'lwc';
//import bannerLogo from '@salesforce/resourceUrl/banner';
import banner from '@salesforce/resourceUrl/PurpleBanner';
import Welcomelogo from '@salesforce/resourceUrl/Welcomelogo';
import MheWelcomemobileimg from '@salesforce/resourceUrl/MheWelcomemobileimg';
import domainurl from '@salesforce/label/c.MSD_CORE_Domain_URL';
import { CurrentPageReference } from 'lightning/navigation';
import isguest from '@salesforce/user/isGuest';
import MSD_CORE_MHEE_LEARN_MORE from '@salesforce/label/c.MSD_CORE_MHEE_LEARN_MORE';
import MSD_CORE_MHEE_LEARN_MORE_DESCRPTION from '@salesforce/label/c.MSD_CORE_MHEE_LEARN_MORE_DESCRPTION';
import MSD_CORE_MHEE_LEARN_MORE_DESCRPTION1 from '@salesforce/label/c.MSD_CORE_MHEE_LEARN_MORE_DESCRPTION1';
import MSD_CORE_MHEE_WELCOME from '@salesforce/label/c.MSD_CORE_MHEE_WELCOME';
import MSD_CORE_MHEE_WELCOME1 from '@salesforce/label/c.MSD_CORE_MHEE_WELCOME1';
import MSD_CORE_MHEE_SIGNUP from '@salesforce/label/c.MSD_CORE_MHEE_SIGNUP';
import MSD_CORE_MHEE_LOGIN from '@salesforce/label/c.MSD_CORE_MHEE_LOGIN';
import mheedomainurl from '@salesforce/label/c.MSD_CORE_MHEE_Domain_URL';

export default class MSD_CORE_MHEE_Organic_Welcome extends LightningElement {
    bannerLogo = banner;
    Welcomelogo = Welcomelogo;
    MheWelcomemobileimg = MheWelcomemobileimg;
    domainurl = domainurl;
    mheedomainurl = mheedomainurl;
    navigatelearnmore;
    navigatelearnmorename;
    navigatesingup;
    navigatesingupname;
    navigateattestation;
    navigateattestationname;
    navigatelogin;
    navigateloginname;
    @track accountId;
    @track portalType;
    @track brandId;
    learnMore = MSD_CORE_MHEE_LEARN_MORE;
    learnMoreDesc = MSD_CORE_MHEE_LEARN_MORE_DESCRPTION;
    learnMoreDescription = MSD_CORE_MHEE_LEARN_MORE_DESCRPTION1;
    welcome = MSD_CORE_MHEE_WELCOME;
    welcome1 = MSD_CORE_MHEE_WELCOME1;
    signup = MSD_CORE_MHEE_SIGNUP;
    login = MSD_CORE_MHEE_LOGIN;

    connectedCallback() {
        if(!this.isGuestUser) {
            window.location.href = this.domainurl+'/dashboard';
        }
        // this.fireOnLoadEvent();
    }

    renderedCallback() {
        
            this.fireOnLoadEvent();
        }

    @wire(CurrentPageReference)
    WiredgetStateParameters(currentPageReference) {
        if (currentPageReference) {
            this.portalType = currentPageReference.state.pType;
            this.accountId = currentPageReference.state.recordId;
            this.brandId = currentPageReference.state.brandId;
        }
    }

    get isGuestUser() {
        return isguest;  
    }
    
    sinupclick() {

        this.fireDataLayerEvent('button', '', 'sign up', '', 'MHEE_Organic_Welcome__c', '/mhee-organic-welcome');

        var url = this.domainurl+'/organic-attestation' + this.addParameters();
        
        window.location.href = url;
        
        
    }

    loginclick() {
        this.fireDataLayerEvent('button', '', 'login', '', 'MHEE_Organic_Welcome__c', '/mhee-organic-welcome');

        var url = this.mheedomainurl+'/mhee-organic-login' + this.addParameters();
        
        window.location.href = url;
    }

    learnmoreClick() {
        this.fireDataLayerEvent('link', '', 'learn more', '', 'MHEE_Organic_Welcome__c', '/mhee-organic-welcome');
        var url = this.mheedomainurl+'/mhee-organic-learn-more' + this.addParameters();
        console.log('url :: '+url);
        window.location.href = url;
    }

    addParameters() {
        var parameters = '';

        if (typeof this.portalType !== 'undefined' && this.portalType !== null) {
            parameters += '?pType=' + this.portalType;
        } 
        else {
            parameters += '?pType=MHEE';
        } 

        if (typeof this.accountId !== 'undefined' && this.accountId !== null) {
            parameters += '&recordId=' + this.accountId;
        }

        if (typeof this.brandId !== 'undefined' && this.brandId !== null) {
            parameters += '&brandId=' + this.brandId;
        }

        return parameters;
    }

    // Analytics Events
    fireDataLayerEvent(category, action, label, module, linkedtext, linkedurl) {

        // alert("entered datalaye event");
        
        this.dispatchEvent(new CustomEvent('datalayereventmodule', {

            detail: {
                data_design_category: category,
                data_design_action: action,
                data_design_label: label,
                data_design_module: module,
                page_type: 'homepage',
                page_purpose: 'homepage',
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
                page_title: 'welcome',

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
                page_purpose: 'welcome',
                page_audience: 'payor',
                page_marketname: 'united_states',
                page_region: 'us',
                page_contentclassification: 'non-commercial',
                link_text: 'Welcome',
                link_url: location.href,
                content_saved: '',
                content_appointments: '',
                content_requests: '',
                content_name: '',
                page_localproductname: '',
                content_count: '',
                sfmc_id: '',
                sfmc_audience:'',
                page_url: location.href,
                page_title: 'welcome',
            },
            bubbles: true,
            composed: true
        }));
    }
}