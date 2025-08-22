import { LightningElement, wire, track } from 'lwc';
import { CurrentPageReference } from 'lightning/navigation';
import banner from '@salesforce/resourceUrl/PurpleBanner';
import Welcomelogo from '@salesforce/resourceUrl/Welcomelogo';
import mheecreatepasswordcss from '@salesforce/resourceUrl/mheecreatepasswordcss';
import domainurl from '@salesforce/label/c.MSD_CORE_Domain_URL';
import Loginnewmoblogo from '@salesforce/resourceUrl/Loginnewmoblogo';
import getSiteNameAndAPIName from '@salesforce/apex/MSD_CORE_MFRSitePageConfiguration.getSiteNameAndAPIName';
import loginToPortals from '@salesforce/apex/CommunityAuthController.loginToPortals';
import { loadStyle } from 'lightning/platformResourceLoader';
import isguest from '@salesforce/user/isGuest';
import MSD_CORE_MHEE_LEARN_MORE from '@salesforce/label/c.MSD_CORE_MHEE_LEARN_MORE';
import MSD_CORE_MHEE_LEARN_MORE_DESCRPTION1 from '@salesforce/label/c.MSD_CORE_MHEE_LEARN_MORE_DESCRPTION1';
import MSD_CORE_MHEE_LEARN_MORE_DESCRPTION from '@salesforce/label/c.MSD_CORE_MHEE_LEARN_MORE_DESCRPTION';
import MSD_CORE_MHEE_WELCOME1 from '@salesforce/label/c.MSD_CORE_MHEE_WELCOME1';
import MSD_CORE_MHEE_LOGIN from '@salesforce/label/c.MSD_CORE_MHEE_LOGIN';
import MSD_CORE_MHEE_SIGNUP from '@salesforce/label/c.MSD_CORE_MHEE_SIGNUP';
import MSD_CORE_MHEE_Email from '@salesforce/label/c.MSD_CORE_MHEE_Email';
import MSD_CORE_MHEE_PASSWORD from '@salesforce/label/c.MSD_CORE_MHEE_PASSWORD';
import MSD_CORE_MHEE_PASSWORD_ERROR from '@salesforce/label/c.MSD_CORE_MHEE_PASSWORD_ERROR';
import MSD_CORE_MHEE_DIDNT_HAVE_ACCOUNT from '@salesforce/label/c.MSD_CORE_MHEE_DIDNT_HAVE_ACCOUNT';
import MSD_CORE_MHEE_FORGOT_PASSWORD from '@salesforce/label/c.MSD_CORE_MHEE_FORGOT_PASSWORD';
import mheedomainurl from '@salesforce/label/c.MSD_CORE_MHEE_Domain_URL';
import MSD_CORE_MHEE_REMEMBER_ME from '@salesforce/label/c.MSD_CORE_MHEE_REMEMBER_ME';
import MSD_CORE_MHEE_PERIOD from '@salesforce/label/c.MSD_CORE_MHEE_PERIOD';
import MSD_CORE_MHEE_QUESTION_MARK from '@salesforce/label/c.MSD_CORE_MHEE_QUESTION_MARK';
import mheeLoginPage from '@salesforce/resourceUrl/mheeLoginPage';
import getMaintenanceStatus from '@salesforce/apex/CommunityAuthController.getMaintenanceStatusMHEE';
//added for auto login
import autoLoginKey from '@salesforce/label/c.MSD_CORE_MFR_AUTO_LOGIN_KEY';
import autoLoginValue from '@salesforce/label/c.MSD_CORE_MFR_AUTO_LOGIN_VALUE';
import autoLoginUn from '@salesforce/label/c.MSD_CORE_MFR_AUTO_LOGIN_USER_NAME';
import autoLoginPs from '@salesforce/label/c.MSD_CORE_MFR_AUTO_LOGIN_PASSWORD';

export default class MSD_CORE_MHEE_Organic_Login extends LightningElement {
    label = { autoLoginKey, autoLoginValue, autoLoginUn, autoLoginPs };
    bannerLogo = banner;
    Welcomelogo = Welcomelogo;
    domainurl = domainurl;
    mheedomainurl = mheedomainurl;
    Loginnewmoblogo = Loginnewmoblogo;
    navigatelearnmore;
    navigatelearnmorename;
    welcomelink;
    welcomeapiname;
    ForgotpasswordNewlink;
    ForgotpasswordNewapiname;
    @track inputType = 'password';
    @track password = '';
    @track emailinp = '';
    @track isChecked;
    @track checkval = true;
    @track subscribe = false;
    @track userinformation;
    @track iserror = false;
    @track emailclass = 'emailcls';
    @track passwordclass = 'input-container';
    @track emaillabelclass = 'field-label';
    @track passwordlabelclass = 'field-label';
    eyeIcon = 'utility:hide';
    @track accountId;
    @track portalType;
    @track brandId;
    @track loginuserid;
    @track loginorgname;
    @track audiencerole;
    @track errormessage = '';
    learnMore = MSD_CORE_MHEE_LEARN_MORE;
    learnMoreDescription = MSD_CORE_MHEE_LEARN_MORE_DESCRPTION1;
    learnMoreDesc = MSD_CORE_MHEE_LEARN_MORE_DESCRPTION;
    welcome1 = MSD_CORE_MHEE_WELCOME1;
    login = MSD_CORE_MHEE_LOGIN;
    signup = MSD_CORE_MHEE_SIGNUP;
    email = MSD_CORE_MHEE_Email;
    passwordPlaceHolder = MSD_CORE_MHEE_PASSWORD;
    passwrodError = MSD_CORE_MHEE_PASSWORD_ERROR;
    didntHaveAccount = MSD_CORE_MHEE_DIDNT_HAVE_ACCOUNT;
    forgotPassword = MSD_CORE_MHEE_FORGOT_PASSWORD;
    rememberMe = MSD_CORE_MHEE_REMEMBER_ME;
    period = MSD_CORE_MHEE_PERIOD;
    questionmark = MSD_CORE_MHEE_QUESTION_MARK;
    showPasswordLabel = false;
    showEmailLabel = false;

    connectedCallback() {
        this.fireOnLoadEvent();
        this.checkMaintenanceStatus();
        if(!this.isGuestUser) {
            window.location.href = this.mheedomainurl+'/dashboard';
        }

        Promise.all([
            loadStyle(this, mheecreatepasswordcss)
        ])
        this.getsitename();
        this.getCookieValue(); 
        this.handleOTAutoLogin();
        
    }

    checkMaintenanceStatus() {
        getMaintenanceStatus()
            .then(result => {
                this.isMaintenanceMode = result;  // Set based on Apex result
                 if (this.isMaintenanceMode) {
                    window.location.href = this.mheedomainurl+'/maintenance-page'; // Change to your actual maintenance page URL
                }  
            })
            .catch(error => {
                console.error('Error fetching maintenance status:', error);
            });
    }

    renderedCallback() {
        Promise.all([
            loadStyle(this, mheeLoginPage)
        ]).then(() => {
            console.log('CSS Loaded');
        })
        .catch(error => {
            console.log('Error in loading CSS-->',{error});
        });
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
    
    // saving the email ans password to browser cookie
    saveToCookie() {
        const cookieName = 'MFRCookie';
        const cookieValue = JSON.stringify({
            email: this.emailinp,
            password: this.password
        });
        const daysToExpire = 30;
        this.setCookie(cookieName, cookieValue, daysToExpire);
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

    // getting the email ans password from browser cookie
    getCookieValue() {
        const cookieValue = this.getCookie('MFRCookie');
        if (cookieValue) {
            const cookieData = JSON.parse(cookieValue);
            this.emailinp = cookieData.email;
            this.password = cookieData.password;

            if (this.emailinp.trim() == '') {
                this.showEmailLabel = false;
                this.emailclass = 'emailcls';
            }
            else {
                this.showEmailLabel = true;
                this.emailclass = 'emailcls inputselected';
            }

            if (this.password.trim() == '') {
                this.showPasswordLabel = false;
                this.passwordclass = 'input-container';
            }
            else {
                this.showPasswordLabel = true;
                this.passwordclass = 'input-container inputselected';
            }
        }
    }

    getCookie(name) {
        const nameEQ = name + "=";
        const ca = document.cookie.split(';');
        for (let i = 0; i < ca.length; i++) {
            let c = ca[i];
            while (c.charAt(0) === ' ') c = c.substring(1, c.length);
            if (c.indexOf(nameEQ) === 0) return c.substring(nameEQ.length, c.length);
        }
        return null;
    }

    getsitename() {
        getSiteNameAndAPIName({ pageName: 'Learnmore' })
            .then((result) => {
                this.navigatelearnmore = this.addURLParameters(result.siteAPIName);
                this.navigatelearnmorename = result.siteName;
            })
            .catch((error) => {
                console.log(' User Calling Error' + JSON.stringify(error));
                this.error = error;
            });

        getSiteNameAndAPIName({ pageName: 'Attestation' })
            .then((result) => {
                this.welcomelink = this.addURLParameters(result.siteAPIName);
                this.welcomeapiname = result.siteName;
            })
            .catch((error) => {
                console.log(' User Calling Error' + JSON.stringify(error));
                this.error = error;
            });
        
        getSiteNameAndAPIName({ pageName: 'ForgotpasswordNew' })
            .then((result) => {
                this.ForgotpasswordNewlink = result.siteAPIName;
                this.ForgotpasswordNewapiname = result.siteName;
            })
            .catch((error) => {
                console.log(' User Calling Error' + JSON.stringify(error));
                this.error = error;
            });
    }

    addURLParameters(url) {
        if (!url.includes('?')) {
            url += '?';
        } else {
            url += '&';
        }
        url += 'pType=' + this.portalType + '&recordId=' + this.accountId;
        return url;
    }

    togglePasswordVisibility() {
        this.inputType = this.inputType === 'password' ? 'text' : 'password';
        this.eyeIcon = this.inputType === 'password' ? 'utility:hide' : 'utility:preview';
    }

    handleChange(event) {
        this.emailinp = event.target.value;
        
        if (this.emailinp.trim() == '') {
            this.showEmailLabel = false;
            this.emailclass = 'emailcls';
            this.emaillabelclass = 'field-label';
        }
        else {
            this.showEmailLabel = true;
            this.emailclass = 'emailcls inputselected';
            this.emaillabelclass = 'field-label field-label-purple';
        }
    }

    handlepasword(event) {
        this.password = event.target.value;
        
        if (this.password.trim() == '') {
            this.showPasswordLabel = false;
            this.passwordclass = 'input-container';
            this.passwordlabelclass = 'field-label';
        }
        else {
            this.showPasswordLabel = true;
            this.passwordclass = 'input-container inputselected';
            this.passwordlabelclass = 'field-label field-label-purple';
        }
    }

    handleCheckboxChange(event) {
        this.loginuserid = '';
        this.audiencerole = '';
        this.fireDataLayerEvent('checkbox', '', 'checkbox', '', 'MHEE_Organic_Login__c', '/mhee-organic-login');
        this.subscribe = event.target.checked;
    }

    handleOTAutoLogin() {
        //alert('autologinentered');
        const queryParamPath = window.location.search;
        console.log('queryParamPath ' + queryParamPath);
        if (queryParamPath) {
            const urlParams = new URLSearchParams(queryParamPath);
            //alert('urlParams>>>>>' + urlParams);
            //alert('autoLoginKey ' + urlParams.get('autoLoginKey'));
            //alert('autoLoginValue ' + urlParams.get('autoLoginValue'));
            //alert('this.label.autoLoginKey ' + this.label.autoLoginKey);
            //alert('this.label.autoLoginValue ' + this.label.autoLoginValue);
            //alert('urlParams.get(this.label.autoLoginKey)' + urlParams.get(this.label.autoLoginKey));

            console.log('urlParams ' + urlParams);
            console.log('urlParams ' + urlParams.get('autoLoginKey'));
            // if (urlParams && urlParams.get(this.label.autoLoginKey) && urlParams.get(this.label.autoLoginValue) === this.label.autoLoginValue) {
            if (urlParams && urlParams.get('autoLoginKey') === this.label.autoLoginKey && urlParams.get('autoLoginValue') === this.label.autoLoginValue) {
                this.emailinp = this.label.autoLoginUn;
                this.password = this.label.autoLoginPs;
                //alert('this.emailinp>>>>>' + this.emailinp);
                //alert('this.password>>>>>' + this.password);
                //this.handleApexLogin();
                this.handlelogin();
            }

        }
    }

    handlelogin(event) {
        console.log('portalType 1 :: '+this.portalType);
        if(this.subscribe == true && this.emailinp && this.password){
            this.saveToCookie(); 
        }
        if (this.emailinp && this.password) {
            //event.preventDefault();
            console.log('portalType 2 :: '+this.portalType);
            loginToPortals({ emailval: this.emailinp, passval: this.password, remberval: this.subscribe, brandId: this.brandId, portaltype: "MHEE"})
                .then(result => {
                    if (result.loginurl.startsWith('http')) {
                        this.iserror = false;
                        this.emailclass = 'emailcls';
                        this.emaillabelclass = 'field-label';
                        this.passwordclass = 'input-container';
                        
                        this.passwordlabelclass = 'field-label';
                        this.loginuserid = result.userid;
                        this.loginorgname = result.orgname;
                        this.audiencerole = result.contactrole !== undefined ? result.contactrole : '';
                        
                        localStorage.setItem('SFMCID', result.userid);
                        localStorage.setItem('ORGANIZATION', result.orgname !== undefined ? result.orgname : '');
                        localStorage.setItem('SFMCAUDIENCE', result.contactrole !== undefined ? result.contactrole : '');
                        this.fireDataLayerEventLogin(this.loginuserid, this.audiencerole, this.loginorgname);
                        
                        this.fireDataLayerEvent('button', '', 'login', '', 'MHEE_Organic_Login__c', '/mhee-organic-login');
                        window.location.href = result.loginurl;
                    } else {
                        console.log('ELSE');
                        this.loginuserid = '';
                        this.audiencerole = '';
                        this.errormessage = 'loginurl is incorrect';
                        this.fireDataLayerEventLoginfailure(this.errormessage);
                        //alert('1');
                        this.fireDataLayerEvent('button', '', 'login error', '', 'MHEE_Organic_Login__c', '/mhee-organic-login');
                    }
                })
                .catch(error => {
                    console.log('error' + JSON.stringify(error));
                    this.iserror = true;
                    this.emailclass = 'emailclserror';
                    this.emaillabelclass = 'field-label labelerror';
                    this.passwordclass = 'input-container1';
                    this.passwordlabelclass = 'field-label labelerror';
                    this.loginuserid = '';
                    //this.loginuserid = '';
                    this.audiencerole = '';
                    this.errormessage = error.body.message;
                    //alert('2');
                    //alert(JSON.stringify(error));
                    this.fireDataLayerEventLoginfailure(this.errormessage);
                    this.fireDataLayerEvent('button', '', 'login error', '', 'MHEE_Organic_Login__c', '/mhee-organic-login');
                });

        } else {
            this.iserror = true;
            this.emailclass = 'emailclserror';
            this.emaillabelclass = 'field-label labelerror';
            this.passwordclass = 'input-container1';
            this.passwordlabelclass = 'field-label labelerror';
            this.loginuserid = '';
            //this.loginuserid = '';
            this.audiencerole = '';
            this.errormessage = 'email and password is not available';
            //alert('3');
            this.fireDataLayerEventLoginfailure(this.errormessage);
            this.fireDataLayerEvent('button', '', 'login error', '', 'MHEE_Organic_Login__c', '/mhee-organic-login');
        }
    }
    
    learnmoreClick() {
        this.loginuserid = '';
        this.audiencerole = '';
        this.fireDataLayerEvent('link', '', 'learn more', '', 'MHEE_Organic_Login__c', '/mhee-organic-login');
        var url = this.mheedomainurl+'/mhee-organic-learn-more' + this.addParameters();
        
        window.location.href = url;
    }

    forgotpasswordClick() {
        this.loginuserid = '';
        this.audiencerole = '';
        this.fireDataLayerEvent('link', '', 'forgot password', '', 'MHEE_Organic_Login__c', '/mhee-organic-login');
        var url = this.mheedomainurl+'/mhee-organic-forgot-password' + this.addParameters();
        
        window.location.href = url;
    }

    signupClick() {
        this.loginuserid = '';
        this.audiencerole = '';
        this.fireDataLayerEvent('link', '', 'sign up', '', 'MHEE_Organic_Login__c', '/mhee-organic-login');
        var url = this.domainurl+'/organic-attestation' + this.addParameters();
        
        window.location.href = url;
    }
    emailclick(){
        this.loginuserid = '';
        this.audiencerole = '';
        this.fireDataLayerEvent('email', '', 'email', '', 'MHEE_Organic_Login__c', '/mhee-organic-login'); 
    }
    passwordclick(){
        this.loginuserid = '';
        this.audiencerole = '';
        this.fireDataLayerEvent('password', '', 'password', '', 'MHEE_Organic_Login__c', '/mhee-organic-login'); 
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

fireDataLayerEvent(category, action, label, module, linkedtext, linkedurl) {

        // alert("entered datalaye event");
        
        this.dispatchEvent(new CustomEvent('datalayereventmodule', {

            detail: {
                data_design_category: category,
                data_design_action: action,
                data_design_label: label,
                data_design_module: module,
                page_type: 'login',
                page_purpose: 'login',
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
                sfmc_id: this.loginuserid,
                sfmc_audience: this.audiencerole,
                page_url: location.href,
                page_title: 'login',

            },
            bubbles: true,
            composed: true
        }));
    }

    fireDataLayerEventLogin(loginuserid, audiencerole, loginorgname) {
      
        this.dispatchEvent(new CustomEvent('jnrEventLibGA4loginsuccess', {

            detail: {
                'sfmc_id': loginuserid, 
                'sfmc_audience': audiencerole, 
				'user_organization': loginorgname 
            },
            bubbles: true,
            composed: true
        }));
    }

    fireDataLayerEventLoginfailure(errormessage) {

        this.dispatchEvent(new CustomEvent('jnrEventLibGA4loginfailure', {

            detail: {
                'error_type': errormessage,
				'sfmc_id': this.loginuserid,
                'sfmc_audience': this.audiencerole,
				'user_organization': ''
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
                page_purpose: 'login',
                page_audience: 'payor',
                page_marketname: 'united_states',
                page_region: 'us',
                page_contentclassification: 'non-commercial',
                link_text: 'Login',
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
                page_title: 'login',
            },
            bubbles: true,
            composed: true
        }));
    }

}