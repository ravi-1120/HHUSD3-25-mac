import { LightningElement, wire, track } from 'lwc';
import getAllConfigurations from '@salesforce/apex/MSD_CORE_Dashboard.getAlllearnmoreConfigurations';

import MHEEImages from '@salesforce/resourceUrl/MHEEImages';

export default class MSD_CORE_MFR_Learn_More extends LightningElement {
@track configurations = [];

@wire(getAllConfigurations)
    wiredConfigurations({ error, data }) {
        if (data) {
            this.configurations = data;
            this.configurations = data.map(config => {
                return {
                    ...config,
                    imagelink: `${MHEEImages}/MHEE images/${config.MSD_Core_MHEE_Image_link__c}`,
                    //isNotMirSearch: config.MSD_Core_MHEE_Explore_header__c !== 'Medical Information',
                    //exploreHeader: config.MSD_Core_MHEE_Explore_header__c === 'Disease Information' ? this.MheemenuDiseaseinfo : config.MSD_Core_MHEE_Explore_header__c
                };
            });
            console.log('Updated configurations:', JSON.stringify(this.configurations));
            this.error = undefined;
        } else if (error) {
            this.error = error;
            this.configurations = undefined;
        }
    }

}