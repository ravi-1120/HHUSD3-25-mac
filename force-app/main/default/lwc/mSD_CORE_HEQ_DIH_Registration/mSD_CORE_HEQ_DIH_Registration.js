import { LightningElement, api, track, wire } from 'lwc';
import { CurrentPageReference } from 'lightning/navigation';
import { NavigationMixin } from 'lightning/navigation';
import isguest from '@salesforce/user/isGuest';

//Static Resources
import dihLogin from '@salesforce/resourceUrl/MSD_CORE_HEQ_FEP';

//Apex Class
//import dihUserRegistration from '@salesforce/apex/MSD_CORE_HEQ_AuthController.createCustomerPortalUser';
import getCountryRestrictions from '@salesforce/apex/UserLocationController.getCountryRestrictionsGeneralized';
import fetchCountryFromApex from '@salesforce/apex/UserLocationController.fetchCountryGeneralized';

//Custom Labels
import geoSettingName from '@salesforce/label/c.MSD_CORE_HEQ_GeoSetting_Name';
import stopGeoValidation from '@salesforce/label/c.MSD_CORE_StopCountryValidation';

export default class MSD_CORE_HEQ_DIH_Registration extends NavigationMixin(LightningElement) {

    @track showContent = false;
    @track allowedCountries = [];
    showSpinner = false;
    uuid;
    @track dihURL;

    @wire(CurrentPageReference)
    wiredStateParameters(currentPageReference) {
        if (currentPageReference) {
            this.stateRef = currentPageReference.state.state;
        }
    }

    connectedCallback() {
        this.showSpinner = true;
        this.dihURL = dihLogin + '/index.html?screenToRender=traditionalRegistration';
        if (stopGeoValidation.toLowerCase() == 'no') {
            this.geoValidation();
        } else {
            this.showContent = true;
            this.showSpinner = false;
        }
        
        // this.dispatchEvent(new CustomEvent("componentInit", {
        //     bubbles: true,
        //     composed: true,
        //     detail: "reg"
        // }))
        this.showSpinner = false;
    }

    // @api
    // setdata(userData){
    //     this.showSpinner = true;
    //     console.log('SetData' + JSON.stringify(userData.uuid));
    //     let usersData = JSON.stringify(userData);
    //     this.uuid = userData.uuid;
    //     console.log('uuid ' + this.uuid);
    //     if(this.uuid && this.stateRef){
    //         this.dihURL = '';
    //         this.userRegistration(userData.email, userData.givenName, userData.familyName, userData.uuid);
    //     }else{
    //         this.dihURL = dihLogin + '/index.html?screenToRender=traditionalRegistration';
    //         this.showSpinner = false;
    //     }
    // }

    // userRegistration(email, firstName, lastName, uuid) {
    //     console.log('userRegistration' + email);
    //     dihUserRegistration({ email: email, firstName: firstName, lastName: lastName, uuid: uuid })
    //         .then((result) => {
    //             if(result !=null && result !=undefined){
    //                 this[NavigationMixin.Navigate]({
    //                     type: 'standard__webPage',
    //                     attributes: {
    //                         url: '/'
    //                     }
    //                 });
    //             }else{
    //                 this.showSpinner = true;
    //             }
    //             console.log('dihUserRegistration' + result);
    //         }).catch((err) => {
    //             console.log('dihUserRegistration ' + JSON.stringify(err));
    //         });
    // }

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