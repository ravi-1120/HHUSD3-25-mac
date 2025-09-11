import { LightningElement, track, wire } from 'lwc';
import { CurrentPageReference } from 'lightning/navigation';
import USER_ID from "@salesforce/user/Id";
import isguest from '@salesforce/user/isGuest';

import bannerLogo from '@salesforce/resourceUrl/banner';
import SignupSubmit_Logo from '@salesforce/resourceUrl/SignupSubmit_Logo';
import SignupSubmit_Logo1 from '@salesforce/resourceUrl/SignupSubmit_Logo1';
import PurpleBanner from '@salesforce/resourceUrl/PurpleBanner';
import closeIcon from '@salesforce/resourceUrl/MSD_CORE_MHEE_Close_Icon';

import domainurl from '@salesforce/label/c.MSD_CORE_Domain_URL';
import MSD_CORE_MHEE_Domain_URL from '@salesforce/label/c.MSD_CORE_MHEE_Domain_URL';
import mheedomainurl from '@salesforce/label/c.MSD_CORE_MHEE_Domain_URL';
import MSD_CORE_EMAIL_EXISTS from '@salesforce/label/c.MSD_CORE_EMAIL_EXISTS';  
import MSD_CORE_Didnt_Receive_Email from '@salesforce/label/c.MSD_CORE_Didnt_Receive_Email';
import MSD_CORE_Question_Mark from '@salesforce/label/c.MSD_CORE_Question_Mark';
import MSD_CORE_Didnt_Receive_Password from '@salesforce/label/c.MSD_CORE_Didnt_Receive_Password';
import MSD_CORE_Email_Sent_to from '@salesforce/label/c.MSD_CORE_Email_Sent_to';
import MSD_CORE_Reset_Your_Password from '@salesforce/label/c.MSD_CORE_Reset_Your_Password';
import MSD_CORE_Email_Sent_Exclamation from '@salesforce/label/c.MSD_CORE_Email_Sent_Exclamation';

import forgotpasswordverify from '@salesforce/apex/CommunityAuthController.forgotpasswordverify';

export default class MSD_CORE_Email_Sent extends LightningElement {
    
    @track emailrecvd;
    @track mheescreen = false;
    @track homebtncls = 'homebtn';
    @track welcls = 'welclslink';
    @track welclslink = 'welclslinkp';
    @track showEmailExistsMessage = true;

    bannerLogo = bannerLogo;
    SignupSubmit_Logo = SignupSubmit_Logo;
    SignupSubmit_Logo1 = SignupSubmit_Logo1;
    MSD_CORE_MHEE_Domain_URL = MSD_CORE_MHEE_Domain_URL;
    PurpleBanner = PurpleBanner;
    mheedomainurl = mheedomainurl;
    domainurl = domainurl;
    closeIcon = closeIcon;
    MSD_CORE_EMAIL_EXISTS = MSD_CORE_EMAIL_EXISTS;
    MSD_CORE_Didnt_Receive_Email = MSD_CORE_Didnt_Receive_Email;
    MSD_CORE_Question_Mark = MSD_CORE_Question_Mark;
    MSD_CORE_Didnt_Receive_Password = MSD_CORE_Didnt_Receive_Password;
    MSD_CORE_Email_Sent_to = MSD_CORE_Email_Sent_to;
    MSD_CORE_Reset_Your_Password = MSD_CORE_Reset_Your_Password
    MSD_CORE_Email_Sent_Exclamation = MSD_CORE_Email_Sent_Exclamation;

    navigatelearnmore;
    navigatelearnmorename;
    navigatesingup;
    navigatesingupname;
    navigatelogin;
    navigateloginname;
    navigateWelcome;
    navigateWelcomeName;
    
    connectedCallback() {
        const currentUrl = window.location.href;
        if (currentUrl.includes(this.mheedomainurl)) {
            this.fireOnLoadEvent('/mhee-organic-email-sent');
        } else if (currentUrl.includes(this.domainurl)) {
            this.fireOnLoadEvent('/organic-email-sent');
        }

        if (currentUrl.includes(MSD_CORE_MHEE_Domain_URL)) {
            this.mheescreen = true;
            this.homebtncls = 'homebtn1';
            this.welcls = 'welclslink1';
            this.welclslink = 'welclslinkp1';
        }
        console.log('mheescreenn>>' + this.mheescreen);


        if (!this.isGuestUser) {
            window.location.href = this.domainurl + '/dashboard';
        }

    }

    @wire(CurrentPageReference)
    WiredgetStateParameters(currentPageReference) {
        if (currentPageReference) {
            this.emailrecvd = currentPageReference.state.email;
        }
    }

    get isGuestUser() {
        return isguest;
    }
    welcomePageClick() {
        window.location.href = this.navigateWelcome;
    }

    // for onlclick on singup button
    sinupclick() {
        window.location.href = this.navigatesingup;
    }

    // for onlclick on login button
    loginclick() {

        const currentUrl = window.location.href;
        if (currentUrl.includes(MSD_CORE_MHEE_Domain_URL)) {
            this.fireDataLayerEvent('button', '', 'login', '', 'MHEE_Organic_Email_Sent__c', '/mhee-organic-email-sent');
            window.location.href = this.MSD_CORE_MHEE_Domain_URL + '/mhee-organic-login';
        } else {
            this.fireDataLayerEvent('button', '', 'login', '', 'emailsent', '/organic-email-sent');
            window.location.href = this.domainurl + '/organic-login';
        }

    }

    userResetPassword() {
        const currentUrl = window.location.href;
        let url = this.domainurl + '/organic-email-sent?email=' + this.emailrecvd;
        let domainURL = this.domainurl;

        if (currentUrl.includes(this.mheedomainurl)) {
            this.fireDataLayerEvent('link', '', 'didn’t receive a password?', '', 'MHEE_Organic_Email_Sent__c', '/mhee-organic-email-sent');
            url = this.mheedomainurl + '/mhee-organic-email-sent?email=' + this.emailrecvd;
            domainURL = this.mheedomainurl;
        } else if (currentUrl.includes(this.domainurl)) {
            this.fireDataLayerEvent('link', '', 'didnt receive an email', '', 'emailsent', '/organic-email-sent');
            url = this.domainurl + '/organic-email-sent?email=' + this.emailrecvd;
            domainURL = this.domainurl;
        }

        forgotpasswordverify({ emailval: this.emailrecvd, domainURL })
            .then((result) => {
                if (result != 'Reset Password Link Sent successfully!') {
                    this.emailerrormsg = true;
                    this.errormsgtext = 'Please enter a valid email address';
                } else {
                    this.emailerrormsg = false;
                    this.errormsgtext = '';
                    this.confirmpage = true;
                }
            })
            .catch((error) => {
                console.log('error of resetPassword-->', { error });
                this.emailerrormsg = true;
            })
    }

    fireDataLayerEvent(category, action, label, module, linkedtext, linkedurl) {

        this.dispatchEvent(new CustomEvent('datalayereventmodule', {

            detail: {
                data_design_category: category,
                data_design_action: action,
                data_design_label: label,
                data_design_module: module,
                page_type: 'registration',
                page_purpose: 'emailsent',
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
                page_title: 'login',

            },
            bubbles: true,
            composed: true
        }));
    }

    closeEmailExistsMessage() {
        this.showEmailExistsMessage = false;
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
                page_purpose: 'email sent',
                page_audience: 'payor',
                page_marketname: 'united_states',
                page_region: 'us',
                page_contentclassification: 'non-commercial',
                link_text: 'Email Sent',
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
                page_title: 'Email Sent',
            },
            bubbles: true,
            composed: true
        }));
    }
}