import { LightningElement, track } from 'lwc';

//Apex Classes
import syncResource from '@salesforce/apex/MSD_CORE_HEQ_SyncLibraryData.syncResource';

import { ShowToastEvent } from 'lightning/platformShowToastEvent';

export default class MSD_CORE_HEQ_SyncFolders extends LightningElement {

    @track showSpinner = false;

    syncFolder() {
        this.showSpinner = true;
        syncResource()
            .then((result) => {
                console.log('Result of syncResource',result);
                this.showSpinner = false;
                this.toastMessage('Success', 'Folder synchronization completed successfully.','success');
            })
            .catch((error) => {
                console.log('Error of syncResource',error);
                this.showSpinner = false;
                this.toastMessage('Error', 'Failed to sync folders. Please try again later.','error');
            })
    }

    toastMessage(title, message,variant) {
        this.dispatchEvent(
            new ShowToastEvent({
                title: title,
                message: message,
                variant: variant,
            })
        );
    }
}