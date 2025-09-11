import { LightningElement, api, wire, track } from 'lwc';

import MSD_CORE_Contract_Popup_Image from '@salesforce/resourceUrl/MSD_CORE_Contract_Cancel_Popup_Image_Desktop';
import MFR_CFS_Calenderlogo from '@salesforce/resourceUrl/MFR_CFS_Calenderlogo';
import MSD_CORE_CFS_Cancel_icon from '@salesforce/resourceUrl/MSD_CORE_CFS_Cancel_icon';
import MSD_CORE_Contract_Calender_frame from '@salesforce/resourceUrl/MSD_CORE_Contract_Calender_frame';
import MSD_CORE_Contract_Close_Icon from '@salesforce/resourceUrl/MSD_CORE_Contract_Close_Icon';
import MSD_CORE_Contract_Request_ReviewPopup_Image_Desktop from '@salesforce/resourceUrl/MSD_CORE_Contract_Request_ReviewPopup_Image_Desktop';

import MSD_CORE_MFR_Contract_Header from '@salesforce/label/c.MSD_CORE_MFR_Contract_Header';
import MSD_CORE_MFR_Contract_Description from '@salesforce/label/c.MSD_CORE_MFR_Contract_Description';
import MSD_CORE_Cancel_Appointment from '@salesforce/label/c.MSD_CORE_Cancel_Appointment';
import MSD_CORE_Schedule_Appointments from '@salesforce/label/c.MSD_CORE_Schedule_Appointments';
import MSD_CORE_Request_Canceled from '@salesforce/label/c.MSD_CORE_Request_Canceled';
import MSE_CORE_Request_Another_Review from '@salesforce/label/c.MSE_CORE_Request_Another_Review';

import updateStatusToClosed from '@salesforce/apex/MSD_CORE_ProductList.updateStatusToClosed';
import USER_ID from "@salesforce/user/Id";
import getContactRole from '@salesforce/apex/MSD_CORE_ProductList.getContactRole';

export default class MSD_CORE_MFR_CFS_Cancel_Appointments extends LightningElement {

    @api selectedmeetingtetails;

    @track error;
    @track isCancelAppointment = false;
    @track isCancelAppointmentPopup = false;
    @track isRequestAnotherReview = false;
    @track selectedMeeting = null;
    @track selectedMeetingList;
    @track requestAnotherReviewscreen = false;
    @track closeallpopup = true;
    @track isSuccess = false;
    @track contactrole = '';

    header = MSD_CORE_MFR_Contract_Header;
    description = MSD_CORE_MFR_Contract_Description;
    close_icon = MSD_CORE_Contract_Close_Icon;
    right_panel_image = MSD_CORE_Contract_Popup_Image;
    rr_right_panel_image = MSD_CORE_Contract_Request_ReviewPopup_Image_Desktop;
    calender_icon = MFR_CFS_Calenderlogo;
    cancel_Icon = MSD_CORE_CFS_Cancel_icon;
    calender_frame = MSD_CORE_Contract_Calender_frame;
    MSD_CORE_Cancel_Appointment = MSD_CORE_Cancel_Appointment;
    MSD_CORE_Schedule_Appointments = MSD_CORE_Schedule_Appointments;
    MSD_CORE_Request_Canceled = MSD_CORE_Request_Canceled;
    MSE_CORE_Request_Another_Review = MSE_CORE_Request_Another_Review;

    connectedCallback() {
        this.selectedMeetingList = this.selectedmeetingtetails;
        this.setImageSource();
        window.addEventListener('resize', this.setImageSource.bind(this));
    }

    disconnectedCallback() {
        window.removeEventListener('resize', this.setImageSource.bind(this));
    }
    cancelClick() {
        this.dispatchEvent(new CustomEvent('closepopup'));
    }

    cancelAppointmentPopupClick() {
        this.isCancelAppointmentPopup = true;
        this.fireDataLayerEvent('button', '', 'cancel appointment', "Scheduled business review", 'Dashboard__c', '/dashboard', '');
        if (this.selectedmeetingtetails && this.selectedmeetingtetails.meetingRequestId) {
            updateStatusToClosed({ meetingRequestId: this.selectedmeetingtetails.meetingRequestId })
                .then(() => {

                })
                .catch(error => {
                    // Error handler: Log the error
                    this.error = error;
                    console.error('Error updating status:', error);
                });
        }
    }

    requestAnotherReviewClick() {
        this.fireDataLayerEvent('button', '', "Request another review", "Scheduled business review", 'Dashboard__c', '/dashboard', '');
        this.isRequestAnotherReview = true;
        this.requestAnotherReviewscreen = true;
    }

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
    }

    handlePopupClose() {
        //this.isCancelAppointment = false;
        this.isRequestAnotherReview = false;
        this.dispatchEvent(new CustomEvent('closepopup'));
    }
    handlecloseallpopup() {
        this.closeallpopup = false;
    }

    handleSuccess() {
        this.isEditAppointment = false;
        this.isCancelAppointment = false;
        this.isSuccess = true;
    }

    handleCreatePopupClose() {
        this.isEditAppointment = false;
        this.isCancelAppointment = false;
        this.isSuccess = false;
    }

    setImageSource = () => {
        if (window.innerWidth <= 768) {
            this.right_panel_image = MSD_CORE_Contract_Popup_Image;
            this.rr_right_panel_image = MSD_CORE_Contract_Popup_Image;
        } else {
            this.right_panel_image = MSD_CORE_Contract_Popup_Image;
            this.rr_right_panel_image = MSD_CORE_Contract_Request_ReviewPopup_Image_Desktop;
        }
    }
    
    fireDataLayerEvent(category, action, label, module, linkedtext, linkedurl, productname) {
        console.log('event triggered');
        this.dispatchEvent(new CustomEvent('datalayereventmodule', {

            detail: {
                data_design_category: category,
                data_design_action: action,
                data_design_label: label,
                data_design_module: module,
                page_type: 'homepage',
                page_purpose: 'homepage',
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
                sfmc_id: USER_ID,
                sfmc_audience: this.contactrole,
                page_url: location.href,
                page_title: 'dashboard',

            },
            bubbles: true,
            composed: true
        }));
    }

}