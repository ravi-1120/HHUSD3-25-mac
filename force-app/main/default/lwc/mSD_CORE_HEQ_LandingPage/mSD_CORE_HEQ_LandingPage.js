import { LightningElement, track } from 'lwc';
import { NavigationMixin } from 'lightning/navigation';
import isGuest from '@salesforce/user/isGuest';

//Static Resources
import HEQLOGO from '@salesforce/resourceUrl/MSD_CORE_HEQ_Logo';
import getCountryRestrictions from '@salesforce/apex/UserLocationController.getCountryRestrictionsGeneralized';
import fetchCountryFromApex from '@salesforce/apex/UserLocationController.fetchCountryGeneralized';

//Custom Labels
import CustomerButton from '@salesforce/label/c.MSD_CORE_HEQ_Customer_Button';
import MerckEmployeeButton from '@salesforce/label/c.MSD_CORE_HEQ_MerckEmployee_Button';
import clickOptions from '@salesforce/label/c.MSD_CORE_HEQ_Landing_Page_Click_Options_Text';
import merckEmployee from '@salesforce/label/c.MSD_CORE_HEQ_Merck_Employee';
import customer from '@salesforce/label/c.MSD_CORE_HEQ_Customer';
import geoSettingName from '@salesforce/label/c.MSD_CORE_HEQ_GeoSetting_Name';
import stopGeoValidation from '@salesforce/label/c.MSD_CORE_StopCountryValidation';

//Apex Class
import isUserImpersonated from '@salesforce/apex/MSD_CORE_HEQ_AuthController.isUserImpersonated';


export default class mSD_CORE_HEQ_LandingPage extends NavigationMixin(LightningElement) {
    
    imageUrl = HEQLOGO; 

    label ={
        CustomerButton,
        MerckEmployeeButton,
        clickOptions,
        merckEmployee,
        customer
    }

    //GeoLocation Restriction
    @track showContent = false;
    @track allowedCountries = [];
    @track userNotAllowed = false;
    @track showSpinner = true;
    @track isImpersonated = false;


    connectedCallback() {
        this.getImpersonationStatus();
        console.log('stopGeoValidation>>>', stopGeoValidation);
        console.log('isImpersonated' + this.isImpersonated);
        document.title='HealthEQ Login';
    }

    getImpersonationStatus() {
        if (!isGuest) {
            console.log('Not Guest');
            isUserImpersonated()
                .then(result => {
                    this.isImpersonated = result;
                    console.log('User impersonation detected:', result);
                    if (this.isImpersonated == true && stopGeoValidation.toLowerCase() == 'no') {
                        this.geoValidation();
                    } else {
                        this[NavigationMixin.Navigate]({
                            type: 'standard__webPage',
                            attributes: {
                                url: `/home`
                            }
                        });
                    }
                })
                .catch(error => {
                    console.error('Error checking impersonation status:', error);
                });

        } else {
            console.log('Guest');
            console.log('isImpersonated' + this.isImpersonated);
            if (stopGeoValidation.toLowerCase() == 'no') {
                this.geoValidation();
            } else {
                this.showContent = true;
                this.showSpinner = false;
            }
        }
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
                console.log('Error fetchLocation data', error);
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
            this.showSpinner = false;
            this.showContent = true;
            if (!isGuest) {
                this[NavigationMixin.Navigate]({
                    type: 'standard__webPage',
                    attributes: {
                        url: `/home`
                    }
                });
            }
        }
        console.log('Country from API>>>', country);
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
        getCountryRestrictions({ lblProject: geoSettingName })
            .then((result) => {
                console.log('Country restrictions fetched>>>');
                this.allowedCountries = result.AllowedCountries__c.split(',');
                this.fetchLocation(result.API_Key__c);
            })
            .catch((error) => {
                console.log('Error getCountryRestrictions >>>', error);
                this.showSpinner = false;
            });
    }

    handleCustomerEnterClick(event){
        if(event.key === 'Enter'){
            this.handleCustomerClick(event);
        }
    }

    handleMerckEmployeeEnterClick(event){
        if(event.key === 'Enter'){
            this.handleMerckEmployeeClick(event);
        }
    }

    //navigation for Customer portal
    handleCustomerClick() {
        window.location.href = this.label.CustomerButton;
    }
    //navigation to merck employee
    handleMerckEmployeeClick() {
        window.location.href = this.label.MerckEmployeeButton;
    }

}