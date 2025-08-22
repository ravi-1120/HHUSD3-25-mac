import { LightningElement, track } from 'lwc';
import getTermsAndConditions from '@salesforce/apex/MSD_CORE_HEQ_UserPreferenceController.getTermsAndConditions';
import handleTnCAcceptance from '@salesforce/apex/MSD_CORE_HEQ_UnregisteredCustomerHandler.handleTnCAcceptance';
import HEQ_Logo from '@salesforce/resourceUrl/MSD_CORE_HEQ_Logo';

export default class MSD_CORE_HEQ_Unregistered_TandC extends LightningElement {

    @track headerText = '';
    @track contentText = '';
    @track footerText = '';
    @track isAccepted = false;
    @track accID;
    @track orderId;

    mainLogo = HEQ_Logo;

    connectedCallback() {
        this.loadTermsAndConditions();
        this.accID = this.getUrlParamValue(window.location.href, 'Id');
        this.orderId = this.getUrlParamValue(window.location.href, 'orderId');
        console.log('accID in connectedCallback:', this.accID);
        console.log('orderId in connectedCallback:', this.orderId);
    }

    getUrlParamValue(url, key) {
        return new URL(url).searchParams.get(key);
    }

    acceptUnregisteredTerms() {
        console.log('acceptUnregisteredTerms>>> ' + this.accID);
        handleTnCAcceptance({ accId: this.accID, orderId: this.orderId })
            .then(result => {
                console.log('handleTnCAcceptance>>> ' + result);
            })
            .catch(error => console.log('Error handleTnCAcceptance::', error));
    }

    handleAcceptTerms() {
        console.log('Button clicked>>> ');
        console.log('accID:', this.accID);
        if (this.accID && !this.isButtonDisabled) {
            console.log('Conditions met, calling acceptUnregisteredTerms()');
            this.acceptUnregisteredTerms();
            this.isAccepted = false; 
        } else {
            console.log('Conditions not met, action skipped');
        }
    }

    async loadTermsAndConditions() {
        try {
            const termsAndConditions = await getTermsAndConditions();
            console.log('LoadTandC >>> ' + termsAndConditions);

            if (termsAndConditions) {
                this.headerText = termsAndConditions.MSD_CORE_Header__c;
                this.contentText = termsAndConditions.MSD_CORE_Content__c;
                this.footerText = termsAndConditions.MSD_CORE_Footer__c;
            }
        } catch (error) {
            console.error('Error fetching terms and conditions:', error.message);
        }
    }

    handleCheckboxChange(event) {
        this.isAccepted = event.target.checked;
    }

    get isButtonDisabled() {
        return !this.isAccepted;
    }

}