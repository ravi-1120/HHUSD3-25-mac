import { LightningElement, track, api, wire } from 'lwc';
import { CurrentPageReference } from 'lightning/navigation';
import { NavigationMixin } from 'lightning/navigation';
import uId from '@salesforce/user/Id';
import USER_ID from "@salesforce/user/Id";
import CATALOG_FIELD from '@salesforce/schema/MSD_CORE_Library__c.MSD_CORE_Catalog__c';
import PAYOR_FIELD from '@salesforce/schema/MSD_CORE_Library__c.MSD_CORE_Payor__c';
import PRODUCTPAYOR_FIELD from '@salesforce/schema/MSD_CORE_Library__c.MSD_CORE_Product_Payor__c';
import ACTIVE from '@salesforce/schema/MSD_CORE_Library__c.MSD_CORE_Active__c';
import libObject from '@salesforce/schema/MSD_CORE_Library__c';
import { createRecord } from 'lightning/uiRecordApi';
import { loadStyle, loadScript } from 'lightning/platformResourceLoader';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';

import newlogo2 from '@salesforce/resourceUrl/like';
import newlogo3 from '@salesforce/resourceUrl/prescribeimg';
import newlogo4 from '@salesforce/resourceUrl/whitearrow';
import newlogo5 from '@salesforce/resourceUrl/whiteboxarrow';
import radiocss from '@salesforce/resourceUrl/radiocss';
import plus from '@salesforce/resourceUrl/plusicon';
import banner from '@salesforce/resourceUrl/banner';
import lightningcss from '@salesforce/resourceUrl/lightningcss';
import DateTimeJS from '@salesforce/resourceUrl/DateTimeJS';
import bannerimg from '@salesforce/resourceUrl/banner';
import callogo from '@salesforce/resourceUrl/calendargreen';
import boxarrow from '@salesforce/resourceUrl/boxarrow';
import rightarrow from '@salesforce/resourceUrl/browseimg';
import reqlogo from '@salesforce/resourceUrl/browse';
import personlogo from '@salesforce/resourceUrl/person';
import edit from '@salesforce/resourceUrl/Editicon';
import cancel from '@salesforce/resourceUrl/cancelicon';
import bookmark from '@salesforce/resourceUrl/bookmark';
import newlogo9 from '@salesforce/resourceUrl/bookmarkSelect';
import closeIcon from '@salesforce/resourceUrl/MFR_Crossicon';
import arrow from '@salesforce/resourceUrl/rightarrow2';
import crossmark from '@salesforce/resourceUrl/cross';

import createMeetRequest from '@salesforce/apex/MSD_CORE_ProductList.createMeetingRequest';
import createMeetingTimes from '@salesforce/apex/MSD_CORE_ProductList.createMeetingTimes';
import deleteMeetingTimes from '@salesforce/apex/MSD_CORE_ProductList.deleteMeetingTimes';
import getMeetingRequest from '@salesforce/apex/MSD_CORE_ProductList.getMeetingRequest';
import getmeetingtime from '@salesforce/apex/MSD_CORE_ProductList.getmeetingtime';
import getAppointmentDetails from '@salesforce/apex/MSD_CORE_ProductList.getAppointmentDetails';
import getCatalogs from '@salesforce/apex/MSD_CORE_ProductList.getCatalogs';
import getCatalogRecord from '@salesforce/apex/MSD_CORE_ProductList.getCatalogRecord';
import getSiteNameAndAPIName from '@salesforce/apex/MSD_CORE_MFRSitePageConfiguration.getSiteNameAndAPIName';
import getContactRole from '@salesforce/apex/MSD_CORE_ProductList.getContactRole';
import getPrimaryExecutive from '@salesforce/apex/MSD_CORE_ProductList.getPrimaryExecutive';
import getUserInfo from '@salesforce/apex/MSD_CORE_ProductList.getUserInfo';
import removeCatalogs from '@salesforce/apex/MSD_CORE_ProductList.removeCatalogs';

import defaultTimeZone from '@salesforce/label/c.defaulttimezone';
import time from '@salesforce/label/c.timezone';
import NavigateToDashboard from '@salesforce/label/c.NavigateToDashboard';      //Custom label for navigation to dashboard page
import NavigateToLibrary from '@salesforce/label/c.NavigateToLibrary';          //Custom label for navigation to library page
import mfrdomainurl from '@salesforce/label/c.MSD_CORE_Domain_URL';
import showproductsGenericNamewithBrand from '@salesforce/label/c.showproductsGenericNamewithBrand'; //Added by Sabari - To Show Generic Name with Brand

const months = ["January", "February", "March", "April", "May", "June", "July", "August", "September", "October", "November", "December"];
const higherlimit = 255;

export default class Scheduled extends NavigationMixin(LightningElement) {
    closeIconUrl = closeIcon;
    logo5 = banner;
    bookmarkSelect = newlogo9;
    @wire(CurrentPageReference)
    getStateParameters(currentPageReference) {
        if (currentPageReference) {
            this.urlStateParameters = currentPageReference.state;
            this.recId = this.urlStateParameters.recordId;
            this.meetingId = this.urlStateParameters.recordId;
        }
    }
    @track isSelected = false;
    currentPageReference = null;
    @api recId;
    @track cmsshowheader = false;
    @track meetingcard;
    @track library;
    @track setDefaultime;
    @track timezonetype;
    @track showLoader = false;
    value = '';
    @track hcplink;
    @track today;
    @track count = 0;
    @track count1 = 0;
    @track templist = [];
    @track addattlst = [];
    @track hideRemoveDate = true;
    @track hideRemoveAttendee = true;
    @track showResponse = false;
    @track meetingRequests = [];
    @track meetingRequestNumber;
    @track tod;
    @track datevalue;
    @track emailVal;
    @track startTime;
    @track dateVal;
    @track timeVal;
    @track catalogName;
    @track noTitle = false;
    @track catalofDescription;
    @track productname;
    @track catalogId1;
    @track ProductpayerID;
    @track datevalidation;
    @track meetingstartdate;
    @track meetingcompletiondate;
    @track meetingshareddate;
    @track meetingattendee;
    @track meetingPreference;
    @track requestId;
    @track requestcreateddate;
    @track requestcreatedtime;
    @track requestStatus;
    @track requestProgress;
    @track editflag;
    @track cancelflag;
    @track attendeeList = [];
    @track displaystatus;
    @track headerstatus = '';
    @track resolution;
    @track resolutionflag;
    @track pathpresentationFlag;
    @track meetingPreference;
    @track pathapprovedFlag = false;
    @track pathpendingFlag = false;
    @track pathclosedFlag = false;
    @track pathdefaultFlag = false;
    @track pathrejectedFlag = false;
    @track meetingRequestId;
    @track meetingId;
    @track mTimes = [];
    @track attendeeList = [];
    @track meetingUpdate = false;
    userId = uId;
    timezone = time;
    @track isRequestCancelled = false;
    @track prescribinginfo;
    @track medicationguide;
    @track patientInfo;
    @track instructionforuselabel;
    @track instructionforuselink;

    plusicon = plus;
    label = {
        NavigateToDashboard,
        NavigateToLibrary
    }
    @track productid;
    contactpageurl = mfrdomainurl + '/my-contacts';
    presinfo = bookmark;
    counttest = 0;
    catalogdata = [];
    loadedMeetingTimes = false;
    loadedAttendeeList = false;
    currentPageReference = null;
    urlStateParameters = null;
    sidearrow = arrow
    cross = crossmark;
    showBrandnamewithGenericName = false;

    cancelbtndis = false;
    sectiondisplay = false;
    appointmentData = [];
    calicon = callogo;
    hcpicon = boxarrow;
    righticon = rightarrow;
    reqicon = reqlogo;
    personicon = personlogo;
    editicon = edit;
    cancelicon = cancel;
    pdfdownloadlink;
    pendigtime = false
    timedisplay;
    @track timeslots = [];
    dateDuplicate = false;
    @track isNLB;

    @track isViewUponRequest = true;              //For View Upon Request

    bool = false;
    requestobj = [];

    footer = false;
    scrollcount;
    showAttendees = true;

    dissablebtn = false;
    // bannerimage = Bannerimg;

    isShow = false;
    sourceTextBox;
    shortDescription;
    isReadMore = false;
    get backgroundStyle() {
        return `background-image:url(${bannerimg})`;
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


    bookmarklogo = newlogo2;
    logo2 = newlogo3;
    logo3 = newlogo4;
    logo4 = newlogo5;
    @api productName;
    @api productLabel;
    @api productDescription;
    @api genericname;
    @api dosage;
    navigatelibrarydetail;
    navigatelibrarydetailname;
    navigatelibrary;
    navigatelibraryname;
    navigatedashboard;
    navigatedashboardname;
    navigateproduct;
    navigateproductname;
    todaysDate;
    @track selectedStep = 'Step1';
    @track catalogID;
    _handler;
    @track contactrole = '';

    selectStep1() {
        this.selectedStep = 'Step1';
    }

    selectStep2() {
        this.selectedStep = 'Step2';
    }

    selectStep3() {
        this.selectedStep = 'Step3';
    }

    selectStep4() {
        this.selectedStep = 'Step4';
    }

    get iconGroupClass() {
        return this.isSelected ? 'slds-input__icon-group rotated' : 'slds-input__icon-group';
    }


    get timeoption() {
        return [
            { label: 'No preference', value: 'No preference' },
            { label: '09:00 AM - 10:00 AM', value: '09:00AM - 10:00AM' },
            { label: '10:00 AM - 11:00 AM', value: '10:00AM - 11:00AM' },
            { label: '11:00 AM - 12:00 PM', value: '11:00AM - 12:00PM' },
            { label: '12:00 PM - 01:00 PM', value: '12:00PM - 01:00PM' },
            { label: '01:00 PM - 02:00 PM', value: '01:00PM - 02:00PM' },
            { label: '02:00 PM - 03:00 PM', value: '02:00PM - 03:00PM' },
            { label: '03:00 PM - 04:00 PM', value: '03:00PM - 04:00PM' },
            { label: '04:00 PM - 05:00 PM', value: '04:00PM - 05:00PM' },
            { label: '05:00 PM - 06:00 PM', value: '05:00PM - 06:00PM' },
            { label: '06:00 PM - 07:00 PM', value: '06:00PM - 07:00PM' },
            { label: '07:00 PM - 08:00 PM', value: '07:00PM - 08:00PM' },
            { label: '08:00 PM - 09:00 PM', value: '08:00PM - 09:00PM' },
            { label: '09:00 PM - 10:00 PM', value: '09:00PM - 10:00PM' },
        ]
    }


    get options() {
        return [
            { label: 'Virtual', value: 'Virtual meeting' },
            { label: 'In-person', value: 'In-Person meeting' },
        ];
    }

    @wire(getContactRole, { userId: USER_ID })
    wiredgetContactRole(value) {
        const { data, error } = value;
        if (data) {
            console.log({ data });
            this.contactrole = data;
        }
        if (error) {
            console.log({ error });
        }
    }

    handleGA() {
        this.fireDataLayerEvent("link", 'step_0', "contact merck", "registration_flow", 'mycontacts', '/my-contacts', 'account management', 'registration');
    }

    handleclickevent(event) {
        var msg = event.target.dataset.name;
        this.fireDataClickEvent("top_nav_breadcrumb", '', msg, "navigation", 'viewschedule__c', '/library/viewschedule', '');
    }

    // Get Time Value
    getmeetingtimevalue() {

        getmeetingtime({ appointmentID: this.recId })
            .then(result => {
                this.timedisplay = result;
                this.timeslots = [];
                for (let i = 0; i < this.timedisplay.length; i++) {
                    let tmslot = {};

                    tmslot.MSD_CORE_Meeting_Date__c = this.timedisplay[i].meetingdate;
                    let tsl = this.timedisplay[i].timeslot;
                    let tsl1 = tsl.replaceAll('AM', ' AM');
                    let tsl2 = tsl1.replaceAll('PM', ' PM');
                    tmslot.MSD_CORE_TimeSlot__c = tsl2;
                    this.timeslots.push(tmslot);
                }
            })
            .catch(error => {
                console.log({ error });
            })
    }

    connectedCallback() {
        this.isViewUponRequest = true;
        document.addEventListener('click', this._handler = this.closeCalendar.bind(this));
        this.load();
        this.getlibrarydetailnames();
        this.getlibrarynames();
        this.getproductnames();
        this.getdashboardnames();

        setTimeout(() => {
            var bodydiv = this.template.querySelector(".container");
            var bb = bodydiv.scrollHeight;
            var getdiv = this.template.querySelector(".mfrsf");
            var distanceToTop = getdiv.getBoundingClientRect().top;
            var scrolldiv = distanceToTop - bb;
            this.dispatchEvent(new CustomEvent('getdetailsdata', { bubbles: true, detail: scrolldiv }));
        }, 3000);

        sessionStorage.setItem("SelectedValue", false);

    }
    getlibrarydetailnames() {
        getSiteNameAndAPIName({ pageName: 'Librarydetail' })
            .then((result) => {
                this.navigatelibrarydetail = result.siteAPIName;
                this.navigatelibrarydetailname = result.siteName;
            })
            .catch((error) => {
                console.log(' User Calling Error' + JSON.stringify(error));
                this.error = error;
            });
    }

    getproductnames() {
        getSiteNameAndAPIName({ pageName: 'ProductList' })
            .then((result) => {
                this.navigateproduct = result.siteAPIName;
                this.navigateproductname = result.siteName;
            })
            .catch((error) => {
                console.log(' User Calling Error' + JSON.stringify(error));
                this.error = error;
            });
    }

    getlibrarynames() {
        getSiteNameAndAPIName({ pageName: 'Library' })
            .then((result) => {
                this.navigatelibrary = result.siteAPIName;
                this.navigatelibraryname = result.siteName;
            })
            .catch((error) => {
                console.log(' User Calling Error' + JSON.stringify(error));
                this.error = error;
            });
    }

    getdashboardnames() {
        getSiteNameAndAPIName({ pageName: 'Dashboard' })
            .then((result) => {
                this.navigatedashboard = result.siteAPIName;
                this.navigatedashboardname = result.siteName;
            })
            .catch((error) => {
                console.log(' User Calling Error' + JSON.stringify(error));
                this.error = error;
            });
    }

    load() {
        this.headerstatus = '';
        this.editflag = false;
        this.cancelflag = false;
        this.pathpresentationFlag = false;
        this.pathapprovedFlag = false;
        this.pathpendingFlag = false;
        this.pathclosedFlag = false;
        this.pathdefaultFlag = true;
        this.sectiondisplay = false;

        var today = new Date();
        this.todaysDate = today.toISOString().substring(0, 10);

        this.datevalidation = false;

        //call the apex controller to get the details for the Catalog
        var d = new Date();
        this.templist.push({ id: 'inputbox' + this.count, value: this.count, calval: '', drpid: 'dropdown' + this.count, caltime: '' });

        this.addattlst.push(this.count1);
        //Get Appointment Details

        this.getmeetingtimevalue();
        this.onloadcall();

        getAppointmentDetails({ appointmentID: this.recId }).then(result => {
            this.appointmentData = result;
            this.productid = result[0].MSD_CORE_Product_Payor__c;
            if (result[0].MSD_CORE_Resource__r && result[0].MSD_CORE_Resource__r.MSD_CORE_Resource_Title__c) {
                this.catalogName = result[0].MSD_CORE_Resource__r.MSD_CORE_Resource_Title__c;
                if (result[0].MSD_CORE_Product_Payor__r.MSD_CORE_Remove_Title_Description__c) {
                    this.noTitle = true;
                }
            }

            if (result[0].MSD_CORE_Resource__r && result[0].MSD_CORE_Resource__r.Id) {
                //Call to get the Library information//
                this.catalogId1 = result[0].MSD_CORE_Resource__r.Id;
                getCatalogRecord({ recId: this.catalogId1, userId: USER_ID })
                    .then(result => {
                        if (result) {
                            if (result.MSD_CORE_Delivery_Framework__c == 'View upon Request') {
                                this.isViewUponRequest = false;
                            }
                            if (result.MSD_CORE_Leave_Behind__c == 'No Leave Behind') {
                                this.isNLB = true;

                            }
                            if (result.MSD_CORE_Content_Type__c == 'Coming Soon') {
                                this.cmsshowheader = true;
                                this.meetingcard = 'noaroundpad';
                            } else {
                                this.meetingcard = 'multiplerow';
                            }
                            this.library = result.Libraries__r;
                        }
                    }).catch(error => {
                        console.log('Inside Error');
                        this.error = error;
                    });
                //end of lib information
            }

            if (result[0].MSD_CORE_Product_Payor__r && result[0].MSD_CORE_Product_Payor__r.Name) {
                this.productname = result[0].MSD_CORE_Product_Payor__r.Name;
            }

            const isMobile = screen.width < 768;
            const isBridion = this.productname?.toLowerCase().includes('bridion');

            if (result[0].MSD_CORE_Resource__r) {
                this.catalofDescription = result[0].MSD_CORE_Resource__r.MSD_CORE_Description__c;

                if (isBridion) {
                    // Bridion-specific handling
                    this.shortDescription = isMobile
                        ? result[0].MSD_CORE_Resource__r.MSD_CORE_Short_Description_Mobile__c || ''
                        : result[0].MSD_CORE_Resource__r.MSD_CORE_Short_Description_Desktop__c || '';
                    this.shortDescription = this.shortDescription.trim();
                    this.isReadMore = this.shortDescription !== '';
                } else {
                    // Default behavior for non-Bridion
                    const desc = result[0].MSD_CORE_Resource__r.MSD_CORE_Description__c;
                    this.shortDescription = (desc != null && desc !== '')
                        ? desc.length > higherlimit
                            ? this.doSubstring(desc, 0, higherlimit)
                            : desc
                        : '';
                    this.isReadMore = (desc != null && desc !== '')
                        ? (result[0].MSD_CORE_Resource__r.MSD_CORE_Show_Read_More__c === true && desc.length > higherlimit)
                        : false;
                }
            } else {
                this.shortDescription = '';
                this.isReadMore = false;
            }

            this.prescribinginfo = result[0].MSD_CORE_Product_Payor__r.MSD_CORE_Prescribing_Information__c;
            this.medicationguide = result[0].MSD_CORE_Product_Payor__r.MSD_CORE_Medication_Guide__c;
            this.patientInfo = result[0].MSD_CORE_Product_Payor__r.MSD_CORE_Patient_information__c;
            this.instructionforuselabel = result[0].MSD_CORE_Product_Payor__r.MSD_CORE_Instructions_For_Use_Label__c;
            this.instructionforuselink = result[0].MSD_CORE_Product_Payor__r.MSD_CORE_Instructions_For_Use_Link__c;

            this.hcplink = result[0].MSD_CORE_Product_Payor__r.MSD_CORE_HCP_site__c;

            if (result[0].MSD_CORE_Product_Payor__c) {
                if (result[0].MSD_CORE_Product_Payor__r.MSD_CORE_Product_Description__c)
                    this.MSD_CORE_productDescription = result[0].MSD_CORE_Product_Payor__r.MSD_CORE_Product_Description__c;
            }

            if (result[0].MSD_CORE_Product_Payor__r.Name)
                this.productName = result[0].MSD_CORE_Product_Payor__r.Name;
            if (result[0].MSD_CORE_Product_Payor__r.MSD_CORE_Product_Labeling__c)
                this.productLabel = result[0].MSD_CORE_Product_Payor__r.MSD_CORE_Product_Labeling__c;

            if (result[0].MSD_CORE_Product_Payor__r.MSD_CORE_Generic_Name__c)
                this.genericname = result[0].MSD_CORE_Product_Payor__r.MSD_CORE_Generic_Name__c;

            if (result[0].MSD_CORE_Product_Payor__r.MSD_CORE_Dosage_Form_and_Strength__c)
                this.dosage = result[0].MSD_CORE_Product_Payor__r.MSD_CORE_Dosage_Form_and_Strength__c;

            if (result[0].Start_DateTime_vod__c)
                this.meetingstartdate = result[0].Start_DateTime_vod__c;
            this.isRequestCancelled = true;
            if (result[0].MSD_CORE_Completion_Date__c)
                this.meetingcompletiondate = result[0].MSD_CORE_Completion_Date__c;
            if (result[0].MSD_CORE_Shared_Date__c)
                this.meetingshareddate = result[0].MSD_CORE_Shared_Date__c;

            if (result[0].MSD_CORE_attendee__c)
                this.meetingattendee = result[0].MSD_CORE_attendee__c;
            if (result[0].MSD_CORE_attendee__c) {
                let emaillet = result[0].MSD_CORE_attendee__c.split(',');
                for (let i = 0; i < emaillet.length; i++) {
                    let emailval = emaillet[i];
                    let emailname = emailval.substring(0, emailval.lastIndexOf("@"));
                    let domain = emailval.substring(emailval.lastIndexOf("@") + 1);
                    let newemailname = emailname.length > 8 ? (emailname.substring(0, 8) + '....' + '@' + domain) : (emailname + '@' + domain);

                    this.attendeeList.push(newemailname);
                }
            }

            if (result[0].MSD_CORE_Meeting_preference__c)
                this.meetingPreference = result[0].MSD_CORE_Meeting_preference__c;
            if (result[0].Name)
                this.requestId = result[0].Name;
            if (result[0].CreatedDate) {
                this.requestcreateddate = result[0].CreatedDate;
            }
            if (result[0].MSD_CORE_Status__c)
                this.requestStatus = result[0].MSD_CORE_Status__c;
            if (result[0].MSD_CORE_Request_Progress__c)
                this.requestProgress = result[0].MSD_CORE_Request_Progress__c;
            if (result[0].MSD_CORE_Request_Resolution__c) {
                this.resolution = result[0].MSD_CORE_Request_Resolution__c;
            }

            this.fireOnLoadEvent();

        }
        ).catch(error => {
            console.log({ error });
            this.error = error;
        });
    }

    @api
    hidefooter(detaildata) {
        if (detaildata == 'true') {
            this.footer = true;
        } else {
            this.footer = false;
        }
    }

    @api
    showHideFooter(pageOffset) {
        let elem = this.template.querySelector('c-mfr_-safety');
        let hideFooterOffset = 0;
        if (elem) {
            hideFooterOffset = elem.offsetTop - window.innerHeight + 100;
            hideFooterOffset = (hideFooterOffset > 0) ? hideFooterOffset : 0;
        }

        this.footer = pageOffset > hideFooterOffset;
    }

    getTime(date) {
        let d = new Date(date);
        let time = d.toLocaleTimeString('en-US', { timeZone: this.defaultTimeZone });
        let AMPM = time.substring(time.length - 2, time.length);
        let tempTime = time.substring(0, 5);
        return tempTime + ' ' + AMPM;

    }
    get setStatusHeader() {
        if (this.requestStatus == 'Approved') {
            this.headerstatus = 'Scheduled';
        }
        else if (this.requestStatus == 'Pending') {
            this.headerstatus = 'Pending';
            this.pendigtime = true;
        }
        else if (this.requestStatus == 'Rejected') {
            this.headerstatus = 'Rejected';
        }
        else if (this.requestStatus == 'Closed') {
            this.headerstatus = 'Closed';
        }
    }


    progressStatus() {
        if (this.isViewUponRequest == true) {
            if (this.requestProgress == 'Appointment Scheduled') {
                this.pathapprovedFlag = true;
                this.pathpendingFlag = false;
                this.pathclosedFlag = false;
                this.pathdefaultFlag = false;
                this.pathpresentationFlag = false;
                this.pathrejectedFlag = false;
            }
            else if (this.requestProgress == 'Request Submitted') {
                this.pathapprovedFlag = false;
                this.pathpendingFlag = true;
                this.pathclosedFlag = false;
                this.pathdefaultFlag = false;
                this.pathpresentationFlag = false;
                this.pathrejectedFlag = false;
            }
            else if (this.requestProgress == 'Presentation Attended') {
                this.pathapprovedFlag = false;
                this.pathpendingFlag = false;
                this.pathclosedFlag = false;
                this.pathdefaultFlag = false;
                this.pathpresentationFlag = true;
                this.pathrejectedFlag = false;
            }
            else if (this.requestProgress == 'Received post-presentation materials') {
                this.pathapprovedFlag = false;
                this.pathpendingFlag = false;
                this.pathclosedFlag = true;
                this.pathdefaultFlag = false;
                this.pathpresentationFlag = false;
                this.pathrejectedFlag = false;
            }
            else {
                this.pathapprovedFlag = false;
                this.pathpendingFlag = true;
                this.pathclosedFlag = false;
                this.pathdefaultFlag = false;
                this.pathpresentationFlag = false;
                this.pathrejectedFlag = false;
            }
        } else {
            if (this.requestProgress == 'Resource received') {
                this.pathapprovedFlag = false;
                this.pathpendingFlag = false;
                this.pathclosedFlag = true;
                this.pathdefaultFlag = false;
                this.pathpresentationFlag = false;
                this.pathrejectedFlag = false;
            } else {
                this.pathapprovedFlag = false;
                this.pathpendingFlag = true;
                this.pathclosedFlag = false;
                this.pathdefaultFlag = false;
                this.pathpresentationFlag = false;
                this.pathrejectedFlag = false;
            }
        }

    }

    get setStatusCSS() {
        this.resolutionflag = false;
        if (this.requestStatus) {
            if ((this.requestStatus == 'Approved') && (this.requestProgress == 'Received post-presentation materials')) {
                this.displaystatus = 'Scheduled';
                this.cancelflag = false;
                this.editflag = false;
                this.progressStatus();

                return 'schedule-appointment__Scheduled-Approved';
            }
            else if (this.requestStatus == 'Approved') {
                this.displaystatus = 'Scheduled';
                this.cancelflag = true;

                // For Disabling Cancel Request Button
                if (this.appointmentData[0].Start_DateTime_vod__c) {
                    const todaydate = new Date();
                    const startdate = new Date(this.appointmentData[0].Start_DateTime_vod__c);
                    if (startdate < todaydate && this.appointmentData[0].MSD_CORE_Status__c == 'Approved') {
                        this.dissablebtn = true;
                    } else {
                        this.dissablebtn = false;
                    }
                }

                this.editflag = false;
                this.progressStatus();

                return 'schedule-appointment__Scheduled-Approved';
            }
            else if (this.requestStatus == 'Pending') {
                this.selectStep1();
                this.cancelflag = true;

                // For Disabling Cancel Request Button
                if (this.appointmentData[0].Start_DateTime_vod__c) {
                    const todaydate = new Date();
                    const startdate = new Date(this.appointmentData[0].Start_DateTime_vod__c);
                    if (startdate < todaydate && this.appointmentData[0].MSD_CORE_Status__c == 'Approved') {
                        this.dissablebtn = true;
                    } else {
                        this.dissablebtn = false;
                    }
                }


                if (this.isViewUponRequest) {
                    this.editflag = true;
                }
                else {
                    this.editflag = false;
                }
                this.displaystatus = 'Pending';
                this.progressStatus();

                return 'schedule-appointment__Scheduled-Pending';
            }
            else if (this.requestStatus == 'Rejected') {
                this.cancelflag = false;
                this.editflag = false;
                this.displaystatus = 'Rejected';
                this.resolutionflag = true;
                this.progressStatus();

                return 'schedule-appointment__Scheduled-Rejected';
            }
            else if (this.requestStatus == 'Closed' && this.resolution == 'Resolved') {
                this.displaystatus = 'Closed';
                this.resolutionflag = true;
                this.cancelflag = false;
                this.editflag = false;
                this.progressStatus();

                return 'schedule-appointment__Scheduled-Rejected';
            }
            else if (this.requestStatus == 'Closed' && this.resolution == 'Request cancelled') {
                this.displaystatus = 'Closed';
                this.resolutionflag = true;
                this.cancelflag = false;
                this.editflag = false;
                this.progressStatus();
                this.isRequestCancelled = true;
                return 'schedule-appointment__Scheduled-Rejected';
            }
            else {
                this.displaystatus = 'Closed';
                this.resolutionflag = true;
                this.cancelflag = false;
                this.editflag = false;
                this.isRequestCancelled = false;
                this.progressStatus();
                return 'schedule-appointment__Scheduled-Rejected';
            }
        }
    }

    backbutton(event) {

        var tabname = '';
        if (this.headerstatus == 'Scheduled') {
            tabname = 'Appointment';
        } else if (this.headerstatus == 'Pending') {
            tabname = 'Request';
        } else if (this.headerstatus == 'Closed') {
            tabname = 'Closed';
        }

        var navigateurl = this.navigatelibrarydetail + '?recordId=';
        navigateurl += this.productid;
        if (tabname != '') {
            navigateurl += '&tab=' + tabname;
        }

        this.fireDataClickEvent("top_nav_breadcrumb", '', event.target.dataset.name, "navigation", 'viewschedule__c', navigateurl, '');
        window.location.replace(navigateurl);
    }
    populateAppointments() {
        if (this.sectiondisplay && this.mTimes && !(this.loadedMeetingTimes)) {
            let dates = this.template.querySelectorAll('.Date');
            let times = this.template.querySelectorAll('.Time');
            for (let i = 0; i < this.mTimes.length; i++) {
                if (dates) {
                    let dt = new Date(this.mTimes[i].MSD_CORE_Meeting_Date__c);
                    dates[i].value = months[dt.getMonth()] + ' ' + dt.getDate() + ', ' + dt.getFullYear();
                }
                if (times) {
                    times[i].value = this.mTimes[i].MSD_CORE_TimeSlot__c;
                }
            }
        }
    }

    renderedCallback() {
        /* Added by Sabari - For Keytruda Launch */
        let brandswithGenericName = showproductsGenericNamewithBrand.split(',');
        if (brandswithGenericName.includes(this.productLabel)) {
            this.showBrandnamewithGenericName = true;
        }

        if (this.sectiondisplay && this.attendeeList && !(this.loadedAttendeeList)) {
            let attendees = this.attendeeList;

            let emailAddress = this.template.querySelectorAll('lightning-input[data-id="attendee"]');
            for (let i = 0; i < attendees.length; i++) {
                emailAddress[i].value = attendees[i];
            }
            this.loadedAttendeeList = true;
        }

        if (this.attendeeList.length > 0) {
            this.showAttendees = true;
        } else {
            this.showAttendees = false;
        }

        Promise.all([
            loadStyle(this, lightningcss),
            loadScript(this, DateTimeJS),
        ]).then(() => {
            console.log('Files loaded');
        })
            .catch(error => {
                console.log(error.body.message);
            });
        Promise.all([
            loadStyle(this, radiocss)
        ]).then(() => {
        })
            .catch(error => {
                console.log(error.body.message);
            });

        if (this.templist.length === 1 && this.templist.length > 0) {
            this.hideRemoveDate = true;
        } else {
            this.hideRemoveDate = false;
        }


        if (this.attendeeList.length === 1 && this.attendeeList.length > 0) {
            this.hideRemoveAttendee = true;
        } else {
            this.hideRemoveAttendee = false;
        }

        /* Added by Sabari to add the new line in Catalog description */
        let finddescelement = this.template.querySelector('.updatedesc');
        if (finddescelement) {
            const datavalue = finddescelement.getAttribute("data-value");
            finddescelement.innerHTML = datavalue;
        }

        if (this.catalofDescription) {
            const jobvalueparts = this.catalofDescription.split(/<br>\s*<br>/);
            if (jobvalueparts.length >= 2) {
                const jobid = jobvalueparts[jobvalueparts.length - 1].trim();
                if (jobid !== "") {
                    let subelement = this.template.querySelector('.jobid');
                    if (subelement) {
                        subelement.innerHTML = '<br>' + jobid;
                    }
                }
            }
        }
    }

    handleDateTime(event) {
        this.dateDuplicate = false;
    }

    catalogList() {
        getCatalogs({ prodId: this.recId, userId: USER_ID })
            .then(result => {
                this.catalogdata = result;
                let record = result;
                this.products = record.map(row => ({
                    ...row,
                    isViewInMeeting: row.MSD_CORE_Delivery_Framework__c === 'View in Meeting',
                    isViewImmediately: row.MSD_CORE_Delivery_Framework__c === 'View Immediately',
                    isViewUponRequest: row.MSD_CORE_Delivery_Framework__c === 'View upon Request',
                }));

                this.error = undefined;
                this.productName = result[0].MSD_CORE_Product_Payor__r.Name;
                this.productLabel = result[0].MSD_CORE_Product_Payor__r.MSD_CORE_Product_Labeling__c;

                this.productDescription = result[0].MSD_CORE_Product_Payor__r.MSD_CORE_Product_Description__c;
                this.genericname = result[0].MSD_CORE_Product_Payor__r.MSD_CORE_Generic_Name__c;
                this.dosage = result[0].MSD_CORE_Product_Payor__r.MSD_CORE_Dosage_Form_and_Strength__c;
                this.aboutProduct = result[0].MSD_CORE_Product_Payor__r.MSD_CORE_Information_About_Product__c;
                this.hcplink = result.MSD_CORE_Product_Payor__r.MSD_CORE_HCP_site__c;
                this.prescribinginfo = result.MSD_CORE_Product_Payor__r.MSD_CORE_Prescribing_Information__c;
                this.medicationguide = result.MSD_CORE_Product_Payor__r.MSD_CORE_Medication_Guide__c;
                this.patientInfo = result[0].MSD_CORE_Product_Payor__r.MSD_CORE_Patient_information__c;
                this.instructionforuselabel = result[0].MSD_CORE_Product_Payor__r.MSD_CORE_Instructions_For_Use_Label__c;
                this.instructionforuselink = result[0].MSD_CORE_Product_Payor__r.MSD_CORE_Instructions_For_Use_Link__c;

                this.showRecordsDetailsLabel(this.products);
                this.displayRecordPerPage(this.page);
            })
            .catch(error => {
                this.error = error;
            });
    }
    handleVisitUrl(event) {
        var linkId = event.currentTarget.dataset.id;
        if (this.products.length > 0) {
            this.products.forEach(ele => {
                if (ele.Id == linkId) {
                    window.open(ele.MSD_CORE_HCP_site__c, '__blank');
                }
            });
        }

    }
    addnewdate(event) {

        try {
            this.isShow = false;
            this.bool = true;
            let dates = this.template.querySelectorAll('.Date');
            let allowDate = true;
            var d = new Date();
            dates.forEach(e => {
                if (allowDate) {
                    if (!e.value) {
                        allowDate = false;
                        this.template.querySelector('c-custom-toast').showToast('error', 'Date cannot be empty');
                    }
                }
            });
            if (this.templist.length >= 3) {
                this.template.querySelector('c-custom-toast').showToast('error', 'Maximum 3 appointment times allowed');
            }
            if (allowDate && this.templist.length < 3 && (!this.dateDuplicate)) {
                this.count += 1;
                this.templist.push({ id: 'inputbox' + this.count, value: this.count, calval: '', drpid: 'dropdown' + this.count, caltime: '' });
            }
        }
        catch (error) {
            console.log('error' + JSON.stringify(error));
        }
        this.fireDataLayerEvent('button', 'step_1_edit', 'add date', 'form', 'viewschedule__c', '/library/viewschedule', this.catalogName, this.productName); //RT-N-1053
    }

    addnewatte() {
        this.loadedAttendeeList = true;
        let validationsList = this.handlerEmailValidation();

        if (!validationsList.includes(false)) {
            if (this.attendeeList.length <= 3) {
                this.count1 += 1;
                this.attendeeList.push('');
            } else {
                this.template.querySelector('c-custom-toast').showToast('error', 'only 4 attendees are allowed');
            }
        }
        this.fireDataLayerEvent('button', 'step_3_edit', 'add attendee', 'form', 'viewschedule__c', '/library/viewschedule', this.catalogName, this.productName); //RT Analytics bug
    }

    removedate(event) {
        let tobeDeletedID = event.currentTarget.dataset.id
        this.loadedMeetingTimes = true;
        var indx = event.target.dataset.value;
        this.removeDatafromTempList(tobeDeletedID);
        this.fireDataLayerEvent('date/time', 'step_1_edit', 'date/time Removed', 'form', 'viewschedule__c', '/library/viewschedule', this.catalogName, this.productName); //RT-N-1053
    }

    removeDatafromTempList(_tobeDeletedID) {
        let _tempList = [];
        this.templist.forEach(currentItem => {
            if (currentItem.id != _tobeDeletedID) {
                _tempList.push(currentItem);
            }
        });
        this.templist = [];
        this.templist = JSON.parse(JSON.stringify(_tempList));
        this.resetTempList();
    }

    resetTempList() {
        let _itemList = [];
        let ctr = 0;
        this.templist.forEach(currentItem => {
            _itemList.push({ id: 'inputbox' + ctr, value: ctr, calval: currentItem.calval, drpid: 'dropdown' + ctr, caltime: currentItem.caltime });
            ctr++;
        });
        this.count = ctr - 1;
        this.templist = [];
        this.templist = JSON.parse(JSON.stringify(_itemList));
    }

    removefield(event) {
        this.loadedAttendeeList = true;
        var indx = event.target.dataset.value;
        if (this.attendeeList.length > 1) {
            this.attendeeList.splice(indx, 1);
        }

        this.fireDataLayerEvent('button', 'step_3_edit', 'attendee removed', 'form', 'viewschedule__c', '/library/viewschedule', this.catalogName, this.productName); //RT GA bug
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
                    times[i].value = 'No preference:No preference';
                }
                this.template.querySelector('c-custom-toast').showToast('error', 'Date cannot be empty');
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
        }
        const unique = Array.from(new Set(datelst));
        if (datelst.length != unique.length) {
            this.dateDuplicate = true;
            this.template.querySelector('c-custom-toast').showToast('error', 'Date and Time must be unique');
            validdate = false;
            return validdate;
        } else {
            this.dateDuplicate = false;
            validdate = true;
        }
        return validdate;
    }

    handlerEmailValidation() {
        let validations = [];
        var flag = true;
        const emailRegex = /^(([^<>()\[\]\\.,;:\s@"]+(\.[^<>()\[\]\\.,;:\s@"]+)*)|(".+"))@((\[[0-9]{1,3}\.[0-9]{1,3}\.[0-9]{1,3}\.[0-9]{1,3}])|(([a-zA-Z\-0-9]+\.)+[a-zA-Z]{2,}))$/;
        let emails = this.template.querySelectorAll('lightning-input[data-id="attendee"]');
        var emaillist = [];

        emails.forEach(currentItem => {

            let emailAddress = currentItem.value;
            var emailVal = emailAddress;
            flag = true;

            // To check Email is Null or Not
            if (emailVal != null || emailVal != '') {

                if (emailAddress) {
                    if (emailVal.match(emailRegex)) {
                        emaillist.push(emailVal);
                        validations.push(flag);
                    } else {
                        flag = false;
                        currentItem.focus();
                        validations.push(flag);
                        this.template.querySelector('c-custom-toast').showToast('error', 'Invalid e-mail');

                    }
                } else {
                    emaillist.push(emailVal);
                    validations.push(true);
                }

            } else if (emailVal = "") {
                emaillist.push(emailVal);
                validations.push(true);
            } else {
                this.template.querySelector('c-custom-toast').showToast('error', 'Please Enter Email Address');
            }
        })
        //For Duplicate EMail Validation

        function getUnique(array) {
            var uniqueArray = [];

            // Loop through array values
            for (var value of array) {
                if (uniqueArray.indexOf(value) === -1) {
                    uniqueArray.push(value);
                }
            }
            return uniqueArray;
        }

        var uniqueNames = getUnique(emaillist);

        if (uniqueNames.length != emaillist.length) {
            flag = false;
            validations.push(flag);
            this.template.querySelector('c-custom-toast').showToast('error', 'Duplicate Email Found!');
        } else {
            flag = true;
            validations.push(flag);
        }

        //
        return validations;
    }

    showToast(theTitle, theMessage, theVariant) {
        const event = new ShowToastEvent({
            title: theTitle,
            message: theMessage,
            variant: theVariant
        });

        this.dispatchEvent(event);
    }

    handleSubmit() {
        let dates = this.template.querySelectorAll('.Date');
        let times = this.template.querySelectorAll('.Time');
        let meetingPreference = this.template.querySelectorAll('.radiobtncls');
        let meetingPreferenceValidation = true;
        meetingPreference.forEach(e => {
            if (meetingPreferenceValidation) {
                if (e.value) {
                    meetingPreferenceValidation = false;
                }
            }
        });

        if (meetingPreferenceValidation) {

        }

        var valid = this.handleTime();

        if (valid) {
            if (dates.length > 0 && dates[0].value != null && dates[0].value != undefined && dates[0].value != '' && times.length > 0 && times[0].value != null && times[0].value != undefined && times[0].value != '') {
                if (!meetingPreferenceValidation) {

                    let response = this.handlerEmailValidation();
                    if (!response.includes(false) && !this.dateDuplicate) {
                        let MeetingRequest = {};
                        let emailAddress = this.template.querySelectorAll('lightning-input[data-id="attendee"]');

                        emailAddress.forEach(item => {
                            if (item.value) {
                                this.emailVal = this.emailVal ? this.emailVal + ',' + item.value : item.value;
                            }
                        });
                        MeetingRequest.MSD_CORE_Status__c = 'Pending';
                        MeetingRequest.MSD_CORE_Meeting_preference__c = this.template.querySelector('.radiobtncls').value;
                        MeetingRequest.MSD_CORE_attendee__c = this.emailVal ? this.emailVal : '';
                        if (this.ProductpayerID) {
                            MeetingRequest.MSD_CORE_Product_Payor__c = this.ProductpayerID;
                        }
                        if (this.meetingId) {
                            MeetingRequest.Id = this.meetingId;
                        }
                        if (this.userId) {
                            MeetingRequest.MSD_CORE_Payor__c = this.userId;
                        }
                        if (this.catalogID) {
                            MeetingRequest.MSD_CORE_Resource__c = this.catalogID;
                        }
                        this.meetingRequests.push(MeetingRequest);


                        this.requestobj.recordId = this.recId;
                        this.requestobj.attendee = this.emailVal;;
                        this.requestobj.meetingPreference = this.template.querySelector('.radiobtncls').value;
                        var req = JSON.stringify(this.requestobj);

                        this.counttest += this.counttest;

                        this.showLoader = true;
                        createMeetRequest({ request: JSON.stringify(this.meetingRequests) })
                            .then(result => {
                                deleteMeetingTimes({ requestID: result.data.Id })
                                    .then(res => {
                                        this.meetingRequestNumber = result.data.Name;
                                        this.meetingRequestId = result.data.Id;
                                        let meetingTimes = [];
                                        for (let i = 0; i < dates.length; i++) {
                                            let formatteddate = this.getformattedDate(dates[i].value);
                                            if (dates.length > 0) {
                                                this.dateVal = formatteddate;
                                            }

                                            if (times.length > 0) {
                                                this.timeVal = times[i].value;
                                            }
                                            if (!this.timeVal) {
                                                this.timeVal = 'No preference:No preference'
                                            }

                                            let dValues = this.dateVal.split('-');
                                            let tValues = this.timeVal.split(':');
                                            if (tValues[0] == 'No preference') {
                                                tValues[0] = '00';
                                                tValues[1] = '00';
                                            } else {
                                                let timestamp = tValues[1].split(' ');
                                                tValues[1] = timestamp[0];
                                            }
                                            let meetingTime = {};
                                            meetingTime.MSD_CORE_Meeting_Date__c = formatteddate;
                                            meetingTime.MSD_CORE_Meeting_Request__c = result.data.Id;
                                            meetingTime.MSD_CORE_Time_Slot__c = times[i].value;

                                            meetingTime.MSD_CORE_TimeSlot__c = times[i].value;
                                            if (meetingTime.MSD_CORE_TimeSlot__c == null || meetingTime.MSD_CORE_TimeSlot__c == '') {
                                                meetingTime.MSD_CORE_TimeSlot__c = 'No preference';
                                            }

                                            meetingTime.MSD_CORE_Time_Slot__c = tValues[0] + ':' + tValues[1];
                                            meetingTimes.push(meetingTime);
                                        }

                                        createMeetingTimes({ request: JSON.stringify(meetingTimes) })
                                            .then(result => {
                                                console.log({ result });
                                            })
                                            .catch(e => {
                                                console.log({ e });
                                            });

                                    })
                                    .catch(error => {
                                        console.log({ error });
                                    }).finally(() => {
                                        this.showResponse = true;
                                        this.showLoader = false;
                                    })

                            })
                            .catch(error => {
                                console.log({ error });
                                console.log('error' + JSON.stringify(error));
                            }).finally(() => {
                                this.showResponse = true;
                                this.showLoader = false;
                            })
                    }
                }
                else {
                    this.showLoader = false;
                    this.template.querySelector('c-custom-toast').showToast('error', 'Please specify Meeting Preference');
                }
            }
            else {
                this.showLoader = false;
                this.template.querySelector('c-custom-toast').showToast('error', 'Plese select atleast one Date');
            }
        }

        this.fireDataLayerEvent('button', 'step_4_edit', 'submit request', 'form', 'viewschedule__c', '/library/viewschedule', this.catalogName, this.productName); //RT-N-1053
    }

    closeResponse() {
        this.showResponse = false;
    }

    cancelbtn() {
        this.cancelbtndis = false;
        this.sectiondisplay = false;

        //reset values
        this.templist = [];
        this.addattlst = [];
        this.attendeeList = [];
        this.connectedCallback();
        this.fireDataLayerEvent('button', 'step_4_edit', 'cancel request', 'form', 'viewschedule__c', '/library/viewschedule', this.catalogName, this.productName);//RT GA bug
        let containerChoosen = this.template.querySelector('.schedulebody');
        containerChoosen.scrollIntoView();
    }

    editclick() {
        this.cancelbtndis = true;
        this.fireDataLayerEvent('button', '', 'edit request', '', 'viewschedule__c', '/library/viewschedule', this.catalogName, this.productName);
        this.sectiondisplay = true;

        if (this.meetingId) {
            this.meetingUpdate = true;
            getMeetingRequest({ mId: this.meetingId })
                .then(result => {
                    this.catalogdata = result;
                    try {
                        if (result) {
                            if (result.data.MSD_CORE_Meeting_preference__c) {
                                this.meetingPreference = result.data.MSD_CORE_Meeting_preference__c;
                            }

                            if (result.data.MSD_CORE_Resource__c) {
                                this.catalogName = result.data.MSD_CORE_Resource__r.Name;
                                this.catalofDescription = result.data.MSD_CORE_Resource__r.MSD_CORE_Description__c;

                                const isMobile = screen.width < 768;
                                const isBridion = result.data.MSD_CORE_Product_Payor__r?.Name?.toLowerCase().includes('bridion');

                                if (isBridion) {
                                    // Bridion-specific short description
                                    this.shortDescription = isMobile
                                        ? result.data.MSD_CORE_Resource__r.MSD_CORE_Short_Description_Mobile__c || ''
                                        : result.data.MSD_CORE_Resource__r.MSD_CORE_Short_Description_Desktop__c || '';
                                    this.shortDescription = this.shortDescription.trim();
                                    this.isReadMore = this.shortDescription !== '';
                                } else {
                                    // Default logic for non-Bridion
                                    const desc = result.MSD_CORE_Description__c;
                                    this.shortDescription = (desc != null && desc !== '')
                                        ? desc.length > higherlimit
                                            ? this.doSubstring(desc, 0, higherlimit)
                                            : desc
                                        : '';
                                    this.shortDescription = this.shortDescription.trim();
                                    this.isReadMore = (desc != null && desc !== '')
                                        ? (result.MSD_CORE_Show_Read_More__c === true && desc.length > higherlimit)
                                        : false;
                                }
                            }

                            if (result.data.Meeting_Times__r) {
                                this.mTimes = result.data.Meeting_Times__r;
                                this.templist = [];
                                this.count = -1
                                for (let i = 0; i < (result.data.Meeting_Times__r.length); i++) {
                                    let meetingDay = result.data.Meeting_Times__r[i].MSD_CORE_Meeting_Date__c;

                                    // Start of Resolve Date ISSUE
                                    let dt = new Date(result.data.Meeting_Times__r[i].MSD_CORE_Meeting_Date__c);
                                    let dayName = this.getWeekday(dt);
                                    dt = dt.toISOString().split('T')[0];
                                    let _timeSheduled = result.data.Meeting_Times__r[i].MSD_CORE_TimeSlot__c;
                                    let calDate = dayName + ', ' + months[dt.split('-')[1] - 1] + ' ' + dt.split('-')[2] + ', ' + dt.split('-')[0];
                                    // End of Resolve Date ISSUE

                                    this.templist.push({ id: 'inputbox' + i, value: i, calval: calDate, drpid: 'dropdown' + i, caltime: _timeSheduled });

                                    this.count += 1;
                                }

                                for (let i = 0; i < (result.data.Meeting_Times__r.length); i++) {
                                    let meetingReq = {
                                        Id: i,
                                        mId: this.mTimes[i].Id,
                                    }
                                }
                            }

                            if (result.data.MSD_CORE_attendee__c) {
                                this.attendeeList = result.data.MSD_CORE_attendee__c.split(',');
                                let attendees = result.data.MSD_CORE_attendee__c.split(',');
                                for (let i = 0; i < (attendees.length - 1); i++) {
                                    this.addattlst.push(i);
                                }
                            } else {
                                this.addattlst.push('0');
                                this.attendeeList.push('');
                            }
                        }
                    } catch (error) {
                        console.log({ error });
                    }
                }).catch(error => {
                    console.log({ error });
                });
            console.log('--->templis=---=>', this.templist);
        }
        setTimeout(() => {
            let containerChoosen = this.template.querySelector('.appointmenttime');
            containerChoosen.scrollIntoView();
            this.populateAppointments();
        }, 1200);
    }

    getWeekday(date) {
        const weekdays = ["Sunday", "Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "Saturday"];
        return weekdays[date.getDay()]; // Get the day of the week
    }

    formatAMPM(date) {
        var hours = date.getHours();
        var minutes = date.getMinutes();
        var ampm = hours >= 12 ? 'PM' : 'AM';
        hours = hours % 12;
        hours = hours ? hours : 12; // the hour '0' should be '12'
        hours = hours < 10 ? '0' + hours : hours;
        minutes = minutes < 10 ? '0' + minutes : minutes;
        var strTime = hours + ':' + minutes + ampm;
        return strTime;
    }

    getTimeFormat(time) {
        if (time.indexOf('AM') > -1) {
            return time.replace('AM', ' AM');
        } else if (time.indexOf('PM') > -1) {
            return time.replace('PM', ' PM');
        } else {
            return time;
        }
    }
    cancelclick() {
        this.sectiondisplay = false;
        this.fireDataLayerEvent('button', 'step_4_edit', 'cancel request', '', 'viewschedule__c', '/library/viewschedule', this.catalogName, this.productName);
        var model = this.template.querySelector('c-mfr_cancelrequest');

        model.openModel();
    }

    navigatepage(event) {
        var getnameval = event.currentTarget.dataset.name;
        this.load();

        if (getnameval == 'Dashboard') {
            window.location.replace(this.navigatedashboard);
        }
        var getnameval = event.currentTarget.dataset.name;

        if (getnameval == 'ProductList') {
            this.fireDataClickEvent('link', '', "ppi.pdf", '', 'Browse catalog', '/library/viewschedule', 'Browse catalog');
            this[NavigationMixin.Navigate]({
                //type: 'comm__namedPage',
                type: 'standard__webPage',
                attributes: {
                    name: this.navigateproductname,
                    url: this.navigateproduct
                },
            });
        }
    }

    // Called on load
    onloadcall() {
        this.requestobj = {};
        this.requestobj.recordId = '';
        this.requestobj.attendee = '';
        this.requestobj.meetingPreference = '';
    }

    handlehcp() {
        this.fireDataClickEvent('link', '', 'hcpsite', '', 'Hcp site', '/library/viewschedule', 'HCP site');
    }

    handlepipdf() {
        this.fireDataClickEvent('link', '', 'pi.pdf', '', 'prescribing information', '/library/viewschedule', 'Prescribing information');
    }

    handlemgpdf(event) {
        const contename = event.currentTarget.dataset.conname;
        if (contename == "Medication guide") {
            this.fireDataClickEvent('link', '', 'mg.pdf', '', 'medication guide', '/library/viewschedule', contename);
        } else {
            this.fireDataClickEvent('link', '', 'ppi.pdf', '', 'patient information', '/library/viewschedule', contename);
        }
    }


    // Bookmark Remove
    handlerBookMarkRemove(event) {
        this.fireDataLayerEvent('bookmark', '', 'remove resource', '', 'viewschedule__c', '/library/viewschedule', this.catalogName, this.productName);
        const selectedRemovalId = event.currentTarget.dataset.id;
        removeCatalogs({ recId: selectedRemovalId, userId: USER_ID })
            .then(result => {
                this.library = null;
            })
            .catch(error => {
                console.log({ error });
            });
    }

    // For Book Mark
    handlerBookMark(event) {
        this.fireDataLayerEvent('bookmark', '', 'save resource', '', 'viewschedule__c', '/library/viewschedule', this.catalogName, this.productName);
        const selectedRecordId = event.currentTarget.dataset.id;
        this.catalogId1 = selectedRecordId;
        this.insertCatlogAction(event.currentTarget.dataset.id, event);
    }

    // Insert Catloag
    insertCatlogAction(selectedRecordId, event) {
        this.catlog = selectedRecordId;
        const fields = {};
        fields[CATALOG_FIELD.fieldApiName] = this.catlog;
        fields[ACTIVE.fieldApiName] = true;
        fields[PAYOR_FIELD.fieldApiName] = USER_ID;
        fields[PAYOR_FIELD.fieldApiName] = USER_ID;
        fields[PRODUCTPAYOR_FIELD.fieldApiName] = this.productid;

        const recordInput = { apiName: libObject.objectApiName, fields };

        createRecord(recordInput)
            .then(libraryobj => {
                this.library = 'added';
            })
            .catch(error => {
                this.dispatchEvent(
                    new ShowToastEvent({
                        title: 'Error creating record',
                        message: error.body.message,
                        variant: 'error',
                    }),
                );
            })
            .finally(() => {
                console.log('Finally');
            });
    }

    viewRequest(event) {
        var msg = event.target.dataset.name;
        this.fireDataLayerEvent('button', '', msg, 'modal', 'viewschedule__c', '/library/viewschedule', this.catalogName, this.productName);
        this.load();
        location.reload();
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

    handleselecteddate(event) {
        let textBoxID = '[data-id="' + event.detail.sourceControl + '"]';
        let textObj = this.template.querySelector(textBoxID);

        if (this.isDateAllowed(event.detail.selectedDate)) {
            textObj.value = event.detail.selectedDate;
            this.setCalendarDateToTempList(event.detail.sourceControl, event.detail.selectedDate);
        } else {
            this.template.querySelector('c-custom-toast').showToast('error', 'Date must be in future');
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

    getCalDateFromTempList(textBoxID) {
        let _calDate = '';
        this.templist.forEach(currentItem => {
            if (currentItem.id == textBoxID) {
                _calDate = currentItem.calval;
            }
        });
        return _calDate
    }

    showCalendar(event) {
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
        this.fireDataLayerEvent('date/time', 'step_1_edit', 'date', 'form', 'viewschedule__c', '/library/viewschedule', this.catalogName, this.productName); //RT GA bug
        return false;
    }

    getformattedDate(_Date) {
        let dt = new Date(_Date);
        let month = dt.getMonth() + 1;
        return dt.getFullYear() + '-' + month + '-' + dt.getDate();
    }

    ignoreCalendarClose(event) {
        event.stopPropagation();
        return false;
    }

    disconnectedCallback() {
        document.removeEventListener('click', this._handler);
    }

    closeCalendar() {
        this.isSelected = false;
        let passParameterObj = { isShow: false }
        if (this.template.querySelector('c-lightning-calendar')) {
            this.template.querySelector('c-lightning-calendar').doCloseCalendar(passParameterObj);
        }
        const iconGroup = this.template.querySelector('.col-sm-4 .form-group .slds-input__icon-group');
        if (iconGroup) {
            iconGroup.style.transform = ''; // Reset rotation
            iconGroup.style.transition = 'transform 0.3s ease';
        }
    }

    // For Read More Functionality
    doSubstring(description, lowerlimit, higherlimit) {
        if (description) {
            let _description = description.substring(lowerlimit, higherlimit);
            return _description.trim(); // Trimming the result to remove any trailing whitespace
        }
        return '';
    }

    handleReadMore(event) {
        this.isReadMore = false;
    }

    fireDataLayerEvent(category, action, label, module, linkedtext, linkedurl, resourcename, prodname) {
        this.dispatchEvent(new CustomEvent('datalayereventbrandcontent', {

            detail: {
                data_design_category: category,
                data_design_action: action,
                data_design_label: label,
                data_design_module: module,
                page_type: 'product',
                page_purpose: 'appointment',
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
                content_name: resourcename,
                page_localproductname: prodname,
                sfmc_id: USER_ID,
                sfmc_audience: this.contactrole,
                page_url: location.href,
                page_title: 'viewschedule',
            },
            bubbles: true,
            composed: true
        }));
    }

    fireDataClickEvent(category, action, label, module, linkedtext, linkedurl, contname) {
        this.dispatchEvent(new CustomEvent('fireDataClickEvent', {

            detail: {
                data_design_category: category,
                data_design_action: action,
                data_design_label: label,
                data_design_module: module,
                page_type: 'product',
                page_purpose: 'appointment',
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
                content_name: contname,
                page_localproductname: this.productName,
                sfmc_id: USER_ID,
                sfmc_audience: this.contactrole,
                page_url: location.href,
                page_title: 'viewschedule',

            },
            bubbles: true,
            composed: true
        }));
    }

    //Google Analytics Event
    fireOnLoadEvent() {
        console.log('EVENT TRIGGERED');
        this.dispatchEvent(new CustomEvent('fireOnLoadEvent', {
            detail: {
                data_design_category: '',
                data_design_action: '',
                data_design_label: '',
                data_design_module: '',
                page_type: 'product',
                page_purpose: 'appointment',
                page_audience: 'payor',
                page_marketname: 'united_states',
                page_region: 'us',
                page_contentclassification: 'non-commercial',
                link_text: 'viewschedule__c',
                link_url: '/library/viewschedule',
                content_count: '',
                content_saved: '',
                content_appointments: '',
                content_requests: '',
                content_name: this.catalogName,
                page_localproductname: this.productName,
                sfmc_id: USER_ID,
                sfmc_audience: this.contactrole,
                page_url: location.href,
                page_title: 'viewschedule',
            },
            bubbles: true,
            composed: true
        }));
    }

    get iconClass() {
        return this.isSelected ? 'rotated' : '';
    }

    handleTimeOption(event) {
        this.isSelected = false;
        const comboboxIcon = this.template.querySelector('.col-sm-4 .form-group .slds-input__icon');
        if (comboboxIcon) {
            comboboxIcon.classList.remove('rotated');
        }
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

    Radioclick(event) {
        if (event.target.value == 'Virtual meeting') {
            this.fireDataLayerEvent("radio", "step_2_edit", "Meeting preference", 'form', 'schedule_1__c', '/schedule', this.catalogName, this.productName);
            this.fireDataLayerEvent('radio selection', 'step_2_edit', 'In-Person meeting', 'form', 'viewschedule__c', '/library/viewschedule', this.catalogName, this.productName); //RT GA bug
        }
        else {
            this.fireDataLayerEvent("radio", "step_2_edit", "Meeting preference", 'form', 'schedule_1__c', '/schedule', this.catalogName, this.productName);
            this.fireDataLayerEvent('radio selection', 'step_2_edit', 'Virtual meeting', 'form', 'viewschedule__c', '/library/viewschedule', this.catalogName, this.productName); //RT GA bug
        }
    }

    handleAddAttendees() {
        this.fireDataLayerEvent("label", "step_3_edit", "Additional attendee email address (optional)", 'form', 'schedule_1__c', '/schedule', this.catalogName, this.productName);
    }

    handleTimeOptionClick(event) {
        this.isSelected = true;
        this.dateDuplicate = false;
        let passParameterObj = { isShow: false }
        const comboboxIcon = this.template.querySelector('.col-sm-4 .form-group .slds-input__icon');
        if (comboboxIcon) {
            comboboxIcon.classList.add('rotated');
        }
        this.template.querySelector('c-lightning-calendar').doCloseCalendar(passParameterObj);
        this.fireDataLayerEvent('date/time', 'step_1_edit', 'Time', 'form', 'viewschedule__c', '/library/viewschedule', this.catalogName, this.productName); //RT GA bug
    }

    handleLinkClick(event) {
        this.fireDataLayerEvent("link", '', 'ppi.pdf', '', 'Instructions for use', '/library/viewschedule', "Instructions for use", event.currentTarget.dataset.value);
        // if (event.currentTarget.dataset.prodname == 'pi.pdf') {
        //     this.fireDataLayerEvent("link", '', event.currentTarget.dataset.prodname, '', event.currentTarget.dataset.prodlabel, event.currentTarget.dataset.prodpath, '', event.currentTarget.dataset.value);// RT GA bug
        // } else {
        //     this.fireDataLayerEvent("link", '', event.currentTarget.dataset.prodlabel, '', event.currentTarget.dataset.prodlabel, event.currentTarget.dataset.prodpath, '', event.currentTarget.dataset.value);// RT GA bug
        // }
    }
}