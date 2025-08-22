// import { LightningElement, track } from 'lwc';
// import processApproval from '@salesforce/apex/PDS_DonationRequestController.processApproval';
// import approvalMsg from '@salesforce/label/c.PDS_ApprovalSuccess';
// import rejectedMsg from '@salesforce/label/c.PDS_ApprovalReject';
// import invalidErrormsg from '@salesforce/label/c.PDS_ApprovalinvalidLink';

// export default class PdsDonationApprovalProcess extends LightningElement {

//     @track message = '';
//     approved = false;
//     rejected = false;

//     connectedCallback() {
//         const urlParams = new URLSearchParams(window.location.search);
//         const status = urlParams.get('status');
//         const recordId = urlParams.get('prid');

//         if (status && recordId) {
//             this.handleApprovalProcess(status, recordId);
//         } else {
//             this.message = invalidErrormsg;
//         }
//     }

//     async handleApprovalProcess(status, recordId) {
//         try {
//             const result = await processApproval({ status, recordId });
//             if (result == 'approve') {
//                 this.message = approvalMsg;
//                 this.approved = true;
//             }else if (result == 'reject') {
//                 this.message = rejectedMsg;
//                 this.rejected = true;
//             }else if (result == 'processed'){
//                 this.message = invalidErrormsg;
//             }else {
//                 this.message = invalidErrormsg;
//             }
//             console.log('Result: '+ JSON.stringify(result));     
//         } catch (error) {
//             console.error('Process Error ' + error.body.message);
//             this.message = invalidErrormsg;
//         }
//     }
// }
import { LightningElement, track } from 'lwc';
import processApproval from '@salesforce/apex/PDS_DonationRequestController.processApproval';
import getApprovalStatus from '@salesforce/apex/PDS_DonationRequestController.getApprovalStatus';
import approvalMsg from '@salesforce/label/c.PDS_ApprovalSuccess';
import rejectedMsg from '@salesforce/label/c.PDS_ApprovalReject';
import invalidErrormsg from '@salesforce/label/c.PDS_ApprovalinvalidLink';

export default class PdsDonationApprovalProcess extends LightningElement {
    @track message = '';
    @track comments = '';
    @track showCommentBox = false;
    approved = false;
    rejected = false;
    status = '';
    recordId = '';
    @track showModal = true;

    connectedCallback() {
        const urlParams = new URLSearchParams(window.location.search);
        this.status = urlParams.get('status');
        this.recordId = urlParams.get('prid');

        if (this.status && this.recordId) {
            this.checkApprovalStatus(); // Check if still pending
        } else {
            this.message = invalidErrormsg;
        }
    }

    async checkApprovalStatus() {
        try {
            const status = await getApprovalStatus({ recordId: this.recordId });
            if (status === 'Pending') {
                this.showCommentBox = true;
            } else {
                this.message = invalidErrormsg;
                this.showCommentBox = false;
            }
        } catch (error) {
            console.error('Error checking approval status', error);
            this.message = invalidErrormsg;
        }
    }
    handleCommentChange(event) {
        this.comments = event.target.value;
    }

    async submitApproval() {
        try {
            const result = await processApproval({
                status: this.status,
                recordId: this.recordId,
                comment: this.comments
            });

            if (result === 'approve') {
                this.message = approvalMsg;
                this.approved = true;
                this.showCommentBox = false;
            } else if (result === 'reject') {
                this.message = rejectedMsg;
                this.rejected = true;
                this.showCommentBox = false;
            } else if (result === 'processed') {
                this.message = invalidErrormsg;
                this.showCommentBox = false;
            } else {
                this.message = invalidErrormsg;
                this.showCommentBox = false;
            }

            console.log('Approval Result: ', result);
        } catch (error) {
            console.error('Approval Process Error: ', error);
            this.message = invalidErrormsg;
            this.showCommentBox = false;
        }
    }
}