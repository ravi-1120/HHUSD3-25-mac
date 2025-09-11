import { LightningElement, api, wire, track } from 'lwc';
import { refreshApex } from '@salesforce/apex';
import USER_ID from "@salesforce/user/Id";

import MSD_CORE_Contract_Mobile_Image from '@salesforce/resourceUrl/MSD_CORE_Contract_Mobile_Image';
import MSD_CORE_Contract_Popup_Mobile_Image from '@salesforce/resourceUrl/MSD_CORE_Contract_Sucess_Popup_Image_Mobile';
import MSD_CORE_Scheduled_Business_Review from '@salesforce/resourceUrl/MSD_CORE_Scheduled_Business_Review';
import MSD_CORE_Contract_Popup_Image from '@salesforce/resourceUrl/MSD_CORE_Contract_Sucess_Popup_Image_Desktop';
import MSD_CORE_Contract_Close_Icon from '@salesforce/resourceUrl/MSD_CORE_Contract_Close_Icon';
import MSD_CORE_Contracr_Success_Icon from '@salesforce/resourceUrl/MSD_CORE_Contracr_Success_Icon';

import mfrdomainurl from '@salesforce/label/c.MSD_CORE_Domain_URL';
import MSD_CORE_Your_Request from '@salesforce/label/c.MSD_CORE_Your_Request';
import MSD_CORE_Request_Submitted from '@salesforce/label/c.MSD_CORE_Request_Submitted';
import MSD_CORE_Go_To_Dashboard from '@salesforce/label/c.MSD_CORE_Go_To_Dashboard';

import getMeetingData from '@salesforce/apex/MSD_CORE_ProductList.getMeetingRequestData';
import getScheduledMeetingData from '@salesforce/apex/MSD_CORE_ProductList.getMeetingRequestDataScheduled';
import getMeetingById from '@salesforce/apex/MSD_CORE_ProductList.getMeetingById';
import getContactRole from '@salesforce/apex/MSD_CORE_ProductList.getContactRole';

export default class MSD_CORE_MFR_CFS_SuccessPopup extends LightningElement {

  @api meetingid;
  @api cancelmeetingid;

  @track meetingWrappers = [];
  @track allTopics = [];
  @track ScheduledmeetingWrappers = [];
  @track selectedMeetingWrapper = [];
  @track isNoPendingMeetingData = false;
  @track isNoApprovedMeetingData = false;
  @track error;
  @track isEditAppointment = false;
  @track selectedmeetingid;
  @track selectedmeeting = null;
  @track selectedmeetingDetails
  @track isCancelAppointment = false;
  @track isSuccess = false;
  @track contactrole = '';
  @track isRequestUpdated = false;

  wiredMeetingResult;
  MSD_CORE_Contract_Mobile_Image = MSD_CORE_Contract_Mobile_Image;
  MSD_CORE_Contract_Popup_Mobile_Image = MSD_CORE_Contract_Popup_Mobile_Image;
  MSD_CORE_Scheduled_Business_Review = MSD_CORE_Scheduled_Business_Review;
  MSD_CORE_Contract_Popup_Image = MSD_CORE_Contract_Popup_Image;
  close_icon = MSD_CORE_Contract_Close_Icon;
  MSD_CORE_Contracr_Success_Icon = MSD_CORE_Contracr_Success_Icon;
  domainurl = mfrdomainurl;
  MSD_CORE_Your_Request = MSD_CORE_Your_Request;
  MSD_CORE_Request_Submitted = MSD_CORE_Request_Submitted;
  MSD_CORE_Go_To_Dashboard = MSD_CORE_Go_To_Dashboard;

  connectedCallback() {
    this.setImageSource();
    window.addEventListener('resize', this.setImageSource.bind(this));
  }

  disconnectedCallback() {
    window.removeEventListener('resize', this.setImageSource.bind(this));
  }
  gotodashclick() {
    this.fireDataLayerEvent('button', '', 'Go to dashboard', "Scheduled business review", 'Dashboard__c', '/dashboard', '');
    var url = this.domainurl + '/dashboard';
    window.location.href = url;
  }
  setImageSource = () => {
    if (window.innerWidth <= 768) {
      this.imageSrc = MSD_CORE_Contract_Mobile_Image;
      this.contractPopupImage = MSD_CORE_Contract_Popup_Mobile_Image;
    } else {
      this.imageSrc = MSD_CORE_Scheduled_Business_Review;
      this.contractPopupImage = MSD_CORE_Contract_Popup_Image;
    }
  }

  cancelClick() {
    this.dispatchEvent(new CustomEvent('closepopup'));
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
  }

  @wire(getMeetingData)
  wiredMeetings(result) {
    this.wiredMeetingResult = result; // <-- Save the result for refresh
    const { data, error } = result;

    if (data) {
      this.selectedMeetingWrapper = data;
      this.isNoPendingMeetingData = data.length === 0;

      this.meetingWrappers = data.map(wrapper => {
        let topicDisplayText = 'No Topics';
        if (wrapper.topics && wrapper.topics.length > 1) {
          topicDisplayText = 'More Topics';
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

      this.allTopics = data.flatMap(wrapper =>
        wrapper.topics.map(topic => topic.topicName)
      );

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
          topicDisplayText = 'More Topics';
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

  ediAppointmentClick(event) {
    this.fireDataLayerEvent('button', '', 'Edit Request', "Scheduled business review", 'Dashboard__c', '/dashboard', '');

    // Wait for refreshApex to finish before proceeding
    refreshApex(this.wiredMeetingResult).then(() => {
      this.selectedmeetingid = this.meetingid;
      if (this.meetingid && this.meetingWrappers?.length > 0) {
        this.selectedmeeting = this.meetingWrappers.find(
          meeting => String(meeting.meetingRequestId) === String(this.meetingid)
        );
        this.selectedmeetingDetails = this.selectedMeetingWrapper.find(
          meeting => String(meeting.meetingRequestId) === String(this.meetingid)
        );
      }

      if (this.selectedmeeting) {
        this.isEditAppointment = true;
        this.isRequestUpdated = true;
      } else {
        console.warn('Meeting not found with id:', this.meetingid);
      }
    }).catch(error => {
      console.error('Error refreshing meeting data:', error);
    });
  }

  handlePopupClose() {
    this.isEditAppointment = false;
    this.isCancelAppointment = false;
    this.selectedmeeting = null; // optional cleanup
    this.dispatchEvent(new CustomEvent('closepopup'));
    this.isSuccess = false;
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