import { LightningElement, api, track } from 'lwc';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import { CloseActionScreenEvent } from 'lightning/actions';

import checkPrintStatus from '@salesforce/apex/MSD_CORE_HEQ_CartController.checkPrintStatus';


export default class MSD_CORE_HEQ_CheckPrintStatus extends LightningElement {

    @api recordId;
    @track showSpinner = false;

    handleClick(){
        this.showSpinner = true;
        checkPrintStatus({orderIdValue: this.recordId})
            .then((result) => {
                if (result == 'Success') {
                    this.dispatchEvent(
                        new ShowToastEvent({
                            title: 'Success',
                            message: 'Print status fetch successfully.',
                            variant: 'success',
                        }),
                    );
                } else {
                    this.dispatchEvent(
                        new ShowToastEvent({
                            title: 'Error',
                            message: result,
                            variant: 'error',
                        }),
                    );
                }
                this.showSpinner = false;
                eval("$A.get('e.force:refreshView').fire();");
                this.dispatchEvent(new CloseActionScreenEvent());
            })
            .catch((error) => {
                this.showSpinner = false;
                this.dispatchEvent(
                    new ShowToastEvent({
                        title: 'Error',
                        message: error.body.message,
                        variant: 'error',
                    }),
                );
            }); 
    }
}