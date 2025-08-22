import { LightningElement, wire, track } from 'lwc';
import { NavigationMixin } from 'lightning/navigation';
import isGuestUsr from '@salesforce/user/isGuest';
import USER_ID from "@salesforce/user/Id";

import mercklogo from '@salesforce/resourceUrl/MSD_CORE_Mercklogo';
import menuHeaderNew from '@salesforce/resourceUrl/MenuHeaderNew';
import Notificationbell from '@salesforce/resourceUrl/blackbellicon';
import close from '@salesforce/resourceUrl/msd_close';
import menuicon from '@salesforce/resourceUrl/whitemenu';
import HeaderArrow from '@salesforce/resourceUrl/HeaderArrow';
import crossmark from '@salesforce/resourceUrl/cross';
import logo from '@salesforce/resourceUrl/vmiblack';

import MSD_CORE_MHEE_Domain_URL from '@salesforce/label/c.MSD_CORE_MHEE_Domain_URL'
import MSD_CORE_MHEE_LOGIN from '@salesforce/label/c.MSD_CORE_MHEE_LOGIN'
import MenuLabel from '@salesforce/label/c.MenuLabel'
import MFR_Portal_Label from '@salesforce/label/c.MFR_Portal_Label';
import mfrportalurl from '@salesforce/label/c.MSD_CORE_Domain_URL';
import Geolocation_API_Endpoint from '@salesforce/label/c.MSD_CORE_Geolocation_API_Endpoint';
import MSD_CORE_MFR_Default_Restrictions from '@salesforce/label/c.MSD_CORE_MFR_Default_Restrictions';
import MSD_CORE_Restriction_URI from '@salesforce/label/c.MSD_CORE_Restriction_URI';
import MSD_CORE_Error_URI from '@salesforce/label/c.MSD_CORE_Error_URI';

import getunreadNotification from '@salesforce/apex/MSD_CORE_Notification.getMHEEUnreadNotificationCount';
import getAllSiteNameAndAPINames from '@salesforce/apex/MSD_CORE_MHEESitePageConfiguration.getAllSiteNameAndAPINames';
import getSiteNameAndAPIName from '@salesforce/apex/MSD_CORE_MHEESitePageConfiguration.getSiteNameAndAPIName';
import getContactRole from '@salesforce/apex/MSD_CORE_ProductList.getContactRole';
import fetchCountryGeneralized from '@salesforce/apex/UserLocationController.fetchCountryGeneralized';
import getCountryRestrictions from '@salesforce/apex/UserLocationController.getCountryRestrictionsGeneralized';

export default class MSD_CORE_Header_White extends NavigationMixin(LightningElement) {

    @track notiCount; // For User Story :1097 by Tausif
    @track contactrole;
    @track headercls = 'header_left slds-grid slds-wrap';
    @track menuiconcls = 'menuiconcls1';
    @track solidbarmenu = 'solidbar-menu1';
    @track showResponse = false;
    @track allowedCountries = [];
    @track location;
    @track error;
    @track isLoading = false;
    @track showContent = false;
    @track isMaintenanceMode = false;

    merck = mercklogo;
    MenuHeaderNew = menuHeaderNew;
    isGuestUser = isGuestUsr;
    MSD_CORE_MHEE_Domain_URL = MSD_CORE_MHEE_Domain_URL;
    close = close
    notificationicon = Notificationbell;
    MSD_CORE_MHEE_LOGIN = MSD_CORE_MHEE_LOGIN;
    MenuLabel = MenuLabel;
    MFR_Portal_Label = MFR_Portal_Label;
    HeaderArrow = HeaderArrow;
    mfrportalurl = mfrportalurl;
    cross = crossmark;
    menu = menuicon;
    vmi = logo;
    menupg = false;
    notificationpg = false;
    geolocationEndpoint = Geolocation_API_Endpoint;
    lblProjectValue = MSD_CORE_MFR_Default_Restrictions;
    restriction = MSD_CORE_Restriction_URI;
    error = MSD_CORE_Error_URI;

    navigatedashboard;

    connectedCallback() {
        if (this.isGuestUser) {
            this.getCountryRestriction();
            this.headercls = 'header_left1 slds-grid slds-wrap';
            this.menuiconcls = 'menuiconcls2';
            this.solidbarmenu = 'solidbar-menu2';
        }

        this.getNotificationCount();// For User Story :1097 by Tausif
        this.setVisibility();
    }
    setVisibility() {
        if (window.location.href.includes("notification")) {// For User Story :1097 by Tausif
            this.notificationpg = true;
            this.menupg = false;
        } else {
            this.menupg = true;
            this.notificationpg = false;
        }
    }
    Showpopup() {
        this.showResponse = true;
    }
    closeResponse(event) {
        this.showResponse = false;
    }

    handleHealthEconomicEvidence() {
        window.open(this.mfrportalurl + '/dashboard');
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

    handleClickMenu(event) {

        this[NavigationMixin.Navigate]({
            type: 'standard__webPage',
            attributes: {
                name: this.siteAPINames.Menu,
                url: this.siteNames.Menu
            }
        })
    }

    @wire(getContactRole, { userId: USER_ID })
    wiredgetContactRole(value) {
        console.log({ value });
        const { data, error } = value;
        if (data) {
            console.log({ data });
            this.contactrole = data;
        }
        if (error) {
            console.log({ error });
        }
    }


    // For getting all Sites API Name and Url
    @wire(getAllSiteNameAndAPINames)
    WiredgetSiteNameAndAPIName({ error, data }) {
        console.log('Data of All Site Name-->', { data });
        console.log('Error of All Site Name-->', { error });
        if (data) {
            this.siteAPINames = data.siteAPINames;
            this.siteNames = data.siteNames;
            this.navigatedashboard = this.siteNames.Dashboard;
        }
        if (error) {
            console.log({ error });
        }
    }
    onclickhandler() {
        window.location.href = this.MSD_CORE_MHEE_Domain_URL + '/mhee-organic-login';
    }
    handleClose(event) {
        window.history.back();
    }
    // For User Story :1097 by Tausif
    get isCountVisible() {
        return (this.notiCount !== undefined && this.notiCount > 0) ? true : false;
    }
    notificationclick() {// For User Story :1097 by Tausif
        this[NavigationMixin.Navigate]({
            type: 'standard__webPage',
            attributes: {
                name: this.siteAPINames.Notification,
                url: this.siteNames.Notification
            }
        })
        this.fireDataClickEvent('button', '', 'notificiation', 'header', '', '');   //RT-1053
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
    navigation(event) {
        var name = event.target.dataset.name;
        console.log('nameno>>>' + name);
        if (window.location.href !== this.MSD_CORE_MHEE_Domain_URL + '/menu') {
            window.location.href = this.MSD_CORE_MHEE_Domain_URL + '/menu'
        }
    }
}