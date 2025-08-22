import { LightningElement, wire, track } from 'lwc';
import { CurrentPageReference } from 'lightning/navigation';
import bannerLogo from '@salesforce/resourceUrl/banner';
import forgotpasswordlogo from '@salesforce/resourceUrl/forgotpasswordlogo'; 
import forgotpasswordmobilelogo from '@salesforce/resourceUrl/forgotpasswordmobilelogo';
import forgotpasswordverify from '@salesforce/apex/CommunityAuthController.forgotpasswordverify';
import getSiteNameAndAPIName from '@salesforce/apex/MSD_CORE_MFRSitePageConfiguration.getSiteNameAndAPIName';
import domainurl from '@salesforce/label/c.MSD_CORE_Domain_URL';
import isguest from '@salesforce/user/isGuest';
import MSD_CORE_MHEE_DIDNT_HAVE_ACCOUNT from '@salesforce/label/c.MSD_CORE_MHEE_DIDNT_HAVE_ACCOUNT';
import MSD_CORE_MHEE_SIGNUP from '@salesforce/label/c.MSD_CORE_MHEE_SIGNUP';
import MSD_CORE_MHEE_FORGOT_PASSWORD from '@salesforce/label/c.MSD_CORE_MHEE_FORGOT_YOUR_PASSWORD';
import MSD_CORE_MHEE_Email from '@salesforce/label/c.MSD_CORE_MHEE_Email';
import MSD_CORE_MHEE_RESET_PASSWORD from '@salesforce/label/c.MSD_CORE_MHEE_RESET_PASSWORD';
import MSD_CORE_MHEE_ENTER_EMAIL from '@salesforce/label/c.MSD_CORE_MHEE_ENTER_EMAIL';
import MSD_CORE_MHEE_PERIOD from '@salesforce/label/c.MSD_CORE_MHEE_PERIOD';
import mheedomainurl from '@salesforce/label/c.MSD_CORE_MHEE_Domain_URL';
import banner from '@salesforce/resourceUrl/PurpleBanner';

export default class MSD_CORE_Forgotpasswordnew extends LightningElement {

    navigatelearnmore;
    navigatelearnmorename;
    welcomelink;
    welcomeapiname;
    bannerLogo = bannerLogo;
    bannerLogoPurple = banner;
    domainurl = domainurl;
    mheedomainurl = mheedomainurl;
    forgotpasswordlogo = forgotpasswordlogo;
    forgotpasswordmobilelogo = forgotpasswordmobilelogo;
    @track emailVal = '';
    @track emailclass= 'emailcls';
    @track emaillabelclass = 'field-label';
    @track errormsgtext = '';
    @track emailerrormsg = false;
    showForm = false;
    showCodeLabel = false;
    @track accountId;
    @track portalType;
    didntHaveAccount = MSD_CORE_MHEE_DIDNT_HAVE_ACCOUNT;
    signup = MSD_CORE_MHEE_SIGNUP;
    forgotPassword = MSD_CORE_MHEE_FORGOT_PASSWORD;
    email = MSD_CORE_MHEE_Email;
    resetPassword = MSD_CORE_MHEE_RESET_PASSWORD;
    enterEmail = MSD_CORE_MHEE_ENTER_EMAIL;
    period = MSD_CORE_MHEE_PERIOD;
    @track resetBtnClass = 'loginbtn';
    @track signupLinkClass = 'frgcls';

    connectedCallback() {
        const currentUrl = window.location.href;
        if (currentUrl.includes(this.mheedomainurl)) {
            this.fireOnLoadEvent('/mhee-organic-forgot-password');
        } else if (currentUrl.includes(this.domainurl)) {
            this.fireOnLoadEvent('/organic-forgot-password');
        }

        this.setBannerLogo();
        if(!this.isGuestUser) {
            window.location.href = this.domainurl+'/dashboard';
        }

        this.showForm = true;
        this.getsitename(); 
    }

    setBannerLogo() {
        const currentUrl = window.location.href;
        if (currentUrl.includes(this.mheedomainurl)) {
            this.bannerLogo = this.bannerLogoPurple; 
            this.resetBtnClass = 'resetButtonClass'; 
            this.signupLinkClass = 'frgclsmhee';
        } else if (currentUrl.includes(this.domainurl)) {
            this.bannerLogo = bannerLogo; 
            this.resetBtnClass = 'loginbtn'; 
            this.signupLinkClass = 'frgcls';
        }
        console.log('Selected bannerLogo :: ' + this.bannerLogo);
        console.log('Selected resetBtnClass :: ' + this.resetBtnClass);
    } 

    @wire(CurrentPageReference)
    WiredgetStateParameters(currentPageReference) {
        if (currentPageReference) {
            this.portalType = currentPageReference.state.pType;
            this.accountId = currentPageReference.state.recordId;
        }
    }

    get isGuestUser() {
        return isguest;  
    }

    getsitename() {
        getSiteNameAndAPIName({ pageName: 'Organic Welcome' })
        .then((result) => {
            console.log({ result });
            this.welcomelink = result.siteAPIName;
            this.welcomeapiname = result.siteName;
        })
        .catch((error) => {
            console.log(' User Calling Error' + JSON.stringify(error));
            this.error = error;
        });
    }

    handleChange(event){
        this.emailinp = event.target.value;
    }

    handleInputFocus(event){
        const currentUrl = window.location.href;
        if (currentUrl.includes(this.mheedomainurl)) {
            this.fireDataLayerEvent('email', '', 'email', '', 'MHEE_Organic_Forgot_Password__c', '/mhee-organic-forgot-password'); 
        } else if (currentUrl.includes(this.domainurl)) {
            this.fireDataLayerEvent('email', '', 'email', '', 'msd_core_forgotpasswordnew', '/organic-forgot-password'); 
        }
        
        this.showForm = false;
        var vl = event.target.value;
        if(vl.trim() == '') {
            this.showCodeLabel = false;
        }
        else {
            this.showCodeLabel = true;
        }

        this.showForm = true;
    }

    handleInputChange(event){
        this.emailinp = event.target.value;
        var vl = event.target.value;

        if(vl.trim() == '') {
            this.showCodeLabel = false;
        }
        else {
            this.showCodeLabel = true;
        }
    }
    
    handleEmailValidation() {
        try {
            var flag = true;
            const emailRegex = /^(([^<>()\[\]\\.,;:\s@"]+(\.[^<>()\[\]\\.,;:\s@"]+)*)|(".+"))@((\[[0-9]{1,3}\.[0-9]{1,3}\.[0-9]{1,3}\.[0-9]{1,3}])|(([a-zA-Z\-0-9]+\.)+[a-zA-Z]{2,}))$/;
            let email = this.template.querySelector('[data-id="txtEmailAddress"]');
            this.emailVal = email.value;
            if (this.emailVal) {
                if (this.emailVal.match(emailRegex)) {
                    this.emailerrormsg = false;
                    this.errormsgtext = '';
                } else {
                    flag = false;
                    this.emailerrormsg = true;
                    this.errormsgtext = 'Please enter a valid email address';
                }
                email.reportValidity();
            }
            return flag;
        } catch (error) {
            console.log('Error in handle Email Validation-->',{error});
        }
    }

    handleForgotPaswd() {

        const currentUrl = window.location.href;
        if (currentUrl.includes(this.mheedomainurl)) {
            this.fireDataLayerEvent('button', '', 'reset password', '', 'MHEE_Organic_Forgot_Password__c', '/mhee-organic-forgot-password');
        } else if (currentUrl.includes(this.domainurl)) {
            this.fireDataLayerEvent('button', '', 'reset password', '', 'msd_core_forgotpasswordnew', '/organic-forgot-password'); 
        }

        try {
            if (this.handleEmailValidation()) {
                if (this.emailVal) {
                    this.emaillabelclass = 'field-label';
                    this.userResetPassword();
                } else {
                    this.emailerrormsg = true;
                    this.errormsgtext = 'Invalid email format.';
                    this.iserror = true;
                    this.emailclass = 'emailclserror';
                    this.emaillabelclass = 'field-label labelerror';
                }
            } else {
                this.emailerrormsg = true;
                this.errormsgtext = 'Invalid email format.';
                this.iserror = true;
                this.emailclass = 'emailclserror';
                this.emaillabelclass = 'field-label labelerror';
            }
        } catch (error) {
            console.log('Error On HandleClick-->',{error});
        }
    }

    signupClick() {

        const currentUrl = window.location.href;
        if (currentUrl.includes(this.mheedomainurl)) {
            this.fireDataLayerEvent('link', '', 'sign up', '', 'MHEE_Organic_Forgot_Password__c', '/mhee-organic-forgot-password');
        } else if (currentUrl.includes(this.domainurl)) {
            this.fireDataLayerEvent('link', '', 'sign up', '', 'msd_core_forgotpasswordnew', '/organic-forgot-password'); 
        }

        var url = this.domainurl+'/organic-attestation' + this.addParameters();
        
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

   userResetPassword() {
    const currentUrl = window.location.href;
    let url = this.domainurl + '/organic-email-sent?email=' + this.emailVal;
    let domainURL = this.domainurl;

    if (currentUrl.includes(this.mheedomainurl)) {
        url = this.mheedomainurl + '/mhee-organic-email-sent?email=' + this.emailVal;
        domainURL = this.mheedomainurl;
    } else if (currentUrl.includes(this.domainurl)) {
        url = this.domainurl + '/organic-email-sent?email=' + this.emailVal;
        domainURL = this.domainurl;
    }

    forgotpasswordverify({ emailval: this.emailVal, domainURL })
        .then((result) => {
            console.log('Result of resetPassword:', { result });

            if (result !== 'Reset Password Link Sent successfully!') {
                this.iserror = true;
                this.emailclass = 'emailclserror';
                this.emaillabelclass = 'field-label labelerror';
            } else {
                this.iserror = false;
                this.emailclass = 'emailcls';
                this.emaillabelclass = 'field-label';
                window.location.href = url;
            }
        })
        .catch((error) => {
            console.error('Error during resetPassword:', { error });
            this.emailerrormsg = true;
        });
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
                page_purpose: 'forgot password',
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
                page_title: 'Forgot Password',

            },
            bubbles: true,
            composed: true
        }));
    }

    fireOnLoadEvent(linkUrl) {
        console.log('EVENT TRIGGERED');
        this.dispatchEvent(new CustomEvent('fireOnLoadEvent', {
            detail: {
                data_design_category: '',
                data_design_action: '',
                data_design_label: '',
                data_design_module: '',
                page_type: 'registration',
                page_purpose: 'forgot password',
                page_audience: 'payor',
                page_marketname: 'united_states',
                page_region: 'us',
                page_contentclassification: 'non-commercial',   
                link_text: 'Forgot Password',
                link_url: linkUrl,      
                content_saved: '',
                content_appointments: '',
                content_requests: '',
                content_name: '',
                page_localproductname: '',
                content_count: '',
                sfmc_id: '',
                sfmc_audience: '',
                page_url: location.href,
                page_title: 'Forgot Password',
            },
            bubbles: true,
            composed: true
        }));
    }
}