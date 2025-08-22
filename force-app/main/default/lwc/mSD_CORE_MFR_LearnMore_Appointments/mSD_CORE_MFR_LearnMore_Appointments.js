import { LightningElement, wire, track } from 'lwc';
import { NavigationMixin } from 'lightning/navigation';
import USER_ID from "@salesforce/user/Id";

import MSD_CORE_Editlogo from '@salesforce/resourceUrl/MSD_CORE_Editlogo';
import MSD_CORE_CFS_Cancel_Appointment from '@salesforce/resourceUrl/MSD_CORE_CFS_Cancel_Appointment';
import phoneicon from '@salesforce/resourceUrl/phone';
import personicon from '@salesforce/resourceUrl/personicon';
import cntuser from '@salesforce/resourceUrl/contact2';
import noprofile from '@salesforce/resourceUrl/noprofile';
import messageicon from '@salesforce/resourceUrl/MSD_CORE_Message';

import MSD_CORE_Contract_Cancel from '@salesforce/label/c.MSD_CORE_Contract_Cancel';

import getMeetingData from '@salesforce/apex/MSD_CORE_ProductList.getMeetingRequestData';
import getScheduledMeetingData from '@salesforce/apex/MSD_CORE_ProductList.getMeetingRequestDataScheduled';
import getContactRole from '@salesforce/apex/MSD_CORE_ProductList.getContactRole';
import getPrimaryExecutive from '@salesforce/apex/MSD_CORE_ProductList.getPrimaryExecutive';


export default class MSD_CORE_MFR_LearnMore_Appointments extends NavigationMixin(LightningElement) {

    @track meetingWrappers = [];
    @track allTopics = [];
    @track ScheduledmeetingWrappers = [];
    @track selectedMeetingWrapper = [];
    @track isNoPendingMeetingData = false;
    @track isNoApprovedMeetingData = false;
    @track error;
    @track isCancelAppointment = false;
    @track selectedmeeting = null;
    @track isEditAppointment = false;
    @track showPrimaryExecutive = false;
    @track primaryExecutive = [];
    @track primaryemail = '';
    @track selectedmeetingid;
    @track isSuccess = false;
    @track contactrole = '';
    @track meetingRequestId;
    @track cancelMeetingRequestId;

    MSD_CORE_Editlogo = MSD_CORE_Editlogo;
    cancel_appointment = MSD_CORE_CFS_Cancel_Appointment;
    cancel_button = MSD_CORE_Contract_Cancel;
    userid = USER_ID;
    phoneicon = phoneicon;
    personicon = personicon;
    cntuser = cntuser;
    noprofile = noprofile;
    messageicon = messageicon;

    get areBothNoMeetingData() {
        return this.isNoApprovedMeetingData && this.isNoPendingMeetingData;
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

    phoneclick(event){
        this.fireDataLayerEvent('button', '', 'phone', "Scheduled business review", 'Learn_More__c', '/learn-more', '');
    }

    emailclick(event){
        this.fireDataLayerEvent('button', '', 'email', "Scheduled business review", 'Learn_More__c', '/learn-more', '');
    }

    @wire(getMeetingData)
    wiredMeetings({ data, error }) {
        if (data) {
            this.meetingWrappers = data;
            this.selectedMeetingWrapper = data;
            if (this.meetingWrappers === null || this.meetingWrappers.length === 0) {
                this.isNoPendingMeetingData = true;
            } else {
                this.isNoPendingMeetingData = false;
            }
            this.meetingWrappers = data.map(wrapper => {
                let topicDisplayText = 'No Topics';
                if (wrapper.topics && wrapper.topics.length > 1) {
                    topicDisplayText = 'Multiple Topics';
                } else if (wrapper.topics && wrapper.topics.length === 1) {
                    topicDisplayText = wrapper.topics[0].topicName;
                }
                let month = '';
                let day = '';
                if (wrapper.meetingDate) {
                    const dateObj = new Date(wrapper.meetingDate);
                    month = dateObj.toLocaleString('default', { month: 'short' }).toUpperCase();
                    day = dateObj.getDate();
                }
                return {
                    ...wrapper,
                    topicDisplayText,
                    month,
                    day
                };
            });
            this.allTopics = data.flatMap(wrapper => wrapper.topics.map(topic => topic.topicName));

        } else if (error) {
            this.error = error;
            console.error('Error in wired method:', error);
        }
    }

    @wire(getScheduledMeetingData)
    wiredScheduledMeetings({ data, error }) {
        if (data) {
            this.ScheduledmeetingWrappers = data;
            if (this.ScheduledmeetingWrappers === null || this.ScheduledmeetingWrappers.length === 0) {
                this.isNoApprovedMeetingData = true;
            } else {
                this.isNoApprovedMeetingData = false;
            }
            this.ScheduledmeetingWrappers = data.map(wrapper => {
                let topicDisplayText = 'No Topics';
                if (wrapper.topics && wrapper.topics.length > 1) {
                    topicDisplayText = 'Multiple Topics';
                } else if (wrapper.topics && wrapper.topics.length === 1) {
                    topicDisplayText = wrapper.topics[0].topicName;
                }
                let month = '';
                let day = '';
                if (wrapper.meetingDate) {
                    const dateObj = new Date(wrapper.meetingDate);
                    month = dateObj.toLocaleString('default', { month: 'short' }).toUpperCase();
                    day = dateObj.getDate();
                }
                return {
                    ...wrapper,
                    topicDisplayText,
                    month,
                    day
                };
            });

        } else if (error) {
            this.error = error;
            console.error('Error in wired method:', error);
        }
    }


    @wire(getPrimaryExecutive, { userId: USER_ID })
    wiredPrimaryExecutive({ error, data }) {
        if (data) {
            this.primaryExecutive = data.map(row => ({
                ...row,
                fullPhotoURL: row.FullPhotoUrl,
                MediumPhotoUrl: row.MediumPhotoUrl,
                isPicturePresent: this.hasProfilePicture(row.FullPhotoUrl),
                formatNumber: this.getFormattedPhnNumber(row.Phone),
                formatEmail: this.getFormattedEmail(row.Email),
                isPhoneAvailable: this.hasPhoneNumber(row.Phone),
                isEmailAvailable: this.hasEmail(row.Email)


            }));

            if (this.primaryExecutive.length > 0) {
                this.primaryemail = this.primaryExecutive[0].Email;
                this.showPrimaryExecutive = true;
            } else {
                this.showPrimaryExecutive = false;
            }
        }
        if (error) {
            console.log('Error' + JSON.stringify(error));
        }
    }

    cancelAppointmentClick(event) {
        this.fireDataLayerEvent('icon', '', 'close', "Scheduled business review", 'Learn_More__c', '/learn-more', '');
        const meetingId = event.currentTarget.dataset.id;
        if (meetingId) {
            // Search in scheduled meetings
            this.selectedmeeting = this.ScheduledmeetingWrappers.find(
                meeting => meeting.meetingRequestId === meetingId
            );
        }
        this.isCancelAppointment = true;
    }

    ediAppointmentClick(event) {
        this.fireDataLayerEvent('icon', '', 'edit', "Scheduled business review", 'Learn_More__c', '/learn-more', '');
        const meetingId = event.currentTarget.dataset.id;
        this.selectedmeetingid = event.currentTarget.dataset.id;;
        if (meetingId) {
            // Search in scheduled meetings
            this.selectedmeeting = this.meetingWrappers.find(
                meeting => meeting.meetingRequestId === meetingId
            );
        }

        if (meetingId) {
            // Search in scheduled meetings
            this.selectedmeetingDetails = this.selectedMeetingWrapper.find(
                meeting => meeting.meetingRequestId === meetingId
            );
        }

        this.isEditAppointment = true;
    }

    hasProfilePicture(photourl) {
        if (photourl.indexOf('/profilephoto/005/F') > -1) {
            return false;
        }
        return true;
    }

    getFormattedPhnNumber(phnNumber) {
        let formattedNumber = "tel:";
        formattedNumber += phnNumber;
        return formattedNumber;
    }

    getFormattedEmail(email) {
        let formattedemail = "mailto:";
        formattedemail += email;
        return formattedemail;
    }

    hasPhoneNumber(phoneNumber) {
        if (phoneNumber === null) {
            return false;
        }

        return true;
    }

    hasEmail(email) {
        if (email === null) {
            return false;
        }

        return true;
    }

    handlePopupClose(event) {
        this.isCancelAppointment = false;
        this.isEditAppointment = false;
        this.selectedmeeting = null; // optional cleanup
        this.cancelMeetingRequestId = event.detail.cencelmeetingid;
        this.isSuccess = false;
    }

    handleSuccess(event) {
        this.isEditAppointment = false;
        this.isCancelAppointment = false;
        this.meetingRequestId = event.detail.selectedmeetingid;
        this.isSuccess = true;
    }

    handleCreatePopupClose() {
        this.isEditAppointment = false;
        this.isCancelAppointment = false;
        this.isSuccess = false;
    }

    fireDataLayerEvent(category, action, label, module, linkedtext, linkedurl, productname) {
        console.log('event triggered');
        this.dispatchEvent(new CustomEvent('datalayereventmodule', {

            detail: {
                data_design_category: category,
                data_design_action: action,
                data_design_label: label,
                data_design_module: module,
                page_type: 'Learnmore',
                page_purpose: 'Learnmore',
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
                page_title: 'Learmore',

            },
            bubbles: true,
            composed: true
        }));
    }
}