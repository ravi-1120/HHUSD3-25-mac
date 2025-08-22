import { LightningElement, track } from 'lwc';
import AMO_FONTS from '@salesforce/resourceUrl/AMO_Fonts'
import Merck_logo from '@salesforce/label/c.Merck_Logo';
import Headermsg1 from '@salesforce/label/c.MSD_CORE_ae_Header_Message1';
import Headermsg from '@salesforce/label/c.MSD_CORE_ae_Header_Message';
import { NavigationMixin } from 'lightning/navigation';
import getCountryRestrictionsGeneralized from '@salesforce/apex/UserLocationController.getCountryRestrictionsGeneralized';
import fetchCountryGeneralized from '@salesforce/apex/UserLocationController.fetchCountryGeneralized';
import DefaultRestrictionsLabel from '@salesforce/label/c.MSD_CORE_ae_DefaultRestrictionsLabel';
import stopValidation from '@salesforce/label/c.MSD_CORE_StopCountryValidation';

export default class MSD_CORE_ae_header extends NavigationMixin(LightningElement) {
    imageUrl = Merck_logo;
    fontsBaseUrl = AMO_FONTS;
    isLoading = true;
    @track showContent = false;
    allowedCountries = [];

    label = {
        Headermsg1,
        Headermsg,
        DefaultRestrictionsLabel
    }

    updateLoadingStatus(isLoading) {
        this.isLoading = isLoading;
        const loadingEvent = new CustomEvent('loadingchange', {
            detail: { isLoading: this.isLoading }
        });
        this.dispatchEvent(loadingEvent);
    }


    connectedCallback() {
        if (stopValidation.toLowerCase() == 'no') {
            getCountryRestrictionsGeneralized({ lblProject: this.label.DefaultRestrictionsLabel })
                .then((result) => {
                    this.allowedCountries = result.AllowedCountries__c.split(',');
                    this.fetchLocation(result.API_Key__c);
                    this.updateLoadingStatus(false);
                })
                .catch((error) => {
                    console.log('Error fetching country restrictions:', error);
                    this.updateLoadingStatus(false);
                });
        } else {
            this.updateLoadingStatus(false);
        }
    }

    loadPicklistOptions() {
        picklistOptions()
            .then(result => {
                this.portalSetting = result;
            })
            .catch(error => {
                console.error('Error retrieving raw picklist options:', error);
            });
    }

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
                const { lat, lng } = data.location;
                this.fetchCountry(lat, lng);
                this.updateLoadingStatus(false);
            })
            .catch((error) => {
                console.log('Error fetching location data:', error);
                this.updateLoadingStatus(false);
            });
    }

    fetchCountry(lat, lng) {
        fetchCountryGeneralized({ latitude: lat, longitude: lng, lblProject: this.label.DefaultRestrictionsLabel })
            .then((result) => {
                this.processCountry(result);
            })
            .catch((error) => {
                this.error = 'Error fetching country data';
                this.isLoading = false;
            });
    }

    handleError(message) {
        this.error = message;
        console.log('Error:', this.error);
        this.isLoading = false;
        this[NavigationMixin.Navigate]({
            type: 'standard__webPage',
            attributes: {
                url: '/error'
            }
        });
        setTimeout(() => {
            this.removeerrorParam();
        }, 1000);
    }

    removeerrorParam() {
        const url = new URL(window.location.href);
        const params = new URLSearchParams(url.search);
        if (url.pathname.includes('/error')) {
            url.pathname = url.pathname.replace('/error', '');
            history.replaceState(null, null, url.href);
        }
    }

    removeUriParam() {
        const url = new URL(window.location.href);
        const params = new URLSearchParams(url.search);
        if (url.pathname.includes('/restriction')) {
            url.pathname = url.pathname.replace('/restriction', '');
            history.replaceState(null, null, url.href);
        }
    }

    processCountry(country) {
        if (!country || country.trim() === '') {
            this.handleError('Invalid country');
            this.updateLoadingStatus(false);
            return;
        }

        this.location = { country: country };

        if (!this.allowedCountries.includes(country)) {
            this[NavigationMixin.Navigate]({
                type: 'standard__webPage',
                attributes: {
                    url: '/restriction'
                }
            });
            setTimeout(() => {
                this.removeUriParam();
            }, 1000);
            this.updateLoadingStatus(false);
        } else {
            this.isLoading = false;
            this.showContent = true;
            this.updateLoadingStatus(false);
        }
    }

}