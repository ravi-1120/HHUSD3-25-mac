import { LightningElement, wire, track } from 'lwc';
import bannerLogo from '@salesforce/resourceUrl/banner';
import SignupSubmit_Logo from '@salesforce/resourceUrl/SignupSubmit_Logo';
import SignupSubmit_Logo1 from '@salesforce/resourceUrl/SignupSubmit_Logo1';
import getSiteNameAndAPIName from '@salesforce/apex/MSD_CORE_MFRSitePageConfiguration.getSiteNameAndAPIName'; // to bring api names and urls of all pages dynamically
import MSD_CORE_MHEE_Domain_URL from '@salesforce/label/c.MSD_CORE_MHEE_Domain_URL';
import domainurl from '@salesforce/label/c.MSD_CORE_Domain_URL';
import PurpleBanner from '@salesforce/resourceUrl/PurpleBanner';

export default class MSD_CORE_Reset_Success extends LightningElement {
    bannerLogo = bannerLogo;
    SignupSubmit_Logo = SignupSubmit_Logo;
    SignupSubmit_Logo1= SignupSubmit_Logo1;
    MSD_CORE_MHEE_Domain_URL = MSD_CORE_MHEE_Domain_URL;
    PurpleBanner = PurpleBanner;
    domainurl = domainurl;
    navigatelearnmore;
    navigatelearnmorename;
    navigatesingup;
    navigatesingupname;
    navigatelogin;
    navigateloginname;
    navigateWelcome;
    navigateWelcomeName;
    @track mheescreen = false;
    @track homebtncls = 'homebtn';

    connectedCallback() {
        
        const currentUrl = window.location.href;
        if (currentUrl.includes(this.MSD_CORE_MHEE_Domain_URL)) {
            this.fireOnLoadEvent('/mhee-organic-success');
        } else if (currentUrl.includes(this.domainurl)) {
            this.fireOnLoadEvent('/organic-success');
        }

        if (currentUrl.includes(MSD_CORE_MHEE_Domain_URL)) {
            this.mheescreen = true;
            this.homebtncls = 'homebtn1';
        } 
        console.log('mheescreenn>>' + this.mheescreen);
        this.getsitename(); // to bring api names and urls of all pages dynamically
        
    }

    getsitename() {
        eNameAndAPIName({ pageName: 'Learnmore' })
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
        window.location.href = this.navigateWelcome;
    }

    // for onlclick on singup button
    sinupclick(){
        window.location.href = this.navigatesingup;
    }
    
    // for onlclick on login button
    loginclick(){
        
        const currentUrl = window.location.href;
        if (currentUrl.includes(MSD_CORE_MHEE_Domain_URL)) {
            this.fireDataLayerEvent('button', '', 'login', '', 'MHEE_Organic_Success__c', '/mhee-organic-success');
            window.location.href = this.MSD_CORE_MHEE_Domain_URL + '/mhee-organic-login';
        } else {
            //window.location.href = this.navigatelogin;   
            this.fireDataLayerEvent('button', '', 'log in', '', 'MSD_CORE_Reset_Success', '/organic-success');
            window.location.href = this.domainurl + '/organic-login';
        }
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
                page_purpose: 'success',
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
                page_title: 'success',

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
                page_purpose: 'success',
                page_audience: 'payor',
                page_marketname: 'united_states',
                page_region: 'us',
                page_contentclassification: 'non-commercial',
                link_text: 'Success',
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
                page_title: 'Success',
            },
            bubbles: true,
            composed: true
        }));
    }
}