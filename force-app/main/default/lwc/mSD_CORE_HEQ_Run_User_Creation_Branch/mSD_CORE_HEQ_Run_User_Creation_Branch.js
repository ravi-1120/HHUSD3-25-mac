import { LightningElement, track } from 'lwc';
import createPortalCustomerUsers from '@salesforce/apex/MSD_CORE_HEQ_HeaderController.createPortalCustomerUsers';
import showRunBatch from '@salesforce/label/c.MSD_CORE_HEQ_Show_Run_Batch'

export default class MSD_CORE_HEQ_Run_User_Creation_Branch extends LightningElement {
    
    @track showrunbatchbutton = false;


    connectedCallback() {
        console.log('$$$ showRunBatch ' + showRunBatch);
        if (showRunBatch == 'Yes') {
            this.showrunbatchbutton = true;
        }
        console.log('$$$ this.showrunbatchbutton ' + this.showrunbatchbutton);
    }

    runBatch() {
        createPortalCustomerUsers()
            .then(result => {
                console.log("Batch Job Ran Successfully. ");
            })
            .catch(error => {
                console.log("Run Batch error==>: " + JSON.stringify(error));
            });

    }
}