import { LightningElement, track, wire, api } from 'lwc';
import { CurrentPageReference } from 'lightning/navigation';
import { NavigationMixin } from 'lightning/navigation';
import { loadStyle } from 'lightning/platformResourceLoader';
import getdonationreqdetails from "@salesforce/apex/PDS_RequestDetailController.getdonationreqdetails";
import cancelRequest from "@salesforce/apex/PDS_RequestDetailController.cancelRequest";
import getContentDocuments from "@salesforce/apex/PDS_RequestDetailController.getContentDocuments";
import updateRecordStatus from "@salesforce/apex/PDS_RequestDetailController.updateRecordStatus";
import submitDeliveryDocuments from "@salesforce/apex/PDS_RequestDetailController.submitDeliveryDocuments";
import pdsMyRequestcss from '@salesforce/resourceUrl/pdsMyRequestcss';
import donationDate from '@salesforce/label/c.PDS_DonationDate';
import ngo from '@salesforce/label/c.PDS_NGO';
import country from '@salesforce/label/c.PDS_Country';
import quantity from '@salesforce/label/c.PDS_Quantity';
import localPartner from '@salesforce/label/c.PDS_LocalPartner';
import sap from '@salesforce/label/c.PDS_SAP';
import ndc from '@salesforce/label/c.PDS_NDC';
import batch from '@salesforce/label/c.PDS_Batch';
import exp from '@salesforce/label/c.PDS_Exp';
import donationInfo from '@salesforce/label/c.PDS_DonationInfo';
import indication from '@salesforce/label/c.PDS_Indication';
import donee from '@salesforce/label/c.PDS_Donee';
import dType from '@salesforce/label/c.PDS_DonationType';
import destination from '@salesforce/label/c.PDS_Destination';
import appName from '@salesforce/label/c.PDS_ApplicantName';
import appInst from '@salesforce/label/c.PDS_ApplicantInstitution';
import tabReq from '@salesforce/label/c.PDS_TabRequested';
import treatmentApp from '@salesforce/label/c.PDS_TreatmentApp';
import appDate from '@salesforce/label/c.PDS_ApprovalDate';
import taxInclusion from '@salesforce/label/c.PDS_TaxInclusion';
import ponumber from '@salesforce/label/c.PDS_PO';
import comments from '@salesforce/label/c.PDS_Comments';
import docs from '@salesforce/label/c.PDS_Documents';
import cancelReq from '@salesforce/label/c.PDS_CancelReq';
import cancelMsg from '@salesforce/label/c.PDS_CancelReqMessage';
import cancelBtn from '@salesforce/label/c.PDS_Cancel_Btn';
import editReq from '@salesforce/label/c.PDS_EditReq';
import back from '@salesforce/label/c.PDS_Back';
import mmop from '@salesforce/label/c.PDS_MMOP';
import cancelSuccess from '@salesforce/label/c.PDS_CancelRequestConfirmation';
import cancelError from '@salesforce/label/c.PDS_CancelRequestError';
import delconfirm from '@salesforce/label/c.PDS_DeliveryConfirmation';
import confirmbtn from '@salesforce/label/c.PDS_Confirm';
import popMsg from '@salesforce/label/c.PDS_DeliveryPopMsg';
import deliveryToastMessage from '@salesforce/label/c.PDS_confirmDeliveryMessage';

import getApplicationSettings from '@salesforce/apex/PDS_CustomMetadataHandler.getApplicationSettings';
import areaToUpload from '@salesforce/label/c.PDS_FileAreaUpload';
import documentTags from '@salesforce/label/c.PDS_Documenttags';
import uploadNewFile from '@salesforce/label/c.PDS_UploadNewFile';
import markAsDeliveredBtn from '@salesforce/label/c.PDS_MarkAsDelivered_Btn';
import uploadDocuments from '@salesforce/label/c.PDS_UploadDocuments';
import uploadDeliveryReceipt from '@salesforce/label/c.PDS_UploadDeliveryReceipt';
import uploadTaxLetter from '@salesforce/label/c.PDS_UploadTaxLetter';
import submitDocumentBtn from '@salesforce/label/c.PDS_SubmitDocument_Btn';
import documentsUplaodMsg from '@salesforce/label/c.PDS_DocumentsUploadMsg';
import reallocation from '@salesforce/label/c.PDS_OpenforRe_allocation';
import noproducts from '@salesforce/label/c.PDS_No_Products';
import CANCELREQUEST from '@salesforce/label/c.PDS_Cancel_Request';


export default class PdsRequestDetail extends NavigationMixin(LightningElement) {

    @api recid;
    @track cancelpop = false;
    @track deliveredPop = false;
    @track showSpinner = false;
    @track documents = [];
    @track reqData = [];
    @track delivered = false;
    documentDataList = [];
    contentDocuments;
    deliveryDocuments;
    appTypeMsg;
    approvalTypeMsg;
    appSettings = [];
    fileFormats = [];
    uploadDeliveryReceipt;
    uploadTaxLetter;
    deliveryReceiptName;
    deliveryReceiptConfirmation;
    taxLetterName;
    taxLetterConfirmation;
    submitBtnStatus = true;
    cancelBtnStatus = true;
    deliveryReceiptErr = false;
    taxReceiptErr = false;
    @track isMissingInfo = false;
    @track donationRequestObj = {};

    @track deliveryReceipts = [];
    @track taxLetters = [];
    @track deliveryReceiptNames = [];
    @track taxLetterNames = [];


    label = {
        donationDate,
        ngo,
        country,
        quantity,
        localPartner,
        sap,
        ndc,
        batch,
        exp,
        donationInfo,
        indication,
        donee,
        dType,
        destination,
        appName,
        appInst,
        tabReq,
        treatmentApp,
        appDate,
        taxInclusion,
        ponumber,
        comments,
        docs,
        cancelReq,
        cancelMsg,
        editReq,
        cancelBtn,
        back,
        mmop,
        cancelSuccess,
        cancelError,
        areaToUpload,
        documentTags,
        uploadNewFile,
        markAsDeliveredBtn,
        uploadDocuments,
        uploadDeliveryReceipt,
        uploadTaxLetter,
        submitDocumentBtn,
        documentsUplaodMsg,
        CANCELREQUEST,
        delconfirm,
        confirmbtn,
        popMsg,
        deliveryToastMessage,
        reallocation,
        noproducts
    };
    connectedCallback() {
        this.showSpinner = true;
        Promise.all([
            loadStyle(this, pdsMyRequestcss)
        ])
        this.getDonationReqDetails();
        this.getDocs();
        this.mdpAppSettingsMethod();
    }

    @wire(CurrentPageReference)
    wiredStateParameters(currentPageReference) {
        if (currentPageReference) {
            this.recid = currentPageReference.state.id;
        }
        console.log('recordid' + this.recid);
    }
    getDonationReqDetails() {
        getdonationreqdetails({ requestid: this.recid })
            .then(data => {
                console.log('Request data -->', data);
                this.reqData = this.getFormattedData(data);
                this.showSpinner = false;
            })
            .catch(error => {
                this.showSpinner = false;
                console.log('Request error--->', JSON.stringify(error));
            });
    }


    getFormattedData(data) {
        let statusMapping = {
            'Pending': { iconName: 'utility:clock', divLabelClass: 'pending-cls', iconLabelClass: 'pending-icon' },
            'Draft': { iconName: 'utility:note', divLabelClass: 'pending-cls', iconLabelClass: 'pending-icon' },
            'Approved': { iconName: 'utility:success', divLabelClass: 'prod-ordered-cls', iconLabelClass: 'prod-ordered-icon' },
            'Products Ordered': { iconName: 'utility:success', divLabelClass: 'prod-ordered-cls', iconLabelClass: 'prod-ordered-icon' },
            'Closed': { iconName: 'utility:clear', divLabelClass: 'closed-cls', iconLabelClass: 'closed-icon' },
            'Reviewed': { iconName: 'utility:preview', divLabelClass: 'reviewed-cls', iconLabelClass: 'reviewed-icon' },
            'Need Additional Details': { iconName: 'utility:info_alt', divLabelClass: 'closed-cls', iconLabelClass: 'closed-icon' },
            'Cancelled': { iconName: 'utility:clear', divLabelClass: 'cancelled-cls', iconLabelClass: 'cancelled-icon' },
        };

        let statusInfo = statusMapping[data.PDS_Donation_Request_Status__c] || { iconName: '', divLabelClass: '', iconLabelClass: '' };
        let products = [];

        // For MMOP, map over Product Line Items if available
        if (data.Product_Line_Items__r) {
            products = data.Product_Line_Items__r.map(item => ({
                plid: item.Id,
                prodNames: item.PDS_Product__r.Name,
                countries: item.PDS_Country__c,
                // quantities: item.PDS_Quantity_Requested__c,
                quantities: item.PDS_Quantity_Requested__c != null && !isNaN(item.PDS_Quantity_Requested__c) ? parseFloat(item.PDS_Quantity_Requested__c).toLocaleString('en-US') : 'N/A',
                // approvedqtys: item.PDS_Quantity_Approved__c,
                // approvedqtys: item.PDS_Quantity_Approved__c ?? 'N/A',
                approvedqtys: item.PDS_Quantity_Approved__c ? parseFloat(item.PDS_Quantity_Approved__c).toLocaleString('en-US') : 'N/A',
                saps: item.PDS_Product__r.PDS_SAP_Code__c,
                localpartners: item.PDS_Local_Partner__c,
                tabletsreqs: item.PDS_Tablets_Requested__c,
                treatmentsapps: item.PDS_Treatments_Approved__c,
                coldchains: item.PDS_Product__r.PDS_Cold_Chain__c,
                ndcnumber: item.PDS_Product__r.PDS_NDC_Number__c,
                exp: item.PDS_Expiration_Date__c ? new Intl.DateTimeFormat('en-US', { month: '2-digit', day: '2-digit', year: 'numeric' }).format(new Date(item.PDS_Expiration_Date__c)) : '',
                batch: item.PDS_Batch_Number__c,
                isDelivered: item.PDS_Shipping_Status__c == 'Delivered',
                donreqId: item.PDS_Donation_Request__c,
                statusDelivered: item.PDS_Shipping_Status__c == 'In-Transit' && data.PDS_Donation_Request_Status__c == 'Products Ordered',
                originalQtys: item.PDS_Original_Requested_Quantity__c ? parseFloat(item.PDS_Original_Requested_Quantity__c).toLocaleString('en-US') : 'N/A',
            }));
        }

        // Check if products are available for MMOP
        let hasProducts = products.length > 0;

        let date = data.PDS_Request_Submit_Date__c ? new Intl.DateTimeFormat('en-US').format(new Date(data.PDS_Request_Submit_Date__c)) : '';
        let approvalDate = data.PDS_Approval_Date__c ? new Intl.DateTimeFormat('en-US').format(new Date(data.PDS_Approval_Date__c)) : '';

        let returndata = {
            RequestId: data.Id,
            reqName: data.Name,
            status: data.PDS_Donation_Request_Status__c,
            divlabelStatus: statusInfo.divLabelClass,
            iconlabelStatus: statusInfo.iconLabelClass,
            iconName: statusInfo.iconName,
            donationDate: date,
            doneeName: data.PDS_Donee__r ? data.PDS_Donee__r.Formatted_Name_vod__c : '',
            prodName: hasProducts ? data.Product_Line_Items__r[0].PDS_Product__r.Name : '',
            coldchain: hasProducts ? data.Product_Line_Items__r[0].PDS_Product__r.PDS_Cold_Chain__c : '',
            country: hasProducts ? data.Product_Line_Items__r[0].PDS_Country__c : '',
            // quantity: hasProducts ? data.Product_Line_Items__r[0].PDS_Quantity_Requested__c : '',
            quantity: hasProducts && data.Product_Line_Items__r[0].PDS_Quantity_Requested__c ? Math.round(parseFloat(data.Product_Line_Items__r[0].PDS_Quantity_Requested__c)).toLocaleString('en-US') : '',
            sap: hasProducts ? data.Product_Line_Items__r[0].PDS_Product__r.PDS_SAP_Code__c : '',
            localpartner: hasProducts ? data.Product_Line_Items__r[0].PDS_Local_Partner__c : '',
            indication: data.PDS_Indication__c,
            donationType: data.PDS_Donation_Type__c,
            destination: data.PDS_Destination__c,
            applicantName: data.PDS_Applicant_Name__c,
            applicantInst: data.PDS_Applicant_Institution__c,
            // tabletsreq: hasProducts ? data.Product_Line_Items__r[0].PDS_Tablets_Requested__c : '',
            // treatmentsapp: hasProducts ? data.Product_Line_Items__r[0].PDS_Treatments_Approved__c : '',
            tabletsreq: hasProducts && data.Product_Line_Items__r[0].PDS_Tablets_Requested__c ? parseFloat(data.Product_Line_Items__r[0].PDS_Tablets_Requested__c).toLocaleString('en-US') : '',
            treatmentsapp: hasProducts && data.Product_Line_Items__r[0].PDS_Treatments_Approved__c ? parseFloat(data.Product_Line_Items__r[0].PDS_Treatments_Approved__c).toLocaleString('en-US') : '',
            approvaldate: approvalDate,
            taxreport: data.PDS_Tax_Report_Inclusion__c ? 'Yes' : 'No',
            comments: data.PDS_Additional_Information__c,
            statusCheck: data.PDS_Donation_Request_Status__c == 'Draft' || data.PDS_Donation_Request_Status__c == 'Pending' || data.PDS_Donation_Request_Status__c == 'Reviewed' || data.PDS_Donation_Request_Status__c == 'Need Additional Details',
            isMDPrectype: data.RecordType.Name == 'MDP',
            isMMOPrectype: data.RecordType.Name == 'MMOP',
            proposalName: data.PDS_Proposal__r ? data.PDS_Proposal__r.Name : '',
            products: products,
            hasProducts: hasProducts, // MMOP specific check for products
            poNumber: data.PDS_PO_Number__c,
            statusCheckMMOP: data.RecordType.Name == 'MMOP' && (data.PDS_Donation_Request_Status__c == 'Draft' || data.PDS_Donation_Request_Status__c == 'Pending' || data.PDS_Donation_Request_Status__c == 'Reviewed' || data.PDS_Donation_Request_Status__c == 'Approved'),
            statusCheckMMOPcancel: data.RecordType.Name == 'MMOP' && (data.PDS_Donation_Request_Status__c == 'Draft' || data.PDS_Donation_Request_Status__c == 'Pending' || data.PDS_Donation_Request_Status__c == 'Reviewed' || data.PDS_Donation_Request_Status__c == 'Approved'),
            statusCheckMMOPReallocation: data.RecordType.Name == 'MMOP' && (data.PDS_Donation_Request_Status__c == 'Products Ordered' || data.PDS_Donation_Request_Status__c == 'Closed'),
            statusCheckMDP: data.RecordType.Name == 'MDP' && (data.PDS_Donation_Request_Status__c == 'Draft' || data.PDS_Donation_Request_Status__c == 'Pending' || data.PDS_Donation_Request_Status__c == 'Reviewed' || data.PDS_Donation_Request_Status__c == 'Need Additional Details'),
            isDelivered: data.PDS_Donation_Request_Status__c == 'Products Ordered',
            prodlineitemId: hasProducts ? products.map(product => product.plid) : '',
            statusMDPDelivered: data.PDS_Donation_Request_Status__c === 'Products Ordered' && hasProducts && data.Product_Line_Items__r[0].PDS_Shipping_Status__c === 'In-Transit',
            isProductsOrdered: data.RecordType.Name == 'MMOP' && (data.PDS_Donation_Request_Status__c === 'Products Ordered' && data.PDS_Donation_Request_Status__c !== 'Closed'),
            isopentoMarkDelivered: data.RecordType.Name == 'MMOP' && (data.PDS_Donation_Request_Status__c === 'Products Ordered' && data.PDS_Shipping_Status__c !== 'Delivered'),
            qtyApproved: data.PDS_Donation_Request_Status__c == 'Products Ordered' || data.PDS_Donation_Request_Status__c == 'Closed',
            isApprovedQty: (data.PDS_Donation_Request_Status__c === 'Draft' || data.PDS_Donation_Request_Status__c === 'Pending'),

            consigneeName: data.PDS_Consignee__r ? data.PDS_Consignee__r.PDS_First_Name__c : '',
            consigneeUnit: data.PDS_Consignee__r ? data.PDS_Consignee__r.PDS_Unit__c : '',
            consigneeOrg: data.PDS_Consignee__r ? data.PDS_Consignee__r.PDS_Organization__c : '',
            consigneeAdd1: data.PDS_Consignee__r ? data.PDS_Consignee__r.PDS_Shipping_Street__c : '',
            consigneeAdd2: data.PDS_Consignee__r ? data.PDS_Consignee__r.PDS_Address_2__c : '',
            consigneeAdd3: data.PDS_Consignee__r ? data.PDS_Consignee__r.PDS_Address_3__c : '',
            consigneeCountry: data.PDS_Consignee__r ? data.PDS_Consignee__r.PDS_Shipping_Country__c : '',
            consigneeState: data.PDS_Consignee__r ? data.PDS_Consignee__r.PDS_Shipping_State__c : '',
            consigneeCity: data.PDS_Consignee__r ? data.PDS_Consignee__r.PDS_Shipping_City__c : '',
            consigneeZip: data.PDS_Consignee__r ? data.PDS_Consignee__r.PDS_Shipping_Postal_Code__c : '',
            consigneePhone1: data.PDS_Consignee__r ? data.PDS_Consignee__r.PDS_Phone__c : '',
            consigneePhone2: data.PDS_Consignee__r ? data.PDS_Consignee__r.PDS_Phone_2__c : '',
            consigneeFax: data.PDS_Consignee__r ? data.PDS_Consignee__r.PDS_Fax_Number__c : '',
            consigneeEmail1: data.PDS_Consignee__r ? data.PDS_Consignee__r.PDS_Email__c : '',
            consigneeEmail2: data.PDS_Consignee__r ? data.PDS_Consignee__r.PDS_Email_Address_2__c : '',
            consigneeEmail3: data.PDS_Consignee__r ? data.PDS_Consignee__r.PDS_Email_Address_3__c : '',
            consigneeEmail4: data.PDS_Consignee__r ? data.PDS_Consignee__r.PDS_Email_Address_4__c : '',

            finalName: data.PDS_Final_Recipient__r ? data.PDS_Final_Recipient__r.PDS_First_Name__c : '',
            finalUnit: data.PDS_Final_Recipient__r ? data.PDS_Final_Recipient__r.PDS_Unit__c : '',
            finalOrg: data.PDS_Final_Recipient__r ? data.PDS_Final_Recipient__r.PDS_Organization__c : '',
            finalAdd1: data.PDS_Final_Recipient__r ? data.PDS_Final_Recipient__r.PDS_Shipping_Street__c : '',
            finalAdd2: data.PDS_Final_Recipient__r ? data.PDS_Final_Recipient__r.PDS_Address_2__c : '',
            finalAdd3: data.PDS_Final_Recipient__r ? data.PDS_Final_Recipient__r.PDS_Address_3__c : '',
            finalCountry: data.PDS_Final_Recipient__r ? data.PDS_Final_Recipient__r.PDS_Shipping_Country__c : '',
            finalState: data.PDS_Final_Recipient__r ? data.PDS_Final_Recipient__r.PDS_Shipping_State__c : '',
            finalCity: data.PDS_Final_Recipient__r ? data.PDS_Final_Recipient__r.PDS_Shipping_City__c : '',
            finalZip: data.PDS_Final_Recipient__r ? data.PDS_Final_Recipient__r.PDS_Shipping_Postal_Code__c : '',
            finalPhone1: data.PDS_Final_Recipient__r ? data.PDS_Final_Recipient__r.PDS_Phone__c : '',
            finalPhone2: data.PDS_Final_Recipient__r ? data.PDS_Final_Recipient__r.PDS_Phone_2__c : '',
            finalFax: data.PDS_Final_Recipient__r ? data.PDS_Final_Recipient__r.PDS_Fax_Number__c : '',
            finalEmail1: data.PDS_Final_Recipient__r ? data.PDS_Final_Recipient__r.PDS_Email__c : '',
            finalEmail2: data.PDS_Final_Recipient__r ? data.PDS_Final_Recipient__r.PDS_Email_Address_2__c : '',
            finalEmail3: data.PDS_Final_Recipient__r ? data.PDS_Final_Recipient__r.PDS_Email_Address_3__c : '',
            finalEmail4: data.PDS_Final_Recipient__r ? data.PDS_Final_Recipient__r.PDS_Email_Address_4__c : '',
            requestedDonationValue: data.PDS_Total_Donation_Value__c
                ? data.PDS_Total_Donation_Value__c.toLocaleString('en-US', { style: 'currency', currency: 'USD' })
                : 'N/A',

            approvedDonationValue: data.PDS_Total_Approved_Value__c
                ? data.PDS_Total_Approved_Value__c.toLocaleString('en-US', { style: 'currency', currency: 'USD' })
                : 'N/A'
        };

        console.log('returndata' + JSON.stringify(returndata));
        return returndata;
    }


    getDocs() {
        getContentDocuments({ requestId: this.recid })
            .then(result => {
                if (result) {
                    //this.contentDocuments = result;
                    this.contentDocuments = Object.keys(result).map(key => ({ name: key, url: result[key].fileData, fileType: result[key].fileType.toLowerCase(), fileExtension: result[key].fileExtension.toLowerCase() }));
                    console.log('content docs: ', JSON.stringify(this.contentDocuments));
                } else {
                    console.error('No data');
                }
            })
            .catch(error => {
                console.error('Error: ', error);
            });

    }
    mdpAppSettingsMethod() {
        getApplicationSettings({ flowDeveloperName: 'MMOP_Flow_Settings' })
            .then(result => {
                this.appSettings = result;
                console.log('334this.appSettings'+JSON.stringify(this.appSettings));
                const fileFormatsString = this.appSettings.pds_accepted_file_formats__c;
                this.fileFormats = fileFormatsString.split(',');
                // this.fileFormats = fileFormatsString
                //     .split(',')
                //     .map(ext => `.${ext.trim()}`)  // Add dot prefix
                //     .join(',');
                console.log('fileFormats ' + this.fileFormats);

            })
            .catch(error => {
                console.error('Error: ', error);
            });
    }


    navigateEdit() {
        this.showSpinner = true;
        this[NavigationMixin.Navigate]({
            type: 'standard__webPage',
            attributes: {
                name: 'edit__c',
                url: '/donation-request/edit' + '?id=' + this.recid
            },
        });
    }
    backClick() {
        this[NavigationMixin.Navigate]({
            type: 'standard__webPage',
            attributes: {
                name: 'My_Requests__c',
                url: '/my-requests'
            },
        });
    }
    cancelRequest() {
        this.cancelpop = true;
    }
    onCancel() {
        this.cancelpop = false;
    }
    oncancelRequest() {
        this.showSpinner = true;
        console.log('this.Status : ', this.recid);
        cancelRequest({ requestid: this.recid })
            .then((result) => {
                if (result === 'Request Cancelled') {
                    console.log('Result in cancelRequest--->', { result });
                    this.cancelpop = false;
                    this.template.querySelector('c-pds-Toast-Message').showToast(this.label.cancelSuccess);
                    setTimeout(() => {
                        this[NavigationMixin.Navigate]({
                            type: 'standard__webPage',
                            attributes: {
                                name: 'My_Requests__c',
                                url: '/my-requests'
                            }
                        });
                    }, 3000);
                }

            })
            .catch((error) => {
                console.log('Error in cancelRequest-->', { error });
                this.template.querySelector('c-pds-Toast-Message').showToast(this.label.cancelError);

            });
    }

    fileTypeToExtension = {
        'pdf': 'pdf',
        'jpeg': 'jpg',
        'png': 'png',
        'word': 'doc',
        'word_x': 'docx',
        'excel_x': 'xlsx',
        'excel': 'xls',
        'xlsm': 'xlsm',
        'xlsx': 'xlsx'
    };

    openDocument(event) {
        const { filename, url, type,extension } = event.target.dataset;
        console.log('Type of document:', type);
        console.log('extension of document:', extension);

        // Extract base64 from data URL
        const base64String = url.split(',')[1];
        if (!base64String) {
            console.error('Invalid base64 URL');
            return;
        }

        const mimeType = type.toLowerCase() === 'pdf' ? 'application/pdf' : 'application/octet-stream';

        // Decode base64 to binary
        const binaryString = atob(base64String);
        const bytes = new Uint8Array(binaryString.length);
        for (let i = 0; i < binaryString.length; i++) {
            bytes[i] = binaryString.charCodeAt(i);
        }

        // Create Blob and URL
        const blob = new Blob([bytes], { type: mimeType });
        const blobUrl = URL.createObjectURL(blob);

        if (extension.toLowerCase() === 'pdf') {
            // Open PDF in a new tab
            const win = window.open(blobUrl, '_blank');
        } else {
            // Trigger download for other file types
            const link = document.createElement('a');
            link.href = blobUrl;
            link.download = `${filename}.${extension.toLowerCase()}`;
            document.body.appendChild(link);
            link.click();
            document.body.removeChild(link);
        }
    }

    markDelivered() {
        this.deliveredPop = true;
    }
    onDelCancel() {
        this.deliveredPop = false;
    }
    onConfirm() {
        this.showSpinner = true;
        updateRecordStatus({ recordId: this.recid })
            .then(() => {
                this.deliveredPop = false;
                this.template.querySelector('c-pds-Toast-Message').showToast(this.label.deliveryToastMessage);
                this.showSpinner = false;
                setTimeout(() => {
                    location.reload();
                }, 3000);
            })
            .catch(error => {
                this.showToast('Error', 'Failed to update record: ' + error.body.message, 'error');
            });
    }


    cancelDocuments() {
        this.deliveryReceipts = [];
        this.taxLetters = [];
        this.deliveryReceiptNames = [];
        this.taxLetterNames = [];
        this.appTypeMsg = '';
        this.approvalTypeMsg = '';
        this.submitBtnStatus = true;
        this.cancelBtnStatus = true;

        // Clear file inputs
        const files = this.template.querySelectorAll('.fileInput');
        files.forEach(input => input.value = '');
    }


    // handleFileInput(event) {
    //     this.cancelBtnStatus = false;
    //     this.hasFileValidationError = false;

    //     const files = Array.from(event.target.files);
    //     const fieldLabel = event.target.name;
    //     const maxSizeInBytes = this.appSettings.pds_maximum_file_size_allowed__c;
    //     // const maxTotalSizeInBytes = 20 * 1024 * 1024;
    //     // const maxFilesPerInput = 5;
    //     // const maxTotalSizeInBytes = this.appSettings.pds_maximum_total_files_size__c;
    //     // const maxFilesPerInput = this.appSettings.pds_files_per_input__c;
    //     const maxFilesPerInput = this.appSettings.pds_files_per_input__c || 5;
    //     const maxTotalSizeInBytes = this.appSettings.pds_maximum_total_files_size__c || (20 * 1024 * 1024);
    //     const invalidFiles = [];

    //     // Determine current file lists based on field
    //     let currentList, currentNameList;
    //     if (fieldLabel === 'uploadDeliveryReceipt') {
    //         currentList = this.deliveryReceipts;
    //         currentNameList = this.deliveryReceiptNames;
    //     } else if (fieldLabel === 'uploadTaxLetter') {
    //         currentList = this.taxLetters;
    //         currentNameList = this.taxLetterNames;
    //     } else {
    //         return;
    //     }

    //     const currentCount = currentList.length;

    //     if (files.length > maxFilesPerInput) {
    //         this.hasFileValidationError = true;
    //         this.template.querySelector('c-pds-Toast-Message')
    //             .showToast(`You can upload a maximum of ${maxFilesPerInput} files for this section.`);
    //         return;
    //     }

    //     const availableSlots = maxFilesPerInput - currentCount;
    //     if (files.length > availableSlots) {
    //         this.hasFileValidationError = true;
    //         this.template.querySelector('c-pds-Toast-Message')
    //             .showToast(`Only ${availableSlots} more file(s) allowed in this section.`);
    //         return;
    //     }

    //     if (currentCount >= maxFilesPerInput) {
    //         this.hasFileValidationError = true;
    //         this.template.querySelector('c-pds-Toast-Message')
    //             .showToast(`You can upload a maximum of ${maxFilesPerInput} files for this section.`);
    //         return;
    //     }


    //     const uploadedFileSize = files.reduce((sum, file) => sum + file.size, 0);
    //     const existingSize = [...this.deliveryReceipts, ...this.taxLetters]
    //         .reduce((sum, f) => sum + (f.size || 0), 0);

    //     if ((uploadedFileSize + existingSize) > maxTotalSizeInBytes) {
    //         this.hasFileValidationError = true;
    //         this.template.querySelector('c-pds-Toast-Message')
    //             .showToast('Total file Size Exceeds Limit.');
    //         return;
    //     }

    //     const filePromises = files.map(file => {
    //         const fileExtension = file.name.split('.').pop().toLowerCase();
    //         if (!this.fileFormats.includes(fileExtension)) {
    //             invalidFiles.push(`${file.name} is a Incorrect file type`);
    //         }

    //         if (file.size > maxSizeInBytes) {   
    //             return Promise.reject(`${file.name} size exceeds the maximum allowed size.`);
    //         }
    //         return new Promise((resolve, reject) => {
    //             const reader = new FileReader();
    //             reader.onload = () => {
    //                 try {
    //                     const base64String = reader.result.split(',')[1];
    //                     const originalFileName = file.name;
    //                     const baseFileName = originalFileName.substring(0, originalFileName.lastIndexOf('.'));
    //                     resolve({
    //                         fileContent: base64String,
    //                         fileName: originalFileName,
    //                         fileType: fileExtension,
    //                         fileTitle: baseFileName,
    //                         size: file.size,
    //                         section: fieldLabel
    //                     });
    //                 } catch (err) {
    //                     reject(`Error reading ${file.name}`);
    //                 }
    //             };
    //             reader.onerror = () => reject(`Failed to load file ${file.name}`);
    //             reader.readAsDataURL(file);
    //         });
    //     }).filter(p => p);

    //     Promise.allSettled(filePromises).then(results => {
    //         const validFiles = [];
    //         const failedFiles = [];

    //         results.forEach(result => {
    //             if (result.status === 'fulfilled') {
    //                 validFiles.push(result.value);
    //             } else {
    //                 failedFiles.push(result.reason);
    //             }
    //         });

    //         const existingNames = new Set(currentNameList);
    //         const newValidFiles = validFiles.filter(f => !existingNames.has(f.fileName));

    //         if (fieldLabel === 'uploadDeliveryReceipt') {
    //             this.deliveryReceipts = [...this.deliveryReceipts, ...newValidFiles];
    //             this.deliveryReceiptNames = [...this.deliveryReceiptNames, ...newValidFiles.map(f => f.fileName)];
    //         } else if (fieldLabel === 'uploadTaxLetter') {
    //             this.taxLetters = [...this.taxLetters, ...newValidFiles];
    //             this.taxLetterNames = [...this.taxLetterNames, ...newValidFiles.map(f => f.fileName)];
    //         }

    //         if (invalidFiles.length > 0 || failedFiles.length > 0) {
    //             this.hasFileValidationError = true;
    //             const toastMessage = [...invalidFiles, ...failedFiles].join(', ');
    //             this.template.querySelector('c-pds-Toast-Message')
    //                 .showToast(toastMessage);
    //         }

    //         this.updateButtonStatus();
    //     }).catch(error => {
    //         this.hasFileValidationError = true;
    //         this.template.querySelector('c-pds-Toast-Message')
    //             .showToast('Unexpected error: ' + error);
    //     });
    // }
handleFileInput(event) {
    this.showSpinner = true; // Start spinner immediately
    this.cancelBtnStatus = false;
    this.hasFileValidationError = false;

    const files = Array.from(event.target.files);
    const fieldLabel = event.target.name;
    const maxFilesPerInput = this.appSettings.pds_files_per_input__c || 5;

    let currentList, currentNameList;
    if (fieldLabel === 'uploadDeliveryReceipt') {
        currentList = this.deliveryReceipts;
        currentNameList = this.deliveryReceiptNames;
    } else if (fieldLabel === 'uploadTaxLetter') {
        currentList = this.taxLetters;
        currentNameList = this.taxLetterNames;
    } else {
        this.showSpinner = false;
        return;
    }

    const currentCount = currentList.length;

    // Combined total for this input (existing + newly selected)
    const availableSlots = maxFilesPerInput - currentCount;

    if (files.length > availableSlots) {
        this.hasFileValidationError = true;
        this.showSpinner = false;
        this.template.querySelector('c-pds-Toast-Message')
            .showToast(`Only ${availableSlots} more file(s) allowed in this section.`);
        return; // Stop further processing
    }

    if (currentCount >= maxFilesPerInput) {
        this.hasFileValidationError = true;
        this.showSpinner = false;
        this.template.querySelector('c-pds-Toast-Message')
            .showToast(`You can upload a maximum of ${maxFilesPerInput} files for this section.`);
        return;
    }

    // Proceed with file reading if count is allowed
    const invalidFiles = [];
    const filePromises = files.map(file => {
        const fileExtension = file.name.split('.').pop().toLowerCase();
        if (!this.fileFormats.includes(fileExtension)) {
            invalidFiles.push(`${file.name} is an incorrect file type`);
            return null; // Will filter out below
        }
        if (file.size > this.appSettings.pds_maximum_file_size_allowed__c) {   
            invalidFiles.push(`${file.name} size exceeds the maximum allowed size.`);
            return null;
        }
        return new Promise((resolve, reject) => {
            const reader = new FileReader();
            reader.onload = () => {
                try {
                    const base64String = reader.result.split(',')[1];
                    const originalFileName = file.name;
                    const baseFileName = originalFileName.substring(0, originalFileName.lastIndexOf('.'));
                    resolve({
                        fileContent: base64String,
                        fileName: originalFileName,
                        fileType: fileExtension,
                        fileTitle: baseFileName,
                        size: file.size,
                        section: fieldLabel
                    });
                } catch (err) {
                    reject(`Error reading ${file.name}`);
                }
            };
            reader.onerror = () => reject(`Failed to load file ${file.name}`);
            reader.readAsDataURL(file);
        });
    }).filter(p => p);

    Promise.allSettled(filePromises).then(results => {
        const validFiles = [];
        const failedFiles = [];

        results.forEach(result => {
            if (result.status === 'fulfilled') {
                validFiles.push(result.value);
            } else {
                failedFiles.push(result.reason);
            }
        });

        const existingNames = new Set(currentNameList);
        const newValidFiles = validFiles.filter(f => !existingNames.has(f.fileName));

        if (fieldLabel === 'uploadDeliveryReceipt') {
            this.deliveryReceipts = [...this.deliveryReceipts, ...newValidFiles];
            this.deliveryReceiptNames = [...this.deliveryReceiptNames, ...newValidFiles.map(f => f.fileName)];
        } else if (fieldLabel === 'uploadTaxLetter') {
            this.taxLetters = [...this.taxLetters, ...newValidFiles];
            this.taxLetterNames = [...this.taxLetterNames, ...newValidFiles.map(f => f.fileName)];
        }

        if (invalidFiles.length > 0 || failedFiles.length > 0) {
            this.hasFileValidationError = true;
            const toastMessage = [...invalidFiles, ...failedFiles].join(', ');
            this.template.querySelector('c-pds-Toast-Message')
                .showToast(toastMessage);
        }

        this.updateButtonStatus();
        this.showSpinner = false; // Stop spinner AFTER all files are processed
    }).catch(error => {
        this.hasFileValidationError = true;
        this.showSpinner = false;
        this.template.querySelector('c-pds-Toast-Message')
            .showToast('Unexpected error: ' + error);
    });
}

    handleSubmit(event) {
        event.preventDefault && event.preventDefault();

        if (this.hasFileValidationError) {
            this.template.querySelector('c-pds-Toast-Message')
                .showToast('Please resolve the file upload errors before submitting.');
            return;
        }

        if (this.deliveryReceipts.length === 0 && this.taxLetters.length === 0) {
            this.template.querySelector('c-pds-Toast-Message')
                .showToast('Please attach at least one file before submitting.');
            return;
        }

        // Combine all files in one array with section info
        const allFiles = [...this.deliveryReceipts, ...this.taxLetters];

        // Batch size for upload - safe limit per batch
        const batchSize = 5;

        // Split files into batches
        const batches = [];
        for (let i = 0; i < allFiles.length; i += batchSize) {
            batches.push(allFiles.slice(i, i + batchSize));
        }

        this.showSpinner = true;

        // Upload batches sequentially to avoid trigger bulk issues
        const uploadBatch = (index = 0) => {
            if (index >= batches.length) {
                this.showSpinner = false;
                console.log('All file batches uploaded successfully');
                this.template.querySelector('c-pds-Toast-Message').showToast(this.label.documentsUplaodMsg);
                // Reload or redirect after successful upload
                this[NavigationMixin.GenerateUrl]({
                    type: 'standard__webPage',
                    attributes: { url: window.location.href }
                }).then(url => { window.location.href = url; });
                return;
            }

            const donationRequestObj = {
                id: this.recid,
                doneName: this.reqData.doneeName,
                authorizationNumber: this.reqData.reqName,
                deliveryReceipts: [],
                taxLetters: []
            };

            // Split files back into correct sections for current batch
            batches[index].forEach(file => {
                if (file.section === 'uploadDeliveryReceipt') {
                    donationRequestObj.deliveryReceipts.push(file);
                } else if (file.section === 'uploadTaxLetter') {
                    donationRequestObj.taxLetters.push(file);
                }
            });

            submitDeliveryDocuments({ donationReqDocuments: donationRequestObj })
                .then(response => {
                    console.log(` Batch ${index + 1}/${batches.length} uploaded successfully. Response:`, response);

                    uploadBatch(index + 1);
                })
                .catch(error => {
                    this.showSpinner = false;
                    console.error(' Upload error:', error);
                    this.template.querySelector('c-pds-Toast-Message').showToast('Error uploading files');
                });
        };

        uploadBatch();
    }

    removeDeliveryReceipt(event) {
        const index = event.target.dataset.index;
        this.deliveryReceipts.splice(index, 1);
        this.deliveryReceiptNames.splice(index, 1);
        this.deliveryReceipts = [...this.deliveryReceipts];
        this.deliveryReceiptNames = [...this.deliveryReceiptNames];
        this.updateButtonStatus();
    }

    removeTaxLetter(event) {
        const index = event.target.dataset.index;
        this.taxLetters.splice(index, 1);
        this.taxLetterNames.splice(index, 1);
        this.taxLetters = [...this.taxLetters];
        this.taxLetterNames = [...this.taxLetterNames];
        this.updateButtonStatus();
    }
    updateButtonStatus() {
        const noFiles = this.deliveryReceipts.length === 0 && this.taxLetters.length === 0;
        this.submitBtnStatus = noFiles;
        this.cancelBtnStatus = noFiles;
}
}