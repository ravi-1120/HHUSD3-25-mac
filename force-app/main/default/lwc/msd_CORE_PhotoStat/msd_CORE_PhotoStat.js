import { LightningElement, api } from 'lwc';
import createPhotoStatRecord from '@salesforce/apex/MSD_CORE_PhotoStatService.createPhotoStatRecord';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';

export default class Msd_CORE_PhotoStat extends LightningElement {

    @api
    setRecordId(recordId) {
        console.log('10 Record ID received from Aura:', recordId);
        this.recordId = recordId;
        
        if (this.recordId) {
            this.callApexMethod(this.recordId);
        } else {
            this.showToast('Error', 'No record ID available', 'error');
        }
    }

 
callApexMethod(recordId) {
    createPhotoStatRecord({ recordId: recordId })
        .then(rawResult => {
            let result;
            try {
                result = JSON.parse(rawResult); // parse JSON string from Apex
            } catch (e) {
                this.showToast('Error', 'Malformed response from server.', 'error');
                return;
            }

            if (result.success) {
                const message = this.formatMessage ? this.formatMessage(result.message) : result.message;
                this.showToast('Success', message, 'success');
                this.refreshView && this.refreshView();
            } else {
                // result.message should contain error info
                this.showToast('Error', result.message || 'Unknown error from Apex', 'error');
            }
        })
        .catch(error => {
            console.error('Error in Apex call:', JSON.stringify(error));
            const errMsg = error?.body?.message || 'Unknown error';
            this.showToast('Error', 'An error occurred while processing: ' + errMsg, 'error');
        });
}



    showToast(title, message, variant) {
        const evt = new ShowToastEvent({
            title: title,
            message: message,
            variant: variant,
            mode: 'dismissable'
        });
        this.dispatchEvent(evt);
    } }