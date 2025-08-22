import { LightningElement, wire, track } from 'lwc';
import bannerLogo from '@salesforce/resourceUrl/banner';
import SignupSubmit_Logo from '@salesforce/resourceUrl/SignupSubmit_Logo';
import SignupSubmit_Logo1 from '@salesforce/resourceUrl/SignupSubmit_Logo1';
import getSiteNameAndAPIName from '@salesforce/apex/MSD_CORE_MFRSitePageConfiguration.getSiteNameAndAPIName'; // to bring api names and urls of all pages dynamically
import domainurl from '@salesforce/label/c.MSD_CORE_Domain_URL';
import MSD_CORE_MHEE_Domain_URL from '@salesforce/label/c.MSD_CORE_MHEE_Domain_URL';
import isguest from '@salesforce/user/isGuest';
import PurpleBanner from '@salesforce/resourceUrl/PurpleBanner';

export default class MSD_CORE_Signup_Submit extends LightningElement {
    bannerLogo = bannerLogo;
    SignupSubmit_Logo = SignupSubmit_Logo;
    SignupSubmit_Logo1= SignupSubmit_Logo1;
    MSD_CORE_MHEE_Domain_URL = MSD_CORE_MHEE_Domain_URL;
    PurpleBanner = PurpleBanner;
    navigatelearnmore;
    navigatelearnmorename;
    navigatesingup;
    navigatesingupname;
    navigatelogin;
    navigateloginname;
    navigateWelcome;
    navigateWelcomeName;
    domainurl = domainurl;
    @track mheescreen = false;

    connectedCallback() {

        if(!this.isGuestUser) {
            window.location.href = this.domainurl+'/dashboard';
        }
        this.getsitename(); // to bring api names and urls of all pages dynamically

        const currentUrl = window.location.href;
        if (currentUrl.includes(MSD_CORE_MHEE_Domain_URL)) {
            this.mheescreen = true;
        } 

        if (currentUrl.includes(this.MSD_CORE_MHEE_Domain_URL)) {
            this.fireOnLoadEvent('/mhee-organic-thank-you');
        } else if (currentUrl.includes(this.domainurl)) {
            this.fireOnLoadEvent('/organic-thank-you');
        }

        console.log('mheescreenn>>' + this.mheescreen);
    }

    renderedCallback(){
        
    }
    get isGuestUser() {
        return isguest;  
    }

    getsitename() {
        getSiteNameAndAPIName({ pageName: 'Learnmore' })
        .then((result) => {
            console.log({ result });
            this.navigatelearnmore = result.siteAPIName;
            this.navigatelearnmorename = result.siteName;
        })
        .catch((error) => {
            console.log(' User Calling Error' + JSON.stringify(error));
            this.error = error;
        });

        getSiteNameAndAPIName({ pageName: 'Signup' })
        .then((result) => {
            console.log({ result });
            this.navigatesingup = result.siteAPIName;
            this.navigatesingupname = result.siteName;
        })
        .catch((error) => {
            console.log(' User Calling Error' + JSON.stringify(error));
            this.error = error;
        });

        getSiteNameAndAPIName({ pageName: 'login' })
        .then((result) => {
            console.log({ result });
            this.navigatelogin = result.siteAPIName;
            this.navigateloginname = result.siteName;
        })
        .catch((error) => {
            console.log(' User Calling Error' + JSON.stringify(error));
            this.error = error;
        });

        getSiteNameAndAPIName({ pageName: 'Welcomepage' })
        .then((result) => {
            console.log({ result });
            this.navigateWelcome = result.siteAPIName;
            this.navigateWelcomeName = result.siteName;
        })
        .catch((error) => {
            console.log('User Calling Error' + JSON.stringify(error));
            this.error = error;
        });
    }

    welcomePageClick() {
        this.fireDataLayerEvent('button', '', 'return home', '', 'MSD_CORE_Signup_Submit', '/organic-thank-you');
        window.location.href = this.domainurl+'/organic-welcome';
    }
    mheewelcomePageClick(){
        this.fireDataLayerEvent('button', '', 'return home', '', 'MHEE_Organic_Thank_You__c', '/mhee-organic-thank-you');
         window.location.href = this.MSD_CORE_MHEE_Domain_URL+'/mhee-organic-welcome';
    }
    // for onlclick on singup button
    sinupclick(){
        window.location.href = this.navigatesingup;
    }

    // for onlclick on login button
    loginclick(){
        window.location.href = this.navigatelogin;
    }

    fireDataLayerEvent(category, action, label, module, linkedtext, linkedurl) {
        console.log('event triggered');
        this.dispatchEvent(new CustomEvent('datalayereventmodule', {

            detail: {
                data_design_category: category,
                data_design_action: action,
                data_design_label: label,
                data_design_module: module,
                page_type: 'registration',
                page_purpose: 'thank you',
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
                page_title: 'Organic Thank You',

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
                page_purpose: 'thank you',
                page_audience: 'payor',
                page_marketname: 'united_states',
                page_region: 'us',
                page_contentclassification: 'non-commercial',
                link_text: 'Thank you',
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
                page_title: 'Thank you',
            },
            bubbles: true,
            composed: true
        }));
    }
}