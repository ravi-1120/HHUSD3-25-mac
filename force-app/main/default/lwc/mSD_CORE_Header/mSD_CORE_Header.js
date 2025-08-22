import { LightningElement, wire, track } from 'lwc';
import { NavigationMixin } from 'lightning/navigation';
import USER_ID from "@salesforce/user/Id";
import isGuestUsr from '@salesforce/user/isGuest';

import mercklogo from '@salesforce/resourceUrl/merck2';
import HeaderArrow from '@salesforce/resourceUrl/HeaderArrow';
import crossmark from '@salesforce/resourceUrl/cross';
import Notificationbell from '@salesforce/resourceUrl/Notificationbell';
import menuicon from '@salesforce/resourceUrl/MSD_CORE_Menuicon';
import logo from '@salesforce/resourceUrl/vmiblack';

import mfrheader from '@salesforce/label/c.MSD_CORE_MFR_Header';
import mfrportalurl from '@salesforce/label/c.MSD_CORE_Domain_URL';
import MheeHeading from '@salesforce/label/c.MheeHeading';
import MFR_Portal_Label from '@salesforce/label/c.MFR_Portal_Label';
import MSD_CORE_MHEE_Domain_URL from '@salesforce/label/c.MSD_CORE_MHEE_Domain_URL';
import MenuLabel from '@salesforce/label/c.MenuLabel';
import Geolocation_API_Endpoint from '@salesforce/label/c.MSD_CORE_Geolocation_API_Endpoint';
import MSD_CORE_MHEE_Default_Restrictions from '@salesforce/label/c.MSD_CORE_MHEE_Default_Restrictions';
import MSD_CORE_Restriction_URI from '@salesforce/label/c.MSD_CORE_Restriction_URI';
import MSD_CORE_Error_URI from '@salesforce/label/c.MSD_CORE_Error_URI';

import getOrgDomain from '@salesforce/apex/MSD_CORE_MFRSitePageConfiguration.getOrgDomain';
import getunreadNotification from '@salesforce/apex/MSD_CORE_Notification.getMHEEUnreadNotificationCount';
import getAllSiteNameAndAPINames from '@salesforce/apex/MSD_CORE_MHEESitePageConfiguration.getAllSiteNameAndAPINames';
import getContactRole from '@salesforce/apex/MSD_CORE_ProductList.getContactRole';
import fetchCountryGeneralized from '@salesforce/apex/UserLocationController.fetchCountryGeneralized';
import getCountryRestrictions from '@salesforce/apex/UserLocationController.getCountryRestrictionsGeneralized';

export default class MSD_CORE_Header extends NavigationMixin(LightningElement) {

    @track siteAPINames;
    @track siteNames;
    @track contactrole = '';
    @track notiCount; // For User Story :1097 by Tausif
    @track showResponse = false;
    @track headercls = "header_left slds-grid slds-wrap";
    @track viewallcls = "viewall_btn";
    @track allowedCountries = [];
    @track location;
    @track error;
    @track isLoading = true;
    @track showContent = false;

    isGuestUser = isGuestUsr;
    MheeHeading = MheeHeading;
    MFR_Portal_Label = MFR_Portal_Label;
    MenuLabel = MenuLabel;
    MSD_CORE_MHEE_Domain_URL = MSD_CORE_MHEE_Domain_URL;
    merck = mercklogo;
    notificationicon = Notificationbell;
    HeaderArrow = HeaderArrow;
    cross = crossmark;
    mfrheader = mfrheader;
    mfrportalurl = mfrportalurl;
    vmi = logo;
    menu = menuicon;
    geolocationEndpoint = Geolocation_API_Endpoint;
    lblProjectValue = MSD_CORE_MHEE_Default_Restrictions;
    restriction = MSD_CORE_Restriction_URI;
    error = MSD_CORE_Error_URI;

    Showpopup() {

        this.showResponse = true;
        console.log('showpopup --- ');
    }
    closeResponse(event) {
        var lablelname = event.currentTarget.dataset.label;
        if (lablelname == 'back to screen_X') {
            this.showResponse = false;
            this.fireDataLayerEvent('button', '', 'back to screen_X', 'modal', 'Home', 'merckmhee/', ''); //RT-N-1053
        } else {
            this.showResponse = false;
            this.fireDataLayerEvent('button', '', 'return to mfr portal', 'modal', 'Home', 'merckmhee/', ''); //RT-N-1053
        }

    }
    // For User Story :1097 by Tausif
    getNotificationCount() {
        getunreadNotification({ userid: USER_ID })
            .then((result) => {
                console.log({ result });
                if (result > 0) {
                    this.notiCount = result;
                }
            })
            .catch((error) => {
                console.log({ error });
            })
    }

    @wire(getOrgDomain, {})
    wiredgetdomain(value) {
        const { data, error } = value;
        if (data) {
            console.log({ data });

        }
        else if (error) {
            console.log(error);

        }
    }

    connectedCallback() {
        if(this.isGuestUser) {
            this.getCountryRestriction();
        }

        sessionStorage.setItem("SFMC_ID", USER_ID);
        console.log('isGuestUser-->', this.isGuestUser);
        this.getNotificationCount();// For User Story :1097 by Tausif

        const currentUrl = window.location.href;
        if (currentUrl.includes('/mhee-organic-thank-you')) {
            this.headercls = "header_left1 slds-grid slds-wrap";
            this.viewallcls = "viewall_btn1";
        }
        console.log('mheescreenn>>' + this.mheescreen);
    }

    @wire(getContactRole, { userId: USER_ID })
    wiredgetContactRole(value) {
        console.log({ value });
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

    }

    // For getting all Sites API Name and Url
    @wire(getAllSiteNameAndAPINames)
    WiredgetSiteNameAndAPIName({ error, data }) {
        console.log({ data });
        console.log({ error });
        if (data) {
            this.siteAPINames = data.siteAPINames;
            this.siteNames = data.siteNames;
        }
        if (error) {
            console.log({ error });
        }
    }

    handlelogin() {
        this.fireDataClickEvent('button', '', 'login', 'header', this.siteAPINames.Menu, this.siteNames.Menu);
        window.location.href = this.MSD_CORE_MHEE_Domain_URL + '/mhee-organic-login';
    }
    menuclickguest() {
        this.fireDataClickEvent('button', '', 'menu', 'header', this.siteAPINames.Menu, this.siteNames.Menu);
        window.location.href = this.MSD_CORE_MHEE_Domain_URL + '/menu';
    }
    handleClickMenu(event) {

        var dcookies = document.cookie;
        if (dcookies != null) {

            var dclen = dcookies.split(";");
            var cookielst = [];

            for (var i = 0; i < dclen.length; i++) {
                if (dclen[i].startsWith(" https://")) {
                }
                else {
                    cookielst.push(dclen[i].trim());
                }
            }

            document.cookie = " ";
            document.cookie = cookielst.join("; ");
            document.cookie = window.location.href;

        }

        this.fireDataClickEvent('button', '', 'menu', 'header', this.siteAPINames.Menu, this.siteNames.Menu); //RT-1053

        this[NavigationMixin.Navigate]({
            type: 'standard__webPage',
            attributes: {
                name: this.siteAPINames.Menu,
                url: this.siteNames.Menu
            }
        })
    }

    logoclick() {
        this.fireDataClickEvent('button', '', 'logo', 'header', this.siteAPINames.Dashboard, this.siteNames.Dashboard);
        console.log('urlredirection', this.siteNames.Dashboard);  //RT-1053
        window.location.href = this.siteNames.Dashboard;
    }
    notificationclick() {
        console.log("notification url redirect from js");
        var dcookies = document.cookie;
        var dclen = dcookies.split(";");
        var cookielst = [];

        for (var i = 0; i < dclen.length; i++) {
            if (dclen[i].startsWith(" https://")) {
            }
            else {
                cookielst.push(dclen[i].trim());
            }
        }

        document.cookie = " ";
        document.cookie = cookielst.join("; ");
        document.cookie = window.location.href;
        this.fireDataClickEvent('button', '', 'notificiation', 'header', '', '');   //RT-1053

        this[NavigationMixin.Navigate]({
            type: 'standard__webPage',
            attributes: {
                name: this.siteAPINames.Notification,
                url: this.siteNames.Notification
            }
        })
    }

    //Google Analytics Event
    fireDataClickEvent(category, action, label, module, linkedtext, linkedurl) {
        console.log('event triggered');
        this.dispatchEvent(new CustomEvent('fireDataClickEvent', {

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
                sfmc_id: USER_ID,
                sfmc_audience: this.contactrole,
                page_url: location.href,
                page_title: 'header',

            },
            bubbles: true,
            composed: true
        }));
    }

    // For User Story :1097 by Tausif
    get isCountVisible() {
        return (this.notiCount !== undefined && this.notiCount > 0) ? true : false;
    }

    handleHealthEconomicEvidence() {
        window.open(this.mfrportalurl + '/dashboard');
    }

    getCountryRestriction() {
        getCountryRestrictions({ lblProject: this.lblProjectValue })
            .then((result) => {
                this.allowedCountries = result.AllowedCountries__c.split(',');
               
                //const storedCountry = this.getCookie('userCountry');
                // if (storedCountry) {
                //     console.log(`Country found in cookies: ${storedCountry}`);
                //     this.processCountry(storedCountry);
                // } else {
                    this.fetchLocation(result.API_Key__c);
                // }
            })
            .catch((error) => {
                this.error = 'Error fetching country restrictions';
                console.log('Error is ----------->', error);
                this.isLoading = false;
            });
    }

    fetchLocation(apiKey) {
        this.isLoading = true;
        fetch(`${this.geolocationEndpoint}?key=${apiKey}`, {
            method: 'POST',
            headers: {
                'Content-Type': 'application/json'
            },
            body: JSON.stringify({ considerIp: true })
        })
            .then(response => {
                if (!response.ok) {
                    throw new Error(`HTTP error! status: ${response.status}`);
                }
                return response.json();
            })
            .then(data => {
                const { lat, lng } = data.location;
                return this.fetchCountry(lat, lng, this.lblProjectValue);
            })
            .catch(error => {
                this.handleError(`Error fetching location data: ${error.message}`);
            })
            .finally(() => {
                this.isLoading = false;
            });
    }

    fetchCountry(lat, lng, lblProject) {
        this.isLoading = true;
        return fetchCountryGeneralized({ latitude: lat, longitude: lng, lblProject: lblProject })
            .then(result => {
                this.processCountry(result);
                //this.setCookie('userCountry', result, 24);
            })
            .catch(error => {
                this.handleError(`Error fetching country data: ${error.message}`);
                throw error;
            })
            .finally(() => {
                this.isLoading = false;
            });
    }

    handleError(message) {
        this.error = message;
        console.error('Error:', this.error);
        this.isLoading = false;

        if (this.isErrorRoute()) {
            return;
        }

        this[NavigationMixin.Navigate]({
            type: 'standard__webPage',
            attributes: {
                url: this.error
            }
        });
    }

    isErrorRoute() {
        const url = new URL(window.location.href);
        return url.pathname.includes(this.error);
    }

    removeUriParam() {
        const url = new URL(window.location.href);
        const params = new URLSearchParams(url.search);
        if (url.pathname.includes(this.restriction)) {
            url.pathname = url.pathname.replace(this.restriction, '');
            history.replaceState(null, null, url.href);
        }
    }

    processCountry(country) {
        if (!country || country.trim() === '') {
            this.handleError('Invalid country');
            return;
        }

        this.location = { country: country };

        if (!this.allowedCountries.includes(country)) {
            this[NavigationMixin.Navigate]({
                type: 'standard__webPage',
                attributes: {
                    url: this.restriction
                }
            });
            setTimeout(() => {
                this.removeUriParam();
                this.isLoading = false;
            }, 1000);

        } else {
            this.isLoading = false;
        }
    }

    getCookie(name) {
        const value = `; ${document.cookie}`;
        const parts = value.split(`; ${name}=`);
        if (parts.length === 2) return parts.pop().split(';').shift();
    }

    setCookie(name, value, hours) {
        const date = new Date();
        date.setTime(date.getTime() + (hours * 60 * 60 * 1000));
        const expires = `expires=${date.toUTCString()}`;
        document.cookie = `${name}=${value};${expires};path=/`;
    }
}