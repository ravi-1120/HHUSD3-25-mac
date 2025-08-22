import { LightningElement, track, wire } from 'lwc';
import { CurrentPageReference } from 'lightning/navigation';
import bannerLogo from '@salesforce/resourceUrl/banner';
import Createpasswordlogo from '@salesforce/resourceUrl/Createpasswordlogo';
import createpasswordcss from '@salesforce/resourceUrl/createpasswordcss';
import MSD_CORE_CloseIcon from '@salesforce/resourceUrl/MSD_CORE_CloseIcon';
import MSD_CORE_SelectIcon from '@salesforce/resourceUrl/MSD_CORE_SelectIcon'; 
import Forgot_Password_Logo from '@salesforce/resourceUrl/Forgot_Password_Logo'; 
import Resetpaswdmobilelogo from '@salesforce/resourceUrl/Resetpaswdmobilelogo';
import redcrossicon from '@salesforce/resourceUrl/redcrossicon';
import Emptycircle from '@salesforce/resourceUrl/Emptycircle';
import greenchecklogo from '@salesforce/resourceUrl/bluechecklogo';
import { loadStyle } from 'lightning/platformResourceLoader';
import Welcomelogo from '@salesforce/resourceUrl/Welcomelogo';
import orgresetPassword from '@salesforce/apex/CommunityAuthController.orgresetPassword';
import domainurl from '@salesforce/label/c.MSD_CORE_Domain_URL';
import isguest from '@salesforce/user/isGuest';
import MSD_CORE_MHEE_RESET_PASSWORD from '@salesforce/label/c.MSD_CORE_MHEE_RESET_PASSWORD';
import MSD_CORE_MHEE_RESET_YOUR_PWD from '@salesforce/label/c.MSD_CORE_MHEE_RESET_YOUR_PWD';
import MSD_CORE_MHEE_CREATE_PWD_CRITERIA from '@salesforce/label/c.MSD_CORE_MHEE_CREATE_PWD_CRITERIA';
import MSD_CORE_MHEE_PWD_NOT_MATCH from '@salesforce/label/c.MSD_CORE_MHEE_PWD_NOT_MATCH';
import MSD_CORE_MHEE_PWD_REQUIREMENTS from '@salesforce/label/c.MSD_CORE_MHEE_PWD_REQUIREMENTS';
import MSD_CORE_MHEE_EIGHT_MORE from '@salesforce/label/c.MSD_CORE_MHEE_EIGHT_MORE';
import MSD_CORE_MHEE_PWD_CRITERIA2 from '@salesforce/label/c.MSD_CORE_MHEE_PWD_CRITERIA2';
import MSD_CORE_MHEE_PWD_CRITERIA3 from '@salesforce/label/c.MSD_CORE_MHEE_PWD_CRITERIA3';
import MSD_CORE_MHEE_PWD_CRITERIA4 from '@salesforce/label/c.MSD_CORE_MHEE_PWD_CRITERIA4';
import MSD_CORE_MHEE_PWD_MATCH from '@salesforce/label/c.MSD_CORE_MHEE_PWD_MATCH';
import mheedomainurl from '@salesforce/label/c.MSD_CORE_MHEE_Domain_URL';
import banner from '@salesforce/resourceUrl/PurpleBanner';
import MSD_CORE_MHEE_NEW_PASSWORD from '@salesforce/label/c.MSD_CORE_MHEE_NEW_PASSWORD';
import MSD_CORE_MHEE_CONFIRM_NEW_PASSWORD from '@salesforce/label/c.MSD_CORE_MHEE_CONFIRM_NEW_PASSWORD';

export default class MSD_CORE_MHEE_Organic_Reset_Password extends LightningElement {

    bannerLogo = bannerLogo;
    Createpasswordlogo =Createpasswordlogo;
    Forgot_Password_Logo = Forgot_Password_Logo;
    Resetpaswdmobilelogo = Resetpaswdmobilelogo;
    Welcomelogo = Welcomelogo;
    closeicon = MSD_CORE_CloseIcon;
    selecticon = MSD_CORE_SelectIcon;
    Emptycircle = Emptycircle;
    redcrossicon = redcrossicon;
    greenchecklogo = greenchecklogo;
    domainurl = domainurl;
    mheedomainurl = mheedomainurl;
    resetPassword = MSD_CORE_MHEE_RESET_PASSWORD;
    bannerLogoPurple = banner;
    resetYourPassword = MSD_CORE_MHEE_RESET_YOUR_PWD;
    createPwdCriteria = MSD_CORE_MHEE_CREATE_PWD_CRITERIA;
    passwordNotMatch = MSD_CORE_MHEE_PWD_NOT_MATCH;
    passwordRequirements = MSD_CORE_MHEE_PWD_REQUIREMENTS;
    eightOrMoreCharacters = MSD_CORE_MHEE_EIGHT_MORE;
    passwordUpperLowerCase = MSD_CORE_MHEE_PWD_CRITERIA2;
    passwordAtleastOneNumber = MSD_CORE_MHEE_PWD_CRITERIA3;
    passwordAtleastOneSpecialChar = MSD_CORE_MHEE_PWD_CRITERIA4;
    passwordMatch = MSD_CORE_MHEE_PWD_MATCH;
    newPassword = MSD_CORE_MHEE_NEW_PASSWORD;
    confirmNewPassword = MSD_CORE_MHEE_CONFIRM_NEW_PASSWORD;
    @track pass_reqsectionClass = 'pass_reqsection';

    @track password = '';
    @track password1 = '';
    @track inputType = 'password';
    @track inputType1 = 'password';
    @track emailclass = 'emailcls';
    @track passwordclass = 'emailcls';
    @track emaillabelclass = 'field-label';
    @track passwordlabelclass = 'field-label';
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
    @track userId;
    @track token = '';

    eyeIcon = 'utility:hide';
    eyeIcon1 = 'utility:hide';

    connectedCallback() {
        this.fireOnLoadEvent();
        this.setBannerLogo();
        if(!this.isGuestUser) {
            window.location.href = this.domainurl+'/dashboard';
        }

        Promise.all([
            loadStyle(this, createpasswordcss)
        ])
    }

    setBannerLogo() {
        const currentUrl = window.location.href;
        console.log('currentUrl :: ' + currentUrl);

        if (currentUrl.includes(this.mheedomainurl)) {
            this.bannerLogo = this.bannerLogoPurple; 
            this.pass_reqsectionClass = 'pass_reqsectionmhee';
        } else if (currentUrl.includes(this.domainurl)) {
            this.bannerLogo = bannerLogo; 
            this.pass_reqsectionClass = 'pass_reqsection';
        }
        console.log('Selected bannerLogo :: ' + this.bannerLogo);
    } 

    @wire(CurrentPageReference)
    WiredgetStateParameters(currentPageReference) {
        if (currentPageReference) {
            this.userId = currentPageReference.state.recordId;
            this.token = currentPageReference.state.token;
        }
    }

    get isGuestUser() {
        return isguest;  
    }

    handleChange(event) {
        this.password = event.target.value;

        if (this.password.trim() == '') {
            this.showPasswordLabel = false;
            this.emailclass = 'emailcls';
        }
        else {
            this.showPasswordLabel = true;
            this.emailclass = 'emailcls inputselected';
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
    passowrdclick(event){
        this.fireDataLayerEvent('new password', '', 'new password', '', 'MHEE_Organic_Reset_Password__c', '/mhee-organic-reset-password');
    }
    confrmpassowrdclick(event){
        this.fireDataLayerEvent('confirm new password', '', 'confirm new password', '', 'MHEE_Organic_Reset_Password__c', '/mhee-organic-reset-password');
    }
    handleChange1(event) {
        this.password1 = event.target.value;

        if (this.password1.trim() == '') {
            this.showConfirmPasswordLabel = false;
            this.passwordclass = 'input-container';
        }
        else {
            this.showConfirmPasswordLabel = true;
            this.passwordclass = 'input-container inputselected';
        }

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

    handlepasword(event) {
        this.password = event.target.value;
        if (this.password.trim() == '') {
            this.showPasswordLabel = false;
            this.passwordclass = 'input-container';
        }
        else {
            this.showPasswordLabel = true;
            this.passwordclass = 'input-container inputselected';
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

        this.fireDataLayerEvent('button', '', 'reset password', '', 'MHEE_Organic_Reset_Password__c', '/mhee-organic-reset-password');

        if (this.password != '' || this.password1 != '') {
            if(this.password === this.password1){
                this.errorval = false;
                this.inputclass = 'input-container';
                this.resetpassword();
            }else {
                this.errorval = true;
                this.inputclass = 'input-container1';
            }
        }
    }

    resetpassword() {
        orgresetPassword({ userId: this.userId, newPassword: this.password, token: this.token, domainurl: this.mheedomainurl })
        .then((result) => {
            if (result == 'Success!') {
                this.passPage = false;
                window.location.href = this.mheedomainurl+'/mhee-organic-success';
            } else {
                this.errorval = true;
                this.inputclass = 'input-container1';
            }
        })
        .catch((error) => {
            this.template.querySelector('c-custom-toast').showToast('error', error);
            this.errorval = true;
            this.inputclass = 'input-container1';
        })
    }

    fireDataLayerEvent(category, action, label, module, linkedtext, linkedurl) {

        // alert("entered datalaye event");
        
        this.dispatchEvent(new CustomEvent('datalayereventmodule', {

            detail: {
                data_design_category: category,
                data_design_action: action,
                data_design_label: label,
                data_design_module: module,
                page_type: 'registration',
                page_purpose: 'reset password',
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

    fireOnLoadEvent() {
        console.log('EVENT TRIGGERED');
        this.dispatchEvent(new CustomEvent('fireOnLoadEvent', {
            detail: {
                data_design_category: '',
                data_design_action: '',
                data_design_label: '',
                data_design_module: '',
                page_type: 'registration',
                page_purpose: 'reset password',
                page_audience: 'payor',
                page_marketname: 'united_states',
                page_region: 'us',
                page_contentclassification: 'non-commercial',
                link_text: 'Reset Password',                        
                link_url: '/mhee-organic-reset-password',
                content_saved: '',
                content_appointments: '',
                content_requests: '',
                content_name: '',
                page_localproductname: '',
                content_count: '',
                sfmc_id: '',
                sfmc_audience: '',
                page_url: location.href,
                page_title: 'Reset Password',
            },
            bubbles: true,
            composed: true
        }));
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