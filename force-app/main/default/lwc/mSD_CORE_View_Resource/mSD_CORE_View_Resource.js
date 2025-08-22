import { LightningElement, wire, track } from 'lwc';
import { CurrentPageReference } from 'lightning/navigation';
import getResourceUrl from '@salesforce/apex/MSD_CORE_Pipeline.getResourceUrl';
import mheebookmark from '@salesforce/resourceUrl/viewresourcebookmark';
import leftarrowicon from '@salesforce/resourceUrl/viewresourceleftarrow';
import MheeRotatephone from '@salesforce/resourceUrl/MheeRotatephone';
import crossmark from '@salesforce/resourceUrl/cross';
import MSD_CORE_MHEE_Domain_URL from '@salesforce/label/c.MSD_CORE_MHEE_Domain_URL';
import MSD_CORE_MHEE_AMCP_Iframe_Title from '@salesforce/label/c.MSD_CORE_MHEE_AMCP_Iframe_Title';

export default class MSD_CORE_View_Resource extends LightningElement {
    mheebookmark = mheebookmark;
    leftarrowicon = leftarrowicon;
    @track iframeUrl = '';
    @track resourceTitle = '';
    @track isLoading = true; 
    @track showRotateMessage = false;
    cross = crossmark;
    domainUrl = MSD_CORE_MHEE_Domain_URL;
    iframeTitle = MSD_CORE_MHEE_AMCP_Iframe_Title;
    MheeRotatephone = MheeRotatephone;

    @wire(CurrentPageReference) pageRef;

    @wire(getResourceUrl, { recordId: '$recordId' })
    wiredResourceUrl({ error, data }) {
        if (data) {
            this.iframeUrl = decodeURIComponent(data.viewResourceUrl);
            this.resourceTitle = data.resourceTitle;
        } else if (error) {
            console.error('Error fetching resource URL:', error);
        }
        this.isLoading = false; 
    }

    checkOrientation() {
        if (window.innerHeight > window.innerWidth) {
            this.showRotateMessage = true;  // Portrait mode
        } else {
            this.showRotateMessage = false; // Landscape mode
        }
        console.log('showRotateMessage>>' + this.showRotateMessage);
    }
   
   closeResponse(){
        this.showRotateMessage = false;
   }

    get recordId() {
        return this.pageRef?.state?.recordId || '';
    }

    goBack() {
        const pageName = this.pageRef?.state?.page || 'all-resources';

        if (pageName === 'all-resources') {
           //window.location.href = '/merckmhee/all-resources';
           window.location.href = `${MSD_CORE_MHEE_Domain_URL}/all-resources`;
        } else if (pageName === 'amcp-dossiers') {
            window.location.href = '/merckmhee/amcp-dossiers';
            window.location.href = `${MSD_CORE_MHEE_Domain_URL}/amcp-dossiers`;
        } else {
            window.location.href = `${MSD_CORE_MHEE_Domain_URL}/all-resources`;
        }
    }

    connectedCallback() {
        this.checkOrientation(); // used for potrait mode check
        window.addEventListener('orientationchange', this.checkOrientation.bind(this));

        setTimeout(() => {
            this.showRotateMessage = false;
        }, 4000); // 4000 milliseconds = 4 seconds

    }

    disconnectedCallback() {
        window.removeEventListener('orientationchange', this.checkOrientation.bind(this));
    }

}