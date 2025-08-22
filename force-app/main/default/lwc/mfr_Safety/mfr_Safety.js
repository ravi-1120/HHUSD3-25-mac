import { LightningElement, api, track } from 'lwc';
import { loadStyle } from 'lightning/platformResourceLoader';
import productDetailCSS from '@salesforce/resourceUrl/productDetailCSS';
import getBrandInformations from '@salesforce/apex/MSD_CORE_ProductList.getBrandInformations';

export default class Mfr_Safety extends LightningElement {
    @api product;
    
    @track indiHeader;
    @track ssiHeader;
    
    infoval;
    safetyinfo;
    
    connectedCallback(){
        this.loadCustomCSS();
        this.getBrandInformations();
    }
    
    loadCustomCSS(){
        Promise.all([
            loadStyle(this, productDetailCSS)
        ]).then(() => {
            console.log('CSS file :productDetailCSS loaded');
        })
        .catch(error => {
            console.log(error.body.message);
        });
    }
    
    getBrandInformations() {
        getBrandInformations({ prodId: this.product })
            .then(result => {
                if (result.hasOwnProperty('Indication')){
                    this.infoval = result['Indication'].Section_Details__c;
                    this.indiHeader = result['Indication'].Section_Label__c;
                }
                if (result.hasOwnProperty('Selected Safety Information')){
                    this.safetyinfo = result['Selected Safety Information'].Section_Details__c;
                    this.ssiHeader = result['Selected Safety Information'].Section_Label__c;
                }
            })
            .catch(error => {
                console.log({ error });
            })
    }
}