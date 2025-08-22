import { LightningElement, api, track, wire } from 'lwc';
import { CurrentPageReference } from 'lightning/navigation';
import { NavigationMixin } from 'lightning/navigation';
import isGuest from '@salesforce/user/isGuest';

//Static Resources
import dihLogin from '@salesforce/resourceUrl/MSD_CORE_HEQ_FEP';

//Custom Labels
import autoLoginID from '@salesforce/label/c.MSD_CORE_HEQ_AutoLogin_ID';
import autoLoginValue from '@salesforce/label/c.MSD_CORE_HEQ_AutoLogin_Value';
import geoSettingName from '@salesforce/label/c.MSD_CORE_HEQ_GeoSetting_Name';
import stopGeoValidation from '@salesforce/label/c.MSD_CORE_StopCountryValidation';

//Apex Class
import dihUserLogin from '@salesforce/apex/MSD_CORE_HEQ_AuthController.dihUserLogin';
import autoLoginUser from '@salesforce/apex/MSD_CORE_HEQ_AuthController.autoLoginUser';
import getCountryRestrictions from '@salesforce/apex/UserLocationController.getCountryRestrictionsGeneralized';
import fetchCountryFromApex from '@salesforce/apex/UserLocationController.fetchCountryGeneralized';

export default class MSD_CORE_HEQ_DIH_Login extends NavigationMixin(LightningElement) {

    @track showContent = false;
    @track allowedCountries = [];
    @track showSpinner = true;
    @track dihURL;

    labels = {
        autoLoginKey: autoLoginID,
        autoLoginValue: autoLoginValue
    };

    @wire(CurrentPageReference)
    wiredStateParameters(currentPageReference) {
        if (currentPageReference) {
            this.stateRef = currentPageReference.state.state;
        }
    }

    connectedCallback() {
        this.showSpinner = true;

        if (window.self !== window.top) {
            window.top.location.href = '/';
        }

        this.dihURL = dihLogin + '/index.html';
        
        if (stopGeoValidation.toLowerCase() == 'no') {
            this.geoValidation();
        } else {
            this.showContent = true;
            this.showSpinner = false;
        }

        this.dispatchEvent(new CustomEvent("componentInit", {
            bubbles: true,
            composed: true,
            detail: "login"
        }))
        
        this.showSpinner = false;
        console.log('Custom Label - autoLoginKey:', this.labels.autoLoginKey);
        console.log('Custom Label - autoLoginValue:', this.labels.autoLoginValue);
        this.handleAutoLogin();
    }

    @api
    setdata(userData) {
        this.showSpinner = true;
        console.log('SetData' + JSON.stringify(userData.uuid));
        let usersData = JSON.stringify(userData);
        this.uuid = userData.uuid;
        console.log('uuid ' + this.uuid);
        if (this.uuid) {
            this.dihURL = '';
            this.userLogin(userData.email, userData.givenName, userData.familyName, userData.uuid);
        } else {
            this.dihURL = dihLogin + '/index.html';
            this.showSpinner = false;
        }
    }

    // userLogin(email, firstName, lastName, uuid) {
    //     this.showSpinner = true;
    //     console.log('userRegistration' + email);
    //     dihUserLogin({ email: email, firstName: firstName, lastName: lastName, uuid: uuid })
    //         .then((result) => {
    //             if (result != 'Error' && isGuest) {
    //                 window.location.href = result;
    //             } else if (result != 'Error' && !isGuest) {
    //                 this[NavigationMixin.Navigate]({
    //                     type: 'standard__webPage',
    //                     attributes: {
    //                         url: `/home`
    //                     }
    //                 });
    //             } else {
    //                 this.dihURL = dihLogin + '/index.html';
    //                 this.showSpinner = true;
    //             }
    //             console.log('dihUserLogin' + result);
    //         }).catch((err) => {
    //             console.log('dihUserLogin ' + JSON.stringify(err));
    //         });
    // }

    userLogin(email, firstName, lastName, uuid) {
        this.showSpinner = true;
        console.log('userLogin' + email);
        dihUserLogin({ email: email, firstName: firstName, lastName: lastName, uuid: uuid })
            .then((result) => {
                if (result.success && result.redirectUrl) {
                    if (isGuest) {
                        window.location.href = result.redirectUrl;
                    } else {
                        this[NavigationMixin.Navigate]({
                            type: 'standard__webPage',
                            attributes: {
                                url: `/home`
                            }
                        });
                    }
                } else {
                    this.dihURL = dihLogin + '/index.html';
                    this.showSpinner = false;
                }
                console.log('dihUserLogin' + JSON.stringify(result));
            })
            .catch((err) => {
                console.log('dihUserLogin ' + JSON.stringify(err));
                this.showSpinner = false;
            });
    }

    handleAutoLogin() {
        const queryParamPath = window.location.search;
        console.log('queryParamPath:', queryParamPath);

        if (queryParamPath) {
            const urlParams = new URLSearchParams(queryParamPath);
            console.log('urlParams:', urlParams);

            // Extract startURL separately
            const startURL = urlParams.get('startURL');
            console.log('startURL:', startURL);

            // Extract autoLoginValue separately
            this.autoLoginValue = urlParams.get('autoLoginValue');
            console.log('Directly extracted autoLoginValue:', this.autoLoginValue);

            // Process startURL parameters if it exists
            if (startURL) {
                const startIndex = startURL.indexOf('?');
                if (startIndex !== -1) {
                    const nestedParams = startURL.substring(startIndex + 1);
                    console.log('nestedParams:', nestedParams);
                    const nestedParamsArray = nestedParams.split('&');

                    for (const param of nestedParamsArray) {
                        const [key, value] = param.split('=');
                        console.log('Key:', key);
                        console.log('Value:', value);

                        if (key === 'autoLoginKey') {
                            this.autoLoginKey = value;
                        }
                    }

                    console.log('Final autoLoginKey:', this.autoLoginKey);
                    console.log('Final autoLoginValue:', this.autoLoginValue);

                    if (this.autoLoginKey === this.labels.autoLoginKey && this.autoLoginValue === this.labels.autoLoginValue) {
                        console.log('Auto-login conditions matched. Calling Apex method...');
                        this.userAutoLogin();
                    }
                }
            }
        }
    }


    userAutoLogin() {
        autoLoginUser()
            .then((result) => {
                if (result && result !== 'Error') {
                    window.location.href = result;
                } else {
                    console.error('Login failed:', result);
                    alert('Login failed. Please try again.');
                }
            })
            .catch((error) => {
                console.error('Error:', error);
                alert('An error occurred. Please try again.');
            });
    }

    geoValidation(){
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
        }
        console.log('Country from API>>>', country);
    }
}