import { LightningElement, track } from 'lwc';

//Apex Classes
import getSessionId from '@salesforce/apex/MSD_CORE_HEQ_TBT_RedirectionHandler.getSessionId';
import getSessionIdSoap from '@salesforce/apex/MSD_CORE_HEQ_PreviewController.getSessionId';

//Custom Labels
import awsPreSignedURL from '@salesforce/label/c.MSD_CORE_HEQ_Video_Presigned_URL';
import awsPreSignedKey from '@salesforce/label/c.MSD_CORE_HEQ_AWS_Presigned_Key';

export default class MSD_CORE_HEQ_External_Download extends LightningElement {

    @track preSignedUrl;
    @track showSpinner = false;
    @track fid;

    connectedCallback() {
        this.showSpinner = true;
        this.fid = this.getUrlParamValue(window.location.href, 'fid');
        this.handleVideoDownload();
    }

    getUrlParamValue(url, key) {
        return new URL(url).searchParams.get(key);
    }

     async handleVideoDownload() {

        try {
            this.showSpinner = true;
            let session_id = await getSessionId();
            let session_idSoap = await getSessionIdSoap();
            console.log('SessionID>>>' + JSON.stringify(session_idSoap));

            if (session_idSoap) {
                const myHeaders = new Headers();
                myHeaders.append("Authorization", session_idSoap);
                myHeaders.append("idp", "SF");
                myHeaders.append("X-Merck-APIKey", awsPreSignedKey);

                const requestOptions = {
                    method: "GET",
                    headers: myHeaders,
                };

                let s3URL = awsPreSignedURL + this.fid;
                console.log('AWS Video Download>>>', s3URL);

                fetch(s3URL, requestOptions)
                    .then((response) => response.text())
                    .then((result) => {
                        const parsedResult = JSON.parse(result);
                        if (parsedResult.statusCode === 200 && parsedResult.body) {
                            this.preSignedUrl = parsedResult.body["Preview URL"];
                        }
                        if (this.preSignedUrl) {
                            this.handlePresignedDownload();
                        }
                        console.log(this.preSignedUrl)
                    })
                    .catch((error) => {
                        console.error(error.message);
                        this.showSpinner = false;
                    });
            }
        }
        catch (e) {
            this.showSpinner = false;
            console.log('e--->>' + JSON.stringify(e));
        }
    }

    // handlePresignedDownload() {
    //     this.showSpinner = true;
    //     const dmURL = this.preSignedUrl;

    //     fetch(dmURL)
    //         .then(response => {
    //             if (!response.ok) {
    //                 throw new Error('Network response was not ok');
    //             }
    //             const fileExtension = dmURL.split('.').pop().split('?')[0];
    //             return response.blob().then(blob => ({ blob, fileExtension }));
    //         })
    //         .then(({ blob, fileExtension }) => {
    //             const blobUrl = URL.createObjectURL(blob);
    //             const link = document.createElement('a');
    //             link.href = blobUrl;

    //             // Use the inferred file extension
    //             link.download = 'download.' + fileExtension;
    //             link.click();

    //             URL.revokeObjectURL(blobUrl);
    //             this.showSpinner = false;
    //         })
    //         .catch(error => {
    //             this.showSpinner = false;
    //             console.error('Error downloading file:', error);
    //         });
    // }

    handlePresignedDownload() {
        this.showSpinner = true;

        try {
            const link = document.createElement('a');
            link.href = this.preSignedUrl;

            const urlParts = this.preSignedUrl.split('?')[0].split('/');
            const fileExtension = this.preSignedUrl.split('.').pop().split('?')[0];
            const fileName = 'download-file.'+fileExtension;

            link.setAttribute('download', fileName);
            link.setAttribute('target', '_self');
            link.setAttribute('rel', 'noopener noreferrer');

            document.body.appendChild(link);
            link.click();
            document.body.removeChild(link);
        } catch (error) {
            console.error('Error triggering download:', error);
        } finally {
            this.showSpinner = false;
        }
    }

}