import { LightningElement, track, api, wire } from 'lwc';
import { loadStyle, loadScript } from 'lightning/platformResourceLoader';
import { createRecord } from 'lightning/uiRecordApi';
import uId from '@salesforce/user/Id';
import USER_ID from "@salesforce/user/Id";
import { NavigationMixin } from 'lightning/navigation';
import { CurrentPageReference } from 'lightning/navigation';

/*STATIC RESOURCES */
import MSD_CORE_Scheduled_Business_Review from '@salesforce/resourceUrl/MSD_CORE_Scheduled_Business_Review';
import MSD_CORE_lmweblogo from '@salesforce/resourceUrl/MSD_CORE_lmweblogo';
import MSD_CORE_Close_Icon from '@salesforce/resourceUrl/MSD_CORE_Close_Icon';
import MSD_CORE_Plus_Icon from '@salesforce/resourceUrl/MSD_CORE_Plus_Icon';
import MSD_CORE_Contract_Close_Icon from '@salesforce/resourceUrl/MSD_CORE_Contract_Close_Icon';
import MSD_CORE_Contract_Popup_Image from '@salesforce/resourceUrl/MSD_CORE_Contract_Popup_Image';
import callogo from '@salesforce/resourceUrl/calb';
import lightningcss from '@salesforce/resourceUrl/MSD_CORE_Contracr_Lightning_CSS';
import MSD_CORE_Contract_Mobile_Image from '@salesforce/resourceUrl/MSD_CORE_Contract_Mobile_Image';
import MSD_CORE_Contract_Popup_Mobile_Image from '@salesforce/resourceUrl/MSD_CORE_Contract_Popup_Mobile_Image';
import dropdown from '@salesforce/resourceUrl/MSD_CORE_Contracr_dropdown_CSS';

/*CUSTOM LABELS */
import MSD_CORE_MFR_Contract_Header from '@salesforce/label/c.MSD_CORE_MFR_Contract_Header';
import MSD_CORE_MFR_Contract_Description from '@salesforce/label/c.MSD_CORE_MFR_Contract_Description';
import MSD_CORE_MFR_Contract_Learnmore from '@salesforce/label/c.MSD_CORE_MFR_Contract_Learnmore';
import MSD_CORE_MFR_Request_review from '@salesforce/label/c.MSD_CORE_MFR_Request_review';
import learnmoredescription from '@salesforce/label/c.learnmoredescription';
import mfrdomainurl from '@salesforce/label/c.MSD_CORE_Domain_URL';
import MSD_CORE_Contract_Cancel from '@salesforce/label/c.MSD_CORE_Contract_Cancel';
import MSD_CORE_MFR_CFS_SELECT_TOPIC from '@salesforce/label/c.MSD_CORE_MFR_CFS_SELECT_TOPIC';
import MSD_CORE_MFR_CFS_SELECT_DATE from '@salesforce/label/c.MSD_CORE_MFR_CFS_SELECT_DATE';
import MSD_CORE_MFR_CFS_SELECT_PREFERENCE from '@salesforce/label/c.MSD_CORE_MFR_CFS_SELECT_PREFERENCE';


import getGroupedTopics from '@salesforce/apex/MSD_CORE_ProductList.getGroupedTopics';
import createMeetRequest from '@salesforce/apex/MSD_CORE_ProductList.createMeetingRequest';
import createMeetingTimes from '@salesforce/apex/MSD_CORE_ProductList.createMeetingTimes';
import getMeetingRequest from '@salesforce/apex/MSD_CORE_ProductList.getMeetingRequest';
import getUserDetails from '@salesforce/apex/MSD_CORE_ProductList.getUserDetails';
import getPrimaryExecutive from '@salesforce/apex/MSD_CORE_ProductList.getPrimaryExecutive';
import getUserInfo from '@salesforce/apex/MSD_CORE_ProductList.getUserInfo';
import createCFSMeetingTopics from '@salesforce/apex/MSD_CORE_ProductList.createCFSMeetingTopics';
import getContactRole from '@salesforce/apex/MSD_CORE_ProductList.getContactRole';

export default class MSD_CORE_MFR_Scheduled_Business_Review extends NavigationMixin(LightningElement) {

  @track isExpanded = true;
  @track isCollapsed = false;
  @track showResponse = false;
  @track showLoader = false;
  @track isLearnMorePage = false;
  @track inputOptions = [];
  @track templist = [];
  @track today;
  @track count = 0;
  @track count1 = 0;
  @track templist = [];
  @track addattlst = [];
  @track hideRemoveDate = true;
  @track hideRemoveAttendee = true;
  @track meetingRequests = [];
  @track meetingRequestNumber;
  @track meetingRequestId;
  @track tod;
  @track datevalue;
  @track emailVal;
  @track startTime;
  @track dateVal;
  @track timeVal;
  @track diseaseval;
  @track compound = '';
  @track containercls = 'container';
  @track leftpanelcls = 'left-panel';
  @track welclscon = 'welcls';
  @track welcome_popup = 'welcls_popup';
  @track welcome_popup_description = 'welclsmatr-popup';
  @track welclsmatrcon = 'welclsmatr';
  @track rightpanel = 'right-panel';
  @track requestreviewbtncls = 'requestreviewbtn';
  @track ProductpayerID;
  @track groupedValuesArray = [];
  @track isDateRequired = false;
  @track isMeetingPreferenceRequired = false;
  @track isTopicsRequired = false;
  @track hasValues;
  @track isSuccess = false;
  @track createContractScreen = false;
  @track contactrole = '';

  Scheduled_Business_Review = MSD_CORE_Scheduled_Business_Review;
  MSD_CORE_lmweblogo = MSD_CORE_lmweblogo;
  minize = MSD_CORE_Close_Icon;
  max = MSD_CORE_Plus_Icon;
  header = MSD_CORE_MFR_Contract_Header;
  description = MSD_CORE_MFR_Contract_Description;
  learnmore = MSD_CORE_MFR_Contract_Learnmore;
  requestreview = MSD_CORE_MFR_Request_review;
  close_icon = MSD_CORE_Contract_Close_Icon;
  MSD_CORE_Contract_Popup_Image = MSD_CORE_Contract_Popup_Image;
  calicon = callogo;
  learnmoredescription = learnmoredescription;
  domainurl = mfrdomainurl;
  cancel_button = MSD_CORE_Contract_Cancel;
  MSD_CORE_Contract_Mobile_Image = MSD_CORE_Contract_Mobile_Image;
  MSD_CORE_Contract_Popup_Mobile_Image = MSD_CORE_Contract_Popup_Mobile_Image;
  dateDuplicate = false;
  loadedMeetingTimes = false;
  userId = uId;
  imageSrc;
  contractPopupImage;
  userData = [];
  primaryExecutive = [];
  dropdownicon = dropdown;
  selectTopic = MSD_CORE_MFR_CFS_SELECT_TOPIC;
  selectDate = MSD_CORE_MFR_CFS_SELECT_DATE;
  selectPreference = MSD_CORE_MFR_CFS_SELECT_PREFERENCE;

  connectedCallback() {
    
    const currentUrl = window.location.href;
    if (currentUrl.includes('learn-more')) {
      this.containercls = 'containerlm';
      this.leftpanelcls = 'left-panellm';
      this.isLearnMorePage = true;
      this.welclscon = 'welclslm';
      this.welclsmatrcon = 'welclsmatrlm';
      this.rightpanel = 'right-panellm';
      this.requestreviewbtncls = 'requestreviewbtnlm';
    }
    this.load();
    this.setImageSource();
    window.addEventListener('resize', this.setImageSource.bind(this));
  }

  disconnectedCallback() {
    window.removeEventListener('resize', this.setImageSource.bind(this));
  }

  @wire(getUserInfo, { userId: USER_ID })
  wireuser({ error, data }) {
    if (error) {
      this.error = error;
    } else if (data) {
      this.setDefaultime = data.TimeZoneSidKey;
      // console.log('this.setDefaultime' + this.setDefaultime);
      this.timezonetype = 'short';
    }

  }

  @wire(getContactRole, { userId: USER_ID })
    wiredgetContactRole(value) {
        // console.log({ value });
        const { data, error } = value;
        if (data) {
            // console.log({ data });
            this.contactrole = data;      
        }
        if (error) {
            this.contactrole = '';
            // console.log({ error });
        }
    }

  @wire(getUserDetails, { 'userId': uId })
  wiredUserDetails({ error, data }) {
    if (data) {
      this.userData = data;
    }
    if (error) {
      console.log('Error' + JSON.stringify(error));
    }
  }

  @wire(getPrimaryExecutive, { userId: USER_ID })
  wiredPrimaryExecutive({ error, data }) {
    // console.log('-->wiredPrimaryExecutive<--');
    // console.log({ data });

    if (data) {
      this.primaryExecutive = data;

      // console.log('Primary executive data = ' + this.primaryExecutive);

    }
    if (error) {
      console.log('Error' + JSON.stringify(error));

    }
  }

  load() {
    var today = new Date();
    this.todaysDate = today.toISOString().substring(0, 16);

    var d = new Date();
    this.today = d.getFullYear() + '-' + (d.getMonth() + 1) + '-' + d.getDate();

    this.templist.push({ id: 'inputbox' + this.count, value: this.count, calval: '', drpid: 'dropdown' + this.count, caltime: '' });
    this.addattlst.push(this.count1);

  }

  renderedCallback() {
    Promise.all([
      loadStyle(this, lightningcss),
    ])
      .then(() => {
        console.log('Files loaded');
      })
      .catch(error => {
        console.error('Error loading resources:', error);
      });
  }

  learnmoreClick() {
    this.fireDataLayerEvent('button', '', 'learnmore', "Scheduled business review", 'Dashboard__c', '/dashboard', '');
    var url = this.domainurl + '/learn-more';
    window.location.href = url;
  }

  requestReviewClick() {
    this.fireDataLayerEvent('button', '', "request a review", "Scheduled business review", 'Dashboard__c', '/dashboard', '');
    this.showLoader = false;
    this.showResponse = true;
    this.isSuccess = false;
    this.isDateRequired = false;
    this.isMeetingPreferenceRequired = false;
    this.isTopicsRequired = false;
    this.createContractScreen = true;
  }


  collapseAll() {
    this.fireDataLayerEvent('button', '', 'close', "Scheduled business review", 'Dashboard__c', '/dashboard', '');
    this.isExpanded = false;
    this.isCollapsed = true;
  }

  expandAll() {
    this.fireDataLayerEvent('button', '', 'expansion', "Scheduled business review", 'Dashboard__c', '/dashboard', '');
    this.isExpanded = true;
    this.isCollapsed = false;
  }

  @wire(getGroupedTopics)
  wiredGroupedTopics({ error, data }) {
    if (data) {
      this.inputOptions = data;
    } else if (error) {
      console.error('Error fetching grouped topics:', error);
    }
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


  handleSuccessPopupClose() {
    this.isSuccess = false;
  }

  handlePopupClose() {
    this.showResponse = false;
    this.createContractScreen = false;
    this.isSuccess = false;
  }

  handleSuccess(event) {
    this.showResponse = false;
    this.createContractScreen = false;
    this.meetingRequestId = event.detail.selectedmeetingid;
    this.isSuccess = true;
  }

  handleCreatePopupClose() {
    this.showResponse = false;
    this.isSuccess = false;
  }

  closeAllPopup() {
    this.showResponse = false;
    this.isSuccess = false;     
  }
   
  //data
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