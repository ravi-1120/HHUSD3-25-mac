import { LightningElement, track, wire } from 'lwc';
import mheedomain from '@salesforce/label/c.MSD_CORE_MHEE_Domain_URL';
import getdieseaseforRecent from '@salesforce/apex/MSD_CORE_RequestController.getdieseaseforRecent';

export default class MSD_CORE_MHEE_Recently_Added_Generic extends LightningElement {

mheedomain = mheedomain;
@track titlelist = ['Disease state decks title', 'Dossiers title', 'IPP title'];
@track myList = {
                    resourcename: "Disease state decks title",
                    title: "Description text Lorem ipsum dolor sit amet, consectetur adipiscing elit, sed do ",
                    content: "Antibacterial/Antifungal"
                };
@track mydiseasedata = [];
   /*     
@wire(getdieseaseforRecent) 
    wiredData({ error, data }) {
        if (data) {
            this.mydiseasedata = data;
            console.log('mydiseasedata>>' + JSON.stringify(this.mydiseasedata));
        } else if (error) {
            console.error('Error fetching data', error);

        }
    }*/
     @wire(getdieseaseforRecent)
    wiredData({ error, data }) {
        if (data) {
            this.mydiseasedata = data.map(item => {
                return {
                    ...item,
                    style: this.getStyle(item)
                };
            });
            console.log('mydiseasedata>>', JSON.stringify(this.mydiseasedata));
        } else if (error) {
            console.error('Error fetching data', error);
        }
    }

    getStyle(item) {
        let style = '';
        if (item.backgroundColor) {
            style += `background-color: ${item.backgroundColor}; `;
        }
        if (item.textColor) {
            style += `color: ${item.textColor}; `;
        }
        return style;
    }

    connectedCallback(){
        console.log('titlelist>>' + this.titlelist);
    }

    onallresources(){
        // window.open(this.mheedomain + '/all-resources');
         window.location.href = this.mheedomain + '/all-resources';
    }

    onbtnclick(event){
        let navigationurl = event.currentTarget.dataset.link;
        navigationurl += '&prevPage=allresources';
        
        //window.open(navigationurl);
        window.location.href = navigationurl;
    }
}