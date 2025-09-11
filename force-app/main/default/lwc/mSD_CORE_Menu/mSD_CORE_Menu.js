import { LightningElement, wire, track } from 'lwc';
import communityPath from '@salesforce/community/basePath';
import imgpopup from '@salesforce/resourceUrl/imgpopup';
import avtar from '@salesforce/resourceUrl/avtar'
import firstimg from '@salesforce/resourceUrl/firstimg'
import secimg from '@salesforce/resourceUrl/secimg'
import phone from '@salesforce/resourceUrl/msd_phone'
import email from '@salesforce/resourceUrl/msd_email'
import noprofile from '@salesforce/resourceUrl/noprofile';
import getPrimaryExecutive from '@salesforce/apex/MSD_CORE_Dashboard.getPrimaryExecutive';
import USER_ID from "@salesforce/user/Id";
import mirSearchUrl from '@salesforce/label/c.MSD_CORE_MedicalInfo_Url';
import { NavigationMixin } from 'lightning/navigation';
import whitearrow from '@salesforce/resourceUrl/whitearrow';
import crossmark from '@salesforce/resourceUrl/cross';
import RightTopArrow from '@salesforce/resourceUrl/RightTopArrow';
import getEnableDisease from '@salesforce/apex/MSD_CORE_Dashboard.getEnableDisease';
import isGuestUser from '@salesforce/user/isGuest';
import MSD_CORE_MedicalInfo_Url from '@salesforce/label/c.MSD_CORE_MedicalInfo_Url';
import MSD_CORE_MedicalSettings_Url from '@salesforce/label/c.MSD_CORE_MedicalSettings_Url';
import getContactRole from '@salesforce/apex/MSD_CORE_ProductList.getContactRole';
import larrow from '@salesforce/resourceUrl/larrow';
import navigationarrow from '@salesforce/resourceUrl/navigationarrow';
import HeaderArrow from '@salesforce/resourceUrl/menuarrownew';
import domainurl from '@salesforce/label/c.MSD_CORE_Domain_URL';
import MSD_CORE_MHEE_Domain_URL from '@salesforce/label/c.MSD_CORE_MHEE_Domain_URL';
import lockblack from '@salesforce/resourceUrl/lockiconblack';
import Mheelogouticon from '@salesforce/resourceUrl/Mheelogouticon';
import getAllSiteNameAndAPINames from '@salesforce/apex/MSD_CORE_MHEESitePageConfiguration.getAllSiteNameAndAPINames';
import Mheemenuhead from '@salesforce/label/c.Mheemenuhead';
import Mheemenuprotal from '@salesforce/label/c.Mheemenuprotal';
import menudashboard from '@salesforce/label/c.menudashboard';
import MSD_CORE_MHEE_AMCP_Dossiers from '@salesforce/label/c.MSD_CORE_MHEE_AMCP_Dossiers';
import MSD_CORE_MHEE_Pipeline_Information from '@salesforce/label/c.MSD_CORE_MHEE_Pipeline_Information';
import MheemenuDiseaseinfo from '@salesforce/label/c.MSD_CORE_Disease_information_Caps';
import MheemenuRequestandAppointment from '@salesforce/label/c.MheemenuRequestandAppointment';
import MheemenuAccountsettings from '@salesforce/label/c.MheemenuAccountsettings';
import Medical_Information_Label from '@salesforce/label/c.MSD_CORE_MHEE_MIR_Request_Label';
import MheemenuHome from '@salesforce/label/c.MheemenuHome';
import MSD_CORE_MHEE_LEARN_MORE from '@salesforce/label/c.MSD_CORE_MHEE_LEARN_MORE';
import MheemenuViewMerck from '@salesforce/label/c.MheemenuViewMerck';
import Mheemfrlabel from '@salesforce/label/c.Mheemfrlabel';
import MFRpopupinfo1 from '@salesforce/label/c.MFRpopupinfo1';
import MFRpopupinfo2 from '@salesforce/label/c.MFRpopupinfo2';
import ContinueMfrLabel from '@salesforce/label/c.ContinueMfrLabel';
import ReturnMheeLabel from '@salesforce/label/c.ReturnMheeLabel';
import MheeMenuContacts from '@salesforce/label/c.MheeMenuContacts';
import MheeMenuinfo1 from '@salesforce/label/c.MheeMenuinfo1';
import MheeMenuLoginInfo from '@salesforce/label/c.MheeMenuLoginInfo';
import MSD_CORE_MHEE_LOGIN from '@salesforce/label/c.MSD_CORE_MHEE_LOGIN';
import MheeMenuLeavingMerck from '@salesforce/label/c.MheeMenuLeavingMerck';
import MheeMenuRedirect from '@salesforce/label/c.MheeMenuRedirect';
import MheeMenuContinue from '@salesforce/label/c.MheeMenuContinue';
import MheeMenuReturn from '@salesforce/label/c.MheeMenuReturn';
import MSD_Core_MHEE_Footer_Job_Code from '@salesforce/label/c.MSD_Core_MHEE_Footer_Job_Code';
import MSD_Core_MHEE_welcome_jobe_code from '@salesforce/label/c.MSD_Core_MHEE_welcome_jobe_code';
import mheedomain from '@salesforce/label/c.MSD_CORE_MHEE_Domain_URL';
import MSD_Core_MHEE_Publications from '@salesforce/label/c.MSD_Core_MHEE_Publications';
import MSD_Core_MHEE_Congress_Presentations from '@salesforce/label/c.MSD_Core_MHEE_Congress_Presentations';
import MSD_Core_MHEE_Congress_Presentations_Page_URL from '@salesforce/label/c.MSD_Core_MHEE_Congress_Presentations_Page_URL';


export default class MSD_CORE_Menu extends NavigationMixin(LightningElement) {
    @track datasetidval;
    @track logouturl;
    @track contactrole = '';
    @track localPart;
    @track domain;
    @track diseaseEnable = false;
    @track layouts = 'layoutmain';
    @track showResponse = false;     //For Mobile Screen
    @track siteAPINames;
    @track siteNames;

    mheedomain = mheedomain;
    isGuestUser = isGuestUser;
    lockiconblack = lockblack;
    mirSearchUrl = mirSearchUrl;
    Mheemenuhead = Mheemenuhead;
    Mheemenuprotal = Mheemenuprotal;
    menudashboard = menudashboard;
    Mheelogouticon = Mheelogouticon;
    MheemenuDiseaseinfo = MheemenuDiseaseinfo;
    MSD_Core_MHEE_Publications = MSD_Core_MHEE_Publications;
    MSD_CORE_MHEE_AMCP_Dossiers = MSD_CORE_MHEE_AMCP_Dossiers;
    MSD_CORE_MHEE_Pipeline_Information = MSD_CORE_MHEE_Pipeline_Information;
    MSD_CORE_MHEE_Domain_URL = MSD_CORE_MHEE_Domain_URL;
    MheemenuRequestandAppointment = MheemenuRequestandAppointment;
    MheemenuAccountsettings = MheemenuAccountsettings;
    Medical_Information_Label = Medical_Information_Label;
    MheemenuHome = MheemenuHome;
    MSD_CORE_MHEE_LEARN_MORE = MSD_CORE_MHEE_LEARN_MORE;
    MheemenuViewMerck = MheemenuViewMerck;
    Mheemfrlabel = Mheemfrlabel;
    MFRpopupinfo1 = MFRpopupinfo1;
    MFRpopupinfo2 = MFRpopupinfo2;
    ContinueMfrLabel = ContinueMfrLabel;
    ReturnMheeLabel = ReturnMheeLabel;
    MheeMenuContacts = MheeMenuContacts;
    MheeMenuinfo1 = MheeMenuinfo1;
    MheeMenuLoginInfo = MheeMenuLoginInfo;
    MSD_CORE_MHEE_LOGIN = MSD_CORE_MHEE_LOGIN;
    MheeMenuLeavingMerck = MheeMenuLeavingMerck;
    MheeMenuRedirect = MheeMenuRedirect;
    MheeMenuContinue = MheeMenuContinue;
    MheeMenuReturn = MheeMenuReturn;
    imgpopup = imgpopup;
    avtar = avtar;
    domainurl = domainurl;
    firstimg = firstimg;
    secimg = secimg;
    phone = phone;
    email = email;
    noprofile = noprofile;
    primaryExecutive;
    warrow = whitearrow;
    cross = crossmark;
    showExternalSiteWarning = false;
    righttoparrow = RightTopArrow;
    leftarrow = larrow;         //For Mobile Screen
    navarrow = navigationarrow;         //For Mobile Screen
    HeaderArrow = HeaderArrow;   //For Mobile Screen
    MSD_Core_MHEE_Footer_Job_Code = MSD_Core_MHEE_Footer_Job_Code;
    MSD_Core_MHEE_welcome_jobe_code = MSD_Core_MHEE_welcome_jobe_code;
    cross = crossmark;  //For Mobile Screen 
    MSD_Core_MHEE_Congress_Presentations = MSD_Core_MHEE_Congress_Presentations;
    MSD_Core_MHEE_Congress_Presentations_Page_URL = MSD_Core_MHEE_Congress_Presentations_Page_URL

    connectedCallback() {
        sessionStorage.setItem("SFMC_ID", USER_ID);
        if (this.isGuestUser) {
            this.layouts = 'layoutmain1';
        }
    }

    showpopup() {
        this.showResponse = true;
    }

    @wire(getContactRole, { userId: USER_ID })
    wiredgetContactRole(value) {
        const { data, error } = value;
        if (data) {
            this.contactrole = data;
        }
        else {
            this.contactrole = '';
        }
        if (error) {
            console.log({ error });
        }
        this.fireOnLoadEvent();
    }

    @wire(getPrimaryExecutive, { userId: USER_ID })
    wiredPrimaryExecutive({ error, data }) {
        if (data) {
            this.primaryExecutive = data.map(row => ({
                ...row,
                Email: this.getEmailBody(row.Email),
                fullPhotoURL: row.FullPhotoUrl,   //mukesh
                MediumPhotoUrl: row.MediumPhotoUrl,  //mukesh 
                primaryemail: this.getprimaryemail(row.Email),
                emailfirstpart: this.localPart,
                emailsecondpart: this.domain,
                isPicturePresent: this.hasProfilePicture(row.FullPhotoUrl),
                formatNumber: this.getFormattedPhnNumber(row.Phone),
                formatEmail: this.getFormattedEmail(row.Email),
                isPhoneAvailable: this.hasPhoneNumber(row.Phone),
                isEmailAvailable: this.hasEmail(row.Email)
            }));
            if (this.primaryExecutive.length > 0) {
                this.showPrimaryExecutive = true;
            } else {
                this.showPrimaryExecutive = false;
            }
        }
        if (error) {
            console.log({ error });
        }
    }

    @wire(getEnableDisease)
    WiredgetEnableDisease({ error, data }) {

        if (data) {
            this.diseaseEnable = data;
        }
        if (error) {
            console.log({ error });
        }
    }

    hasProfilePicture(photourl) {
        if (photourl.indexOf('/profilephoto/005/F') > -1) {
            return false;
        } else {
            return true;
        }
    }

    handlegaevent(event) {
        let lablname = event.currentTarget.dataset.name;
        if (lablname == 'phone') {
            this.fireDataLayerEvent('link', '', 'phone', '', 'Menu__c', '/menu');
        } else if (lablname == 'email') {
            this.fireDataLayerEvent('link', '', 'email', '', 'Menu__c', '/menu');
        }
    }

    getprimaryemail(email) {
        this.primaryemail = email;

        const emailcompl = email;
        const parts = emailcompl.split("@");

        this.localPart = parts[0];
        this.domain = parts[1];
        this.primaryemail = this.localPart + '<wbr>@' + this.domain;

        return this.primaryemail;
    }

    onclickhandler() {
        this.fireDataLayerEvent('button', '', 'login', '', 'Menu__c', '/menu');
        window.location.href = this.MSD_CORE_MHEE_Domain_URL + '/mhee-organic-login'
    }

    getEmailBody(emailfieldval) {
        var emailval = emailfieldval;
        var width = screen.width;
        var emailname = emailval.substring(0, emailval.lastIndexOf("@"));
        var domain = emailval.substring(emailval.lastIndexOf("@") + 1);
        var finalemail;

        if (width < 768) {
            if (emailname.length >= 8) {
                let newemailname = emailname.substring(0, 5) + '...' + '@' + domain;
                this.primaryemail = newemailname;
                finalemail = newemailname;
            }
            else {
                this.primaryemail = emailname;
                finalemail = emailval;
            }
        }
        else {
            if (emailname.length >= 25) {
                let newemailname = emailname.substring(0, 21) + '...' + '@' + domain;
                this.primaryemail = newemailname;
                finalemail = newemailname;
            }
            else {
                this.primaryemail = emailval;
                finalemail = emailval;
            }
        }
        return finalemail;
    }

    // For getting all Sites API Name and Url
    @wire(getAllSiteNameAndAPINames)
    WiredgetSiteNameAndAPIName({ error, data }) {
        if (data) {
            this.siteAPINames = data.siteAPINames;
            this.siteNames = data.siteNames;
        }
        if (error) {
            console.log({ error });
        }
    }

    handleNavigation(event) {
        let navigation = event.currentTarget.dataset.id;
        switch (navigation) {
            case 'logout': 
                this.logouturl = communityPath + '/secur/logout.jsp?retUrl=' + communityPath + '/mhee-organic-welcome';
                window.location.href = this.logouturl;
                break;
            case 'Home':
                this.fireDataLayerEvent('top_nav_primary', '', 'home', 'navigation', 'menu', '/menu');
                window.location.href = this.MSD_CORE_MHEE_Domain_URL + '/mhee-organic-welcome';
                break;
            case 'publications':
                //this.fireDataLayerEvent('top_nav_primary', '', 'home', 'navigation', 'menu', '/menu');
                window.location.href = this.MSD_CORE_MHEE_Domain_URL + '/publication';
                break;
            case 'congressPresentation':
                window.location.href = this.MSD_CORE_MHEE_Domain_URL + this.MSD_Core_MHEE_Congress_Presentations_Page_URL;
                break;
            case 'Learn More':
                this.fireDataLayerEvent('top_nav_primary', '', 'learnmore', 'navigation', 'menu', '/menu');
                window.location.href = this.MSD_CORE_MHEE_Domain_URL + '/mhee-organic-learn-more';
                break;
            case 'dashboard':
                this.fireDataLayerEvent('top_nav_primary', '', 'dashboard', 'navigation', this.siteNames.Dashboard, this.siteAPINames.Dashboard); //Event Added
                this.navigation(this.siteAPINames.Dashboard, this.siteNames.Dashboard);
                break;
            case 'amcpDossiers':
                this.fireDataLayerEvent('top_nav_primary', '', 'amcpDossiers', 'navigation', this.siteNames.Dashboard, this.siteAPINames.Dashboard); //Event Added
                this.navigation(this.siteAPINames.AmcpDossiers, this.siteNames.AmcpDossiers);
                break;
            case 'mhee':
                this.fireDataLayerEvent('button', '', 'return to mhee portal', 'modal', 'Home', '/'); //Event Added
                this.navigation(this.siteAPINames.Dashboard, this.siteNames.Dashboard);
                break;
            case 'pipeline':
                this.fireDataLayerEvent('top_nav_primary', '', 'pipeline', 'navigation', this.siteNames.Pipeline, this.siteAPINames.Pipeline); //Event Added
                this.navigation(this.siteAPINames.Pipeline, this.siteNames.Pipeline);
                break;
            case 'settings':
                this.showExternalSiteWarning = true;
                this.datasetidval = 'medicalsettings';
                this.fireDataLayerEvent('top_nav_primary', '', 'settings', 'navigation', this.datasetidval, this.datasetidval); //Event Added
                break;
            case 'medicalinfo':
                window.location.href = this.MSD_CORE_MHEE_Domain_URL + this.mirSearchUrl;
                //window.open(this.mirSearchUrl);
                break;
            case 'medicalinfonavigate':
                this.fireDataLayerEvent('button', '', 'medical information', 'modal', MSD_CORE_MedicalInfo_Url, MSD_CORE_MedicalInfo_Url); //Event Added
                window.location.href = this.MSD_CORE_MHEE_Domain_URL + this.mirSearchUrl;
                //window.open(MSD_CORE_MedicalInfo_Url, '_blank');
                break;
            case 'medicalsettings':
                this.fireDataLayerEvent('button', '', 'account settings', 'modal', MSD_CORE_MedicalInfo_Url, MSD_CORE_MedicalSettings_Url); //Event Added
                window.open(MSD_CORE_MedicalSettings_Url, '_blank');
                break;
            case 'disease':
                this.fireDataLayerEvent('top_nav_primary', '', 'disease', 'navigation', this.siteNames.DiseaseInformation, this.siteAPINames.DiseaseInformation); //Event Added
                this.navigation(this.siteAPINames.DiseaseInformation, this.siteNames.DiseaseInformation);
                break;
            case 'request':
                this.fireDataLayerEvent('top_nav_primary', '', 'request', 'navigation', this.siteNames.RequestAppointment, this.siteAPINames.RequestAppointment); //Event Added
                this.navigation(this.siteAPINames.RequestAppointment, this.siteNames.RequestAppointment);
                break;
            default:
                break;
        }
    }

    navigation(name, url) {
        this[NavigationMixin.Navigate]({
            type: 'standard__webPage',
            attributes: {
                name: name,
                url: url
            }
        });
    }

    closeResponse(event) {
        this.showExternalSiteWarning = false;
        this.fireDataLayerEvent('button', '', 'back to screen_X', 'modal', 'Menu__c', '/menu');
    }

    closeResponse() {
        this.showResponse = false;
    }

    closeResponseMobile() {
        this.showExternalSiteWarning = false;
    }

    handleHealthEconomicEvidence() {
        window.open(this.domainurl + '/dashboard', "_blank");
    }

    fireDataLayerEvent(category, action, label, module, linkedtext, linkedurl) {
        this.dispatchEvent(new CustomEvent('datalayereventmodule', {
            detail: {
                data_design_category: category,
                data_design_action: action,
                data_design_label: label,
                data_design_module: module,
                page_type: 'menu',
                page_purpose: 'site navigation',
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
                sfmc_id: (USER_ID !== null && USER_ID !== undefined && USER_ID !== '') ? USER_ID : '',
                sfmc_audience: (this.contactrole !== null && this.contactrole !== undefined && this.contactrole !== '') ? this.contactrole : '',
                page_url: location.href,
                page_title: 'menu',
            },
            bubbles: true,
            composed: true
        }));
    }

    //Google Analytics Event
    fireOnLoadEvent() {
        this.dispatchEvent(new CustomEvent('fireOnLoadEvent', {
            detail: {
                data_design_category: '',
                data_design_action: '',
                data_design_label: '',
                data_design_module: '',
                page_type: 'menu',
                page_purpose: 'site navigation',
                page_audience: 'payor',
                page_marketname: 'united_states',
                page_region: 'us',
                page_contentclassification: 'non-commercial',
                link_text: 'Menu__c',
                link_url: '/menu',
                content_saved: '',
                content_appointments: '',
                content_requests: '',
                content_name: '',
                page_localproductname: '',
                content_count: '',
                sfmc_id: (USER_ID !== null && USER_ID !== undefined && USER_ID !== '') ? USER_ID : '',
                sfmc_audience: (this.contactrole !== null && this.contactrole !== undefined && this.contactrole !== '') ? this.contactrole : '',
                page_url: location.href,
                page_title: 'menu',
            },
            bubbles: true,
            composed: true
        }));
    }

    hasPhoneNumber(phoneNumber) {
        if (phoneNumber === null) {
            return false;
        }

        return true;
    }

    hasEmail(email) {
        if (email === null) {
            return false;
        }

        return true;
    }

    //  <!-- Mukesh -->
    getFormattedPhnNumber(phnNumber) {
        let formattedNumber = "tel:";
        formattedNumber += phnNumber;
        return formattedNumber;
    }

    //  <!-- Mukesh -->
    getFormattedEmail(email) {
        let formattedemail = "mailto:";
        formattedemail += email;
        return formattedemail;
    }
}