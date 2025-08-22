import { LightningElement, api, track } from 'lwc';
import home from '@salesforce/label/c.MSD_CORE_HEQ_Home';
import logoutURL from '@salesforce/label/c.MSD_CORE_HEQ_LogoutURL';
import communityPath from '@salesforce/community/basePath';
import { NavigationMixin } from 'lightning/navigation';
import updateUserPreference from '@salesforce/apex/MSD_CORE_HEQ_UserPreferenceController.updateUserPreference';
import getTermsAndConditions from '@salesforce/apex/MSD_CORE_HEQ_UserPreferenceController.getTermsAndConditions';
import termsandconditions from '@salesforce/label/c.MSD_CORE_HEQ_Terms_Conditions';
import tandcacceptance from '@salesforce/label/c.MSD_CORE_HEQ_TandC_acceptance';
import sendTandCConfirmationEmail from '@salesforce/apex/MSD_CORE_HEQ_UserPreferenceController.sendTandCConfirmationEmail';
import AEsendTandCConfirmationEmail from '@salesforce/apex/MSD_CORE_HEQ_UserPreferenceController.AEsendTandCConfirmationEmail';
import getuser from '@salesforce/apex/MSD_CORE_HEQ_HeaderController.getuser';



//import getUserProfileName from '@salesforce/apex/MSD_CORE_HEQ_HeaderController.getUserProfileName';


export default class MSD_CORE_HEQ_TandC_Customer extends NavigationMixin(LightningElement) {
    @api isPopup = false;


    @track headerText = '';
    @track contentText = '';
    @track footerText = '';
    @track isAccepted = false;

    labels = {
        home,
        termsandconditions,
        tandcacceptance
    }

    connectedCallback() {
        this.loadTermsAndConditions();
        this.loadUserEmail();
    }

    async loadUserEmail() {
        try {
            const user = await getuser();
            if (user) {
                this.userEmail = user.Email;
                this.userId = user.Id;
                this.FirstName = user.FirstName;
                this.LastName = user.LastName;
                console.log('User Email:', this.userEmail);
            }
        } catch (error) {
            console.error('Error fetching user email:', error);
        }
    }

    async loadTermsAndConditions() {
        try {
            const termsAndConditions = await getTermsAndConditions();

            if (termsAndConditions) {
                this.headerText = termsAndConditions.MSD_CORE_Header__c;
                this.contentText = termsAndConditions.MSD_CORE_Content__c;
                this.footerText = termsAndConditions.MSD_CORE_Footer__c;
            }
        } catch (error) {
            console.error('Error fetching terms and conditions:', error);
        }
    }


    handleCheckboxChange(event) {
        this.isAccepted = event.target.checked;
    }

    get isButtonDisabled() {
        return !this.isAccepted;
    }

    // async handlePopup() {
    //     if (this.isAccepted) {
    //         try {
    //             await updateUserPreference({ acceptedTC: true });
    //             this.dispatchEvent(new CustomEvent('tandcaccepted', { detail: true }));
    //             if (this.isPopup) {
    //                 this.dispatchEvent(new CustomEvent('closepopup'));
    //             }
    //         } catch (error) {
    //             console.error('Error updating user preference:', error);
    //         }
    //     }
    // }

    async handlePopup() {
    if (this.isAccepted) {
        try {
            // Update user preferences
            await updateUserPreference({ acceptedTC: true });

            // Get user details
            const userEmail = 'sai.shravan.gottuparthy@merck.com'; 

            // Send the email
            const emailResponse = await sendTandCConfirmationEmail({userEmail: this.userEmail});
            console.log(emailResponse);

            const AEemailResponse = await AEsendTandCConfirmationEmail({userId: this.userId, FirstName: this.FirstName, LastName: this.LastName});
            console.log(AEemailResponse);

            // Dispatch the events
            this.dispatchEvent(new CustomEvent('tandcaccepted', { detail: true }));
            if (this.isPopup) {
                this.dispatchEvent(new CustomEvent('closepopup'));
            }
        } catch (error) {
            console.error('Error in handlePopup:', error);
        }
    }
}


    // handleClose() {
    //     if (this.isPopup) {
    //         this.dispatchEvent(new CustomEvent('closepopup'));
    //     } else {
    //         this.redirectToHome();
    //     }
    // }

    handleClose() {

        this.dispatchEvent(new CustomEvent("endSession", {
            bubbles: true,
            composed: true,
            detail: "endSession"
        }))

    }

    redirectToHome() {
        this.showSpinner = true;
        this[NavigationMixin.Navigate]({
            type: 'standard__webPage',
            attributes: {
                url: '/home'
            }
        });
    }
}