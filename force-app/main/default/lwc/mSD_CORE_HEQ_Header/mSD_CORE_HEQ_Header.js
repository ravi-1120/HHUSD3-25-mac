import { LightningElement, wire, api, track } from 'lwc';
import { NavigationMixin } from 'lightning/navigation';
import communityPath from '@salesforce/community/basePath';
import { loadStyle } from 'lightning/platformResourceLoader';
import isGuest from '@salesforce/user/isGuest';

//Static Resources
import HEQ_Header_CSS_1 from '@salesforce/resourceUrl/MSD_CORE_HEQ_Header_CSS_1';
import HEQ_Header_CSS_2 from '@salesforce/resourceUrl/MSD_CORE_HEQ_Header_CSS_2';
import HEQ_Logo from '@salesforce/resourceUrl/MSD_CORE_HEQ_Logo';

//Custom Labels
import customerProfileName from '@salesforce/label/c.MSD_CORE_HEQ_CustomerProfile';
import aeProfileName from '@salesforce/label/c.MSD_CORE_HEQ_AEProfile';
import logoutURL from '@salesforce/label/c.MSD_CORE_HEQ_LogoutURL';
import logoAlt from '@salesforce/label/c.MSD_CORE_HEQ_LogoAlt';
import searchPlaceholder from '@salesforce/label/c.MSD_CORE_HEQ_SearchPlaceholder';
import close from '@salesforce/label/c.MSD_CORE_Close_Btn';
import menu from '@salesforce/label/c.MSD_CORE_Menu';
import search from '@salesforce/label/c.MSD_CORE_Search';
import helplink2 from '@salesforce/label/c.MSD_CORE_HEQ_HelpLink2';
import helplink1 from '@salesforce/label/c.MSD_CORE_HEQ_HelpLink1';
import sitePath from '@salesforce/label/c.MSD_CORE_HEQ_SitePath_For_Download';
import geoSettingName from '@salesforce/label/c.MSD_CORE_HEQ_GeoSetting_Name';
import stopGeoValidation from '@salesforce/label/c.MSD_CORE_StopCountryValidation';

//Apex Classes
import getUser from '@salesforce/apex/MSD_CORE_HEQ_HeaderController.getuser';
import retrieveHeqHeaderMetadata from '@salesforce/apex/MSD_CORE_HEQ_HeaderController.retrieveHeqHeaderMetadata';
import getUserPreference from '@salesforce/apex/MSD_CORE_HEQ_UserPreferenceController.getUserPreference';
import getCartCount from '@salesforce/apex/MSD_CORE_HEQ_HeaderController.getCartCount';
import checkIfCustomerAEAllowed from '@salesforce/apex/MSD_CORE_HEQ_HeaderController.checkIfCustomerAEAllowed';
import getCountryRestrictions from '@salesforce/apex/UserLocationController.getCountryRestrictionsGeneralized';
import fetchCountryFromApex from '@salesforce/apex/UserLocationController.fetchCountryGeneralized';
import isUserImpersonated from '@salesforce/apex/MSD_CORE_HEQ_AuthController.isUserImpersonated';

export default class mSD_CORE_HEQ_Header extends NavigationMixin(LightningElement) {

    mainLogo = HEQ_Logo;

    @api recordId;

    @track isDropdownOpen = false;
    @track mobileVersionMenu = true;
    @track isShow = true;
    @track showDropdown = false;
    @track showSignout = false;
    @track isMenu = false;
    @track isSearch = false;
    @track dropdownValue = 'Browse All';
    @track userChar;
    @track userVar;
    @track keyword = '';
    @track resourcedata;
    @track myaccountList = [];
    @track profileMenuList = [];
    @track showTandC = false;
    @track showHelpDropdown = false;
    @track helpSubMenuItems = [];
    @track helpMenuItem = null;
    @track mobileHelpDropdownOpen = false;
    @track showMobileHelpMenu = false;
    @track showSpinner = false;
    @track cartCount = 0;
    @track profileName;
    @track userprofilephoto = false;

    //GeoLocation Restriction
    @track showContent = false;
    @track allowedCountries = [];
    @track userNotAllowed = false;
    @track isImpersonated = false;

    labels = {
        logoAlt,
        searchPlaceholder,
        menu,
        close,
        search,
        helplink1,
        helplink2
    };


    constructor() {
        super();
        checkIfCustomerAEAllowed()
            .then(result => {
                if (!result) {
                    // this[NavigationMixin.Navigate]({
                    //     type: 'standard__webPage',
                    //     attributes: {
                    //         url: `/accessrestricted`
                    //     }
                    // });
                    this.userNotAllowed = true;
                } else {
                    console.log("Access allowed for the user.");
                }
            })
            .catch(error => {
                console.log("Error during AE check: " + JSON.stringify(error));
            });
    }

    connectedCallback() {
        this.getImpersonatedUserStatus();
        document.addEventListener('click', this.closeDropdown.bind(this));

        Promise.all([
            loadStyle(this, HEQ_Header_CSS_1),
            loadStyle(this, HEQ_Header_CSS_2)
        ])
            .then(() => {
                console.log("All scripts and CSS are loaded. perform any initialization function.")
            })
            .catch(error => {
                console.log("failed to load the scripts");
            });

        const paramValue = this.getUrlParamValue(window.location.href, 'Id');

        getUser({ userId: paramValue })
            .then(result => {
                console.log('getUser>>>', result);
                this.userVar = result;
                this.userChar = (this.userVar.FirstName?.charAt(0) ?? '') + (this.userVar.LastName?.charAt(0) ?? '');

                if (result.Profile.Name == customerProfileName) {
                    this.isShow = false;
                    this.checkUserPreference();
                } else {
                    this.isShow = true;
                    this.profileName = aeProfileName;
                    this.showTandC = false;
                    if (this.userVar.FullPhotoUrl.endsWith('005/F')) {
                        this.userprofilephoto = false;
                    } else {
                        this.userprofilephoto = true;
                    }
                }
            })
            .catch(error => {
                console.log("getUser header" + JSON.stringify(error));
            })

        retrieveHeqHeaderMetadata({}).then(result => {
            console.log('Header Config List->' + JSON.stringify(result));
            result.forEach(item => {
                if (item.Icon__c !== null && item.Icon__c !== undefined) {
                    item.Icon__c = item.Icon__c ? communityPath + '/' + item.Icon__c : item.Icon__c;
                }
                if (item.Menu_Type__c == 'My Account') {
                    this.myaccountList.push(item);
                } else if (item.Menu_Type__c == 'Profile') {
                    this.profileMenuList.push(item);
                }

            });

            this.helpMenuItem = this.profileMenuList.find(item => item.Label === 'Help');

            console.log('My Account List ->' + JSON.stringify(this.myaccountList));
            console.log('Profile List ->' + JSON.stringify(this.profileMenuList));
            console.log('Help Menu Item ->' + JSON.stringify(this.helpMenuItem));

        }).catch(error => {
            console.log('error->' + JSON.stringify(error));
        });

        this.getCartCount();
        setTimeout(() => {
            const anchor = document.createElement('a');
            anchor.href = '#';
            anchor.target = '_blank';
            anchor.style.position = 'absolute';
            anchor.style.width = '1px';
            anchor.style.height = '1px';
            anchor.style.opacity = '0';
            anchor.style.top = '0';
            anchor.style.left = '0';

            document.body.appendChild(anchor);

            anchor.focus();

            anchor.addEventListener('blur', () => {
                document.body.removeChild(anchor);
            });
        }, 3000);
    }

    getImpersonatedUserStatus() {
        isUserImpersonated()
            .then(result => {
                this.isImpersonated = result;
                console.log('User impersonation detected:', result);
                if (isGuest && stopGeoValidation.toLowerCase() == 'no') {
                    this.geoValidation();
                } else {
                    if (this.isImpersonated == true && stopGeoValidation.toLowerCase() == 'no') {
                        this.geoValidation();
                    } else {
                        this.showContent = true;
                        this.showSpinner = false;
                    }
                }
            })
            .catch(error => {
                console.error('Error checking impersonation status:', error);
            });
    }

    getCookie(countryVal) {
        const value = `; ${document.cookie}`;
        const parts = value.split(`; ${countryVal}=`);
        if (parts.length === 2) return parts.pop().split(';').shift();
    }

    setCookie(countryVal, value, hours) {
        const d = new Date();
        d.setTime(d.getTime() + (hours * 60 * 60 * 1000));
        const expires = `expires=${d.toUTCString()}`;
        document.cookie = `${countryVal}=${value};${expires};path=/`;
    }

    //Geo Location
    fetchLocation(apiKey) {
        const geolocationEndpoint = `https://www.googleapis.com/geolocation/v1/geolocate?key=${apiKey}`;
        fetch(geolocationEndpoint, {
            method: 'POST',
            headers: {
                'Content-Type': 'application/json'
            },
            body: JSON.stringify({ considerIp: true })
        })
            .then((response) => response.json())
            .then((data) => {
                console.log('Geo location callout successful:', JSON.stringify(data));
                const { lat, lng } = data.location;
                this.fetchCountry(lat, lng);
            })
            .catch((error) => {
                this.error = 'Error fetching location data';
                this.showSpinner = false;
            });
    }

    fetchCountry(lat, lng) {
        console.log('Calling Apex to fetch country with lat:', lat, 'lng:', lng);
        fetchCountryFromApex({ latitude: lat, longitude: lng, lblProject: geoSettingName })
            .then((result) => {
                this.processCountry(result);
            })
            .catch((error) => {
                console.log('Error fetching country data', error);
                this.showSpinner = false;
            });
    }

    processCountry(country) {
        if (!country || country.trim() === '') {
            return;
        }

        this.location = { country: country };

        if (!this.allowedCountries.includes(country)) {
            this[NavigationMixin.Navigate]({
                type: 'standard__webPage',
                attributes: {
                    url: '/user-access-restricted'
                }
            });
            setTimeout(() => {
                this.removeUriParam();
            }, 1000);
        } else {
            if (this.userNotAllowed) {
                this[NavigationMixin.Navigate]({
                    type: 'standard__webPage',
                    attributes: {
                        url: '/accessrestricted'
                    }
                });
            }else{
                this.showSpinner = false;
                this.showContent = true;
            }
        }
        console.log('Location:', this.location);
    }

    removeUriParam() {
        const url = new URL(window.location.href);
        const params = new URLSearchParams(url.search);
        if (url.pathname.includes('/restriction')) {
            url.pathname = url.pathname.replace('/restriction', '');
            history.replaceState(null, null, url.href);
        }
    }

    geoValidation() {
        getCountryRestrictions({lblProject: geoSettingName})
            .then((result) => {
                console.log('Country restrictions fetched>>>');
                this.allowedCountries = result.AllowedCountries__c.split(',');
                this.fetchLocation(result.API_Key__c);
            })
            .catch((error) => {
                console.log('Error getCountryRestrictions>>>', error);
                this.showSpinner = false;
            });
    }

    //Geo Location End

    @api
    updateCount() {
        console.log('update Count');
        this.getCartCount();
    }

    handleKeystroke(event) {
        var eleId = event.currentTarget.dataset.id;
        if (event.keyCode === 13) {
            this.template.querySelector(`[data-id="${eleId}"]`).click();
        }
    }

    getCartCount() {
        getCartCount()
            .then(result => {
                console.log('result of getCartCount>>', result);
                this.cartCount = result;
            })
            .catch(error => {
                console.log('error in getCartCount->' + JSON.stringify(error));
            });
    }
    // @api
    // handleKeywordEvent(event){
    //     this.keyword = '';
    // }

    get mobileHelpDropdownIcon() {
        return this.mobileHelpDropdownOpen ? 'utility:chevronup' : 'utility:chevrondown';
    }

    get mobileHelpDropdownClass() {
        return this.mobileHelpDropdownOpen ? 'mobile-help-submenu show' : 'mobile-help-submenu';
    }

    openMobileHelpMenu() {
        this.showMobileHelpMenu = true;
        this.helpMenuItems = [
            { label: 'Help FAQs', url: '/help/home' },
            { label: 'Quick guide', url: '/help/quick-guide' },
            { label: 'Contact us', url: '/help/contact-us' }
        ];
    }

    closeMobileHelpMenu() {
        this.showMobileHelpMenu = false;
    }

    // toggleMobileHelpDropdown() {
    //     this.mobileHelpDropdownOpen = !this.mobileHelpDropdownOpen;
    //     //  this.showHelpDropdown = !this.showHelpDropdown;
    //     if (this.mobileHelpDropdownOpen) {
    //         this.helpMenuItems = [
    //             { label: 'Help home', url: '/help/home' },
    //             { label: 'Quick guides', url: '/help/quick-guide' },
    //             { label: 'Contact us', url: '/help/contact-us' }
    //         ];
    //     }
    // }

    closeDropdown(event) {
        if (!this.template.querySelector('.profile-icon').contains(event.target)) {
            this.isDropdownOpen = false;
            this.showHelpDropdown = false;
        }
        //this.handleRemoveSearch();
    }

    redirectHomePage(event) {
        this.keyword = '';
        this[NavigationMixin.Navigate]({
            type: 'standard__webPage',
            attributes: {
                url: '/home'
            }
        });

        if (!this.mobileVersionMenu) this.handleMobileMenu();
    }

    handleMobileMenu() {
        if (this.mobileVersionMenu) {
            document.body.classList.add('no-scroll');
        } else {
            document.body.classList.remove('no-scroll');
        }
        this.mobileVersionMenu = !this.mobileVersionMenu;
        this.showSpinner = false;
    }

    toggleDropdown(event) {
        event.stopPropagation();
        this.isDropdownOpen = !this.isDropdownOpen;
        if (this.isShow == false) {
            console.log('CSS ' + this.isShow);
            setTimeout(() => {
                const element = this.template.querySelector('.dropdown-menu');
                if (element) {
                    element.classList.add('dropdown-mb');
                }
            }, 0);
        }
    }

    searchKeyword(event) {
        this.isSearch = false;
        if (this.dropdownValue) {
            if (window.location.href.includes('/resources')) {
                this[NavigationMixin.Navigate]({
                    type: 'standard__webPage',
                    attributes: {
                        url: `/resources?keyword=${encodeURIComponent(this.keyword)}&search=${encodeURIComponent('Global')}&type=${encodeURIComponent(this.dropdownValue)}`
                    }
                });
                this.callBrowseAll();
            } else {
                this[NavigationMixin.Navigate]({
                    type: 'standard__webPage',
                    attributes: {
                        url: `/resources?keyword=${encodeURIComponent(this.keyword)}&search=${encodeURIComponent('Global')}&type=${encodeURIComponent(this.dropdownValue)}`
                    }
                });
            }
        }
    }

    handleLogout() {
        this.showSpinner = true;
        if (!this.isShow) {
            console.log('logout --->');
            this.dispatchEvent(new CustomEvent("endSession", {
                bubbles: true,
                composed: true,
                detail: "endSession"
            }))
        } else {
            let LogoutURL = communityPath + logoutURL;
            console.log('LogoutURL---->' + JSON.stringify(LogoutURL));
            window.location.replace(LogoutURL);
        }
    }

    handleChange(event) {
        this.keyword = event.target.value;
        if (event.key == 'Enter') {
            this.isSearch = false;
            if (window.location.href.includes('/resources')) {
                this[NavigationMixin.Navigate]({
                    type: 'standard__webPage',
                    attributes: {
                        url: `/resources?keyword=${encodeURIComponent(event.target.value)}&search=${encodeURIComponent('Global')}&type=${encodeURIComponent(this.dropdownValue)}`
                    }
                });
                this.callBrowseAll();
            } else {
                this[NavigationMixin.Navigate]({
                    type: 'standard__webPage',
                    attributes: {
                        url: `/resources?keyword=${encodeURIComponent(event.target.value)}&search=${encodeURIComponent('Global')}&type=${encodeURIComponent(this.dropdownValue)}`
                    }
                });
            }

        }
    }

    handleRedirection(event) {
        const { name, label } = event.currentTarget.dataset;
        event.preventDefault();
        if (label === 'Sign out') {
            this.handleLogout();
        } else if (label === 'Help') {
            event.stopPropagation();
            this.toggleHelpDropdown(event);
        } else {
            this.showHelpDropdown = false;
            if (name) {
                console.log('%%% name ' + name);
                console.log('%%% label ' + label);
                this.keyword = '';
                this[NavigationMixin.Navigate]({
                    type: 'standard__webPage',
                    attributes: {
                        url: name
                    }
                });
                if (label == 'Browse all') {
                    this.callBrowseAll();
                }
            }
        }

        if (!this.mobileVersionMenu) this.handleMobileMenu();
        // this.showDropdown = false;
    }


    toggleHelpDropdown(event) {
        event.stopPropagation();
        this.showHelpDropdown = !this.showHelpDropdown;
        console.log('this.showHelpDropdown>>' + this.showHelpDropdown);
        this.showMobileHelpMenu = true;
        if (this.showHelpDropdown) {
            // this.helpSubMenuItems = [
            //     { label: 'Help FAQs', url: (this.profileName == aeProfileName) ? this.labels.helplink1 : helpCust },
            //     { label: 'Quick guides', url: (this.profileName == aeProfileName) ? this.labels.helplink2 : quickGuidesCust },
            //     { label: 'Contact us', url: '/contactus' }
            // ];
            this.helpSubMenuItems = [
                { label: 'FAQs', url: sitePath + '/file-viewer?page=faq' },
                { label: 'User guide', url: sitePath + '/file-viewer?page=quickguides' },
                { label: 'Contact us', url: '/contactus' }
            ];
        }
        console.log('Help clicked, showHelpDropdown:', this.showHelpDropdown);
        console.log('helpSubMenuItems:', JSON.stringify(this.helpSubMenuItems));
    }

    submenuclick(event) {
        let urlval = event.currentTarget.dataset.url;
        let labelval = event.currentTarget.dataset.label;
        if (labelval == 'Contact us') {
            this.mobileVersionMenu = true;
            this[NavigationMixin.Navigate]({
                type: 'standard__webPage',
                attributes: {
                    url: urlval
                }
            });
        } else {
            window.open(urlval, '_blank');
        }
    }

    handleKeyEvent(event) {
        var eleId = event.currentTarget.dataset.id;

        if (event.keyCode === 13) {
            this.template.querySelector(`[data-id="${eleId}"]`).click();
        }
    }

    async checkUserPreference() {
        try {
            console.log('Fetching user preference...');
            const userPreference = await getUserPreference();
            console.log('User preference fetched:', userPreference);

            if (!userPreference) {
                console.log('No user preference found.');
            } else if (userPreference.MSD_CORE_Accepted_T_C__c === false) {
                console.log('MSD_CORE_Accepted_T_C__c is false, showing popup.');
                this.showTandC = true;
            } else if (userPreference.MSD_CORE_Accepted_T_C__c === true) {
                console.log('MSD_CORE_Accepted_T_C__c is true, no need to show popup.');
            } else {
                console.log('Unexpected value for MSD_CORE_Accepted_T_C__c:', userPreference.MSD_CORE_Accepted_T_C__c);
            }
        } catch (error) {
            console.error('Error fetching user preference:', error);
        }
    }

    handleClosePopup() {
        this.showTandC = false;
    }

    handleCartClick() {
        this[NavigationMixin.Navigate]({
            type: 'standard__webPage',
            attributes: {
                url: '/cart'
            }
        });
    }

    getUrlParamValue(url, key) {
        return new URL(url).searchParams.get(key);
    }

    disconnectedCallback() {
        document.removeEventListener('click', this.closeDropdown.bind(this));
    }

    callBrowseAll() {
        setTimeout(() => {
            this.dispatchEvent(new CustomEvent('callBrowseAll', {
                detail: '',
                bubbles: true,
                composed: true,
            }));
        }, 500);
    }
}