import { LightningElement, wire, api, track } from 'lwc';
    import newlogo from '@salesforce/resourceUrl/MerckLogoblack';
    import { NavigationMixin } from 'lightning/navigation';
    import ftlogo1 from '@salesforce/resourceUrl/image';
    import ftlogo2 from '@salesforce/resourceUrl/truste';
    import ftlogo3 from '@salesforce/resourceUrl/truste2';

    import TermsOfUse from '@salesforce/label/c.MSD_CORE_MHEE_Terms';
    import Trustee from '@salesforce/label/c.MSD_CORE_MHEE_Trustee';
    import ApecPrivacy from '@salesforce/label/c.MSD_CORE_MHEE_Apec_Privacy';
    import Privacy from '@salesforce/label/c.MSD_CORE_MHEE_Privacy';
    import Accessibility from '@salesforce/label/c.MSD_CORE_MHEE_Accessibility';
    import termsofuse from '@salesforce/label/c.MSD_CORE_MHEE_TermsOfUse';
    import privacypolicy from '@salesforce/label/c.MSD_CORE_MHEE_PrivacyPolicy';
    import cookiepreference from '@salesforce/label/c.MSD_CORE_MHEE_CookiePreference';
    import accessibilitytxt from '@salesforce/label/c.MSD_CORE_MHEE_AccessibilityText';
    import additionalmerck from '@salesforce/label/c.MSD_CORE_MHEE_AdditionalMerck';
    import MSD_CORE_MHEE_Domain_URL from '@salesforce/label/c.MSD_CORE_MHEE_Domain_URL'; 
    import MSD_CORE_Domain_URL from '@salesforce/label/c.MSD_CORE_Domain_URL';
    import MSD_Core_MHEE_Footer_Job_Code from '@salesforce/label/c.MSD_Core_MHEE_Footer_Job_Code';  
    import MSD_Core_MHEE_welcome_jobe_code from '@salesforce/label/c.MSD_Core_MHEE_welcome_jobe_code';
    import getAllSiteNameAndAPINames from '@salesforce/apex/MSD_CORE_MHEESitePageConfiguration.getAllSiteNameAndAPINames';
    import USER_ID from "@salesforce/user/Id"; 
    import getContactRole from '@salesforce/apex/MSD_CORE_ProductList.getContactRole';
    import isGuestUser from '@salesforce/user/isGuest';
    import yourprivacychoices from '@salesforce/resourceUrl/yourprivacychoices_svg';


    export default class MSD_CORE_Footer extends NavigationMixin(LightningElement) {

        @track yyyy;
        logo1 = newlogo;
        ftlogo1 = ftlogo1;
        ftlogo2 = ftlogo2;
        ftlogo3 = ftlogo3;
        isGuestUser = isGuestUser;
        MSD_Core_MHEE_Footer_Job_Code = MSD_Core_MHEE_Footer_Job_Code;
        MSD_Core_MHEE_welcome_jobe_code =MSD_Core_MHEE_welcome_jobe_code;
        @track products = [];
        @track contactrole = '';
        @track siteAPINames;
        @track siteNames;
        @track mheescreenfooter = false;
        @track isMaintenanceMode = false;
        domainUrl = MSD_CORE_MHEE_Domain_URL;
        MSD_CORE_Domain_URL = MSD_CORE_Domain_URL;
        yourprivacychoices = yourprivacychoices;
        
        label = {
            termsofuse,
            privacypolicy,
            cookiepreference,
            accessibilitytxt,
            additionalmerck,
        }

        connectedCallback() {
            var today = new Date();
            this.yyyy = today.getFullYear();
            const currentUrl = window.location.href;
            if (currentUrl.includes('mhee-organic-thank-you')) {
                this.mheescreenfooter = true;
            }
            if (currentUrl.includes('pipeline')) {
                this.isGuestUser = true;
            } 
            
            
            if (currentUrl.includes('maintenance')) {
                this.isMaintenanceMode = true;
            }
        }

        redirectTermsofUse(event) {
            window.open(TermsOfUse, '_blank').focus();
            let term = event.currentTarget.dataset.value;
            this.fireDataLayerEvent('link', '', term, 'footer', 'Home', '/merckmhee/', '');//RT GA 1122
        }


        accessibility() {
            window.open(Accessibility, '_blank').focus();
            let term = event.currentTarget.dataset.value;
            this.fireDataLayerEvent('link', '', term, 'footer', 'Home', '/merckmhee/', '');//RT GA 1122
        }

        verifyTrustee() {
            window.open(Trustee, '_blank').focus();
        }

        apecPriviacy() {
            window.open(ApecPrivacy, '_blank').focus();
        }

        privacyPolicy(event) { 
            //window.open(Privacy, '_blank').focus(); 
            window.open('https://dsr.msd.com/DSR/United_States/English/', '_blank').focus();
            this.fireDataLayerEvent('link', '', 'Your Privacy Choices', 'footer', 'footer', 'https://dsr.msd.com/DSR/United_States/English/');
            //let term = event.currentTarget.dataset.value;
            //this.fireDataLayerEvent('link', '', term, 'footer', 'Home', '/merckmhee/', '');//RT GA 1122
            
        }
        cookiepref(event){
            let term = event.currentTarget.dataset.value;
            this.fireDataLayerEvent('link', '', term, 'footer', 'Home', '/merckmhee/', '');//RT GA 1122
        }
        imageclick(){
            this.fireDataLayerEvent('button', '',"accessibility icon", 'footer', 'Home', '/merckmhee/', '');//RT GA 1122   
        }

        chdPrivacyPolicy(event) {
            window.open('https://www.msdprivacy.com/us/en/chd-policy/', '_blank').focus();
            this.fireDataLayerEvent('link', '', 'Consumer Health Data Privacy Policy', 'footer', 'footer', 'https://www.msdprivacy.com/us/en/chd-policy/');
        }
        
        // For getting all Sites API Name and Url
        @wire(getAllSiteNameAndAPINames)
        WiredgetSiteNameAndAPIName({error, data}) {
            console.log({data});
            console.log({error});
            if (data) {
                this.siteAPINames = data.siteAPINames;
                this.siteNames = data.siteNames;
            }
            if (error) {
                console.log({error});
            } 
        }    
        @wire(getContactRole, { userId:USER_ID })
        wiredgetContactRole(value) {
            console.log({value});
            const { data, error } = value;
            if(data) {
                console.log({data});
                this.contactrole = data;
                console.log('raviteja>>>>>',data);
            }
            if(error) {
                console.log({error});
            }
        }

        Additional(event) {
            // window.open(this.domainUrl +'/othermercksites');

            this[NavigationMixin.Navigate]({
                //type: 'comm__namedPage',
                type:'standard__webPage',
                attributes: {
                    name: this.siteAPINames.othermercksite,
                    url: this.siteNames.othermercksite
                },
            });
            let term = event.currentTarget.dataset.value;
            this.fireDataLayerEvent('link', '', term, 'footer', 'Home', '/merckmhee/', '');//RT GA 1122
        }

    //     handleNavigateDashboard(event) {
    //     event.preventDefault();

    //     // Navigate to the dashboard URL
    //     window.location.href = this.siteNames.Dashboard;

    //     // Scroll to approximately 60% of the page height after navigation
    //     window.addEventListener('load', () => {
    //         window.scrollTo({
    //             top: document.documentElement.scrollHeight * 0.6,
    //             behavior: 'smooth'
    //         });
    //     });
    // }

    handleNavigateDashboard(event) {
        event.preventDefault();
        window.location.href = `${MSD_CORE_MHEE_Domain_URL}?contactus=true`;
    }

    handlemorecontacts(){
        this.fireDataLayerEvent('link', '', 'More contact options', 'footer', 'Home', '/merckmhee/', '');
        window.location.href = this.MSD_CORE_Domain_URL + '/my-contacts';
    }

        // Google Analytics
        fireDataLayerEvent(category, action, label, module, linkedtext, linkedurl, productname) {
            console.log('event triggered');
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
                    page_localproductname: productname,
                    sfmc_id: USER_ID,
                    sfmc_audience: this.contactrole,
                    page_url: location.href,
                    page_title: 'dashboard',

                },
                bubbles: true,
                composed: true
            }));
        }
    }