import { LightningElement, api, track, wire } from 'lwc';
import { NavigationMixin } from 'lightning/navigation';
import isguest from '@salesforce/user/isGuest';

//Static Resources
import dihLogin from '@salesforce/resourceUrl/MSD_CORE_HEQ_FEP';

export default class MSD_CORE_HEQ_Edit_Profile extends NavigationMixin(LightningElement) {

    showSpinner = false;
    @track dihURL;

    connectedCallback() {
        this.showSpinner = true;
        if (isguest) {
            this[NavigationMixin.Navigate]({
                type: 'standard__webPage',
                attributes: {
                    url: `/dih-login`
                }
            });
        } else {
            this.dihURL = dihLogin + '/index.html?screenToRender=editProfile';
        }
    }

    renderedCallback(){
        this.showSpinner = false;
    }
}