import { LightningElement, wire, track } from 'lwc';
import bannerLogo from '@salesforce/resourceUrl/banner';
import Welcomelogo from '@salesforce/resourceUrl/Welcomelogo'; 
import Mheewelcomemobimg from '@salesforce/resourceUrl/Mheewelcomemobimg';
import domainurl from '@salesforce/label/c.MSD_CORE_Domain_URL';
import { CurrentPageReference } from 'lightning/navigation';
import isguest from '@salesforce/user/isGuest';

export default class MSD_CORE_Welcome extends LightningElement {
    bannerLogo = bannerLogo;
    Welcomelogo = Welcomelogo;
    Mheewelcomemobimg = Mheewelcomemobimg;
    domainurl = domainurl;
    //samplegif = samplegif;
    navigatelearnmore;
    navigatelearnmorename;
    navigatesingup;
    navigatesingupname;
    navigateattestation;
    navigateattestationname;
    navigatelogin;
    navigateloginname;
    @track accountId;//Account Id
    @track portalType;
    @track brandId;
    connectedCallback() {
        this.fireOnLoadEvent();
        if(!this.isGuestUser) {
            window.location.href = this.domainurl+'/dashboard';
        }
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

        this.fireDataLayerEvent('button', '', 'sign up', '', 'welcome', '/');
        var url = this.domainurl+'/organic-attestation' + this.addParameters();
        window.location.href = url;
    }

    loginclick() {
        this.fireDataLayerEvent('button', '', 'log in', '', 'welcome', '/');
        var url = this.domainurl+'/organic-login' + this.addParameters();
        window.location.href = url;
    }

    learnmoreClick() {
        this.fireDataLayerEvent('link', '', 'learn more', '', 'welcome', '/');
        var url = this.domainurl+'/organic-learn-more' + this.addParameters();
        window.location.href = url;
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
                page_title: 'Welcome',
            },
            bubbles: true,
            composed: true
        }));
    }
}