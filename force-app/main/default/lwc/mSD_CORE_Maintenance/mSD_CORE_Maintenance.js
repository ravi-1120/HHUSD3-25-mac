import { LightningElement, wire, track } from 'lwc';
import { CurrentPageReference } from 'lightning/navigation';
import Maintenencelogopic from '@salesforce/resourceUrl/Maintenencelogo';
import MSD_Core_Maintenance_Oops_label from '@salesforce/label/c.MSD_Core_Maintenance_Oops_label';
import MSD_Core_Maintenance_Heading from '@salesforce/label/c.MSD_Core_Maintenance_Heading';
import MSD_Core_Maintenance_Subheading from '@salesforce/label/c.MSD_Core_Maintenance_Subheading';
import MSD_Core_Maintenance_Subheading2 from '@salesforce/label/c.MSD_Core_Maintenance_Subheading2';
import MSD_Core_Maintenance_Dailno from '@salesforce/label/c.MSD_Core_Maintenance_Dailno';
import getContactRole from '@salesforce/apex/MSD_CORE_ProductList.getContactRole';
import USER_ID from "@salesforce/user/Id";


export default class MSD_CORE_Maintenance extends LightningElement {

    Maintenencelogopic = Maintenencelogopic;
    MSD_Core_Maintenance_Oops_label = MSD_Core_Maintenance_Oops_label;
    MSD_Core_Maintenance_Heading = MSD_Core_Maintenance_Heading;
    MSD_Core_Maintenance_Subheading = MSD_Core_Maintenance_Subheading;
    MSD_Core_Maintenance_Subheading2 = MSD_Core_Maintenance_Subheading2;
    MSD_Core_Maintenance_Dailno = MSD_Core_Maintenance_Dailno;
    @track contactrole = '';

    @wire(getContactRole, { userId: USER_ID })
    wiredgetContactRole(value) {
        console.log({ value });
        const { data, error } = value;
        if (data) {
            console.log({ data });
            this.contactrole = data;
        }
        if (error) {
            this.contactrole = '';
            console.log({ error });
        }
        // this.fireOnLoadEvent();
    }

    dailerclick() {
        this.fireDataLayerEvent('link', '', 'phone', "", 'Maintenance_Page__c', '/maintenance-page', '');
        const phoneNumber = '1-800-489-5119'; // Replace with the actual phone number
        window.location.href = `tel:${phoneNumber}`;
    }



    fireDataLayerEvent(category, action, label, module, linkedtext, linkedurl, productname) {
        console.log('event triggered');
        this.dispatchEvent(new CustomEvent('datalayereventmodule', {

            detail: {
                data_design_category: category,
                data_design_action: action,
                data_design_label: label,
                data_design_module: module,
                page_type: 'maintenance',
                page_purpose: 'maintenance',
                page_audience: 'payor',
                page_marketname: 'united_states',
                page_region: 'us',
                page_contentclassification: 'non-commercial',
                link_text: linkedtext,
                link_url: linkedurl,
                content_count: '',
                content_saved: '',
                content_appointments: '',
                content_requests: '',
                content_name: '',
                page_localproductname: productname,
                sfmc_id: "",
                sfmc_audience: this.contactrole,
                page_url: location.href,
                page_title: 'maintenance',

            },
            bubbles: true,
            composed: true
        }));
    }
}