import { LightningElement, wire, track } from 'lwc';
import { CurrentPageReference } from 'lightning/navigation';
import { NavigationMixin } from 'lightning/navigation';
import { loadStyle } from 'lightning/platformResourceLoader';
import { getRecord } from 'lightning/uiRecordApi';

import PROFILE_NAME_FIELD from '@salesforce/schema/User.Profile.Name';
import USER_ID from "@salesforce/user/Id";
import strUserId from '@salesforce/user/Id';
import isguest from '@salesforce/user/isGuest';

import newlogo from '@salesforce/resourceUrl/merck2';
import newlogo1 from '@salesforce/resourceUrl/menu2';
import HeaderArrow from '@salesforce/resourceUrl/HeaderArrow';
import Notificationbell from '@salesforce/resourceUrl/Notificationbell';
import cssfile from '@salesforce/resourceUrl/librarypagecss';
import logo from '@salesforce/resourceUrl/vmiblack';
import crossmark from '@salesforce/resourceUrl/cross';

import domainurl from '@salesforce/label/c.MSD_CORE_Domain_URL';
import jobcode from '@salesforce/label/c.nonbrandjobcode';
import mheeheader from '@salesforce/label/c.MSD_CORE_MHEE_Header';
import HealthEconomicEvidenceLink from '@salesforce/label/c.MSD_CORE_HealthEconomicEvidence';
import Geolocation_API_Endpoint from '@salesforce/label/c.MSD_CORE_Geolocation_API_Endpoint';
import MSD_CORE_MFR_Default_Restrictions from '@salesforce/label/c.MSD_CORE_MFR_Default_Restrictions';
import MSD_CORE_Restriction_URI from '@salesforce/label/c.MSD_CORE_Restriction_URI';
import MSD_CORE_Error_URI from '@salesforce/label/c.MSD_CORE_Error_URI';

import getactivity from '@salesforce/apex/MSD_CORE_Notification.getActivity';
import getContactRole from '@salesforce/apex/MSD_CORE_ProductList.getContactRole';
import getnotificationcount from '@salesforce/apex/MSD_CORE_Notification.getNotificationCount';
import getSiteNameAndAPIName from '@salesforce/apex/MSD_CORE_MFRSitePageConfiguration.getSiteNameAndAPIName';
import getMHEEURL from '@salesforce/apex/MSD_CORE_MFRSitePageConfiguration.getMHEEURL';
import getAccountLockStatus from '@salesforce/apex/MSD_CORE_RedirectController.getAccountLockStatus';
import fetchCountryGeneralized from '@salesforce/apex/UserLocationController.fetchCountryGeneralized';
import getCountryRestrictions from '@salesforce/apex/UserLocationController.getCountryRestrictionsGeneralized';

export default class Header extends NavigationMixin(LightningElement) {

    @track prfName;
    @track showResponse = false;
    @track contactrole = '';
    @track isAccountLocked = false;
    @track logodisable = false;  // based on current page url of welcome page we are making this variable true
    @track accountId;//Account Id
    @track portalType;
    @track allowedCountries = [];
    @track location;
    @track error;
    @track isLoading = false;
    @track showContent = false;
    @track isMaintenanceMode = false;

    HeaderArrow = HeaderArrow;
    domainurl = domainurl;
    label = { jobcode };
    userId = strUserId;
    subscription = null;
    runonce = false;
    logo1 = newlogo;
    logo2 = newlogo1;
    notificationicon = Notificationbell;
    vmi = logo;
    cross = crossmark;
    mheeheader = mheeheader;
    geolocationEndpoint = Geolocation_API_Endpoint;
    lblProjectValue = MSD_CORE_MFR_Default_Restrictions;
    restriction = MSD_CORE_Restriction_URI;
    error = MSD_CORE_Error_URI;

    navigatedashboard;
    navigatedashboardname;
    navigatemenu;
    navigatemenuname;
    navigatenotification;
    navigatenotificationname;
    navigatelogin;
    navigateloginname;
    noticount;
    domain;

    Showpopup() {
        this.showResponse = true;
        this.fireDataLayerEvent('button', '', 'medical affairs', 'header', 'Home', '/merckmhee/', ''); //RT-1053
    }
    closeResponse(event) {
        var lablelname = event.currentTarget.dataset.label;
        if (lablelname == 'back to screen_X') {
            this.showResponse = false;
            this.fireDataLayerEvent('button', '', 'back to screen_X', 'modal', 'Home', 'merckportal/', ''); //RT-N-1053
        } else {
            this.showResponse = false;
            this.fireDataLayerEvent('button', '', 'return to mfr portal', 'modal', 'Home', 'merckportal/', ''); //RT-N-1053
        }
    }
    get isGuestUser() {
        return isguest;

    }

    @wire(getContactRole, { userId: USER_ID })
    wiredgetContactRole(value) {
        const { data, error } = value;
        if (data) {
            console.log({ data });
            this.contactrole = data;
        }
        if (error) {
            console.log({ error });
        }
    }

    @wire(getAccountLockStatus, { userId: USER_ID })
    wiredgetAccountLockStatus(value) {
        const { data, error } = value;
        if (data) {
            this.data = data;
            console.log('this.data==>', this.data);
            console.log(this.data.accountStatus, 'accountstatus');
            if (this.data.accountStatus == 'Locked') {
                this.isAccountLocked = true;
            }
            console.log(this.isAccountLocked, 'isAccountLocked');
        }
        else if (error) {
            console.log(error);
        }
    }

    @wire(CurrentPageReference)
    WiredgetStateParameters(currentPageReference) {
        if (currentPageReference) {
            this.portalType = currentPageReference.state.pType;
            this.accountId = currentPageReference.state.recordId;
        }
    }

    gotoNotification(event) {
        console.log("notification url redirect from js");

        var dcookies = document.cookie;
        var dclen = dcookies.split(";");
        var cookielst = [];

        for (var i = 0; i < dclen.length; i++) {
            if (dclen[i].startsWith(" https://")) {
                // dclen.splice(i, 1);
            }
            else {
                cookielst.push(dclen[i].trim());
            }
        }

        document.cookie = " ";
        document.cookie = cookielst.join("; ");
        document.cookie = window.location.href;
        this.fireDataLayerEvent('button', '', 'notificiation', 'header', this.navigatenotificationname, this.navigatenotification, ''); //RT-1053
        this[NavigationMixin.Navigate]({
            type: 'standard__webPage',
            attributes: {
                name: this.navigatenotificationname,
                url: this.navigatenotification
            }
        });
    }
    navigatedash(event) {
        window.location.href = this.navigatedashboard;
        this.fireDataLayerEvent('button', '', 'logo', 'header', 'Home', '/merckportal/', ''); //RT-1053

    }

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

    connectedCallback() {

        if (this.isGuestUser) {
            this.getCountryRestriction();
        }

        const currenweltUrl = window.location.href.split("/").join("");
        if (currenweltUrl.includes('welcomepage') || currenweltUrl.includes('organic-login') || currenweltUrl.includes('organic') || currenweltUrl === this.domainurl.split("/").join("")) {
            this.logodisable = true;
        }

        const currentUrl = window.location.href;
        if (currentUrl.includes('maintenance')) {
            this.isMaintenanceMode = true;
        }

        this.getdashboardnames();
        this.getloginnames();
        this.getnotificationnames();
        this.getmenunames();
        this.getnoticount();
        var x = document.createElement("TITLE");
        var t = document.createTextNode("Rusheel");
        x.appendChild(t);
        document.head.appendChild(x);

        setTimeout(() => {
            this.dispatchEvent(new CustomEvent('hideHeader', {
                detail: '',
                bubbles: true,
                composed: true
            }));
        }, 200);
    }

    getdashboardnames() {
        getSiteNameAndAPIName({ pageName: 'Dashboard' })
            .then((result) => {
                console.log({ result });
                this.navigatedashboard = result.siteAPIName;
                this.navigatedashboardname = result.siteName;
            })
            .catch((error) => {
                console.log(' User Calling Error' + JSON.stringify(error));
                this.error = error;
            });
    }

    getmenunames() {
        getSiteNameAndAPIName({ pageName: 'menu' })
            .then((result) => {
                console.log({ result });
                this.navigatemenu = result.siteAPIName;
                this.navigatemenuname = result.siteName;
            })
            .catch((error) => {
                console.log(' User Calling Error' + JSON.stringify(error));
                this.error = error;
            });
    }
    getnotificationnames() {
        getSiteNameAndAPIName({ pageName: 'notification' })
            .then((result) => {
                console.log({ result });
                this.navigatenotification = result.siteAPIName;
                this.navigatenotificationname = result.siteName;
            })
            .catch((error) => {
                console.log(' User Calling Error' + JSON.stringify(error));
                this.error = error;
            });
    }
    getloginnames() {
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
    }

    renderedCallback() {
        console.log('Rendered call back');
        Promise.all([
            loadStyle(this, cssfile)
        ]).then(() => {
            console.log('Files loaded!!');
        })
            .catch(error => {
                console.log(error.body.message);
            });
        console.log('END Rendered call back');

        let logoToFocus = this.template.querySelector(".logo");
        if (logoToFocus && !this.runonce) {
            window.scrollTo(0, 0);
            this.runonce = true;

        }
    }

    @wire(getMHEEURL, {})
    wiredgetdomain(value) {
        const { data, error } = value;
        if (data) {
            console.log(data);
            this.domain = data;

        }
        else if (error) {
            console.log(error);

        }
    }


    getnoticount() {
        getnotificationcount({ userid: USER_ID })
            .then((result) => {
                if (result.total != 0) {
                    this.noticount = result.total;
                }
            })
            .catch((error) => {
                console.log({ error });
            })
    }

    getnotification() {
        console.log("GET Notification Count");

        getnotificationcount({ userid: USER_ID })
            .then((result) => {
                console.log('<<::::getnotificationcount result::::>>');
                console.log({ result });
                if (result.total != 0) {
                    this.noticount = result.total;
                }
            })
            .catch((error) => {
                console.log('<<::::getnotificationcount error::::>>');
                console.log({ error });
            })
    }

    login() {
        this.fireDataLayerEvent('button', '', 'log in', 'header', this.navigateloginname, this.navigatelogin, '');
        if (typeof this.portalType !== 'undefined' && this.portalType !== null &&
            typeof this.accountId !== 'undefined' && this.accountId !== null) {
            window.location.href = this.domainurl + '/organic-login?pType=' + encodeURIComponent(this.portalType) + '&recordId=' + encodeURIComponent(this.accountId);
        } else {
            window.location.href = this.domainurl + '/organic-login';
        }
    }
    menuredirect(event) {

        var dcookies = document.cookie;
        if (dcookies != null) {


            var dclen = dcookies.split(";");
            var cookielst = [];

            for (var i = 0; i < dclen.length; i++) {
                if (dclen[i].startsWith(" https://")) {
                    // dclen.splice(i, 1);
                }
                else {
                    cookielst.push(dclen[i].trim());
                }
            }

            console.log(cookielst);

            document.cookie = " ";
            document.cookie = cookielst.join("; ");
            document.cookie = window.location.href;

        }
        this.fireDataLayerEvent('button', '', 'menu', 'header', this.navigatemenuname, this.navigatemenu, ''); //RT-1053
        window.location.href = this.navigatemenu; // changed to window method from navi maxin to recevie prev url in menu page
    }
    handleHealthEconomicEvidence() {
        this.fireDataLayerEvent('button', '', 'continue to medical affairs', 'modal', 'Home', 'merckmhee/', ''); //RT-N-1053
        console.log('baseurl --- ' + this.domain);
        window.open(this.domain);
    }

    getCountryRestriction() {
        getCountryRestrictions({ lblProject: this.lblProjectValue })
            .then((result) => {
                this.allowedCountries = result.AllowedCountries__c.split(',');
                // const storedCountry = this.getCookie('userCountry');
                // if (storedCountry) {
                //     console.log(`Country found in cookies: ${storedCountry}`);
                //     this.processCountry(storedCountry);
                // } else {
                    this.fetchLocation(result.API_Key__c);
                //}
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