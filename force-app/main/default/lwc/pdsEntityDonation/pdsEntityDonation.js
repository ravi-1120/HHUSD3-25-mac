import { LightningElement } from 'lwc';
import getLoginUrl from '@salesforce/apex/PDS_EntityDonationController.getLoginUrl';
import { NavigationMixin } from 'lightning/navigation';

export default class PdsEntityDonation extends NavigationMixin(LightningElement) {
    async getLoginDetails() {
        try {
            return await getLoginUrl();
        } catch (error) {
            console.error('Error fetching login URL:', error);
        }
    }

    async connectedCallback() {
        const url = window.location.href;
        console.log('Current URL:', url);

        //Check if the URL contains the access token in the fragment (after #)
        if (url.includes('access_token')) {
            console.log('Access token exists');
            console.log(sessionStorage.getItem('access_token'));
            // Extract the access_token from the fragment
            const hashParams = new URLSearchParams(url.split('#')[1]);
            const accessToken = hashParams.get('access_token');
            if (accessToken) {
                sessionStorage.setItem('access_token', accessToken);
                this.redirectToForm();
            }
        } else {
            console.log('no access token');
            window.location.href = await this.getLoginDetails();
        }

    }

    redirectToForm() {
        this[NavigationMixin.Navigate]({
            type: 'standard__webPage',
            attributes: {
                url: '/osis'
            }
        });
        //    window.location.href = 'https://msdlogin--hhusd1.sandbox.my.site.com/MEDs/osis';
    }

 
}