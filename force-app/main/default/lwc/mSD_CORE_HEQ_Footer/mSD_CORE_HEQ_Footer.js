import { LightningElement, track } from 'lwc';
import isGuest from '@salesforce/user/isGuest';
import { NavigationMixin } from 'lightning/navigation';


// Custom Label
import HEQ_Copyright_Text1 from '@salesforce/label/c.MSD_CORE_HEQ_Copyright_Text1';
import HEQ_Copyright_Text2 from '@salesforce/label/c.MSD_CORE_HEQ_Copyright_Text2';
import HEQ_Copyright_Text3 from '@salesforce/label/c.MSD_CORE_HEQ_Copyright_Text3';
import jobcodeAE from '@salesforce/label/c.MSD_CORE_HEQ_Job_code_AE';
import landingJobCode from '@salesforce/label/c.MSD_CORE_Landing_Job_Code';
import jobcodeCustomer from '@salesforce/label/c.MSD_CORE_HEQ_Job_code_Customer';
import Address1 from '@salesforce/label/c.MSD_CORE_HEQ_Address1';
import Address2 from '@salesforce/label/c.MSD_CORE_HEQ_Address2';
import ContactUs from '@salesforce/label/c.MSD_CORE_HEQ_Contact_us';
import ViewOptions from '@salesforce/label/c.MSD_CORE_HEQ_View_Options';
import HEQ_MerckLogoLink from '@salesforce/label/c.MSD_CORE_HEQ_MerckLogo';
import HEQ_AccessibilityLogoLink from '@salesforce/label/c.MSD_CORE_HEQ_AccessibilityLogo';
import HEQ_MercklogoTarget from '@salesforce/label/c.MSD_CORE_HEQ_MercklogoTarget';
import HEQ_AccessibilityLogoTarget from '@salesforce/label/c.MSD_CORE_HEQ_AccessibilityLogoTarget';
import AdditionalSites from '@salesforce/label/c.MSD_CORE_HEQ_Merck_sites';
import customerProfileName from '@salesforce/label/c.MSD_CORE_HEQ_CustomerProfile';
import aeProfileName from '@salesforce/label/c.MSD_CORE_HEQ_AEProfile';
import cancel from '@salesforce/label/c.MSD_CORE_Cancel';
import Close from '@salesforce/label/c.MSD_CORE_Close_Btn';
import Proceed from '@salesforce/label/c.MSD_CORE_HEQ_Proceed';
import popupmsg from '@salesforce/label/c.MSD_CORE_HEQ_Popup_msg';
import logoAlt from '@salesforce/label/c.MSD_CORE_HEQ_LogoAlt';


// Static Resource
import HEQ_MerckLogo from '@salesforce/resourceUrl/MSD_CORE_HEQ_MerckLogo';
import HEQ_Logo from '@salesforce/resourceUrl/MSD_CORE_HEQ_Footer_Logo';
import HEQ_Accessibilitylogo from '@salesforce/resourceUrl/MSD_CORE_HEQ_Accessibility';
import HEQ_Privacy_Choices from '@salesforce/resourceUrl/MSD_CORE_HEQ_Privacy_Choices';

// Apex Class
import getFooterConfig from '@salesforce/apex/MSD_CORE_HEQ_FooterController.getFooterConfig';
import getCopyrightLabel from '@salesforce/apex/MSD_CORE_HEQ_FooterController.getCopyrightLabel';
import getUserProfileName from '@salesforce/apex/MSD_CORE_HEQ_HeaderController.getUserProfileName';

export default class mSD_CORE_HEQ_Footer extends NavigationMixin(LightningElement) {

    @track additionalMerckSites = [];
    @track footerLinks = [];
    @track profileName = '';
    @track showPopup = false;
    @track selectedLink = '';
    @track showrunbatchbutton = false;
    copyright = '';
    // urlSegment;

    label = {
        HEQ_Copyright_Text1,
        HEQ_Copyright_Text2,
        HEQ_Copyright_Text3,
        jobcodeAE,
        jobcodeCustomer,
        Address1,
        Address2,
        ContactUs,
        ViewOptions,
        HEQ_MerckLogoLink,
        AdditionalSites,
        HEQ_AccessibilityLogoLink,
        HEQ_MercklogoTarget,
        HEQ_AccessibilityLogoTarget,
        cancel,
        Close,
        Proceed,
        popupmsg,
        logoAlt
    };
    HEQ_Accessibilitylogo = HEQ_Accessibilitylogo;
    HEQ_MerckLogo = HEQ_MerckLogo;
    HEQ_Logo = HEQ_Logo;
    HEQ_Privacy_Choices = HEQ_Privacy_Choices;

    connectedCallback() {
        this.getUserData();
        this.loadFooterConfig();
        this.isGuestUser = isGuest;
        this.getCopyrightLabel();

        this.url = window.location.href;

        const url = this.url;
        this.paramValue = this.getUrlParamValue(url, 'Id');

        // const currentUrl = window.location.href;
        // console.log('currentUrl>>'+currentUrl);
        // const url = new URL(currentUrl);
        // console.log('url>>'+url);
        // const pathSegments = url.pathname.split('/');
        // console.log('pathSegments>>'+pathSegments);
        // this.urlSegment = pathSegments[pathSegments.length - 1];
        // console.log('Captured URL Segment:', this.urlSegment);
    }

    getCopyrightLabel() {
        getCopyrightLabel({})
            .then((result) => {
                this.copyright = result;
                console.log('copyright value===>> ', this.copyright);
            })
            .catch((error) => {
                console.log('error-->', { error });
            });
    }


    // get hideSection() {
    //     return this.urlSegment === 'dih-login';
    // }

    getUserData() {
        getUserProfileName()
            .then(profileName => {
                this.profileName = profileName;
                console.log('Profile Name==> footer', this.profileName);
            })
            .catch(error => console.error('Error getting profile name:', error));
    }

    get copyrightText() {
        // if (this.profileName === customerProfileName) {
        //     return jobcodeCustomer;
        // } else if (this.profileName === aeProfileName) {
        //     return jobcodeAE;
        // }
        // return HEQ_Copyright_Text3;


        if (this.url && (this.url.includes('/login') || isGuest)) {
            return landingJobCode;
        } else if (this.profileName === customerProfileName) {
            return jobcodeCustomer;
        } else if (this.profileName !== customerProfileName) {
            return jobcodeAE;
        }
        return HEQ_Copyright_Text3;
    }

    getUrlParamValue(url, key) {
        return new URL(url).searchParams.get(key);
    }

    loadFooterConfig() {
        getFooterConfig()
            .then(result => {
                console.log('Footer config result:', result);
                if (result) {
                    this.footerLinks = result.footerLinks || [];
                    console.log('this.footerLinks------->' + JSON.stringify(this.footerLinks));
                    const cookiePreferenceIndex = this.footerLinks.findIndex(link => link.developerName === 'Cookie_preferences');
                    console.log('Cookie preference index:', cookiePreferenceIndex);

                    if (cookiePreferenceIndex !== -1) {
                        this.footerLinks = [
                            ...this.footerLinks.slice(0, cookiePreferenceIndex),
                            {
                                developerName: 'Cookie_preferences',
                                url: 'javascript:Optanon.ToggleInfoDisplay()',
                                label: this.footerLinks[cookiePreferenceIndex].label || 'Cookie Preferences'
                            },
                            ...this.footerLinks.slice(cookiePreferenceIndex + 1)
                        ];
                        console.log('Updated cookie preference link:', this.footerLinks[cookiePreferenceIndex]);
                    } else {
                        console.log('Cookie preference link not found, pushing new one.');
                        this.footerLinks = [
                            ...this.footerLinks,
                            {
                                developerName: 'Cookie_preferences',
                                url: 'javascript:Optanon.ToggleInfoDisplay()',
                                label: 'Cookie Preferences'
                            }
                        ];
                    }

                    //  "Privacy Choices" image
                    const privacyChoicesIndex = this.footerLinks.findIndex(link => link.developerName === 'Your_Privacy_Choices_Links');
                    if (privacyChoicesIndex !== -1) {
                        this.footerLinks[privacyChoicesIndex] = {
                            ...this.footerLinks[privacyChoicesIndex],
                            iconUrl: HEQ_Privacy_Choices 
                        };
                    }

                    this.additionalMerckSites = result.additionalMerckSites || [];
                }
            })
            .catch(error => {
                console.error('Error retrieving footer metadata:', error);
            });
    }


    handleLinkClick(event) {
        event.preventDefault();

        const url = event.target.dataset.url;
        const interstitialPopup = event.target.dataset.interstitial === 'true';
        const developerName = event.target.dataset.developerName;
        console.log('Link clicked!');
        console.log('URL:', url);
        console.log('Interstitial Popup:', interstitialPopup);
        console.log('Developer Name:', developerName);

        if (developerName === 'Cookie_preferences') {
            console.log('Cookie preferences link clicked!');
            window.location.href = url;
        } else if (interstitialPopup) {
            console.log('Displaying popup for URL:', url);
            this.selectedLink = url;
            this.showPopup = true;
        } else {
            console.log('Opening URL directly:', url);
            window.open(url, '_blank');
        }
    }




    handleProceed() {
        window.open(this.selectedLink, '_blank');
        this.showPopup = false;
    }

    handleCancel() {
        this.showPopup = false;
    }

    redirectHomePage(event) {

        // First reset scroll
        window.scrollTo(0, 0);
        document.body.scrollTop = 0;
        document.documentElement.scrollTop = 0;

        this[NavigationMixin.Navigate]({
            type: 'standard__webPage',
            attributes: {
                url: '/home'
            }
        });
    }


}