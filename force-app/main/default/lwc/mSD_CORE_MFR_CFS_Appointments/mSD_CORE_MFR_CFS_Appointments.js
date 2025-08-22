import { LightningElement, track, api, wire } from 'lwc';

/*STATIC RESOURCES */
import MFR_CFS_Calenderlogo from '@salesforce/resourceUrl/MFR_CFS_Calenderlogo';
import MSD_CORE_Editlogo from '@salesforce/resourceUrl/MSD_CORE_Editlogo';
import MSD_CORE_CFS_Cancel_Appointment from '@salesforce/resourceUrl/MSD_CORE_CFS_Cancel_Appointment';

/*Apex classes */
import getMeetingData from '@salesforce/apex/MSD_CORE_ProductList.getMeetingRequestData';
import getScheduledMeetingData from '@salesforce/apex/MSD_CORE_ProductList.getMeetingRequestDataScheduled';
import getContactRole from '@salesforce/apex/MSD_CORE_ProductList.getContactRole';
import USER_ID from "@salesforce/user/Id";
import { refreshApex } from '@salesforce/apex';

export default class MSD_CORE_MFR_CFS_Appointments extends LightningElement {

    @track meetingWrappers = [];
    @track ScheduledmeetingWrappers = [];
    @track isNoPendingMeetingData = false;
    @track isNoApprovedMeetingData = false;
    @track error;
    @track iconshide;
    @track isCancelAppointment = false;
    @track isSuccess = false;
    @track selectedmeeting = null;
    @track selectedmeetingid;
    @track isEditAppointment = false;
    @track scheduledMeetingDataResult;
    @track contactrole = '';

    @api requestanotherreviewscreenapp;

    MFR_CFS_Calenderlogo = MFR_CFS_Calenderlogo;
    MSD_CORE_Editlogo = MSD_CORE_Editlogo;
    MSD_CORE_CFS_Cancel_Appointment = MSD_CORE_CFS_Cancel_Appointment;

    connectedCallback() {
        this.iconshide = this.requestanotherreviewscreenapp;

        if (this.requestanotherreviewscreenapp) {
            // Delay refresh slightly to let wire finish first
            setTimeout(() => {
                if (this.scheduledMeetingDataResult) {
                    refreshApex(this.scheduledMeetingDataResult)
                        .then(() => {
                            console.log('Scheduled meeting data refreshed successfully.');
                        })
                        .catch(error => {
                            console.error('Error refreshing scheduled meeting data:', error);
                        });
                }
            }, 500); // small delay (optional)
        }
    }

    @wire(getContactRole, { userId: USER_ID })
    wiredgetContactRole(value) {
        const { data, error } = value;
        if (data) {
            this.contactrole = data;      
        }
        if (error) {
            this.contactrole = '';
            console.log({ error });
        }
        // this.fireOnLoadEvent();
    }


    @wire(getMeetingData)
    wiredMeetings({ data, error }) {
        if (data) {
            this.meetingWrappers = data;
            if (this.meetingWrappers === null || this.meetingWrappers.length === 0) {
                this.isNoPendingMeetingData = true;
            } else {
                this.isNoPendingMeetingData = false;
            }
            this.meetingWrappers = data.map(wrapper => {
                let topicDisplayText = 'No Topics';
                if (wrapper.topics && wrapper.topics.length === 1) {
                    topicDisplayText = wrapper.topics[0].topicName;
                } else if (wrapper.topics && wrapper.topics.length > 1) {
                    topicDisplayText = `${wrapper.topics.length} topics selected`;
                }
                let month = '';
                let day = '';
                
                let formattedDate = '';
                if (wrapper.meetingDate) {
                    const dateObj = new Date(wrapper.meetingDate);
                    month = dateObj.toLocaleString('default', { month: 'short' }).toUpperCase(); // e.g., "APR"
                    day = dateObj.getDate(); // e.g., 18
                    formattedDate = dateObj.toLocaleDateString('en-GB'); // e.g., "18/04/2025"
                }
                let formattedTime = '';
                if (wrapper.timeSlot) {
                    formattedTime = wrapper.timeSlot.replace(/(AM|PM)/i, ' $1');
                }

                return {
                    ...wrapper,
                    topicDisplayText,
                    month,
                    day,
                    formattedDate,
                    formattedTime
                };
            });
            this.allTopics = data.flatMap(wrapper => wrapper.topics.map(topic => topic.topicName));
        } else if (error) {
            this.error = error;
            console.error('Error in wired method:', error);
        }
    }

    @wire(getScheduledMeetingData)
    wiredScheduledMeetings(result) {
        this.scheduledMeetingDataResult = result; // <-- store wire result for refresh
        const { data, error } = result;

        if (data) {
            this.ScheduledmeetingWrappers = data;
            this.isNoApprovedMeetingData = data.length === 0;
            this.ScheduledmeetingWrappers = data.map(wrapper => {
                let topicDisplayText = 'No Topics';
                if (wrapper.topics?.length === 1) {
                    topicDisplayText = wrapper.topics[0].topicName;
                } else if (wrapper.topics?.length > 1) {
                    topicDisplayText = `${wrapper.topics.length} topics selected`;
                }

                let formattedDate = '';
                let month = '', day = '';
                if (wrapper.meetingDate) {
                    const dateObj = new Date(wrapper.meetingDate);
                    month = dateObj.toLocaleString('default', { month: 'short' }).toUpperCase();
                    day = dateObj.getDate();
                    formattedDate = dateObj.toLocaleDateString('en-GB');
                }

                let formattedTime = wrapper.timeSlot?.replace(/(AM|PM)/i, ' $1') || '';

                return {
                    ...wrapper,
                    topicDisplayText,
                    month,
                    day,
                    formattedDate,
                    formattedTime
                };
            });

        } else if (error) {
            this.error = error;
            console.error('Error in wiredScheduledMeetings:', error);
        }
    }

    cancelAppointmentClick(event) {
        const meetingId = event.currentTarget.dataset.id;
        this.fireDataLayerEvent('icon', '', 'close', "Scheduled business review", 'Dashboard__c', '/dashboard', '');
        if (meetingId) {
            // Search in scheduled meetings
            this.selectedmeeting = this.ScheduledmeetingWrappers.find(
                meeting => meeting.meetingRequestId === meetingId
            );
        }
        this.isCancelAppointment = true;
    }

    handlePopupClose() {
        this.isEditAppointment = false;
        this.isCancelAppointment = false;
        this.selectedmeeting = null; // optional cleanup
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

    ediAppointmentClick(event) {
        const meetingId = event.currentTarget.dataset.id;
        this.selectedmeetingid = event.currentTarget.dataset.id;;
        this.fireDataLayerEvent('icon', '', 'edit', "Scheduled business review", 'Dashboard__c', '/dashboard', '');
        if (meetingId) {
            // Search in meetings
            this.selectedmeeting = this.meetingWrappers.find(
                meeting => meeting.meetingRequestId === meetingId
            );
        }

        if (meetingId) {
            // Search in scheduled meetings
            this.selectedmeetingDetails = this.ScheduledmeetingWrappers.find(
                meeting => meeting.meetingRequestId === meetingId
            );
        }

        this.isEditAppointment = true;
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