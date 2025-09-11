import { LightningElement, track, api, wire } from 'lwc';
import { CurrentPageReference } from 'lightning/navigation';
import { NavigationMixin } from 'lightning/navigation';
//Static Resource
import pdsMagnify from '@salesforce/resourceUrl/pdsMagnify';
//Apex
import getRelatedProducts from '@salesforce/apex/PDS_DashboardController.getRelatedProducts';
import getApplicationSettings from '@salesforce/apex/PDS_CustomMetadataHandler.getApplicationSettings';
import getPicklistValues from '@salesforce/apex/PDS_Utility.getPicklistValues';
import submitDonationRequest from '@salesforce/apex/PDS_DonationRequestController.submitDonationRequest';
import getDoneeOptions from '@salesforce/apex/PDS_DonationRequestController.getDoneeOptions';
import getDonationRequestDetails from '@salesforce/apex/PDS_DonationRequestController.getDonationRequestDetails';
import getAccountIdByUserId from '@salesforce/apex/PDS_DonationRequestController.getAccountIdByUserId';
//Labels
import draftMessage from '@salesforce/label/c.PDS_Draft_Saved_Msg';
import saveForLater from '@salesforce/label/c.PDS_SaveforLater';
import cancelReq from '@salesforce/label/c.PDS_CancelReq';
import goBackPopUp from '@salesforce/label/c.PDS_GoBackPopup';
import cancelBtn from '@salesforce/label/c.PDS_Cancel_Btn';
import discardChanges from '@salesforce/label/c.PDS_DiscardChanges';
import sendRequest from '@salesforce/label/c.PDS_SendRequest';
import areaToUpload from '@salesforce/label/c.PDS_FileAreaUpload';
import uploadNewFile from '@salesforce/label/c.PDS_UploadNewFile';
import uploadProposal from '@salesforce/label/c.PDS_UploadProposal';
import downloadProposal from '@salesforce/label/c.PDS_DownloadProposal';
import edit from '@salesforce/label/c.PDS_Edit';
import del from '@salesforce/label/c.PDS_Delete';
import createForm from '@salesforce/label/c.PDS_CreateForm';
import productLimitExceed from '@salesforce/label/c.PDS_ProductSelectionExceeded';
import budgetLimitExceed from '@salesforce/label/c.PDS_BudgetLimitExceed';
import addAnotherCountry from '@salesforce/label/c.PDS_AddCountry';
import expiration from '@salesforce/label/c.PDS_ExpirationDate';
import batchNum from '@salesforce/label/c.PDS_BatchNumber';
import localPartner from '@salesforce/label/c.PDS_LocalPartner';
import selectCountry from '@salesforce/label/c.PDS_SelectCountry';
import quantity from '@salesforce/label/c.PDS_Quantity';
import enterQuantity from '@salesforce/label/c.PDS_EnterQuantity';
import sap from '@salesforce/label/c.PDS_SAP';
import ndc from '@salesforce/label/c.PDS_NDC';
import mmop from '@salesforce/label/c.PDS_MMOP';
import generateForm from '@salesforce/label/c.PDS_GenerateForm';
import searchProducts from '@salesforce/label/c.PDS_SearchforProduct';
import pleaseSpecify from '@salesforce/label/c.PDS_PleaseSpecify';
import country from '@salesforce/label/c.PDS_Country';
import batch from '@salesforce/label/c.PDS_Batch';
import exp from '@salesforce/label/c.PDS_Exp';
import select from '@salesforce/label/c.PDS_Select';
import back from '@salesforce/label/c.PDS_Back';
import quantityExceeds from '@salesforce/label/c.PDS_Quantityexceeds';
import forBatch from '@salesforce/label/c.PDS_QuantityexceedsforBatch';
import reduceQuantEntered from '@salesforce/label/c.PDS_ReduceQuantityEntered';
import donee from '@salesforce/label/c.PDS_Donee';
import dType from '@salesforce/label/c.PDS_DonationType';
import applicantName from '@salesforce/label/c.PDS_ApplicantName';
import ponumber from '@salesforce/label/c.PDS_PO';
import taxInclusion from '@salesforce/label/c.PDS_TaxInclusion';
import doneeErrorMsg from '@salesforce/label/c.PDS_DoneeErrorMsg';
import dTypeErrorMsg from '@salesforce/label/c.PDS_DonationTypeErrorMsg';
import minExpirationDating from '@salesforce/label/c.PDS_MinExpiriationDate';
import minExpirationDatingErrMsg from '@salesforce/label/c.PDS_MinExpiriationDateErrorMsg';
import applicantNameErrorMsg from '@salesforce/label/c.PDS_ApplicantNameErrorMsg';
import poErrorMsg from '@salesforce/label/c.PDS_POErrorMsg';
import qtyValidErrorMsg from '@salesforce/label/c.PDS_QtyValidError';
import documentTags from '@salesforce/label/c.PDS_Documenttags';


//Static Resource
import PDSApplicationForm from '@salesforce/resourceUrl/PDSApplicationForm';
import { loadStyle,loadScript } from 'lightning/platformResourceLoader';
import PDSDashboardcss from '@salesforce/resourceUrl/PDSDashboardcss';
import xlsxLib from '@salesforce/resourceUrl/PDSwriteExcelFile';

export default class PdsDonationForm extends NavigationMixin(LightningElement) {
  @api dtype;

  @track productOptions = [];
  @track isDropdownOpen = false;
  @track submitDisabled = true;
  @track allProducts;
  doneeList;
  donationTypes = [];
  minExpDating = [];
  fileFormats = [];
  @track saveForLaterEnable = false;
  showSpinner = false;
  appTypeMsg;
  dropdownMenu = false;
  @track fileConfirmation = false;
  @track goBackPopup = false;

  @track mmopRequest = {};
  appSettings = [];
  donationType;
  proposalId;
  pdsMagnify = pdsMagnify;
  searchKey = '';
  @track noResultsFound = true;
  currentDate;
  mmopType = true;
  requestStatus;
  shippingStatus;
  lineItemShippingStatus;
  prodId;
  lineItemId;
  drCountry;
  tabletsReq;
  localPartner;
  productsPage = false;
  requestPage = false;
  initialLoad = true;
  countryOptions = [];
  totalValue = 0.00;
  @track budgetError = false;
  @track maxProductsError = false;
  @track validationResults = [];
  @track isExcessProduct = false;
  isSpecialReq = false;
  toCompare;
  editMMOPRequestData;
  editExcessType;
  @track isFileRequired = false;
  deletedLineItemIds = [];
  xlsxInitialized = false;
  XLSX;
  labels = {
    draftMessage,
    saveForLater,
    cancelReq,
    goBackPopUp,
    cancelBtn,
    discardChanges,
    sendRequest,
    areaToUpload,
    uploadNewFile,
    uploadProposal,
    downloadProposal,
    edit,
    del,
    createForm,
    productLimitExceed,
    budgetLimitExceed,
    addAnotherCountry,
    expiration,
    batchNum,
    localPartner,
    selectCountry,
    quantity,
    enterQuantity,
    sap,
    ndc,
    mmop,
    generateForm,
    searchProducts,
    pleaseSpecify,
    country,
    quantity,
    sap,
    ndc,
    batch,
    exp,
    select,
    back,
    quantityExceeds,
    forBatch,
    reduceQuantEntered,
    donee,
    dType,
    applicantName,
    ponumber,
    taxInclusion,
    doneeErrorMsg,
    dTypeErrorMsg,
    minExpirationDating,
    minExpirationDatingErrMsg,
    poErrorMsg,
    qtyValidErrorMsg,
    documentTags
  };

  doneeObj = { label: donee, required: true, errorMsg: doneeErrorMsg, name: 'doneeName' };
  donationTypeObj = { label: dType, required: false, errorMsg: dTypeErrorMsg, readonly: true, name: 'donationType' };
  minExpDateObj = { label: minExpirationDating, required: false, errorMsg: minExpirationDatingErrMsg, readonly: false, name: 'minExpDating' };
  applicantNameObj = { label: applicantName, required: true, errorMsg: applicantNameErrorMsg, maxlength: 100, name: 'applicantName' };
  poNumberObj = { label: ponumber, required: true, errorMsg: poErrorMsg, maxlength: 20, name: 'poNumber' };
  taxReportObj = { label: taxInclusion, required: false, errorMsg: '', name: 'taxValue' };


  async connectedCallback() {
    setTimeout(() => {
      window.scrollTo(0, 0);
    }, 100);
    Promise.all([
      loadStyle(this, PDSDashboardcss)
    ])

    await this.mmopAppSettingsMethod();
    await this.getDoneeOptionsMethod('MMOP');
    this.getPicklistOptions('PDS_Product_Line_Item__c', 'PDS_Country__c', 'countryOptions');
    this.getPicklistOptions('PDS_Donation_Request__c', 'PDS_Donation_Type__c', 'donationTypes');
    this.getPicklistOptions('PDS_Donation_Request__c', 'PDS_Minimum_Expiration_Dating__c', 'minExpDating');
    const today = new Date();
    const month = ('0' + (today.getMonth() + 1)).slice(-2);
    const day = ('0' + today.getDate()).slice(-2);
    const year = today.getFullYear();
    this.currentDate = `${year}-${month}-${day}`;

    const path = window.location.pathname;
    if (path.includes('/edit')) {
      this.isEditForm = true;
      // await this.editMMOPData();
      await this.loadOrEditMMOPData();
    } else {
      //this.saveForLaterEnable = (this.mdpType) ? true : false;
    }
    window.addEventListener('scroll', this.handleScroll.bind(this));
    getAccountIdByUserId()
      .then(result => {
        if (!this.mmopRequest.doneeId) {
          this.mmopRequest.doneeId = result;
        }
      })
      .catch(error => {
        console.error('Error fetching Account ID: ', error);
      });
  }
  
   renderedCallback() {
        if (this.xlsxInitialized) return;

        loadScript(this, xlsxLib)
            .then(() => {
                this.XLSX = window.XLSX;
                this.xlsxInitialized = true;
                console.log('XLSX loaded', this.XLSX);
            })
            .catch(error => {
                console.error('Error loading XLSX', error);
            });
    }
  // Helper function to update saveForLaterEnable based on URL and status
  updateSaveForLaterEnable() {
    const path = window.location.pathname;
    const isEditForm = path.includes('/edit');
    if (!isEditForm) {
      this.saveForLaterEnable = true;
    } else {
      this.saveForLaterEnable = this.mmopRequest.requestStatus === 'Draft';
    }

    console.log('saveForLaterEnable is now: ' + this.saveForLaterEnable);
  }

  // async loadExistingData() {
  //   console.log('MMOP load Form Called');
  //   this.showSpinner = true;
  //   try {
  //     const result = await getDonationRequestDetails({ donationRequestId: this.mmopRequest.donationReqId });
  //     if (result) {
  //       this.editMMOPRequestData = result;
  //       this.mapMMOPEditData();
  //       this.showSpinner = false;
  //     }
  //     console.log('getDonationRequestDetails Result MMOP' + JSON.stringify(result));
  //   } catch (error) {
  //     console.error('getDonationRequestDetails Error MMOP' + error);
  //   }
  // }

  // async editMMOPData() {
  //   console.log('MMOP Edit Form Called');
  //   this.showSpinner = true;

  //   const currentUrl = window.location.href;
  //   const urlParams = new URLSearchParams(new URL(currentUrl).search);
  //   let donationReqId = urlParams.get('id');

  //   try {
  //     const result = await getDonationRequestDetails({ donationRequestId: donationReqId });
  //     if (result) {
  //       this.editMMOPRequestData = result;
  //       this.saveForLaterEnable = result.requestStatus === 'Draft';
  //       console.log('this.saveForLaterEnable' + this.saveForLaterEnable);
  //       this.donationType = this.editMMOPRequestData.donationType;
  //       this.editExcessType = this.donationType == 'Excess Product Donation';
  //       this.isSpecialReq = (this.donationType == 'Disaster Response' || this.donationType == 'Special Request') ? true : false;
  //       this.mmopRequest.proposalId = result.proposalId;
  //       this.getDonationProducts();
  //       this.showSpinner = false;
  //       this.mapMMOPEditData();
  //     }
  //     console.log('getDonationRequestDetails Result MMOP' + JSON.stringify(result));
  //   } catch (error) {
  //     console.error('getDonationRequestDetails Error MMOP' + error);
  //   }
  // }
  async loadOrEditMMOPData() {
    console.log('MMOP Data Load/Edit Called');
    this.showSpinner = true;

    try {
      let donationReqId = this.mmopRequest.donationReqId;
      if (!donationReqId) {
        const urlParams = new URLSearchParams(window.location.search);
        donationReqId = urlParams.get('id');
      }

      if (!donationReqId) {
        console.error('No donation request ID found!');
        this.showSpinner = false;
        return;
      }

      const result = await getDonationRequestDetails({ donationRequestId: donationReqId });
      if (result) {
        this.editMMOPRequestData = result;
        this.saveForLaterEnable = result.requestStatus === 'Draft';

        this.donationType = result.donationType;
        this.editExcessType = this.donationType === 'Excess Product Donation';
        this.isSpecialReq = (this.donationType == 'Disaster Response' || this.donationType == 'Special Request') ? true : false;

        this.mmopRequest.proposalId = result.proposalId;
        this.getDonationProducts();
        this.showSpinner = false;
        this.mapMMOPEditData();
      }

      console.log('getDonationRequestDetails Result MMOP:', JSON.stringify(result));
    } catch (error) {
      console.error('getDonationRequestDetails Error MMOP:', error);
    } finally {
      this.showSpinner = false;
    }
  }



  mapMMOPEditData() {
    try {
      console.log('mapEditData Called' + JSON.stringify(this.editMMOPRequestData));
      let totalValue = 0.00;
      let reqData = this.editMMOPRequestData;

      this.mmopRequest.recordTypeName = 'MMOP';
      this.mmopRequest.donationReqId = reqData.donationReqId;
      this.mmopRequest.taxValue = reqData.taxValue ?? this.appSettings.pds_default_tax_inclusion__c;
      this.mmopRequest.doneeId = reqData.doneeId;
      this.mmopRequest.doneeName = reqData.doneeId;
      this.mmopRequest.donationType = reqData.donationType;
      this.mmopRequest.applicantName = reqData.applicantName;
      this.mmopRequest.requestStatus = reqData.requestStatus;
      // this.saveForLaterEnable = (this.requestStatus === 'Draft');
      this.mmopRequest.shippingStatus = reqData.shippingStatus;
      this.mmopRequest.proposalDocName = reqData.proposalDocName;
      this.proposalDocName = reqData.proposalDocName;
      this.mmopRequest.proposalId = reqData.proposalId;
      this.mmopRequest.minExpDate = reqData.minExpDate;
      this.mmopRequest.poNumber = reqData.poNumber;
      this.mmopRequest.totalValue = reqData.totalValue.toFixed(2);
      this.totalValue = 0.00;
      this.mmopRequest.approver = reqData.approver ? reqData.approver : this.appSettings.pds_approver_username__c;
      this.mmopRequest.reviewer = reqData.reviewer ? reqData.reviewer : this.appSettings.pds_reviewer_username__c;

      const productDict = {};

      // Ensure that allProducts is defined and is an array before attempting to iterate
      if (Array.isArray(this.allProducts) && this.allProducts.length > 0) {
        this.allProducts.forEach(product => {
          productDict[product.productId] = product;
        });
        console.log('Line 160' + JSON.stringify(productDict));
      } else {
        console.warn('No products available in allProducts.');
      }
      const productsListMap = {};

      // const path = window.location.pathname;
      // console.log('path-363--' + path);
      // const isEditTrue = path.includes('/edit');
      // console.log('path-isEditTrue--' + isEditTrue);
      // const requestStatus = reqData.requestStatus;
      // console.log('path-requestStatus--' + requestStatus);

      if (Array.isArray(reqData.productLineItems) && reqData.productLineItems.length > 0) {
        reqData.productLineItems.forEach(item => {
          console.log('Line 165' + JSON.stringify(item));

          const productId = item.productId;
          if (productDict[productId]) {
            const productDetails = productDict[productId];
            console.log('Line 169' + JSON.stringify(productDetails));

            // if ((!isEditTrue || (isEditTrue && requestStatus === 'Draft')) && (item.totalOriginalQty === undefined || item.totalOriginalQty === null))
            //  {
            //   let tabletsReqVal = 0;
            //   if (typeof item.tabletsReq === 'string') {
            //     tabletsReqVal = parseInt(item.tabletsReq.replace(/,/g, ''), 10) || 0;
            //   } else if (typeof item.tabletsReq === 'number') {
            //     tabletsReqVal = item.tabletsReq;
            //   }
            //   item.totalOriginalQty = tabletsReqVal;
            //   console.log(`Set totalOriginalQty for lineItemId ${item.lineItemId} to ${tabletsReqVal}`);
            // }
            if (!productsListMap[productId]) {
              // let excessQtyList = this.convertExcessQty(productDetails.availableQty);
              // let tooltipText = excessQtyList
              //   .map(batch => `Batch: ${batch.batch}, Qty: ${batch.qty}`)
              //   .join(' | ');
              productsListMap[productId] = {
                productId: productDetails.productId,
                prodName: productDetails.productName,
                sapCode: productDetails.productSap,
                // availableQty: productDetails.availableQty,
                availableQty: productDetails.availableQty ? parseFloat(productDetails.availableQty).toLocaleString('en-US') : 'N/A',
                isColdChain: productDetails.isColdChain,
                // totalAvailableQty: productDetails.totalAvailableQty,
                totalAvailableQty: productDetails.totalAvailableQty ? parseFloat(String(productDetails.totalAvailableQty).replace(/,/g, '')).toLocaleString('en-US') : 'N/A',
                productPrice: productDetails.actualSalePrice ? parseFloat(productDetails.actualSalePrice).toFixed(2) : productDetails.actualSalePrice,
                uiproductPrice: productDetails.productPrice ? Number(productDetails.productPrice).toLocaleString('en-US', { minimumFractionDigits: 2, maximumFractionDigits: 2 }) : productDetails.productPrice,
                actualProductPrice: productDetails.actualProductPrice ? parseFloat(productDetails.actualProductPrice).toFixed(2) : productDetails.actualProductPrice,
                ndcNumber: productDetails.ndcNumber,
                productLineItems: [],
                excessQtyList: this.convertExcessQty(productDetails.availableQty)
                // totalOriginalQty: productDetails.totalOriginalQty
                // excessQtyTooltip: excessQtyTooltip
                // excessQtyTooltip: tooltipText
              };
            }

            let formattedExpDate = '';
            if (item.expDate) {
              const date = new Date(item.expDate);
              formattedExpDate = date.toLocaleDateString('en-US');
            }

            let totalPrice = '0.00';
            if (item.tabletsReq && !isNaN(item.tabletsReq)) {
              totalPrice = (productDetails.productPrice * Number(item.tabletsReq)).toFixed(2);
            }

            productsListMap[productId].productLineItems.push({
              lineItemId: item.lineItemId,
              productId: productDetails.productId,
              tabletsReq: item.tabletsReq ?? '',
              uiTabletsReq: item.tabletsReq ? Number(item.tabletsReq).toLocaleString('en-US') : '',
              country: item.country ?? '',
              actualSalePrice: productDetails.productPrice,
              actualproductPrice: productDetails.actualProductPrice,
              totalPrice: parseFloat(totalPrice).toLocaleString(undefined, { minimumFractionDigits: 2, maximumFractionDigits: 2 }),
              localPartner: item.localPartner ?? '',
              batchNumber: item.batchNumber ?? '',
              expDate: item.expDate ?? '',
              expDateUS: formattedExpDate ?? '',
              // availableQty: item.availableQty ?? '',
              showDropdown: false,
              shippingStatus: item.shippingStatus ?? "Pending",
              batchNumbers: productDetails.batchNumbers ?? undefined,
              // totalAvailableQty: productDetails.totalAvailableQty,
              totalAvailableQty: productDetails.totalAvailableQty ? parseFloat(productDetails.totalAvailableQty).toLocaleString('en-US') : 'N/A',
            });
            totalValue = (parseFloat(totalValue) + parseFloat(totalPrice)).toFixed(2);
          }
        });
        this.totalValue = parseFloat(totalValue).toLocaleString(undefined, { minimumFractionDigits: 2, maximumFractionDigits: 2 });

      } else {
        console.warn('No product line items found in reqData.productLineItems.');
      }

      this.mmopRequest.productsList = Object.values(productsListMap);
      this.toCompare = JSON.parse(JSON.stringify(this.mmopRequest.productsList));
      console.log('Line 188' + JSON.stringify(this.mmopRequest.productsList));

      this.fileConfirmation = (this.proposalDocName) ? true : false;
      console.log('Doc Name ' + this.mmopRequest.proposalDocName);
      if (this.mmopRequest.proposalDocName) {
        this.fileTypeError('uploadProposal', false, this.mmopRequest.proposalDocName, '');
      }
      this.checkTotalProducts();
      this.calculateBudget();
      this.calculateAvailableQty();
      console.log('getDonationRequestDetails Result MMOP Mapped Data' + JSON.stringify(this.mmopRequest));
    } catch (error) {
      console.error('mapData Error ', error.message);
    }
  }

  //Added to disable the products input.
  get isInputDisabled() {
    const status = this.mmopRequest.requestStatus;
    return status === 'Products Ordered' || status === 'Closed';
  }

  async getPicklistOptions(objectApiName, fieldApiName, fieldName) {
    try {
      const data = await getPicklistValues({ objectApiName: objectApiName, fieldApiName: fieldApiName });
      if (data) this[fieldName] = data;
      console.log('Picklist Options ' + JSON.stringify(this.donationTypes));
    } catch (error) {
      console.error('getPicklistOptions ' + { error });
    }
  }

  async getDoneeOptionsMethod(programName) {
    console.log('getDoneeOptionsMethod MMOP ');
    try {
      const data = await getDoneeOptions({ programName: programName });
      if (data) this.doneeLists = data;
      console.log('getDoneeOptionsMethod MMOP Result' + JSON.stringify(data));
    } catch (error) {
      console.error('getDoneeOptionsMethod ' + JSON.stringify(error));
    }
  }

  setupMMOPObject() {
    this.mmopRequest = {
      donationReqId: '',
      recordTypeName: 'MMOP',
      requestSubmitDate: new Date(),
      doneeId: '',
      donationType: this.donationType ?? '',
      applicantName: '',
      minExpDate: '',
      poNumber: '',
      proposalDocument: '',
      proposalDocName: '',
      proposalId: this.proposalId,
      totalValue: this.totalValue ?? 0.00,
      taxValue: this.appSettings.pds_default_tax_inclusion__c,
      requestStatus: this.requestStatus ? this.requestStatus : this.appSettings.pds_request_status__c,
      shippingStatus: this.shippingStatus ? this.shippingStatus : this.appSettings.pds_shipping_status__c,
      approver: this.appSettings.pds_approver_username__c,
      reviewer: this.appSettings.pds_reviewer_username__c,
      productsList: [
      ],
    }
    console.log('setupMMOPObject ' + JSON.stringify(this.mmopRequest));
  }

  @wire(CurrentPageReference)
  wiredStateParameters(currentPageReference) {
    if (currentPageReference) {
      this.donationType = currentPageReference.state.name;
      this.proposalId = currentPageReference.state.pid;
      this.mmopRequest.proposalId = this.proposalId;
      this.isExcessProduct = (this.donationType == 'Excess Product Donation') ? true : false;
      this.isSpecialReq = (this.donationType == 'Disaster Response' || this.donationType == 'Special Request') ? true : false;
      if (this.donationType != '') this.getDonationProducts();
    }
    console.log('this.donationType' + JSON.stringify(this.donationType));
  }

  async mmopAppSettingsMethod() {
    console.log('mmopAppSettingsMethod Called');
    try {
      const data = await getApplicationSettings({ flowDeveloperName: 'MMOP_Flow_Settings' });
      if (data) {
        this.appSettings = data;
        console.log('mmopAppSettingsResult ' + JSON.stringify(data));
        this.setupMMOPObject();
        const fileFormatsString = this.appSettings.pds_accepted_file_formats__c;
        this.fileFormats = fileFormatsString?.includes(',') ? fileFormatsString.split(',') : fileFormatsString;
        console.log('404--' + this.fileFormats);
      }
    } catch (error) {
      console.error({ error });
    }
  }

  get taxOptions() {
    return [
      { label: 'Yes', value: 'Yes' },
      { label: 'No', value: 'No' },
    ];
  }

  handleChange(event) {
    console.log('Handle Change');
    this.searchKey = event.target.value;
    this.isDropdownOpen = true;
    if (this.searchKey) {
      this.productOptions = this.allProducts
        .filter(product => product.productName.toLowerCase().includes(this.searchKey.toLowerCase()));
    } else {
      this.productOptions = this.allProducts;
    }
    //this.noResultsFound = (this.productOptions.length>0) ? false : true;
  }

  selectedProduct(event) {
    console.log('Selected Product ' + event.currentTarget.dataset.id + ':::' + event.currentTarget.dataset.sap + '::::' + event.currentTarget.dataset.iscold);
    const { id, sap, price, name, ndc, iscold, acs, qty, totalqty } = event.currentTarget.dataset;
    // const currentRequestStatus = this.mmopRequest.requestStatus;
    // console.log('Current Request Status: ' + currentRequestStatus);
    // let shouldEnableSaveForLater = (currentRequestStatus === 'Draft');
    let excessProduct = '';
    if (id != '') {
      this.noResultsFound = false;
      let productExists = this.mmopRequest.productsList.some(product => product.productId === id);

      if (this.donationType == 'Excess Product Donation') {
        excessProduct = this.productOptions.find(product => product.productId === id);
      }
      if (!productExists) {
        let product = {
          productId: id ?? '',
          prodName: name ?? '',
          sapCode: sap ?? '',
          isColdChain: (iscold == "true") ? true : false,
          productPrice: price ? parseFloat(price).toFixed(2) : '',
          uiproductPrice: price ? parseFloat(price).toLocaleString('en-US', { minimumFractionDigits: 2, maximumFractionDigits: 2 }) : '',
          actualProductPrice: acs ? parseFloat(acs).toFixed(2) : '',
          // availableQty: qty ?? 'N/A',
          availableQty: qty ? parseFloat(qty).toLocaleString('en-US') : 'N/A',
          excessQty: excessProduct ? excessProduct.availableQty : {},
          // totalAvailableQty: totalqty ?? '',
          totalAvailableQty: totalqty ? parseFloat(totalqty.toString().replace(/,/g, '')).toLocaleString('en-US') : 'N/A',
          ndcNumber: ndc ?? '',
          productLineItems: [{
            lineItemId: this.generateUniqueId(),
            productId: id,
            tabletsReq: '',
            country: '',
            totalPrice: '0.00',
            actualSalePrice: price,
            actualproductPrice: acs,
            localPartner: '',
            batchNumber: '',
            expDate: '',
            showDropdown: false,
            shippingStatus: this.appSettings.pds_shipping_status__c,
            batchNumbers: excessProduct.batchNumbers ?? undefined
          }],
        };

        product.excessQtyList = this.convertExcessQty(product.excessQty);
        product.excessQtyTooltip = product.excessQtyList.length
          ? product.excessQtyList.map(batch => `Batch: ${batch.batch}, Qty: ${batch.qty}`).join(' | ')
          : '';
        this.mmopRequest.productsList.push(product);
        this.submitDisabled = false;
        this.productsPage = true;
        // this.saveForLaterEnable = true;
        // this.saveForLaterEnable = shouldEnableSaveForLater;
        this.updateSaveForLaterEnable();
        console.log('this.saveForLaterEnable-->' + this.saveForLaterEnable);
      }
      this.calculateBudget();
      if (this.mmopRequest.productsList.length > 0) {
        this.checkValidCountry();
      }
      console.log('selectedProduct ' + JSON.stringify(this.mmopRequest));
    }
  }


  // convertExcessQty(excessQty) {
  //   if (!excessQty || typeof excessQty !== 'object') {
  //     return [];
  //   }
  //   return Object.keys(excessQty).map(batchNumber => ({
  //     batch: batchNumber,
  //     qty: excessQty[batchNumber]
  //   }));
  // }

  // convertExcessQty(excessQty) {
  //   if (!excessQty || typeof excessQty !== 'object' || Object.keys(excessQty).length === 0) {
  //     return [{ batch: 'N/A', qty: 'N/A' }];
  //   }
  //   return Object.keys(excessQty).map(batchNumber => ({
  //     batch: batchNumber,
  //     qty: excessQty[batchNumber] || 'N/A'
  //   }));
  // }
  convertExcessQty(excessQty) {
    if (!excessQty || typeof excessQty !== 'object' || Object.keys(excessQty).length === 0) {
      return [{ batch: 'N/A', qty: 'N/A' }];
    }

    return Object.keys(excessQty).map(batchNumber => {
      const rawQty = excessQty[batchNumber];
      const formattedQty =
        rawQty != null && !isNaN(rawQty)
          ? parseFloat(rawQty).toLocaleString('en-US')
          : 'N/A';

      return {
        batch: batchNumber,
        qty: formattedQty
      };
    });
  }



  addCountry(event) {
    try {
      this.checkValidCountry();
      let excessProduct = '';
      const prodId = event.currentTarget.dataset.id;
      const { price, acs } = event.currentTarget.dataset;

      const product = this.mmopRequest.productsList.find(prod => prod.productId === prodId);
      console.log('add Country ' + acs + ':::' + product.actualProductPrice + JSON.stringify(product));
      if (this.donationType == 'Excess Product Donation') {
        excessProduct = this.productOptions.find(product => product.productId === prodId);
      }

      if (product) {
        const lineItemId = this.generateUniqueId();
        product.productLineItems.push({
          lineItemId: lineItemId,
          productId: prodId,
          tabletsReq: '',
          totalPrice: '0.00',
          actualSalePrice: price,
          actualproductPrice: acs,
          country: '',
          batchNumber: '',
          expDate: '',
          localPartner: '',
          showDropdown: false,
          // shippingStatus: this.appSettings.pds_shipping_status__c,
          shippingStatus: this.shippingStatus ? this.shippingStatus : this.appSettings.pds_shipping_status__c,
          batchNumbers: excessProduct.batchNumbers ?? undefined
        });
      } else {
        console.error(`Product with ID ${prodId} not found in products list.`);
      }
    } catch (e) {
      console.error('error' + e.message);
    }
  }

  checkValidCountry() {
    this.allValid = [
      ...this.template.querySelectorAll('lightning-input,lightning-combobox,lightning-textarea,lightning-radio-group'),
    ].reduce((validSoFar, inputCmp) => {
      inputCmp.reportValidity();
      return validSoFar && inputCmp.checkValidity();
    }, true);
  }

  generateUniqueId() {
    return 'lineItem_' + Math.random().toString(36).substr(2, 9);
  }

  // handleDeleteLineItem(event) {
  //   const { id, prodid, del } = event.currentTarget.dataset;
  //   const productIndex = this.mmopRequest.productsList.findIndex(product => product.productId === prodid);

  //   if (productIndex !== -1) {
  //     const product = this.mmopRequest.productsList[productIndex];

  //     product.productLineItems.forEach((lineItem, index) => {
  //       if (lineItem.lineItemId === id) {
  //         product.productLineItems.splice(index, 1);

  //         if (product.productLineItems.length === 0) {
  //           this.mmopRequest.productsList.splice(productIndex, 1);
  //         }
  //       }
  //     });
  //   } else {
  //     console.error(`Product with ID ${prodid} not found.`);
  //   }

  //   this.checkTotalProducts(del);
  //   this.calculateBudget();
  //   this.calculateAvailableQty();
  // }


  // handleDeleteProduct() {
  //   const { id } = event.currentTarget.dataset;

  //   const productIndex = this.mmopRequest.productsList.findIndex(product => product.productId === id);

  //   if (productIndex !== -1) {
  //     this.mmopRequest.productsList.splice(productIndex, 1);
  //   } else {
  //     console.error(`Product with ID ${id} not found in products list.`);
  //   }

  //   this.checkTotalProducts();
  //   this.calculateBudget();
  //   this.calculateAvailableQty();
  // }

  handleDeleteLineItem(event) {
    const { id, prodid, del } = event.currentTarget.dataset;
    console.log(`handleDeleteLineItem called - Line Item ID: ${id}, Product ID: ${prodid}, Delete Type: ${del}`);
    const productIndex = this.mmopRequest.productsList.findIndex(product => product.productId === prodid);
    console.log(`Product Index Found: ${productIndex}`);

    if (productIndex !== -1) {
      let product = this.mmopRequest.productsList[productIndex];
      console.log('Product before deletion:', JSON.stringify(product));

      // Capture the ID of deleted line item
      const deletedItem = product.productLineItems.find(lineItem => lineItem.lineItemId === id);
      if (deletedItem && deletedItem.lineItemId) {
        this.deletedLineItemIds.push(deletedItem.lineItemId);
        console.log(`Deleted Line Item ID stored: ${deletedItem.lineItemId}`);
      }

      // Filter out the deleted line item
      product.productLineItems = product.productLineItems.filter(lineItem => lineItem.lineItemId !== id);
      console.log('Updated Product after deleting line item:', JSON.stringify(product));

      // If no line items remain, remove the entire product
      if (product.productLineItems.length === 0) {
        console.log(`No remaining line items. Removing Product ID: ${prodid}`);
        this.mmopRequest.productsList.splice(productIndex, 1);
      }

      // Force LWC reactivity update
      this.mmopRequest = { ...this.mmopRequest };
      console.log('Updated mmopRequest:', JSON.stringify(this.mmopRequest));
    } else {
      console.error(`Product with ID ${prodid} not found.`);
    }

    this.checkTotalProducts(del);
    this.calculateBudget();
    this.calculateAvailableQty();
  }
  handleDeleteProduct(event) {
    const { id } = event.currentTarget.dataset;
    console.log(`handleDeleteProduct called - Product ID: ${id}`);
    const productIndex = this.mmopRequest.productsList.findIndex(product => product.productId === id);
    console.log(`Product Index Found: ${productIndex}`);

    if (productIndex !== -1) {
      let product = this.mmopRequest.productsList[productIndex];
      console.log('Product before deletion:', JSON.stringify(product));
      // Store all line item IDs for deletion before removing the product
      product.productLineItems.forEach(lineItem => {
        if (lineItem.lineItemId) {
          this.deletedLineItemIds.push(lineItem.lineItemId);
          console.log(`Deleted Line Item ID stored: ${lineItem.lineItemId}`);
        }
      });

      // Remove the product from the list
      this.mmopRequest.productsList.splice(productIndex, 1);
      console.log(`Product ID ${id} removed from products list.`);
      // Force LWC reactivity update
      this.mmopRequest = { ...this.mmopRequest };
      console.log('Updated mmopRequest:', JSON.stringify(this.mmopRequest));
    } else {
      console.error(`Product with ID ${id} not found in products list.`);
    }

    this.checkTotalProducts();
    this.calculateBudget();
    this.calculateAvailableQty();
  }



  checkTotalProducts(del) {
    console.log('del ' + del);
    let dele = (del == "true") ? true : false;
    if (this.mmopRequest.productsList.length === 0) {
      this.noResultsFound = true;
      this.requestPage = false;
      this.budgetError = false;
      this.productsPage = false;
      this.saveForLaterEnable = false;
      this.submitDisabled = true;
    } else if (dele || this.isEditForm) {
      this.noResultsFound = false;
      this.requestPage = false;
      this.productsPage = true;
      this.submitDisabled = false;
      this.saveForLaterEnable = (this.editMMOPRequestData.requestStatus == 'Draft') ? true : false;
    }
  }

  getDonationProducts() {
    console.log('donationType ' + this.donationType);
    console.log(' ProposalId' + this.proposalId);
    this.proposalId = this.proposalId ?? this.mmopRequest.proposalId;
    getRelatedProducts({ donationType: this.donationType, proposalId: this.proposalId })
      .then(result => {
        if (this.donationType == 'Excess Product Donation') {
          this.excessProductList(result);
        } else {
          this.productOptions = result;
          this.allProducts = result;
          if (this.isEditForm) this.mapMMOPEditData();
        }
        if (result && result.length > 0) {
          this.proposalName = result[0].proposalName;
        }
        console.log('getRelatedProducts Result ', JSON.stringify(result));
      })
      .catch(error => {
        console.error('getRelatedProducts Error: ', JSON.stringify(error));
         console.error('getRelatedProducts Error: ', error);
      });
  }

    // getExportRowsForExcessDonation() {
    //     const data = this.productOptions;
    //     const exportRows = [];
    //     data.forEach(product => {
    //         if (!product.batchNumbers || product.batchNumbers.length === 0) {
    //             // No batch info, export product level row
    //             exportRows.push({
    //                 productName: product.productName,
    //                 productSap: product.productSap,
    //                 productPrice: product.productPrice,
    //                 actualProductPrice: product.actualProductPrice,
    //                 batchNumber: '',
    //                 expDate: '',
    //                 availableQty: '',
    //                 ndcNumber: product.ndcNumber
    //             });
    //         } else {
    //             product.batchNumbers.forEach(bn => {
    //                 exportRows.push({
    //                     productName: product.productName,
    //                     productSap: product.productSap,
    //                     productPrice: product.productPrice,
    //                     actualProductPrice: product.actualProductPrice,
    //                     batchNumber: bn.value,
    //                     expDate: product.expDateMap ? product.expDateMap[bn.value] : '',
    //                     availableQty: product.availableQty ? product.availableQty[bn.value] : '',
    //                     ndcNumber: product.ndcNumber
    //                 });
    //             });
    //         }
    //     });
    //     console.log('exportRows'+JSON.stringify(exportRows));
    //     console.log('exportRows'+exportRows);
    //     return exportRows;
    // }

getExportRowsForExcessDonation() {
    const data = this.productOptions;
    const exportRows = [];

    data.forEach(product => {
        if (!product.batchNumbers || product.batchNumbers.length === 0) {
            // No batch info, export product level row
            exportRows.push({
                productName: product.productName,
                availableQty: product.availableQty ? Number(product.availableQty).toLocaleString("en-US") : "",
                productSap: product.productSap,
                ndcNumber: product.ndcNumber,
                batchNumber: '',
                expDate: ''
            });
        } else {
            product.batchNumbers.forEach(bn => {
                let rawDate = product.expDateMap ? product.expDateMap[bn.value] : "";
                let formattedDate = "";

                if (rawDate) {
                    // Convert string like "2030-05-23" → Date → "MM/dd/yyyy"
                    let d = new Date(rawDate);
                    if (!isNaN(d)) {
                        formattedDate = `${String(d.getMonth() + 1).padStart(2, "0")}/${String(d.getDate()).padStart(2, "0")}/${d.getFullYear()}`;
                    }
                }

                exportRows.push({
                    productName: product.productName,
                    availableQty: product.availableQty && product.availableQty[bn.value] != null
                        ? Number(product.availableQty[bn.value]).toLocaleString("en-US")
                        : "",
                    productSap: product.productSap,
                    ndcNumber: product.ndcNumber,
                    batchNumber: bn.value,
                    expDate: formattedDate
                });
            });
        }
    });

    return exportRows;
}

  // downloadXls() {
  //     let dataToExport = [];
  //     if (this.donationType === 'Excess Product Donation') {
  //         dataToExport = this.getExportRowsForExcessDonation()
  //         console.log('ExcessproductXLS', JSON.stringify(dataToExport));
  //     } else {
  //         dataToExport = this.allProducts;
  //         console.log('productXLS', JSON.stringify(dataToExport));
  //     }
  //     let fileName = (this.proposalName ? this.proposalName : "DonationProducts") + ".xlsx";
  //     console.log('ProposalfileName'+fileName)

  //     let table = `
  //         <html xmlns:o="urn:schemas-microsoft-com:office:office"
  //               xmlns:x="urn:schemas-microsoft-com:office:excel"
  //               xmlns="http://www.w3.org/TR/REC-html40">
  //         <head>
  //           <meta charset="UTF-8">
  //           <!--[if gte mso 9]>
  //           <xml>
  //             <x:ExcelWorkbook>
  //               <x:ExcelWorksheets>
  //                 <x:ExcelWorksheet>
  //                   <x:Name>Sheet1</x:Name>
  //                   <x:WorksheetOptions><x:DisplayGridlines/></x:WorksheetOptions>
  //                 </x:ExcelWorksheet>
  //               </x:ExcelWorksheets>
  //             </x:ExcelWorkbook>
  //           </xml>
  //           <![endif]-->
  //         </head>
  //         <body>
  //           <table border="1">
  //             <tr>
  //               <th>Product Name</th>
  //               <th>Available Quantity</th>
  //               <th>SAP Code</th>
  //               <th>NDC Number</th>
  //               <th>Batch Number</th>
  //               <th>Expiration Date</th>
  //             </tr>`;

  //     dataToExport.forEach(row => {
  //         table += `
  //             <tr>
  //               <td>${row.productName ?? ''}</td>
  //               <td>${row.availableQty ?? ''}</td>
  //               <td>${row.productSap ?? ''}</td>
  //               <td>${row.ndcNumber ?? ''}</td>
  //               <td>${row.batchNumber ?? ''}</td>
  //               <td style="mso-number-format:'mm\\/dd\\/yyyy';">${this.formatDate(row.expDate)}</td>
  //             </tr>`;
  //     });

  //     table += `
  //           </table>
  //         </body>
  //         </html>`;

  //     if (window.navigator && window.navigator.msSaveOrOpenBlob) {
  //         const blob = new Blob([table], { type: "application/vnd.ms-excel;charset=utf-8" });
  //         // window.navigator.msSaveOrOpenBlob(blob, "DonationProducts.xls");
  //         window.navigator.msSaveOrOpenBlob(blob, fileName); 

  //     } else {
  //         const uri = 'data:application/vnd.ms-excel;charset=utf-8,' + encodeURIComponent(table);
  //         const link = document.createElement('a');
  //         link.href = uri;
  //         link.download = fileName;
  //         document.body.appendChild(link);
  //         link.click();
  //         document.body.removeChild(link);
  //     }
  // }

  // downloadXls() {
  //     if (!this.xlsxInitialized || !this.XLSX) {
  //         console.error(' XLSX not loaded yet');
  //         return;
  //     }
  //     const headers = [
  //         "Product Name",
  //         "Available Quantity",
  //         "SAP Code",
  //         "NDC Number",
  //         "Batch Number",
  //         "Expiration Date"
  //     ];

  //     let rows = this.getExportRowsForExcessDonation();  
  //     const data = [
  //         headers,
  //         ...rows.map(r => [
  //             r.productName ?? "",
  //             r.availableQty ?? "",
  //             r.productSap ?? "",
  //             r.ndcNumber ?? "",
  //             r.batchNumber ?? "",
  //             r.expDate ?? ""
  //         ])
  //     ];
  //     let worksheet = this.XLSX.utils.aoa_to_sheet(data);

  //     worksheet['!cols'] = [
  //         { wch: 20 },
  //         { wch: 20 }, 
  //         { wch: 15 }, 
  //         { wch: 15 }, 
  //         { wch: 15 }, 
  //         { wch: 20 }  
  //     ];

  //     let workbook = this.XLSX.utils.book_new();
  //     this.XLSX.utils.book_append_sheet(workbook, worksheet, "Products");

  //     let fileName = (this.proposalName || "DonationProducts") + ".xlsx";
  //     this.XLSX.writeFile(workbook, fileName);
  // }
  downloadXls() {
      if (!this.xlsxInitialized || !this.XLSX) {
          console.error(' XLSX not loaded yet');
          return;
      }

      // Check if donation type is excess
      const isExcessDonation = this.donationType === 'Excess Product Donation'; // Set your actual logic here

      const headers = isExcessDonation
          ? ["Product Name", "Available Quantity", "SAP Code", "NDC Number", "Batch Number", "Expiration Date"]
          : ["Product Name", "Available Quantity", "SAP Code", "NDC Number"];

      let rows = isExcessDonation
          ? this.getExportRowsForExcessDonation()
          : this.productOptions.map(product => ({
              productName: product.productName,
              availableQty: product.availableQty ? Number(product.availableQty).toLocaleString("en-US") : "",
              productSap: product.productSap,
              ndcNumber: product.ndcNumber
          }));

      const data = [
          headers,
          ...rows.map(r => isExcessDonation
              ? [
                  r.productName ?? "",
                  r.availableQty ?? "",
                  r.productSap ?? "",
                  r.ndcNumber ?? "",
                  r.batchNumber ?? "",
                  r.expDate ?? ""
                ]
              : [
                  r.productName ?? "",
                  r.availableQty ?? "",
                  r.productSap ?? "",
                  r.ndcNumber ?? ""
                ]
          )
      ];

      let worksheet = this.XLSX.utils.aoa_to_sheet(data);

      worksheet['!cols'] = isExcessDonation 
          ? [{ wch: 20 }, { wch: 20 }, { wch: 15 }, { wch: 15 }, { wch: 15 }, { wch: 20 }]
          : [{ wch: 20 }, { wch: 20 }, { wch: 15 }, { wch: 15 }];

      let workbook = this.XLSX.utils.book_new();
      this.XLSX.utils.book_append_sheet(workbook, worksheet, "Products");

      let fileName = (this.proposalName || "Proposal") + ".xlsx";
      this.XLSX.writeFile(workbook, fileName);
  }


  excessProductList(data) {
    let productList = [];
    let processedProducts = new Map();

    data.forEach(product => {
      if (!processedProducts.has(product.productId)) {
        processedProducts.set(product.productId, true);

        let newProduct = {
          productId: product.productId,
          productName: product.productName,
          productPrice: product.productPrice.toFixed(2),
          actualProductPrice: product.actualProductPrice.toFixed(2),
          productSap: product.productSap,
          isColdChain: product.isColdChain,
          ndcNumber: product.ndcNumber,
          batchNumbers: [],
          expDateMap: {},
          availableQty: {},
          // totalAvailableQty: product.totalAvailableQty ?? 0
          totalAvailableQty: product.totalAvailableQty ? parseFloat(product.totalAvailableQty).toLocaleString('en-US') : 'N/A'
        };

        if (product.batchNumber) {

          newProduct.batchNumbers.push({
            label: product.batchNumber,
            value: product.batchNumber
          });
          newProduct.expDateMap[product.batchNumber] = product.expDate;
          newProduct.availableQty[product.batchNumber] = product.availableQty;
        }

        productList.push(newProduct);
      } else {
        let existingProduct = productList.find(item => item.productId === product.productId);

        if (product.batchNumber) {
          existingProduct.batchNumbers.push({
            label: product.batchNumber,
            value: product.batchNumber
          });
          existingProduct.expDateMap[product.batchNumber] = product.expDate;
          existingProduct.availableQty[product.batchNumber] = product.availableQty;
        }
      }
    });
    this.productOptions = productList;
    this.allProducts = productList;
    if (this.isEditForm) this.mapMMOPEditData();
    console.log('Excess Products ' + JSON.stringify(productList));
  }


    handleUserData(event) {
      const { name, value } = event.target;
      const { id, lineitem, price } = event.currentTarget.dataset;

      const product = this.mmopRequest.productsList.find(product => product.productId === id);
      const lineItem = product?.productLineItems.find(item => item.lineItemId === lineitem);

      if (lineItem) {
        if (name === 'tabletsReq') {
          if (value === '') {
            event.target.setCustomValidity('');
            lineItem[name] = '';
          } else {
            const parsedValue = parseInt(value, 10);
            if (isNaN(parsedValue) || parsedValue === 0) {
              event.target.setCustomValidity('Please Specify a Valid Value');
              event.target.reportValidity();
              return;
            } else {
              event.target.setCustomValidity('');
            }
            lineItem[name] = parsedValue;
            lineItem.formattedTabletsReq = parsedValue.toLocaleString('en-US');
            lineItem.uiTabletsReq = parsedValue.toLocaleString('en-US');

            const totalPrice = parsedValue * price;
            const formattedTotalPrice = totalPrice.toFixed(2);
            lineItem['totalPrice'] = parseFloat(formattedTotalPrice).toLocaleString(undefined, { minimumFractionDigits: 2, maximumFractionDigits: 2 });

            // Update the input field value to reflect the parsed value without leading zeros
            event.target.value = parsedValue;
          }
        } else if (name == 'batchNumber' && this.donationType == 'Excess Product Donation') {
          lineItem[name] = value;
          console.log(`Available expDate for Product ${id}, Line Item ${lineitem}: ${lineItem[name]}`);
          this.calculateAvailableQty();
          let exProduct = this.allProducts.find(item => item.productId === id);
          if (exProduct) {
            const date = new Date(exProduct.expDateMap[value]);
            lineItem['expDate'] = exProduct.expDateMap[value];
            lineItem['expUSDate'] = date.toLocaleDateString('en-US') ?? '';
            // lineItem['availableQty'] = exProduct.availableQty[value] ?? '';
            // lineItem['availableQty'] = exProduct.availableQty ?? '';
          }
        } else {
          lineItem[name] = value;
        }
      } else {
        console.error(`Line item with ID ${lineitem} not found in products list.`);
      }

      event.target.reportValidity();
    }
  calculateAvailableQty() {
    if (!this.mmopRequest.productsList) {
      console.error("No products found in mmopRequest.");
      return [];
    }
    this.validationResults = [];
    this.allProducts.forEach(product => {
      const calculatedQuantities = {};

      for (const reqProduct of this.mmopRequest.productsList.filter(reqProduct => reqProduct.productId === product.productId)) {
        if (reqProduct.productLineItems) {
          for (const lineItem of reqProduct.productLineItems) {
            const { batchNumber, tabletsReq } = lineItem;
            if (batchNumber && tabletsReq) {
              calculatedQuantities[batchNumber] = (calculatedQuantities[batchNumber] || 0) + parseInt(tabletsReq);
            }
          }
        }
      }

      const productValidationResults = [];
      for (const [batchNumber, calculatedQty] of Object.entries(calculatedQuantities)) {
        const validationQty = product.availableQty[batchNumber];
        const result = validationQty != null ? calculatedQty <= validationQty : true;
        if (!result) {
          productValidationResults.push({
            batchNumber,
            result,
            validationQty: validationQty || 0
          });
        } else {
          const indexToRemove = this.validationResults.findIndex(item => item.batchNumber === batchNumber);
          if (indexToRemove !== -1) {
            this.validationResults.splice(indexToRemove, 1);
          }
        }
      }

      this.validationResults.push(...productValidationResults);
    });

    console.log("Validation Results:", JSON.stringify(this.validationResults));
  }


  get hasValidationResults() {
    return this.validationResults.length > 0;
  }

  handleQuantityBlur() {
    this.calculateBudget();
    this.calculateAvailableQty();
  }

  calculateBudget() {
    console.log('calculateBudget ' + JSON.stringify(this.mmopRequest));

    if (this.isEditForm) {
      this.changeNotification();
    }

    let totalValue = 0.00;
    this.mmopRequest.productsList.forEach(product => {
      product.productLineItems.forEach(lineItem => {
        if (lineItem.totalPrice !== '') {
          const totalPriceWithoutCommas = lineItem.totalPrice.replace(/,/g, '');
          totalValue += parseFloat(totalPriceWithoutCommas);
          totalValue = parseFloat(totalValue.toFixed(2));
          this.mmopRequest.totalValue = totalValue;
          this.totalValue = totalValue.toLocaleString(undefined, { minimumFractionDigits: 2, maximumFractionDigits: 2 });
        }
      });
    });

    const numericTotalValue = parseFloat(this.totalValue.replace(/,/g, ''));
    if (numericTotalValue > this.appSettings.pds_mmop_annual_allotment_budget__c && this.mmopRequest.donationType == 'Annual Allotment') {
      this.budgetError = true;
      this.submitDisabled = true;
    } else {
      this.budgetError = false;
      this.submitDisabled = false;
    }

    this.maxProductsError = (((this.mmopRequest?.productsList?.length ?? 0) > this.appSettings.pds_max_products_allowed_aa__c) && this.mmopRequest.donationType == 'Annual Allotment') ? true : false;
    //Disable Create Form button if product list greater than allowed in AA
    if ((this.mmopRequest?.productsList?.length > this.appSettings.pds_max_products_allowed_aa__c) && this.mmopRequest.donationType == 'Annual Allotment') {
      this.submitDisabled = true;
    } else {
      this.submitDisabled = false;
    }
  }

  get errorClass() {
    let errorClass;
    errorClass = this.budgetError ? 'error' : '';
    return errorClass;
  }

  hideDropdown() {
    setTimeout(() => {
      this.isDropdownOpen = false;
    }, 300);
  }

  handleFocus() {
    if (this.productOptions.length > 0) {
      this.isDropdownOpen = true;
    }
  }

  // handleSelection(event) {
  //     this.searchKey = event.currentTarget.dataset.value;
  //     this.productOptions = [];
  //     this.isDropdownOpen = false;
  // }

  get getContainerClass() {
    return 'slds-combobox_container';
    //return 'slds-combobox_container slds-has-inline-listbox';
  }

  get getDropdownClass() {
    let css = 'slds-combobox slds-dropdown-trigger slds-dropdown-trigger_click ';
    css += this.isDropdownOpen ? 'slds-is-open' : 'slds-combobox-lookup';
    return css;
  }
  get getListboxClass() {
    return 'slds-listbox slds-listbox_vertical slds-dropdown slds-dropdown_fluid';
  }

  navigateToDashboard() {
    if (this.requestPage) {
      this.showSpinner = true;
      this.requestPage = false;
      this.productsPage = true;
      this.dropdownMenu = false;
      this.showSpinner = false;
      this.closeAllDropdowns();
      setTimeout(() => {
        window.scrollTo(0, 0);
      }, 100);
      return;
    } else {
      if (this.noResultsFound) {
        this.onPopupProceed();
      } else {
        this.goBackPopup = true;
      }
    }
  }

  cancelToDashboard() {
    if (this.noResultsFound) {
      this.onPopupProceed();
    } else {
      this.goBackPopup = true;
    }
  }

  handleDownload() {
    var downloadLink = document.createElement('a');
    var downloadUrl = PDSApplicationForm;
    downloadLink.download = this.appSettings.pds_application_file_name__c;

    downloadLink.href = downloadUrl;
    document.body.appendChild(downloadLink);

    try {
      //window.open(downloadUrl, "_blank");
      downloadLink.click();
    }
    catch (e) {
      console.log(e);
    }
  }


  handleCombobox(event) {
    const { value, name } = event.target;
    if (name == 'doneeName') {
      this.mmopRequest.doneeId = value;
    } else if (name == 'donationType') {
      this.mmopRequest.donationType = value;
    } else if (name == 'minExpDating') {
      this.mmopRequest.minExpDate = value;
    }
    event.target.reportValidity();
    console.log('handleCombobox ' + value);
  }

  handleRadioChange() {
    const { value, name } = event.target;
    this.mmopRequest.taxValue = value;
  }

  handleUserInput() {
    const { value, name } = event.target;
    if (name == 'applicantName') {
      this.mmopRequest.applicantName = value;
    } else if (name == 'poNumber') {
      this.mmopRequest.poNumber = value;
    }
  }

  async submitRequest() {
    this.allValid = [
      ...this.template.querySelectorAll('lightning-input,lightning-combobox,lightning-textarea,lightning-radio-group'),
    ].reduce((validSoFar, inputCmp) => {
      inputCmp.reportValidity();
      return validSoFar && inputCmp.checkValidity();
    }, true);

    if (this.requestPage && !this.mmopRequest.proposalDocName) {
      this.isFileRequired = true;
      return;
    } else {
      this.isFileRequired = false;
    }

    if (this.isEditForm) {
      this.changeNotification();
    }

    if (this.allValid && !this.budgetError && this.validationResults.length <= 0 && !this.maxProductsError && this.mmopRequest?.productsList?.length > 0 && this.mmopRequest.productsList?.some(product => product.productLineItems?.length > 0)) {
      this.showSpinner = true;

      if (this.requestPage == true) {
        try {
          this.mmopRequest.requestStatus = (this.mmopRequest.requestStatus == 'Draft') ? 'Pending' : this.mmopRequest.requestStatus;

          if (this.donationType === 'Annual Allotment') {
            this.mmopRequest.approver = this.appSettings.pds_approver_2_username__c;
          } else if (this.mmopRequest.totalValue > this.appSettings.pds_threshold_value_approval_1__c && this.donationType != 'Annual Allotment') {
            this.mmopRequest.approver = this.appSettings.pds_approver_2_username__c;
          } else {
            this.mmopRequest.approver = this.appSettings.pds_approver_username__c;
          }
          //         let mmopsaveRequest = { ...this.mmopRequest };
          //         mmopsaveRequest.productLineItems = mmopsaveRequest.productsList.flatMap(product => product.productLineItems);
          //         mmopsaveRequest.productLineItems = mmopsaveRequest.productLineItems.map(productLineItem => {
          //           if (productLineItem.lineItemId) {
          //             return {
          //               ...productLineItem,
          //               lineItemId: null
          //             };
          //           } else {
          //             return productLineItem;
          //           }
          //         });
          let mmopsaveRequest = JSON.parse(JSON.stringify(this.mmopRequest));
          mmopsaveRequest.productLineItems = mmopsaveRequest.productsList.flatMap(product => product.productLineItems);

          mmopsaveRequest.productLineItems = mmopsaveRequest.productLineItems.map(productLineItem => {
            if (productLineItem.lineItemId && productLineItem.lineItemId.startsWith('lineItem_')) {
              productLineItem.lineItemId = '';
            }
            return productLineItem;
          });

          delete mmopsaveRequest.productsList;

          // Include deleted line items in request
          // mmopsaveRequest.deletedLineItemIds = this.deletedLineItemIds;
          mmopsaveRequest.deletedLineItemIds = (this.deletedLineItemIds || []).filter(id => !id.startsWith('lineItem_'));

          console.log('submitDonationRequest MMOP Request:', JSON.stringify(mmopsaveRequest));

          const data = await submitDonationRequest({ requestString: JSON.stringify(mmopsaveRequest) });

          if (data) {
            console.log('submitDonationRequest MMOP Response:', JSON.stringify(data));
            this.saveForLaterEnable = false;
            this.deletedLineItemIds = []; // Reset after successful submission
            const mmopsubmitEvent = new CustomEvent('mmopsubmit', {
              detail: data.donationRequest.Id
            });
            this.dispatchEvent(mmopsubmitEvent);
            this.requestPage = false;
            this.showSpinner = false;
          }
        } catch (e) {
          console.log('submitDonationRequest MMOP Error:', JSON.stringify(e));
        }
      } else {
        console.log('Request Submitted');
        this.productsPage = false;
        this.requestPage = true;
        this.showSpinner = false;
        setTimeout(() => {
          window.scrollTo(0, 0);
          if (this.mmopRequest.proposalDocName) {
            this.fileTypeError('uploadProposal', false, this.mmopRequest.proposalDocName, '');
          }
        }, 100);
      }
    } else {
      const firstInvalidInput = [...this.template.querySelectorAll('lightning-input, lightning-combobox, lightning-textarea, lightning-radio-group')].find(inputCmp => !inputCmp.checkValidity());
      if (firstInvalidInput) {
        firstInvalidInput.focus();
      }
    }
  }


  changeNotification() {
    const changes = new Set();

    const currentLineItemsMap = new Map();
    this.toCompare.forEach(product => {
      if (product.productLineItems) {
        product.productLineItems.forEach(lineItem => {
          currentLineItemsMap.set(lineItem.lineItemId, lineItem);
        });
      }
    });

    this.mmopRequest.productsList.forEach(newProduct => {
      const currentProduct = this.toCompare.find(product => product.productId === newProduct.productId);

      if (!currentProduct) {
        changes.add("Products added");
      } else {
        if (newProduct.productLineItems && newProduct.productLineItems.length > 0) {
          newProduct.productLineItems.forEach(newLineItem => {
            const currentLineItem = currentLineItemsMap.get(newLineItem.lineItemId);

            if (!currentLineItem) {
              changes.add("Products added");
            } else {
              if (Number(currentLineItem.tabletsReq) !== Number(newLineItem.tabletsReq)) {
                changes.add("Change in Quantity");
              }
              if (currentLineItem.country !== newLineItem.country) {
                changes.add("Change in Country");
              }
              if (currentLineItem.localPartner !== newLineItem.localPartner) {
                changes.add("Change in Local Partner");
              }
            }
          });
        }
      }
    });

    currentLineItemsMap.forEach(currentLineItem => {
      if (!this.mmopRequest.productsList.some(newProduct =>
        newProduct.productLineItems.some(item => item.lineItemId === currentLineItem.lineItemId))) {
        changes.add("Products deleted");
      }
    });

    const mmopProductIds = new Set(this.mmopRequest.productsList.map(product => product.productId));
    this.toCompare.forEach(product => {
      if (!mmopProductIds.has(product.productId)) {
        changes.add("Products deleted");
      }
    });

    this.mmopRequest.updateNotify = changes.size > 0 ? Array.from(changes).join('\n') : 'No Changes';
    this.mmopRequest.hasChanges = this.mmopRequest.updateNotify !== 'No Changes' ? true : false;
    console.log('calculateBudget Compare' + JSON.stringify(this.mmopRequest));
  }


  get getClassName() {
    return (this.isSpecialReq) ? 'slds-p-right_large inputField-mb' : '';
  }

  get getPOClassName() {
    return (this.isSpecialReq) ? '' : 'slds-p-right_large inputField-mb';
  }

  handleScroll(event) {
    if (this.saveForLaterEnable) {
      const windowHeight = window.innerHeight;
      const documentHeight = document.documentElement.scrollHeight;
      const scrollTop = window.scrollY;
      this.scrollPercentage = (scrollTop / (documentHeight - windowHeight)) * 100;

      if (this.scrollPercentage >= 98) {
        this.template.querySelector('.floating-button').classList.add('bottom-expanded');
        this.template.querySelector('.floating-button').classList.remove('bottom');
      } else {
        this.template.querySelector('.floating-button').classList.add('bottom');
        this.template.querySelector('.floating-button').classList.remove('bottom-expanded');
      }
    }
  }

  async saveForLater() {
    this.showSpinner = true;
    console.log('Save for Later');
    try {
      this.mmopRequest.requestStatus = 'Draft';

      if (this.donationType === 'Annual Allotment') {
        this.mmopRequest.approver = this.appSettings.pds_approver_2_username__c;
      } else if (this.mmopRequest.totalValue > this.appSettings.pds_threshold_value_approval_1__c) {
        this.mmopRequest.approver = this.appSettings.pds_approver_2_username__c;
      } else {
        this.mmopRequest.approver = this.appSettings.pds_approver_username__c;
      }

      let mmopsaveRequest = JSON.parse(JSON.stringify(this.mmopRequest));
      mmopsaveRequest.productLineItems = mmopsaveRequest.productsList.flatMap(product => product.productLineItems);

      mmopsaveRequest.productLineItems = mmopsaveRequest.productLineItems.map(productLineItem => {

        if (productLineItem.lineItemId && productLineItem.lineItemId.startsWith('lineItem_')) {
          productLineItem.lineItemId = '';
        }

        if (productLineItem.tabletsReq == '') productLineItem.tabletsReq = 0;
        if (productLineItem.actualproductPrice == '') productLineItem.actualproductPrice = 0;
        if (productLineItem.actualSalePrice == '') productLineItem.actualSalePrice = 0;

        return productLineItem;
      });

      delete mmopsaveRequest.productsList;

      // mmopsaveRequest.deletedLineItemIds = this.deletedLineItemIds || []; 
      mmopsaveRequest.deletedLineItemIds = (this.deletedLineItemIds || []).filter(id => !id.startsWith('lineItem_'));

      console.log('saveForLater Before Save', JSON.stringify(mmopsaveRequest));

      const data = await submitDonationRequest({ requestString: JSON.stringify(mmopsaveRequest) });
      if (data) {
        console.log('mmopReq before', JSON.stringify(this.mmopRequest));
        this.mmopRequest.donationReqId = data.donationRequest.Id;

        // // Map valid Salesforce-generated lineItemIds from the response
        // this.mmopRequest.productsList.forEach(product => {
        //   const productId = product.productId;
        //   const lineItemIds = data.productToLineItemsMap[productId];

        //   if (!lineItemIds) {
        //     console.error(`No line item IDs found for product ${productId}`);
        //     return;
        //   }

        //   product.productLineItems.forEach((lineItem, index) => {
        //     const lineItemId = lineItemIds[index];
        //     if (!lineItemId) {
        //       console.log(`No ID found for line item at index ${index} of product ${productId}`);
        //       return;
        //     }
        //     lineItem.lineItemId = lineItemId;
        //   });
        // });

        console.log('mmopReq', JSON.stringify(this.mmopRequest));
        console.log('saveForLater Success', JSON.stringify(data));

        try {
          this.showSpinner = false;
          this.template.querySelector('c-pds-Toast-Message').showToast(this.labels.draftMessage);
          // await this.loadExistingData();
          await this.loadOrEditMMOPData();
        } catch (error) {
          console.error('Toast Message Error', error);
        }
      }
    } catch (error) {
      console.error('saveForLater Error', JSON.stringify(error));
      this.showSpinner = false;
    }
  }



  // handleInputFileClick(event) {
  //     if (this.mmopRequest.proposalDocName) {
  //         event.preventDefault();
  //         this.fileConfirmation = true;
  //         return;   
  //     }
  // }

  // get fileConfirmation(){
  //     return (this.mmopRequest.proposalDocName) ? true : false;
  // }

  handleFileInput(event) {
    try {
      const file = event.target.files[0];
      if (!file) {
        this.mmopRequest.proposalDocument = '';
        this.isFileRequired = true;
      }
      this.isFileRequired = false;

      let fieldLabel = event.target.name;
      const maxSizeInBytes = this.appSettings.pds_maximum_file_size_allowed__c;
      if (file.size > maxSizeInBytes) {
        this.mmopRequest.uploadProposal = '';
        this.fileTypeError(fieldLabel, true, file.name, 'File size exceeds the maximum allowed size');
        return;
      }

      console.log('File type:', event.target.name);
      const fileExtension = file.name.split('.').pop().toLowerCase();
      if (!this.fileFormats.includes(fileExtension)) {
        this.mmopRequest.proposalDocument = '';
        console.error('Invalid file type.');
        this.fileTypeError(fieldLabel, true, file.name, '');
        return;
      }
      if (fieldLabel == 'uploadProposal') {
        this.mmopRequest.proposalDocName = fileExtension;
        this.fileConfirmation = (this.mmopRequest.proposalDocName) ? true : false;
      }

      const reader = new FileReader();
      reader.onload = () => {
        const fileContents = reader.result;
        const base64String = btoa(new Uint8Array(fileContents)
          .reduce((data, byte) => data + String.fromCharCode(byte), ''));
        console.log('File Data ' + base64String);
        this.mmopRequest.proposalDocument = base64String;
        this.fileTypeError(fieldLabel, false, file.name, '');
        console.log(`File Contents for ${fieldLabel}:`, this[fieldLabel]);
      };
      reader.onerror = () => {
        console.error('Error reading file');
        this.fileTypeError(fieldLabel, true, file.name, '');
      };

      reader.readAsArrayBuffer(file);
    } catch (e) {
    }
  }


  fileTypeError(fieldLabel, valid, fileName, msg) {
    console.log('FieldLabel ' + fieldLabel);
    console.log('valid ' + valid);
    console.log('fileName ' + fileName);
    console.log('msg ' + msg);

    const element = this.template.querySelector('.' + fieldLabel);
    if (element && valid) {
      element.style.display = 'block';
      element.style.color = '#9A151C';
      if (fieldLabel == 'uploadProposal') {
        this.appTypeMsg = (msg != '') ? msg : 'Incorrect file type selected';
      } else {
        this.approvalTypeMsg = (msg != '') ? msg : 'Incorrect file type selected';
      }
    } else if (element && !valid) {
      console.log('else if TypeError');
      element.style.display = 'block';
      element.style.color = '#000000E0';
      this.fileTypeMsg = fileName;
      if (fieldLabel == 'uploadProposal') {
        this.appTypeMsg = fileName;
      } else {
        this.approvalTypeMsg = fileName;
      }
    }
  }

  handledropdownMenu(event) {
    const { lineid, id } = event.currentTarget.dataset;

    this.mmopRequest.productsList = this.mmopRequest.productsList.map(product => {
      if (product.productId === id) {
        product.productLineItems = product.productLineItems.map(lineItem => {
          return lineItem.lineItemId === lineid
            ? { ...lineItem, showDropdown: !lineItem.showDropdown }
            : { ...lineItem, showDropdown: false };
        });
      } else {
        product.productLineItems = product.productLineItems.map(lineItem => ({
          ...lineItem,
          showDropdown: false
        }));
      }
      return product;
    });
  }

  onPopupCancel() {
    this.goBackPopup = false;
  }

  onPopupProceed() {
    this[NavigationMixin.Navigate]({
      type: 'standard__webPage',
      attributes: {
        name: 'Home',
        url: '/'
      }
    });
  }

  closeAllDropdowns() {
    this.mmopRequest.productsList = this.mmopRequest.productsList.map(({ productLineItems, ...rest }) => ({
      ...rest,
      productLineItems: productLineItems.map(lineItem => ({
        ...lineItem,
        showDropdown: false
      }))
    }));
  }
}