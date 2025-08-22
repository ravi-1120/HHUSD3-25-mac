import { LightningElement, wire, track } from 'lwc';
import bannerLogo from '@salesforce/resourceUrl/banner';
import SignupSubmit_Logo from '@salesforce/resourceUrl/SignupSubmit_Logo';
import SignupSubmit_Logo1 from '@salesforce/resourceUrl/SignupSubmit_Logo1';
import { CurrentPageReference } from 'lightning/navigation';
import submitOTP from '@salesforce/apex/MSD_CORE_SignUpController.submitOTP';
import createOTP from '@salesforce/apex/MSD_CORE_SignUpController.createOTP';
import submitEligibility from '@salesforce/apex/MSD_CORE_SignUpController.submitEligibility';
import domainurl from '@salesforce/label/c.MSD_CORE_Domain_URL';
import isguest from '@salesforce/user/isGuest';
import mheedomainurl from '@salesforce/label/c.MSD_CORE_MHEE_Domain_URL';

export default class MSD_CORE_Verifyemail extends LightningElement {
    @track bannerLogo = bannerLogo;
    @track SignupSubmit_Logo = SignupSubmit_Logo;
    @track SignupSubmit_Logo1 = SignupSubmit_Logo1;
    @track inputValue;
    @track errorOtp = false;
    @track showCodeLabel = false;
    @track showForm = false;
    @track otpClass = 'otpcode';
    @track emailReceivedFromSignup;
    @track recordId;
    @track errorDetails = 'Please Enter Valid OTP';
    @track isButtonDisabled = false;
    domainurl = domainurl;
    @track brandId;
    mheedomainurl = mheedomainurl;
    @track portalType;

    connectedCallback() {
        this.fireOnLoadEvent();
        if(!this.isGuestUser) {
            window.location.href = this.domainurl+'/dashboard';
        }

        this.showForm = true;
        this.createOTPOnLoad();
    }

    @wire(CurrentPageReference)
    WiredgetStateParameters(currentPageReference) {
        if (currentPageReference) {
            this.emailReceivedFromSignup = currentPageReference.state.email;
            this.accountId = currentPageReference.state.recordId;
            this.brandId = currentPageReference.state.brandId;
            this.portalType = currentPageReference.state.pType;
        }
    }

    get isGuestUser() {
        return isguest;  
    }
    
    createOTPOnLoad() {
        createOTP({ recordId: this.accountId })
        .then(result => {
            if (!result) {
                this.errorOtp = true;
                this.errorDetails = 'Failed to create OTP on load';
            }
        })
        .catch(error => {
            console.error('Error in createOTP on load:', error);
            this.errorDetails = 'Error in createOTP';
            this.errorOtp = true;
        });
    }

    handleInput(event) {
        this.fireDataLayerEvent('code', '', 'code', 'form', 'Verify your email address', '/organic-verify-email');
        this.inputValue = event.target.value.trim();
        this.showCodeLabel = this.inputValue !== '';
    }

    resendVerification() {
        this.fireDataLayerEvent('link', '', 'resend verification code', '', 'Verify your email address', '/organic-verify-email');
        createOTP({ recordId: this.accountId })
        .then(result => {
            if (!result) {
                this.errorOtp = true;
                this.errorDetails = 'Failed to resend OTP';
            }
        })
        .catch(error => {
            console.error('Error in resendVerification:', error);
            this.errorDetails = 'Error in resendVerification';
            this.errorOtp = true;
        });
    }

    verify() {
        this.fireDataLayerEvent('button', '', 'verify', '', 'Verify your email address', '/organic-verify-email');
        // Disable the button to prevent multiple clicks
        this.isButtonDisabled = true;

        submitOTP({ recordId: this.accountId, otpval: this.inputValue })
        .then(result => {
            if (result === 'Valid OTP!') {
                return submitEligibility({ accountid: this.accountId });
            } else {
                throw new Error('Invalid OTP');
                this.errorDetails = 'Please Enter Valid OTP';
                this.errorOtp = true;
            }
        })
        .then(result => {
            if (result === 'Success') {
                var url = this.domainurl+'/organic-create-password' + this.addParameters();
        
                window.location.href = url;
            } else {
                this.errorDetails = 'Please try again. The code you entered is invalid or may have expired. ';
                this.errorOtp = true;
                this.otpClass = 'otpcodered';
            }
        })
        .catch(error => {
            console.error('Error:', error);
            this.errorDetails = 'Please try again. The code you entered is invalid or may have expired. ';
            this.errorOtp = true;
            this.otpClass = 'otpcodered';
        })
        .finally(() => {
            this.isButtonDisabled = false;
        });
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
                page_purpose: 'verify your email address',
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
                page_title: 'Verify your email address',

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
                page_purpose: 'verify your email address',
                page_audience: 'payor',
                page_marketname: 'united_states',
                page_region: 'us',
                page_contentclassification: 'non-commercial',
                link_text: 'Verify your email address',
                link_url: '/organic-verify-email',
                content_saved: '',
                content_appointments: '',
                content_requests: '',
                content_name: '',
                page_localproductname: '',
                content_count: '',
                sfmc_id: '',
                sfmc_audience: '',
                page_url: location.href,
                page_title: 'Verify your email address',
            },
            bubbles: true,
            composed: true
        }));
    }
}