import { LightningElement, wire, track} from 'lwc';
import { NavigationMixin } from 'lightning/navigation';
import getAssetList from '@salesforce/apex/MSD_CORE_HEQ_AE_REPORTING_Handler.getAssetList';
import FORM_FACTOR from '@salesforce/client/formFactor'
export default class MSD_CORE_HEQ_AE_REPORTING extends  NavigationMixin(LightningElement) {

    get options() {
        return [
            { label: 'Resources within a collection', value: 'Resources within a collection' },
            { label: 'Shared collections', value: 'Shared collections' },
            { label: 'Customer registration status', value: 'Customer registration status' }
        ];
    }
    showReports = false;
    @track error;
    @track assetList = [] ;
    @track lstToBeShown;
    @track recToBeDiplayed;
    reportType;
    showSpinner = false;
    @track mobileView = false;

    @track columns = [];
    
    connectedCallback() {
        this.showSpinner = true;
        if(FORM_FACTOR == 'Small') {
            this.mobileView = true;
        }
        console.log('### Form Factor '+FORM_FACTOR);
        console.log('### mobileView '+this.mobileView);
        getAssetList() 
            .then(data => {
                this.showSpinner = false;
                console.log('### Here');
                this.assetList = data;
                console.log('### Here '+JSON.stringify(this.assetList));
            })
            .catch(error => {
                console.log('### Here error '+JSON.stringify(error));
                this.error = error;
            });     
    }

    

    handleChange(event) {
        this.columns = [];
        this.reportType = event.detail.value;
        console.log('### this.reportType '+this.reportType);
        if(this.reportType == 'Please Select a Report Type') {
            this.showReports = false;
        } else {
            this.showSpinner = true;
            console.log('### this.showSpinner '+this.showSpinner);
            if(this.reportType == 'Resources within a collection') {
                this.lstToBeShown = this.assetList.filter((rec) => rec.reportName == 'Resources within a collection');
            } else if(this.reportType == 'Shared collections') {
                this.lstToBeShown = this.assetList.filter((rec) => rec.reportName == 'Shared collections');
            } else if(this.reportType == 'Customer registration status') {
                this.lstToBeShown = this.assetList.filter((rec) => rec.reportName == 'Customer registration status');
            }
            
            this.lstToBeShown[0].lstOfFieldsToBeShown.forEach((element) => this.columns.push({label: element.split(';')[0],fieldName: element.split(';')[1],type: 'text',sortable: false}));
            this.showSpinner = false;
            this.showReports = true;
            console.log('### this.showSpinner '+this.showSpinner);
            console.log('### this.reportType '+this.reportType);
            if(this.reportType == 'Customer registration status') {
                this.recToBeDiplayed = this.lstToBeShown[0].lstOfRecords;
                console.log('this.recToBeDiplayed----->'+JSON.stringify(this.recToBeDiplayed));
            } else {
                this.recToBeDiplayed = this.lstToBeShown[0].lstContentShadowDocLinkWrapper;
                console.log('this.recToBeDiplayedwrapper----->'+JSON.stringify(this.recToBeDiplayed));
            }
            
            
        }
        
    }

    redirectToHome() {
        this[NavigationMixin.Navigate]({
            type: 'standard__webPage',
            attributes: {
                url: '/home'
            }
        });
    }

    get isExportDisabled() {
        return !(this.lstToBeShown && this.lstToBeShown.length > 0);
    }

    handleExport() {
        if (!this.recToBeDiplayed  || this.recToBeDiplayed.length === 0) {
            console.warn('No data to export.');
            return;
        }

        const columns = this.columns; // use your actual column definition
        const headerRow = columns.map(col => `"${col.label}"`).join(',');
        let csvContent = headerRow + '\n';

        
        this.recToBeDiplayed.forEach(row => {
            const rowData = columns.map(col => {
                const field = col.fieldName;
                let value = row[field];

                if (value === undefined || value === null) {
                    value = '';
                } else if (typeof value === 'object') {
                    value = JSON.stringify(value);
                } else {
                    value = value.toString();
                }

                // Escape quotes
                value = value.replace(/"/g, '""');
                return `"${value}"`;
            }).join(',');

            csvContent += rowData + '\n';
        });

        const csvData = 'data:text/csv;charset=utf-8,\uFEFF' + encodeURIComponent(csvContent);
        const link = document.createElement('a');
        link.setAttribute('href', csvData);
        link.setAttribute('download', this.reportType + '.csv');
        document.body.appendChild(link);
        link.click();
        document.body.removeChild(link);
    }
}