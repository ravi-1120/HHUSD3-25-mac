import { LightningElement, track, api, wire } from 'lwc';
import { loadStyle, loadScript } from 'lightning/platformResourceLoader';
import uId from '@salesforce/user/Id';
import USER_ID from "@salesforce/user/Id";
import { NavigationMixin } from 'lightning/navigation';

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
import editIcon from '@salesforce/resourceUrl/MSD_CORE_Contract_Edit_Icon';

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
import MSD_CORE_Edit_Request from '@salesforce/label/c.MSD_CORE_Edit_Request';
import MSD_CORE_Pending_Appointment from '@salesforce/label/c.MSD_CORE_Pending_Appointment';
import MSD_CORE_MFR_Submit from '@salesforce/label/c.MSD_CORE_MFR_Submit';
import MSD_CORE_MFR_Cancel_Request from '@salesforce/label/c.MSD_CORE_MFR_Cancel_Request';

import getGroupedTopics from '@salesforce/apex/MSD_CORE_ProductList.getGroupedTopics';
import createMeetRequest from '@salesforce/apex/MSD_CORE_ProductList.createMeetingRequest';
import createMeetingTimes from '@salesforce/apex/MSD_CORE_ProductList.createMeetingTimes';
import getMeetingRequest from '@salesforce/apex/MSD_CORE_ProductList.getMeetingRequest';
import getUserDetails from '@salesforce/apex/MSD_CORE_ProductList.getUserDetails';
import getPrimaryExecutive from '@salesforce/apex/MSD_CORE_ProductList.getPrimaryExecutive';
import getUserInfo from '@salesforce/apex/MSD_CORE_ProductList.getUserInfo';
import createCFSMeetingTopics from '@salesforce/apex/MSD_CORE_ProductList.createCFSMeetingTopics';
import upsertCFSMeetingTopics from '@salesforce/apex/MSD_CORE_ProductList.upsertCFSMeetingTopics';
import updateStatusToClosed from '@salesforce/apex/MSD_CORE_ProductList.updateStatusToClosed';
import getContactRole from '@salesforce/apex/MSD_CORE_ProductList.getContactRole';

export default class MSD_CORE_MFR_CFS_Create_Edit_Popup extends NavigationMixin(LightningElement) {

    @track isExpanded = true;
    @track isCollapsed = false;
    @track showResponse = true;
    @track showLoader = false;
    @track isLearnMorePage = false;
    @track inputOptions = [];
    @track templist = [];
    @track today;
    @track count = 0;
    @track count1 = 0;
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
    @track requestAnotherReviewscreen;
    @track containerPopupcls = 'containerPopup';
    @track leftpanelpopupcls = 'left-panel-popup';
    @track isCreateContract = false;
    @track isCancelAppointment = false;
    @track contactrole = '';
    _selectedmeetingdetails;

    @api requestanotherreviewscreen;
    @api createcontractscreen;
    @api selectedmeetingdetails = [];
    @api selectedmeetingrequestid;
    topics = [];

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
    editIcon = editIcon;
    MSD_CORE_Edit_Request = MSD_CORE_Edit_Request;
    MSD_CORE_Pending_Appointment = MSD_CORE_Pending_Appointment;
    MSD_CORE_MFR_Submit = MSD_CORE_MFR_Submit;
    MSD_CORE_MFR_Cancel_Request = MSD_CORE_MFR_Cancel_Request;
    // dropdownicon = dropdown + '/IconDropDown.svg'; 
    value;
    meetingId;

    connectedCallback() {
        this.requestAnotherReviewscreen = this.requestanotherreviewscreen;
        if (this.requestAnotherReviewscreen) {
            //this.showResponse = true;
            this.isCreateContract = true;
            this.containerPopupcls = 'rrcontainerPopup';
            this.leftpanelpopupcls = 'rrleft-panel-popup';
        }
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

        if (this.createcontractscreen) {
            this.isCreateContract = true;
        }
        this.load();
        this.setImageSource();

        if (this.selectedmeetingdetails) {
            this.templist.forEach(currentItem => {
                const date = new Date(this.selectedmeetingdetails.meetingDate);
                const options = { weekday: 'long', year: 'numeric', month: 'long', day: 'numeric' };
                const formattedDate = new Intl.DateTimeFormat('en-US', options).format(date);

                currentItem.calval = formattedDate;
                currentItem.caltime = this.selectedmeetingdetails.fulltimeSlot;
            });

            this.topics = this.selectedmeetingdetails.topics;
            this.value = this.selectedmeetingdetails.meetingPreference;
            this.meetingId = this.selectedmeetingdetails.meetingRequestId;
        }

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
            this.timezonetype = 'short';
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

        if (data) {
            this.primaryExecutive = data;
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
        var url = this.domainurl + '/learn-more';
        window.location.href = url;
    }

    requestReviewClick() {
        this.showLoader = false;
        this.showResponse = true;
        this.isSuccess = false;
        this.isDateRequired = false;
        this.isMeetingPreferenceRequired = false;
        this.isTopicsRequired = false;
    }

    handleUpsertContractRequest() {

        let dates = this.template.querySelectorAll('.Date');
        let times = this.template.querySelectorAll('.Time');
        let meetingPreference = this.template.querySelectorAll('.radiobtncls');
        let meetingPreferenceValidation = true;
        this.isDateRequired = false;
        this.isMeetingPreferenceRequired = false;
        if (this.isCreateContract == true) {
            this.fireDataLayerEvent('button', '', 'Request a review submit', "Scheduled business review", 'Dashboard__c', '/dashboard', '');
        } else {
            this.fireDataLayerEvent('button', '', 'submit', "Scheduled business review", 'Dashboard__c', '/dashboard', '');
        }


        meetingPreference.forEach(e => {
            if (meetingPreferenceValidation) {
                if (e.value) {
                    meetingPreferenceValidation = false;
                }
            }
        });
        var valid = this.handleTime();

        let isFutureDate = false;
        if (dates.length > 0 && dates[0].value) {
            let selectedDate = new Date(dates[0].value);
            let today = new Date();
            today.setHours(0, 0, 0, 0);
            if (selectedDate > today) {
                isFutureDate = true;
            }
        }

        if (!dates[0].value || !isFutureDate) {
            this.isDateRequired = true;
        }

        if (meetingPreferenceValidation) {
            this.isMeetingPreferenceRequired = true;
        }

        if (!this.selectedTopics || Object.keys(this.selectedTopics).length === 0) {
            this.isTopicsRequired = true;
            return;
        } else {
            this.isTopicsRequired = false;
        }

        // Show error and return if any validation fails
        if (!valid || this.isDateRequired || this.isMeetingPreferenceRequired || this.isTopicsRequired) {
            console.log('Validation failed');
            return;
        }

        if (valid) {
            if (dates.length > 0 && dates[0].value != null && dates[0].value != undefined && dates[0].value != '') {
                if (!meetingPreferenceValidation) {

                    if (!this.dateDuplicate) {
                        let MeetingRequest = {};

                        MeetingRequest.MSD_CORE_Status__c = 'Pending';
                        MeetingRequest.MSD_CORE_Time_zone__c = this.setDefaultime;
                        MeetingRequest.MSD_CORE_Source__c = 'MFR';
                        MeetingRequest.MSD_CORE_Meeting_preference__c = this.template.querySelector('.radiobtncls').value;

                        if (this.meetingId) {
                            MeetingRequest.Id = this.meetingId;
                        }
                        if (this.userId) {
                            MeetingRequest.MSD_CORE_Payor__c = this.userId;
                        }

                        if (this.userData[0].AccountId) {
                            MeetingRequest.Account_vod__c = this.userData[0].AccountId;
                        }
                        if (this.primaryExecutive[0].Id) {
                            MeetingRequest.Assignee_vod__c = this.primaryExecutive[0].Id;
                        }


                        this.meetingRequests.push(MeetingRequest);
                        //this.showResponse = true;
                        this.showLoader = true;
                        this.isSuccess = false;
                        createMeetRequest({ request: JSON.stringify(this.meetingRequests) })
                            .then(result => {
                                this.meetingRequestNumber = result.message;
                                this.meetingRequestId = result.data.Id;

                                let meetingTimes = [];
                                for (let i = 0; i < dates.length; i++) {
                                    var localDate = new Date(dates[i].value).toLocaleString("en-US", {
                                        localeMatcher: "best fit",
                                        timeZoneName: "short"
                                    });


                                    let formatteddate = this.getformattedDate(localDate);
                                    if (dates.length > 0) {
                                        this.dateVal = formatteddate;
                                    }

                                    let times = this.template.querySelectorAll('.Time');
                                    if (times.length > 0) {
                                        this.timeVal = times[i].value;
                                    }
                                    let dValues = this.dateVal.split('-');
                                    let tValues;
                                    if (times[i].value != undefined && times[i].value.includes(':')) {
                                        tValues = times[i].value.split(':');
                                    }
                                    else {
                                        var defaultval = 'No preference:No preference';
                                        tValues = defaultval.split(':');
                                    }

                                    if (times[i].value == undefined || tValues[0] == 'No preference') {
                                        tValues[0] = '00';
                                        tValues[1] = '00';
                                    } else {
                                        let timestamp = tValues[1].split(' ');
                                        tValues[1] = timestamp[0];
                                    }
                                    let meetingTime = {};

                                    meetingTime.MSD_CORE_Meeting_Date__c = formatteddate;
                                    meetingTime.MSD_CORE_Meeting_Request__c = result.data.Id;
                                    if (times[i].value == null || times[i].value == '') {
                                        meetingTime.MSD_CORE_TimeSlot__c = 'No preference';
                                    } else {
                                        meetingTime.MSD_CORE_TimeSlot__c = times[i].value;
                                    }

                                    meetingTime.MSD_CORE_Time_Slot__c = tValues[0] + ':' + tValues[1];
                                    meetingTimes.push(meetingTime);

                                }
                                if (result.data.Meeting_Times__r && result.data.Meeting_Times__r.length > 0) {

                                    meetingTimes.forEach(meetingTime => {
                                        meetingTime.Id = result.data.Meeting_Times__r[0].Id;
                                    });
                                }

                                createMeetingTimes({ request: JSON.stringify(meetingTimes) })
                                    .then(result => {

                                    })
                                    .catch(e => {
                                        this.showLoader = false;
                                        this.isSuccess = false;
                                        console.log('error' + JSON.stringify(e));
                                    }).finally(() => {
                                        //this.showResponse = false;
                                        //this.showLoader = true;
                                        console.log('Finally2');
                                    })

                                this.handleSaveTopics(this.meetingRequestId);
                                this.showLoader = false;
                                this.showResponse = false;
                                this.isSuccess = true;

                                if (!this.meetingRequestId)
                                    this.meetingRequestId = this.selectedmeetingrequestid;

                                this.dispatchEvent(new CustomEvent('closesuccess', {
                                    detail: {

                                        selectedmeetingid: this.meetingRequestId
                                    }
                                }));

                            })
                            .catch(error => {
                                this.showLoader = false;
                                this.isSuccess = false;
                                console.log('error' + JSON.stringify(error));
                            })
                            .finally(() => {
                                this.showLoader = false;
                                this.showResponse = false;
                                this.isSuccess = true;
                                console.log('Finally1');
                            })
                    }
                }
                else {
                    this.showLoader = false;
                    this.isSuccess = false;
                }
            }
            else {
                this.showLoader = false;
                this.isSuccess = false;
            }
        }
        else {
            this.showLoader = false;
            this.isSuccess = false;
           
        }

    }
    cancelClick() {
        this.fireDataLayerEvent('button', '', 'cancel', "Scheduled business review", 'Dashboard__c', '/dashboard', '');
        this.showResponse = false;
        this.isSuccess = false;
        this.dispatchEvent(new CustomEvent('closepopup'));
    }

    collapseAll() {
        this.isExpanded = false;
        this.isCollapsed = true;
    }

    expandAll() {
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

    handleTimeOption(event) {
        let toBeSelectedID = event.currentTarget.dataset.id
        let selectedValue = this.template.querySelector('[data-id="' + toBeSelectedID + '"]').value;
        let _tempList = [];
        this.templist.forEach(currentItem => {
            if (currentItem.drpid != toBeSelectedID) {
                _tempList.push(currentItem);
            } else {
                _tempList.push({ id: currentItem.id, value: currentItem.value, calval: currentItem.calval, drpid: currentItem.drpid, caltime: selectedValue });

            }
        });
        this.templist = [];
        this.templist = JSON.parse(JSON.stringify(_tempList));
    }

    handleTimeOptionClick(event) {
        this.dateDuplicate = false;
        let passParameterObj = { isShow: false }
        this.fireDataLayerEvent('time', '', 'time', "Scheduled business review", 'Dashboard__c', '/dashboard', '');
        this.template.querySelector('c-lightning-calendar').doCloseCalendar(passParameterObj);
    }

    getformattedDate(_Date) {

        let dt = new Date(_Date);
        let month = dt.getMonth() + 1;
        return dt.getFullYear() + '-' + month + '-' + dt.getDate();
    }

    ignoreCalendarClose(event) {
        console.log("Click Outside of Calendar")
        event.stopPropagation();
        return false;
    }


    handleValueChange(event) {
        const grouped = event.detail;
        this.selectedTopics = grouped;

        this.groupedValuesArray = Object.keys(grouped).map(topicType => {
            return {
                topicType,
                values: grouped[topicType]
            };
        });

        this.hasValues = this.groupedValuesArray.length > 0;

        // If no values selected, show error. Otherwise, hide it.
        this.isTopicsRequired = this.groupedValuesArray.length === 0;
    }

    handleBlur() {
        this.isTopicsRequired = this.groupedValuesArray.length === 0;
    }


    handleselecteddate(event) {
        let textBoxID = '[data-id="' + event.detail.sourceControl + '"]';
        let textObj = this.template.querySelector(textBoxID);

        if (this.isDateAllowed(event.detail.selectedDate)) {
            textObj.value = event.detail.selectedDate;
            this.setCalendarDateToTempList(event.detail.sourceControl, event.detail.selectedDate);
            this.isDateRequired = false;
        } else {
            this.isDateRequired = true;
        }
    }

    handleOptions() {
        let multiSelectPicklist = this.template.querySelector('c-m-s-d_-c-o-r-e_-multi-select-search');
        if (multiSelectPicklist) {
            multiSelectPicklist.options = this.optionslst;
        }
    }

    isDateAllowed(selectedDate) {
        let today = new Date();
        let date = new Date(selectedDate);
        if (date.getDate() === today.getDate() && date.getFullYear() === today.getFullYear() && date.getMonth() === today.getMonth()) {
            return false;
        } else {
            return true;
        }
    }
    setCalendarDateToTempList(sourceControl, selectedDate) {
        let _tempList = [];
        this.templist.forEach(currentItem => {
            if (currentItem.id != sourceControl) {
                _tempList.push(currentItem);
            } else {
                _tempList.push({ id: currentItem.id, value: currentItem.value, calval: selectedDate, drpid: currentItem.drpid, caltime: currentItem.caltime });

            }
        });
        this.templist = [];
        this.templist = _tempList;
    }

    showCalendar(event) {
        let top = this.setTopCordinate(event);
        this.fireDataLayerEvent('date', '', 'date', "Scheduled business review", 'Dashboard__c', '/dashboard', '');
        if (event.currentTarget.dataset.id.indexOf('inputbox') > -1) {
            this.sourceTextBox = event.currentTarget.dataset.id;
        } else {
            this.sourceTextBox = 'inputbox' + event.currentTarget.dataset.id;
        }

        this.isShow = this.isShow ? false : true;

        let caldate = '';
        this.templist.forEach(currentItem => {
            if (currentItem.id == this.sourceTextBox) {
                if (currentItem.calval != '' && currentItem.calval != null && currentItem.calval != undefined && currentItem.calval.length > 0) {
                    caldate = new Date(currentItem.calval);
                } else {
                    caldate = new Date();
                }
            }
        });

        let objparameter = { isShow: this.isShow, sourceTextBox: this.sourceTextBox, calday: caldate.getDate(), calmonth: caldate.getMonth(), calyear: caldate.getFullYear(), apicss: this.sourceTextBox.slice(-1), pagename: 'schedule' };
        this.template.querySelector('c-lightning-calendar').passcalenderparameter(objparameter);
        event.stopPropagation();
        return false;
    }
    setTopCordinate(eve) {
        let cordinate = 0;
        return cordinate;
    }

    get options() {
        return [
            { label: 'In-person', value: 'In-Person meeting' },
            { label: 'Virtual', value: 'Virtual meeting' },
        ];
    }

    // get timeoption() {
    //     return [
    //         { label: 'No preference', value: 'No preference' },
    //         { label: '09:00 AM - 10:00 AM', value: '09:00AM - 10:00AM' },
    //         { label: '10:00 AM - 11:00 AM', value: '10:00AM - 11:00AM' },
    //         { label: '11:00 AM - 12:00 PM', value: '11:00AM - 12:00PM' },
    //         { label: '12:00 PM - 01:00 PM', value: '12:00PM - 01:00PM' },
    //         { label: '01:00 PM - 02:00 PM', value: '01:00PM - 02:00PM' },
    //         { label: '02:00 PM - 03:00 PM', value: '02:00PM - 03:00PM' },
    //         { label: '03:00 PM - 04:00 PM', value: '03:00PM - 04:00PM' },
    //         { label: '04:00 PM - 05:00 PM', value: '04:00PM - 05:00PM' },
    //         { label: '05:00 PM - 06:00 PM', value: '05:00PM - 06:00PM' },
    //         { label: '06:00 PM - 07:00 PM', value: '06:00PM - 07:00PM' },
    //         { label: '07:00 PM - 08:00 PM', value: '07:00PM - 08:00PM' },
    //         { label: '08:00 PM - 09:00 PM', value: '08:00PM - 09:00PM' },
    //         { label: '09:00 PM - 10:00 PM', value: '09:00PM - 10:00PM' },
    //     ]
    // }

    get timeoption() {
        return [
            { label: 'No preference', value: 'No preference' },
            { label: '09:00 AM', value: '09:00AM - 10:00AM' },
            { label: '10:00 AM', value: '10:00AM - 11:00AM' },
            { label: '11:00 AM', value: '11:00AM - 12:00PM' },
            { label: '12:00 PM', value: '12:00PM - 01:00PM' },
            { label: '01:00 PM', value: '01:00PM - 02:00PM' },
            { label: '02:00 PM', value: '02:00PM - 03:00PM' },
            { label: '03:00 PM', value: '03:00PM - 04:00PM' },
            { label: '04:00 PM', value: '04:00PM - 05:00PM' },
            { label: '05:00 PM', value: '05:00PM - 06:00PM' },
            { label: '06:00 PM', value: '06:00PM - 07:00PM' },
            { label: '07:00 PM', value: '07:00PM - 08:00PM' },
            { label: '08:00 PM', value: '08:00PM - 09:00PM' },
            { label: '09:00 PM', value: '09:00PM - 10:00PM' },
        ]
    }

    get timezoneoption() {
        return [

            { label: 'EST', value: 'America/New_York' },
        ]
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

    handleTime() {

        var validdate = [];
        this.loadedMeetingTimes = true;
        let dates = this.template.querySelectorAll('.Date');
        let times = this.template.querySelectorAll('.Time');
        let datelst = [];
        for (let i = 0; i < dates.length; i++) {
            let formatteddate = '';
            if (dates[i] != undefined || dates[i] != null) {
                formatteddate = this.getformattedDate(dates[i].value);
            }

            if (formatteddate == null || formatteddate == '' || formatteddate == undefined || formatteddate == 'NaN-NaN-NaN') {
                if (times[i].value == null || times[i].value == '') {
                    times[i].value = 'No preference';
                }
                validdate = false;
                return validdate;
            } else {
                if (dates[i] && times[i]) {
                    let dValues = formatteddate.split('-');
                    let tValues;
                    if (times[i].value != undefined && times[i].value.includes(':')) {
                        tValues = times[i].value.split(':');
                    }
                    else {
                        var defaultval = 'No preference:No preference';
                        tValues = defaultval.split(':');
                    }

                    if (times[i].value == undefined || tValues[0] == 'No preference') {
                        tValues[0] = '00';
                        tValues[1] = '00';
                    } else {
                        let timestamp = tValues[1].split(' ');
                        tValues[1] = timestamp[0];
                        if (tValues[1] == '00PM') {
                            tValues[0] = tValues[0] + 12;
                            tValues[1] = '00';
                        }
                        if (tValues[1] == '00AM') {
                            tValues[1] = '00';
                        }
                    }

                    let dt = new Date(dValues[0], dValues[1], dValues[2], tValues[0], tValues[1], 0);
                    datelst.push(dt.toString());
                    validdate = true;
                }
            }
            // this.fireDataLayerEvent("date/time", "step_1", "Time (Optional)", 'form', 'schedule_1__c', '/schedule', this.catalogName, this.productName);
        }
        const unique = Array.from(new Set(datelst));
        if (datelst.length != unique.length) {
            this.dateDuplicate = true;
            //this.template.querySelector('c-custom-toast').showToast('error', 'Date and Time must be unique');
            validdate = false;
            return validdate;
        } else {
            this.dateDuplicate = false;
            validdate = true;
        }
        return validdate;
    }

    handleTimezone() {

    }

    handleSaveTopics(meetingRequestId) {
        let records = [];

        this.groupedValuesArray.forEach(item => {
            const topicType = item.topicType;
            const values = item.values;

            values.forEach(topicName => {
                records.push({
                    meetingTopicNameCFS: topicName,
                    meetingtopicTypeCFS: topicType
                });
            });
        });

        upsertCFSMeetingTopics({ requestId: meetingRequestId, topics: records })
            .then(() => {
            })
            .catch(error => {
                console.error('Error upserting topics:', error);
            });
    }

    handleCancelRequest() {
        if (!this.selectedmeetingrequestid) {
            console.error('Meeting Request ID not available');
            return;
        }

        this.showLoader = true;
        this.fireDataLayerEvent('button', '', 'cancel Request', "Scheduled business review", 'Dashboard__c', '/dashboard', '');

        updateStatusToClosed({ meetingRequestId: this.selectedmeetingrequestid })
            .then(() => {

                // this.dispatchEvent(new CustomEvent('closepopup'));
                this.dispatchEvent(new CustomEvent('closepopup', {
                    detail: {
                        cencelmeetingid: this.meetingRequestId
                    }
                }));
                this.showLoader = false;
                this.isSuccess = false;
            })
            .catch(error => {
            });
    }

    handleMeetingPreferenceChange(event) {
        this.value = event.detail.value; // Update selected value
        if (this.value == 'Virtual meeting') {
            this.fireDataLayerEvent('radio', '', 'virtual', "Scheduled business review", 'Dashboard__c', '/dashboard', '');
        } else {
            this.fireDataLayerEvent('radio', '', 'in-person', "Scheduled business review", 'Dashboard__c', '/dashboard', '');
        }
        this.isMeetingPreferenceRequired = false; // Hide error if anything is selected
    }

    handleSuccessPopupClose() {
        this.isSuccess = false;
    }

    handleCreatePopupClose() {
        this.showResponse = false;
        this.isSuccess = false;
        this.dispatchEvent(new CustomEvent('closepopup'));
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