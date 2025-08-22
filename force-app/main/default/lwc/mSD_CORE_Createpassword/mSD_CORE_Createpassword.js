import { LightningElement, track, wire } from 'lwc';
import { CurrentPageReference } from 'lightning/navigation';
import bannerLogo from '@salesforce/resourceUrl/banner';
import Createpasswordlogo from '@salesforce/resourceUrl/Createpasswordlogo';
import createpasswordcss from '@salesforce/resourceUrl/createpasswordcss';
import MSD_CORE_CloseIcon from '@salesforce/resourceUrl/MSD_CORE_CloseIcon';
import MSD_CORE_SelectIcon from '@salesforce/resourceUrl/MSD_CORE_SelectIcon'; 
import redcrossicon from '@salesforce/resourceUrl/redcrossicon';
import Emptycircle from '@salesforce/resourceUrl/Emptycircle';
import greenchecklogo from '@salesforce/resourceUrl/greenchecklogo';
import { loadStyle } from 'lightning/platformResourceLoader';
import Welcomelogo from '@salesforce/resourceUrl/Welcomelogo';
import doLogin from '@salesforce/apex/MSD_CORE_ResetPasswordController.doLogin';
import doLoginMHEE from '@salesforce/apex/MSD_CORE_ResetPasswordController.doLoginMHEE';
import createPassword from '@salesforce/apex/MSD_CORE_ResetPasswordController.createPassword';
import isguest from '@salesforce/user/isGuest';
import domainurl from '@salesforce/label/c.MSD_CORE_Domain_URL';
import mheedomainurl from '@salesforce/label/c.MSD_CORE_MHEE_Domain_URL';

export default class MSD_CORE_Createpassword extends LightningElement {

    bannerLogo = bannerLogo;
    Createpasswordlogo =Createpasswordlogo;
    Welcomelogo = Welcomelogo;
    closeicon = MSD_CORE_CloseIcon;
    selecticon = MSD_CORE_SelectIcon;
    Emptycircle = Emptycircle;
    redcrossicon = redcrossicon;
    greenchecklogo = greenchecklogo;
    
    @track loginuserid;
    @track loginorgname;
    @track audiencerole;
    @track errormessage = '';
    @track password = '';
    @track password1 = '';
    @track inputType = 'password';
    @track inputType1 = 'password';
    @track errorval = false;
    @track inputclass = 'input-container';
    @track intialchar = true;
    @track checkcharerror = false;
    @track intialletter = true;
    @track checklettererror = false;
    @track intialnum = true;
    @track checknumerror = false;
    @track intialspecail = true;
    @track checkspecialerror = false;
    @track intialpassword = true;
    @track checkpasserror = false;
    @track accountId;//Account Id
    showPasswordLabel = false;
    showConfirmPasswordLabel = false;
    @track brandId;
    domainurl = domainurl;
    mheedomainurl = mheedomainurl;
    @track subscribe = false;
    eyeIcon = 'utility:hide';
    eyeIcon1 = 'utility:hide';
    @track portalType;
    connectedCallback() {
        const currentUrl = window.location.href;
        if (currentUrl.includes(this.mheedomainurl)) {
            this.fireOnLoadEvent('/mhee-organic-create-password');
        } else if (currentUrl.includes(this.domainurl)) {
            this.fireOnLoadEvent('/organic-create-password');
        }

        if(!this.isGuestUser) {
            window.location.href = this.domainurl+'/dashboard';
        }
        
        Promise.all([
            loadStyle(this, createpasswordcss)
        ])
    }

    @wire(CurrentPageReference)
    WiredgetStateParameters(currentPageReference) {
        if (currentPageReference) {
            this.accountId = currentPageReference.state.recordId;
            this.brandId = currentPageReference.state.brandId;
            this.portalType = currentPageReference.state.pType;
        }
    }

    get isGuestUser() {
        return isguest;  
    }

    handleChange(event) {
        this.password = event.target.value;

        if(this.password.trim() == '') {
            this.showPasswordLabel = false;
        }
        else {
            this.showPasswordLabel = true;
        }
        
        this.checkchar  = contains8Char(this.password);
        if(this.checkchar == true){
            this.intialchar = false;
            this.checkcharerror = false;
        }else {
            this.intialchar = false;
            this.checkcharerror = true;
        }
            
        this.checkletter = containsUppercase(this.password);
        if(this.checkletter == true){
            this.intialletter = false;
            this.checklettererror = false;
        }else {
            this.intialletter = false;
            this.checklettererror = true;
        }

        this.checknum = containsNumber(this.password);
        if(this.checknum == true){
            this.intialnum = false;
            this.checknumerror = false;
        }else {
            this.intialnum  = false;
            this.checknumerror = true;
        }
        
        this.checkspecial = containsSpecialChar(this.password);
        if(this.checkspecial == true){
            this.intialspecail = false;
            this.checkspecialerror = false;
        }else {
            this.intialspecail = false;
            this.checkspecialerror = true;
        }

        if (!this.password) {
            this.intialchar = true;
            this.intialletter = true;
            this.intialnum = true;
            this.intialspecail = true;
            this.intialpassword = true;
            this.checkcharerror = false;
            this.checklettererror = false;
            this.checknumerror = false;
            this.checkspecialerror = false;
            this.checkpasserror = false;
        }

        this.passwordmatch=false;
        this.intialpassword=true;
        this.checkpasserror = false;
    }

    handleChange1(event) {
        this.password1 = event.target.value;

        if(this.password1.trim() == '') {
            this.showConfirmPasswordLabel = false;
        }
        else {
            this.showConfirmPasswordLabel = true;
        }

        this.password1 = event.target.value;
        
        if(this.password === this.password1){
            this.passwordmatch = true;
            this.intialpassword = false;
            this.checkpasserror = false;
        }else{
            this.checkpasserror = true;
            this.intialpassword = false;
            this.passwordmatch = false;
        }
    }

    togglePasswordVisibility() {
        this.inputType = this.inputType === 'password' ? 'text' : 'password';
        this.eyeIcon = this.inputType === 'password' ? 'utility:hide' : 'utility:preview';
    }

    togglePasswordVisibility1() {
        this.inputType1 = this.inputType1 === 'password' ? 'text' : 'password';
        this.eyeIcon1 = this.inputType1 === 'password' ? 'utility:hide' : 'utility:preview';
    }

    passwordclick(event){
        if(this.password === this.password1){
            this.errorval = false;
            this.inputclass = 'input-container';
            this.createAndLogin();
        }else {
            this.errorval = true;
            this.inputclass = 'input-container1';
            this.loginuserid = '';
            this.loginorgname = '';
            this.errormessage = 'password doesnt match';
            this.fireDataLayerEventSignupfailure(this.errormessage);
            this.fireDataLayerEvent('button', '', 'create password error', '', 'create password', '/organic-create-password');
        }
    }
 
    handlepassword(){
        this.loginuserid = '';
        this.loginorgname = '';
        this.fireDataLayerEvent('password', '', 'password', '', 'Create a password', '/organic-create-password'); 
    }

    handleConfirmPassword(){
        this.loginuserid = '';
        this.loginorgname = '';
        this.fireDataLayerEvent('confirm password', '', 'confirm password', '', 'Create a password', '/organic-create-password'); 
    }

    createAndLogin() {
        if (this.portalType === 'MFR') {
            this.fireDataLayerEvent('button', '', 'create password', '', 'create password', '/organic-create-password');
        }
        createPassword({ accountID: this.accountId, newPassword: this.password })
            .then(result => {
                if (result === 'Success!') {

                    if (this.portalType === 'MHEE') {
                        doLoginMHEE({ accountID: this.accountId, password: this.password, portaltype: this.portalType})
                        .then(result => {
                            if (result.url.startsWith('http')) {
                                localStorage.setItem('SFMCID', result.userId);
                                localStorage.setItem('ORGANIZATION', result.orgName);
                                this.loginuserid = result.userId;
                                this.loginorgname = result.orgName;
                                //this.audience = result.audience;
                                this.audiencerole = result.audience !== undefined ? result.audience : '';
                                this.fireDataLayerEventSignupsuccess(this.loginuserid, this.audiencerole, this.loginorgname);
                                this.fireDataLayerEvent('button', '', 'signup success', '', 'create password', '/mhee-organic-create-password');
                                window.location.href = result.url;
                            } else {
                                this.loginuserid = '';
                                this.loginorgname = '';
                                this.errormessage = 'signup url incorrect';
                                this.fireDataLayerEventSignupfailure(this.errormessage);
                                this.fireDataLayerEvent('button', '', 'signup failure', '', 'create password', '/mhee-organic-create-password');
                                this.showToast('Error', 'Login URL not available', 'error');
                            }
                        })
                        .catch(error => {
                            this.loginuserid = '';
                            this.loginorgname = '';
                            this.errormessage = error.body.message;
                            this.fireDataLayerEventSignupfailure(this.errormessage);
                            this.fireDataLayerEvent('button', '', 'signup failure', '', 'create password', '/mhee-organic-create-password');
                            console.log('error' + JSON.stringify(error));
                        });
                    } else if (this.portalType === 'MFR') {
                        //this.fireDataLayerEvent('button', '', 'create password', '', 'create password', '/organic-create-password');
                        doLogin({ accountID: this.accountId, password: this.password, brandId: this.brandId })
                        .then(result => {
                            if (result.url.startsWith('http')) {
                                localStorage.setItem('SFMCID', result.userId);
                                localStorage.setItem('ORGANIZATION', result.orgName);
                                this.loginuserid = result.userId;
                                this.loginorgname = result.orgName;
                                //this.audience = result.audience;
                                this.audiencerole = result.audience !== undefined ? result.audience : '';
                                this.fireDataLayerEventSignupsuccess(this.loginuserid, this.audiencerole, this.loginorgname);
                                this.fireDataLayerEvent('button', '', 'signup success', '', 'create password', '/organic-create-password');
                                window.location.href = result.url;
                            } else {
                                this.loginuserid = '';
                                this.loginorgname = '';
                                this.errormessage = 'signup url incorrect';
                                this.fireDataLayerEventSignupfailure(this.errormessage);
                                this.fireDataLayerEvent('button', '', 'signup failure', '', 'create password', '/organic-create-password');
                                this.showToast('Error', 'Login URL not available', 'error');
                            }
                        })
                        .catch(error => {
                            this.loginuserid = '';
                            this.loginorgname = '';
                            this.errormessage = error.body.message;
                            this.fireDataLayerEventSignupfailure(this.errormessage);
                            this.fireDataLayerEvent('button', '', 'signup failure', '', 'create password', '/organic-create-password');
                            this.showToast('Error', error.body.message, 'error');
                        });
                    } else {
                        this.loginuserid = '';
                        this.loginorgname = '';
                        this.errormessage = 'Portal type not recognized';
                        this.fireDataLayerEventSignupfailure(this.errormessage);
                        this.fireDataLayerEvent('button', '', 'signup failure', '', 'create password', '/organic-create-password');
                        throw new Error('Portal type not recognized');
                    }
                } else {
                    this.loginuserid = '';
                    this.loginorgname = '';
                    this.errormessage = 'singup url incorrect';
                    this.fireDataLayerEventSignupfailure(this.errormessage);
                    this.fireDataLayerEvent('button', '', 'signup failure', '', 'create password', '/organic-create-password');
                    this.showToast('Error', result, 'error');
                    throw new Error(result);
                }
            })
            .catch(error => {
                console.error('Error:', error); 
                this.showToast('Error', error.body ? error.body.message : error.message, 'error');
                this.loginuserid = '';
                this.loginorgname = '';
                this.errormessage = error.body.message;
                this.fireDataLayerEventSignupfailure(this.errormessage);
                this.fireDataLayerEvent('button', '', 'signup failure', '', 'create password', '/organic-create-password');
            });
    }

    fireDataLayerEvent(category, action, label, module, linkedtext, linkedurl) {
        this.dispatchEvent(new CustomEvent('datalayereventmodule', {

            detail: {
                data_design_category: category,
                data_design_action: action,
                data_design_label: label,
                data_design_module: module,
                page_type: 'login',
                page_purpose: 'create a password',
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
                sfmc_id: this.loginuserid,
                sfmc_audience: '',
                page_url: location.href,
                page_title: 'Create a password',

            },
            bubbles: true,
            composed: true
        }));
    }

    fireDataLayerEventSignupsuccess(loginuserid, audiencerole, loginorgname) {
      
        this.dispatchEvent(new CustomEvent('jnrEventLibGA4signupsuccess', {

            detail: {
                'sfmc_id': loginuserid, 
                'sfmc_audience': audiencerole, 
				'user_organization': loginorgname 
            },
            bubbles: true,
            composed: true
        }));
    }

    fireDataLayerEventSignupfailure(errormessage) {

        this.dispatchEvent(new CustomEvent('jnrEventLibGA4signupfailure', {

            detail: {
                'error_message': errormessage,
				'sfmc_id': this.loginuserid,
                'sfmc_audience': '',
				'user_organization': ''
            },
            bubbles: true,
            composed: true
        }));
    }

    fireOnLoadEvent(linkUrl) {
        this.dispatchEvent(new CustomEvent('fireOnLoadEvent', {
            detail: {
                data_design_category: '',
                data_design_action: '',
                data_design_label: '',
                data_design_module: '',
                page_type: 'registration',
                page_purpose: 'create a password',
                page_audience: 'payor',
                page_marketname: 'united_states',
                page_region: 'us',
                page_contentclassification: 'non-commercial',
                link_text: 'Create a password',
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
                page_title: 'Create a password',
            },
            bubbles: true,
            composed: true
        }));
    }

    setCookie(name, value, days) {
        let expires = "";
        if (days) {
            const date = new Date();
            date.setTime(date.getTime() + (days * 24 * 60 * 60 * 1000));
            expires = "; expires=" + date.toUTCString();
        }
        document.cookie = name + "=" + (value || "")  + expires + "; path=/";
    }
}

function contains8Char(str) {
    return /.{8,}$/.test(str);
}

function containsUppercase(str) {
    let checkup = /[A-Z]/.test(str);
    let checklo= /[a-z]/.test(str);
    let checkval;
    if(checkup && checklo) {
        checkval = true;
    } else {
        checkval = false;
    }
    return checkval;
}

function containsNumber(str) {
    return /[0-9]/.test(str);
}

function containsSpecialChar(str) {
    return /[-’/`~!#*$@_%+=.,^&(){}[\]|;:”<>?\\]/g.test(str);
}