import { LightningElement, wire, track } from 'lwc';
import { NavigationMixin } from 'lightning/navigation';
import newlogo2 from '@salesforce/resourceUrl/banner';
import newlogo6 from '@salesforce/resourceUrl/active2';
import newlogo7 from '@salesforce/resourceUrl/rightarrow2';
import document from '@salesforce/resourceUrl/calender';
import newlogo9 from '@salesforce/resourceUrl/downarrow';
import uparrow from '@salesforce/resourceUrl/uparrowicon';
import banner from '@salesforce/resourceUrl/PurpleBanner';
import mheedashpipeimg1 from '@salesforce/resourceUrl/mheedashpipeimg1'; 
import mheedashpipeimg2 from '@salesforce/resourceUrl/mheedashpipeimg2';
import MheeDashboardbigtile from '@salesforce/resourceUrl/MheeDashboardbigtile';
import whitearrow from '@salesforce/resourceUrl/whitearrow';
import mheeearrowexp from '@salesforce/resourceUrl/mheeearrowexp';
import accounticon from '@salesforce/resourceUrl/account';
import usericon from '@salesforce/resourceUrl/MSD_CORE_Usericon';
import phone from '@salesforce/resourceUrl/MSD_CORE_Phone';
import bookicon from '@salesforce/resourceUrl/ActiveMHEE';
import noprofile from '@salesforce/resourceUrl/noprofile';
import message from '@salesforce/resourceUrl/MSD_CORE_Message';
import USER_ID from "@salesforce/user/Id";
import getPrimaryExecutive from '@salesforce/apex/MSD_CORE_Dashboard.getPrimaryExecutive';
import getAllConfigurations from '@salesforce/apex/MSD_CORE_Dashboard.getAllConfigurations';
import getAllSiteNameAndAPINames from '@salesforce/apex/MSD_CORE_MHEESitePageConfiguration.getAllSiteNameAndAPINames';
import getContactRole from '@salesforce/apex/MSD_CORE_ProductList.getContactRole';
import mheedomain from '@salesforce/label/c.MSD_CORE_MHEE_Domain_URL';
import mfrportalurl from '@salesforce/label/c.MSD_CORE_Domain_URL';
import MheeBrowseAllButtonLabel from '@salesforce/label/c.MheeBrowseAllButtonLabel';
import MheeAppointmentHeading from '@salesforce/label/c.MheeAppointmentHeading';
import MheeAppointmentsdescription from '@salesforce/label/c.MheeAppointmentsdescription';
import Mheelookingformorehead from '@salesforce/label/c.Mheelookingformorehead';
import Mheecheckoutlabel from '@salesforce/label/c.Mheecheckoutlabel';
import Mheemfrlabel from '@salesforce/label/c.Mheemfrlabel';
import ReturnMheeLabel from '@salesforce/label/c.ReturnMheeLabel';   
import MSD_Core_MHEE_Publications from '@salesforce/label/c.MSD_Core_MHEE_Publications'; 
import MSD_Core_MHEE_Congress_Presentations from '@salesforce/label/c.MSD_Core_MHEE_Congress_Presentations';
import MSD_Core_MHEE_Congress_Presentations_Page_URL from '@salesforce/label/c.MSD_Core_MHEE_Congress_Presentations_Page_URL'; 
import Mheemfrdescription from '@salesforce/label/c.Mheemfrdescription';
import MSD_CORE_MHEE_MIR_Search_URL from '@salesforce/label/c.MSD_CORE_MedicalInfo_Url';
import MFRpopupinfo1 from '@salesforce/label/c.MFRpopupinfo1';
import MFRpopupinfo2 from '@salesforce/label/c.MFRpopupinfo2';
import ContinueMfrLabel from '@salesforce/label/c.ContinueMfrLabel';
import crossmark from '@salesforce/resourceUrl/cross';
import Mheecontactbanner from '@salesforce/resourceUrl/Mheecontactbanner';
import MHEEImages from '@salesforce/resourceUrl/MHEEImages';
import medicalInformation from '@salesforce/label/c.MSD_CORE_Medical_information_Caps';
import MheemenuDiseaseinfo from '@salesforce/label/c.MSD_CORE_Disease_information_Caps';
import MSD_CORE_MHEE_AMCP_Dossiers from '@salesforce/label/c.MSD_CORE_MHEE_AMCP_Dossiers';
import getActiveRequests from '@salesforce/apex/MSD_CORE_RequestController.getActiveRequestsTest';
import getMeetingsWrapper from '@salesforce/apex/MSD_CORE_RequestController.getMeetingRequestsWrapper';
const monthShortNames = ["JAN", "FEB", "MAR", "APR", "MAY", "JUN", "JUL", "AUG", "SEP", "OCT", "NOV", "DEC"];

export default class MSD_CORE_Dashboard extends NavigationMixin(LightningElement) {
    docicon = document;             //Calender icon
    uparrowimg = uparrow;
    logo5 = newlogo2;               //Banner image
    logo7 = newlogo6;               //Active icon
    logo8 = newlogo7;               //Arrow icon
    logo10 = newlogo9;               //Down Arrow icon
    bannerimg = banner;
    cross = crossmark;
    mheedomain = mheedomain;
    MHEEImages = MHEEImages;
    MFRpopupinfo2 = MFRpopupinfo2;
    MFRpopupinfo1 = MFRpopupinfo1;
    ContinueMfrLabel = ContinueMfrLabel;
    MheeDashboardbigtile = MheeDashboardbigtile;
    ReturnMheeLabel = ReturnMheeLabel;
    Mheecontactbanner = Mheecontactbanner;
    MheeBrowseAllButtonLabel = MheeBrowseAllButtonLabel;
    MheeAppointmentHeading = MheeAppointmentHeading;
    MheeAppointmentsdescription = MheeAppointmentsdescription;
    Mheelookingformorehead = Mheelookingformorehead;
    Mheecheckoutlabel = Mheecheckoutlabel;
    Mheemfrlabel = Mheemfrlabel;
    Mheemfrdescription = Mheemfrdescription;
    MSD_Core_MHEE_Publications = MSD_Core_MHEE_Publications;
    MSD_Core_MHEE_Congress_Presentations_Page_URL = MSD_Core_MHEE_Congress_Presentations_Page_URL;
    MSD_Core_MHEE_Congress_Presentations = MSD_Core_MHEE_Congress_Presentations;
    MSD_CORE_MHEE_MIR_Search_URL = MSD_CORE_MHEE_MIR_Search_URL;
    MSD_CORE_MHEE_AMCP_Dossiers = MSD_CORE_MHEE_AMCP_Dossiers;
    mheedashpipeimg1 = mheedashpipeimg1;
    mheedashpipeimg2 = mheedashpipeimg2;
    warrow = whitearrow;
    book = bookicon;
    mheeearrowexp = mheeearrowexp;
    accicon = accounticon;
    phoneicon = phone;
    messageicon = message;
    user = usericon;
    noprofile = noprofile
    mfrportalurl = mfrportalurl;
    medicalInformation = medicalInformation;
    MheemenuDiseaseinfo = MheemenuDiseaseinfo;
    @track primaryExecutive;
    @track showPrimaryExecutive = false;

    // @track imagebgcls;
    @track pipelinepage;
    @track pipelinepageapi;
    @track contactrole = '';
    @track configurations = [];
    @track showResponse = false;
    @track todaylist = false;
    @track currentmontlist = false;
    @track recordsToDisplay;
    @track listOne = [];
    @track listTwo = [];
    @track recordid;
    error;

    @wire(getAllConfigurations)
    wiredConfigurations({ error, data }) {
        if (data) {
            this.configurations = data;
            this.configurations = data.map(config => {
                const style = `${MHEEImages}/MHEE images/${config.MSD_Core_MHEE_Image_link__c}`;
                return {
                    ...config,
                    //imagelink: 'background: URL('+ `${MHEEImages}/MHEE images/${config.MSD_Core_MHEE_Image_link__c}` +')'
                    //imagelink: 'background: URL('+ this.Mheecontactbanner +')'
                    imagelink: `${MHEEImages}/MHEE images/${config.MSD_Core_MHEE_Image_link__c}`,
                    mobimagelink: `${MHEEImages}/MHEE images/${config.MSD_Core_Mhee_Mobile_Image_link__c}`,
                    imagebgcls: (config.MSD_Core_MHEE_Explore_header__c === "AMCP Dossiers Request" || config.MSD_Core_MHEE_Explore_header__c === "PIE Act Presentation Request") ? "pipeimg2" : "pipeimg1"
                };
            });
            console.log('Updated configurations:', JSON.stringify(this.configurations));
            this.error = undefined;
        } else if (error) {
            this.error = error;
            this.configurations = undefined;
        }
    }

    @wire(getContactRole, { userId: USER_ID })
    wiredgetContactRole(value) {
        console.log({ value });
        const { data, error } = value;
        if (data) {
        
            this.contactrole = data;
           
        }
        else{
            this.contactrole = '';
           
        }
        if (error) {
            console.log({ error });
        }

        this.fireOnLoadEvent();
    }

    @wire(getMeetingsWrapper)
    wiredgetMeetingsWrapper({ error, data }) {
        if (data) {

            this.listOne = data.map(row => {
                // Map each appointment detail to extract day, month, and title
                const appointmentDetails = row.appointmentDetails.map(detail => ({
                    ...detail,
                    //day: this.getDay(detail.appdate),
                    day: detail.appday,
                    month: this.getMonth(detail.appdate),
                    //month: detail.appmonth,
                    time: this.getTimeValueSplit(detail.apptime),
                    restitle: this.gettitle(detail.title),
                    description1: detail.description
                }));

                return {
                    ...row,
                    blueback: row.appointmentHeading === 'Today' ? 'backseccls1' : 'backseccls',
                    resourcecls: row.appointmentHeading === 'Today' ? 'resourcecls1' : 'resourcecls',
                    aecls: row.appointmentHeading === 'Today' ? 'aecls1' : 'aecls',
                    todaydatecls: row.appointmentHeading === 'Today' ? 'datebackcls' : 'datebackcls1',
                    appointmentDetails // Updated appointmentDetails with day, month, and restitle
                };
            });
            console.log('applistdata>>>' +  JSON.stringify(this.listOne));
            this.error = undefined;
        } else if (error) {
            console.log({ error });
        }
    }

    get hasData() {
        return this.listOne && this.listOne.length > 0;
        
    }

    gettitle(title) {
        if (!title) return '';
        const titleList = title.split(',');
        return titleList[0].trim();
    }

    getDay(date) {
        let d = new Date(date);
        return d.getDate();
    }

    getMonth(date) {
        let d = new Date(date);
        return monthShortNames[d.getMonth()];
    }

    getTimeValueSplit(strTime) {
        let timeval = strTime;
        if (timeval.endsWith('AM')) {
            timeval = timeval.slice(0, -2);
            timeval = timeval + ' AM';
        }
        if (timeval.endsWith('PM')) {
            timeval = timeval.slice(0, -2);
            timeval = timeval + ' PM';
        }
        return timeval;
    }

    onallresources() {
        this.fireDataLayerEvent('button', '', 'browse resource catalog', '', 'Home', '/');
        window.location.href = this.mheedomain + '/all-resources';
    }

    @wire(getPrimaryExecutive, { userId: USER_ID })
    wiredPrimaryExecutive({ error, data }) {
        console.log({ data });
        if (data) {
            this.primaryExecutive = data.map(row => ({
                ...row,
                Email: this.getEmailBody(row.Email),
                fullPhotoURL: row.FullPhotoUrl, //<!--Mukesh-->
                MediumPhotoUrl: row.MediumPhotoUrl, //<!--Mukesh-->
                primaryemail: this.getprimaryemail(row.Email),
                isPicturePresent: this.hasProfilePicture(row.FullPhotoUrl),
                formatNumber: this.getFormattedPhnNumber(row.Phone), //<!--Mukesh-->
                formatEmail: this.getFormattedEmail(row.Email),//<!--Mukesh-->
                isPhoneAvailable: this.hasPhoneNumber(row.Phone),//<!--Mukesh-->
                isEmailAvailable: this.hasEmail(row.Email)//<!--Mukesh-->
            }));
            if (this.primaryExecutive.length > 0) {
                this.showPrimaryExecutive = true;
            } else {
                this.showPrimaryExecutive = false;
            }
            console.log('Primary Executive' + JSON.stringify(data));
            console.log('Primary executive data = ' + this.primaryExecutive);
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

    onlearnmore() {
        window.open(this.mfrportalurl + '/organic-learn-more?dashboard=no');
        // window.location.href = this.mfrportalurl + '/organic-learn-more?dashboard=no';
    }
    ongetstarted() {
        this.showResponse = true;
    }

    tabclick(event) {
        this.recordid = event.currentTarget.dataset.recordid;
        this.fireDataLayerEvent('button', '', 'appointment', '', 'Home', '/');
        window.location.href = this.mheedomain + '/requestappointment/requestdetail?recordId=' + this.recordid;
    }


    onviewappslink() {
        this.fireDataLayerEvent('link', '', 'View all appointments', '', 'Home', '/');
        window.location.href = this.mheedomain + '/requestappointment?tab=Pending';
    }

    onbrowseallresrcs() {
        this.fireDataLayerEvent('link', '', 'browse all resources', '', 'Home', '/');
        window.location.href = this.mheedomain + '/all-resources';
    }

    closeResponse() {
        this.showResponse = false;
    }

    handleHealthEconomicEvidence() {
        window.open(this.mfrportalurl + '/dashboard');
    }

    handlegaevent(event) {
        let buttonName = event.currentTarget.dataset.id;
        if (buttonName == 'phone') {
            this.fireDataLayerEvent('link', '', 'phone', '', 'Home', '/');
        } else if (buttonName == 'email') {
            this.fireDataLayerEvent('link', '', 'email', '', 'Home', '/');
        }
    }

    handleViewresource(event) {
        let tabname = event.currentTarget.dataset.name; 
        console.log('tabname>>' + this.tabname);
        if (tabname == 'PIE Act Presentation Request') {
            this.fireDataLayerEvent('link', '', 'view presentation request', '', 'Home', '/');
            window.location.href = this.mheedomain + '/pipeline';
        } else if (tabname == this.MheemenuDiseaseinfo) {
            this.fireDataLayerEvent('link', '', 'view resources', '', 'Home', '/');
            window.location.href = this.mheedomain + '/disease-information';
        } else if (tabname == this.MSD_CORE_MHEE_AMCP_Dossiers) {
            this.fireDataLayerEvent('link', '', 'phone', '', 'Home', '/');
            window.location.href = this.mheedomain + '/amcp-dossiers';
        } else if (tabname == this.medicalInformation) {
            this.fireDataLayerEvent('link', '', 'access database', '', 'Home', '/');
            window.location.href = this.mheedomain + this.MSD_CORE_MHEE_MIR_Search_URL;
        }
        else if (tabname == this.MSD_Core_MHEE_Publications) {
            this.fireDataLayerEvent('link', '', 'view resources', 'publications', 'Home', '/');
            window.location.href = this.mheedomain + '/publication';
        }
        else if (tabname == this.MSD_Core_MHEE_Congress_Presentations) {
            this.fireDataLayerEvent('link', '', 'view resources', 'congress presentations', 'Home', '/');
            window.location.href = this.mheedomain + this.MSD_Core_MHEE_Congress_Presentations_Page_URL;
        }
    }

    getprimaryemail(email) {
        this.primaryemail = email;
        
        return this.primaryemail;
    }

    getEmailBody(emailfieldval) {
        var emailval = emailfieldval;
        var width = screen.width;
        var emailname = emailval.substring(0, emailval.lastIndexOf("@"));
        var domain = emailval.substring(emailval.lastIndexOf("@") + 1);
        console.log('Email--> ' + emailname);
        console.log('Email--> ' + domain);
        var finalemail;
        if (width < 768) {
            if (emailname.length >= 8) {
                let newemailname = emailname.substring(0, 6) + '....' + '@' + domain;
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
                let newemailname = emailname.substring(0, 21) + '....' + '@' + domain;
                this.primaryemail = newemailname;
                finalemail = newemailname;
            }
            else {
                this.primaryemail = emailval;
                finalemail = emailval;
            }
        }
        console.log({ finalemail });
        return finalemail;

    }

    // For getting all Sites API Name and Url
    @wire(getAllSiteNameAndAPINames)
    WiredgetSiteNameAndAPIName({ error, data }) {
        console.log({ data });
        console.log({ error });
        if (data) {
            this.pipelinepageapi = data.siteAPINames.Pipeline;
            this.pipelinepage = data.siteNames.Pipeline;
        }
        if (error) {
            console.log({ error });
        }
    }

    connectedCallback() {
        let scrollOptions = {
            left: 0,
            top: 0,
            behavior: 'smooth'
        }
        window.scrollTo(scrollOptions);

        var name = sessionStorage.getItem("Name");
        var user = sessionStorage.getItem("User");

        sessionStorage.setItem("SFMC_ID", USER_ID);
    }

    renderedCallback() {
        const urlParams = new URLSearchParams(window.location.search);
        const contactus = urlParams.get('contactus');
        if (contactus === 'true') {
            console.log('contactus parameter is true, scrolling to rightpannel...');
            window.setTimeout(() => {
                this.scrollToRightPannel();
                let url = new URL(window.location.href);
                url.searchParams.delete('contactus');
                window.history.replaceState({}, document.title, url.toString());
            }, 1000);
        }
    }

    scrollToRightPannel() {
        const rightPannelDiv = this.template.querySelector('.rightpannel');
        console.log('Right Pannel Div:', rightPannelDiv);
        if (rightPannelDiv) {
            console.log('Scrolling to rightpannel...');
            rightPannelDiv.scrollIntoView({
                behavior: 'smooth',
                block: 'start',
                inline: 'nearest'
            });  
            console.log('Scroll complete.');
        } else {
            console.error('rightpannel element not found.');
        }
    }

    navigation(event) {
        this.fireDataLayerEvent('button', '', 'browse pipeline information', 'Horizontal', this.pipelinepageapi, this.pipelinepage);// RT-N-1053
        this[NavigationMixin.Navigate]({
            type: 'standard__webPage',
            //type: 'comm__namedPage',
            attributes: {
                name: this.pipelinepageapi,
                url: this.pipelinepage
            },
        });
    }

    // Analytics Events
    fireDataLayerEvent(category, action, label, module, linkedtext, linkedurl) {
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
                link_url: linkedurl,
                content_count: '',
                content_saved: '',
                content_appointments: '',
                content_requests: '',
                content_name: '',
                page_localproductname: '',
                sfmc_id: USER_ID,
                sfmc_audience: this.contactrole,
                page_url: location.href,
                page_title: 'dashboard',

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
                page_type: 'homepage',
                page_purpose: 'homepage',
                page_audience: 'payor',
                page_marketname: 'united_states',
                page_region: 'us',
                page_contentclassification: 'non-commercial',
                link_text: 'Home',
                link_url: '/merckmhee',
                content_saved: '',
                content_appointments: '',
                content_requests: '',
                content_name: '',
                page_localproductname: '',
                content_count: '',
                sfmc_id: USER_ID,
                sfmc_audience: this.contactrole,
                page_url: location.href,
                page_title: 'dashboard',
            },
            bubbles: true,
            composed: true
        }));
    } //  <!-- Mukesh -->


    hasPhoneNumber(phoneNumber) {
        if (phoneNumber === null) {
            return false;
        }
        return true;
    } //  <!-- Mukesh -->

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
        console.log('EVENT TRIGGERED Recent chnages ' + formattedNumber);
        return formattedNumber;
    }
    //  <!-- Mukesh -->

    getFormattedEmail(email) {
        let formattedemail = "mailto:";
        formattedemail += email;
        console.log('EVENT TRIGGERED Recent chnages ' + formattedemail);
        return formattedemail;
    }
}