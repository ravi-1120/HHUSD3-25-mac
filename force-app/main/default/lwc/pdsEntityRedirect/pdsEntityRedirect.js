import { LightningElement, track, wire,api } from 'lwc';
import getPicklistValues from '@salesforce/apex/PDS_Utility.getPicklistValues';
import getLoginUrl from '@salesforce/apex/PDS_EntityDonationController.getLoginUrl';
import submitDonationRequest from '@salesforce/apex/PDS_EntityDonationController.submitDonationRequest';
import getApplicationSettings from '@salesforce/apex/PDS_CustomMetadataHandler.getApplicationSettings';
import uploadNewFile from '@salesforce/label/c.PDS_UploadNewFile';
import fetchMetadataByRegion from '@salesforce/apex/PDS_EntityDonationController.fetchMetadataByRegion';
import getPingFedConfig from '@salesforce/apex/PDS_EntityDonationController.getPingFedConfig';
// import userinfoURL from '@salesforce/label/c.PDS_UserinfoUrl';
import entityattestation from '@salesforce/label/c.PDS_EntityAttestation';
import sponsorDept from '@salesforce/label/c.PDS_SponsoringDept';
import sponsorDeptPlaceHolder from '@salesforce/label/c.PDS_Sponsoringplaceholder';
import sponsorDeptFLH from '@salesforce/label/c.PDS_SponsoringFLH';
import conName from '@salesforce/label/c.PDS_ContactName';
import conPlaceholder from '@salesforce/label/c.PDS_Contactplaceholder';
import conflh from '@salesforce/label/c.PDS_Contact_FLH';
import contactplaceholder from '@salesforce/label/c.PDS_ContactPEmail';
import conEmail from '@salesforce/label/c.PDS_ContactEmail';
import conEmailFLH from '@salesforce/label/c.PDS_ContactFLH';
import donationRecepient from '@salesforce/label/c.PDS_DonationRecepient';
import donationRecepientplaceholder from '@salesforce/label/c.PDS_DonationRecepientP';
import donationflh from '@salesforce/label/c.PDS_DonationRecepientFLH';
import orgType from '@salesforce/label/c.PDS_OrgType';
import orgTypePlaceholder from '@salesforce/label/c.PDS_OrgTypeP';
import orgTypeflh from '@salesforce/label/c.PDS_OrgTypeFLH';
import otherOrg from '@salesforce/label/c.PDS_OtherOrg';
import otherOrgplaceholder from '@salesforce/label/c.PDS_OrgTypeOtherP';
import region from '@salesforce/label/c.PDS_Region';
import prodName from '@salesforce/label/c.PDS_ProdNameandDosage';
import size from '@salesforce/label/c.PDS_Size';
import marketValue from '@salesforce/label/c.PDS_MarketValue';
import addProduct from '@salesforce/label/c.PDS_AddProduct';
import purpose from '@salesforce/label/c.PDS_Purpose';
import purposeP from '@salesforce/label/c.PDS_PurposeP';
import purposePflh from '@salesforce/label/c.PDS_Pupose_FLH';
import influence from '@salesforce/label/c.PDS_Influence';
import influenceflh from '@salesforce/label/c.PDS_Influence_FLH';
import acknowledge from '@salesforce/label/c.PDS_Acknowledge';
import producthandling from '@salesforce/label/c.PDS_ProductHandling';
import producthandlingflh from '@salesforce/label/c.PDS_ProductHandlingFLH';
import pharmacovigilance from '@salesforce/label/c.PDS_Pharmacovigilance';
import pharmacovigilanceFlh from '@salesforce/label/c.PDS_PharmacovigilanceFLH';
import notApplicable from '@salesforce/label/c.PDS_NotApplicable';
import dueDiligence from '@salesforce/label/c.PDS_DueDiligence';
import dueFLH from '@salesforce/label/c.PDS_DueFLH';
import md from '@salesforce/label/c.PDS_MD';
import mdFlh from '@salesforce/label/c.PDS_MDFLH';
import mdApproverName from '@salesforce/label/c.PDS_MD_Approver';
import uploadMD from '@salesforce/label/c.PDS_UploadMD';
import legalApprover from '@salesforce/label/c.PDS_Legal';
import legalFLH from '@salesforce/label/c.PDS_LegalFLH';
import legalApproverName from '@salesforce/label/c.PDS_LegalApprover';
import legalUpload from '@salesforce/label/c.PDS_LegalUpload';
import compliance from '@salesforce/label/c.PDS_Compliance';
import complianceFlh from '@salesforce/label/c.PDS_ComplianceFLH';
import complianceName from '@salesforce/label/c.PDS_ComplianceName';
import complianceUpload from '@salesforce/label/c.PDS_Compliance_Upload';
import confirm from '@salesforce/label/c.PDS_ConfirmAll';
import otherUpload from '@salesforce/label/c.PDS_OtherUpload';
import comments from '@salesforce/label/c.PDS_EntityComments';
import sendReq from '@salesforce/label/c.PDS_SendRequest';
import cancel from '@salesforce/label/c.PDS_Cancel_Btn';
import country from '@salesforce/label/c.PDS_Country';
import selectCountry from '@salesforce/label/c.PDS_SelectCountry';
import expDate from '@salesforce/label/c.PDS_ExpirationDate';
import quantity from '@salesforce/label/c.PDS_Quantity';
import popupHeader from '@salesforce/label/c.PDS_PopHeader';
import mdpopup from '@salesforce/label/c.PDS_MDPopup';
import compliancepopup from '@salesforce/label/c.PDS_CompliancePopup';
import legalpopup from '@salesforce/label/c.PDS_LegalPopup';
import osisHeader from '@salesforce/label/c.PDS_OSISHeader';
import pleaseSpecify from '@salesforce/label/c.PDS_PleaseSpecify';
import successMsg from '@salesforce/label/c.PDS_ED_Success_Msg';
import pleaseNote from '@salesforce/label/c.PDS_Please_Note';
import noteforUser from '@salesforce/label/c.PDS_Note_for_User';
import responibility from '@salesforce/label/c.PDS_responsibility';
import pdsAttestation from '@salesforce/label/c.PDS_Attestation';
import pdsHumanitarian from '@salesforce/label/c.PDS_Humanitarian';
import pdsCivic from '@salesforce/label/c.PDS_NGO_or_Civic';
import pdsDonGrant from '@salesforce/label/c.PDS_Donation_Grants';
import medicalMissions from '@salesforce/label/c.PDS_Medical_Missions';
import finishedProds from '@salesforce/label/c.PDS_Finished_Products';
import doneeOrgs from '@salesforce/label/c.PDS_Donee_Orgs';
import internalRevenue from '@salesforce/label/c.PDS_Internal_Revenue';
import donorDemonstrate from '@salesforce/label/c.PDS_Donor_Demonstrate';
import donorTrack from '@salesforce/label/c.PDS_Donor_Tracking';
import clickHere from '@salesforce/label/c.PDS_Click_here';
import clickReview from '@salesforce/label/c.PDS_Click_Review';
import conInfo from '@salesforce/label/c.PDS_Contact_Info';
import anyQns from '@salesforce/label/c.PDS_Any_Questions';
import convertCurrency from '@salesforce/label/c.PDS_Convert_Currency';
import addComments from '@salesforce/label/c.PDS_Add_Additional_Comments';
import contributionURL from '@salesforce/label/c.PDS_Charitable_Contribution_URL';
import contentCentral from '@salesforce/label/c.PDS_ContentCentralProd';
import allApproversPop from '@salesforce/label/c.PDS_AllApproversPop';
import fileArea from '@salesforce/label/c.PDS_FileAreaUpload';
import allApproversPopHeader from '@salesforce/label/c.PDS_AllApproversPopHeader';
import wholesaleCost from '@salesforce/label/c.PDS_Wholesale_Cost';

export default class PdsEntityRedirect extends LightningElement {
    @track productOptions = [];
    appSettings = [];
    metadataRecords = [];
    @track entityForm = false;
    @track mDshowSection = false;
    @track legalshowSection = false;
    @track compshowSection = false;
    @track confirmSection = false;

    @track mdFilesection = false;
    @track comFilesection = false;
    @track approverFilesection = false;
    @track isAuthorisedUser = true;
    //  @track isAuthorisedUser = false;
    @track selectedValue = '';
    @track countryOptions = [];
    @track regionOptions = [];
    @track orgnizationOptions = [];
    @track isOtherOrg = false;
    @track entityRequestObj = {};
    @track products = [];
    @track fileNames = {};
    appTypeMsg;
    mdMsg;
    legalUploadMsg;
    complianceMsg;
    otherFileMsg;
    @track mdFileConfirmation = false;
    @track legalConfirmation = false;
    @track complianceConfirmation = false;
    @track otherFileConfirmation = false;

    @track successScreen = false;
    userDetails = {};
    @track showSpinner = false;
    // @track submittedName;
     @api submittedName;
    // @track userInfoUrl;
    htmlContent = '';
    labels = {
        uploadNewFile,
        // userinfoURL,
        entityattestation,
        sponsorDept,
        sponsorDeptPlaceHolder,
        sponsorDeptFLH,
        conName,
        conPlaceholder,
        conflh,
        contactplaceholder,
        conEmail,
        donationRecepient,
        donationRecepientplaceholder,
        donationflh,
        orgType,
        orgTypePlaceholder,
        orgTypeflh,
        otherOrg,
        otherOrgplaceholder,
        region,
        prodName,
        size,
        marketValue, legalpopup, osisHeader,
        addProduct, purpose, purposeP, purposePflh, influence, influenceflh, acknowledge, producthandling, producthandlingflh, pharmacovigilance, pharmacovigilanceFlh, notApplicable,
        dueDiligence, dueFLH, md, mdFlh, mdApproverName, uploadMD, legalApprover, legalFLH, legalApproverName, legalUpload, compliance, complianceFlh, complianceName,
        complianceUpload, confirm, otherUpload, comments, sendReq, cancel, country, selectCountry, expDate, quantity, conEmailFLH, popupHeader, mdpopup, compliancepopup,
        pleaseSpecify,pleaseNote,noteforUser,responibility,pdsAttestation,pdsHumanitarian,pdsCivic,pdsDonGrant,medicalMissions,finishedProds,
        doneeOrgs,
        internalRevenue,
        donorDemonstrate,
        donorTrack,
        clickHere,
        clickReview,
        conInfo,
        anyQns,
        convertCurrency,
        addComments,
        contributionURL,
        contentCentral,
        allApproversPop,
        fileArea,
        allApproversPopHeader,
        wholesaleCost
        
    };

    async fetchPingFedData() {
        console.log(' Fetching PingFedConfig data...');
        return getPingFedConfig()
            .then(data => {
                if (data) {
                    this.pingFedData = data;
                    this.userInfoServiceUrl = data.UserInfo_Service_URL__c;
                } else {
                    console.error('PingFed Config Data is empty.');
                }
            })
            .catch(error => {
                console.error('Error fetching PingFed config:', error);
            });
    }

    async getLoginDetails() {
        try {
            return await getLoginUrl();
        } catch (error) {
            console.error('Error fetching login URL:', error);
        }
    }

    async connectedCallback() {
        await this.fetchPingFedData();
       const parts = contentCentral.split(';').map(p => {
            const [text, url] = p.split(',');
            return `<a href="${url}" style="color:#00857C; text-decoration:underline;">${text}</a>`;
        });

        let links = '';
        if (parts.length === 2) {
            links = `${parts[0]} and ${parts[1]}`;
        } else if (parts.length > 2) {
            links = parts.slice(0, -1).join(', ') + ' and ' + parts[parts.length - 1];
        } else {
            links = parts[0] || '';
        }

        this.htmlContent = clickHere.replace('{policies}', links);

        const url = window.location.href;
        // if (url.includes('access_token') || sessionStorage.getItem('access_token')) {
        //     let accessToken = url.includes('access_token') ? new URLSearchParams(url.split('#')[1]).get('access_token') : sessionStorage.getItem('access_token');
        //     const isValid = await this.getUserDetails(accessToken);
        //     if (isValid) {

        //         this.isAuthorisedUser = true;
        //         sessionStorage.setItem('access_token', accessToken);
                this.addProduct();
                this.fetchCountryValues();
                this.fetchRegionValues();
                this.fetchOrganizationValues();
                await this.fetchPingFedData();
                await this.mdpAppSettingsMethod();
                this.startSessionTimeout();
                //this.addUserActivityListeners();
        //     } else {
        //         window.location.href = await this.getLoginDetails();

        //     }
        // } else {
        //     console.log('no access token');
        //     window.location.href = await this.getLoginDetails();
        // }

    }
    renderedCallback() {
        const el = this.template.querySelector('.policy');
        if (el) {
            el.innerHTML = this.htmlContent;
        }
    }
    startSessionTimeout() {
        const timeout = this.sessionTimeoutDuration || 30 * 60 * 1000;
        if (this.sessionTimeout) {
            clearTimeout(this.sessionTimeout);
        }
        this.sessionTimeout = setTimeout(() => {
            this.redirectToLogin();
        }, timeout);
    }
    // redirectToLogin() {
    // window.location.href = '/MEDs/entity-donation';
    // }
    // addUserActivityListeners() {
    //     ['keypress', 'click'].forEach(event => {
    //         window.addEventListener(event, this.resetSessionTimeout.bind(this));
    //     });
    // }
    // resetSessionTimeout() {
    //     console.log('User activity detected. Resetting session timer.');
    //     this.startSessionTimeout();
    // }

    async redirectToLogin() {
        sessionStorage.removeItem('access_token'); // Remove stored token
        window.location.href = await this.getLoginDetails(); // Redirect to login page
    }

    addProduct() {
        const lineitemId = this.generateUniqueId();
        const newProduct = {
            id: lineitemId,
            name: '',
            size: '',
            marketValue: '',
            quantity: '',
            expirationDate: ''
        };
        this.products = [...this.products, newProduct];
    }

    async mdpAppSettingsMethod() {
        console.log('mdpAppSettingsMethod Called');
        try {
            const data = await getApplicationSettings({ flowDeveloperName: 'EDP_Flow_Settings' });
            if (data) {
                this.appSettings = data;
                this.reqStatus = this.appSettings.pds_request_status__c;
                this.shipStatus = this.appSettings.pds_shipping_status__c;
                this.donationType = this.appSettings.pds_donation_type__c;
                const fileFormatsString = this.appSettings.pds_accepted_file_formats__c;
                this.fileFormats = fileFormatsString.split(',');
                // this.timeout =this.pds_maximum_pagination_requests__c;
                const timeoutInMinutes = parseInt(this.appSettings.pds_session_timeout__c, 10);
                this.sessionTimeoutDuration = isNaN(timeoutInMinutes) ? 30 * 60 * 1000 : timeoutInMinutes * 60 * 1000;
            }
        } catch (error) {
            console.error({ error });
        }
    }



    fetchRegionMetadata(region) {
        if (!region) {
            console.error('Region value is empty or invalid.');
            return;
        }

        fetchMetadataByRegion({ region })
            .then((records) => {
                if (records.length > 0) {
                    const firstRecord = records[0];
                    this.developerName = firstRecord.DeveloperName || '';
                    this.masterLabel = firstRecord.MasterLabel || '';
                    this.regionalManagerEmail = firstRecord.Regional_Manager_Email__c || '';
                    this.regionalManagerName = firstRecord.Regional_Manager_Name__c || '';
                } else {
                    console.warn('No records found for the specified region.');
                    this.developerName = '';
                    this.masterLabel = '';
                    this.regionalManagerEmail = '';
                    this.regionalManagerName = '';
                }
            })
            .catch((error) => {
                console.error('Error fetching metadata:', error);
                this.error = error;
            });
    }
    handleInput(event) {
        const { name, type, value } = event.target;
        if (type === 'checkbox') {
            this.entityRequestObj[name] = event.target.checked;
            console.log(`Checkbox [${name}] is ${event.target.checked}`);
        }
        else {
            this.entityRequestObj[name] = value;
            if (name === 'region') {
                this.fetchRegionMetadata(value);
            }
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
            if (fieldLabel == 'mdFile') {
                this.mdMsg = (msg != '') ? msg : 'Incorrect file type selected';
            } else if (fieldLabel == 'uploadLegal') {
                this.legalUploadMsg = (msg != '') ? msg : 'Incorrect file type selected';
            } else if (fieldLabel == 'uploadCompliance') {
                this.complianceMsg = (msg != '') ? msg : 'Incorrect file type selected';
            } else if (fieldLabel == 'uploadOtherFile') {
                this.otherFileMsg = (msg != '') ? msg : 'Incorrect file type selected';
            }
        }
        else if (element && !valid) {
            element.style.display = 'block';
            element.style.color = '#000000E0';
            this.fileTypeMsg = fileName;
            if (fieldLabel == 'mdFile') {
                this.mdMsg = fileName;
            }
            else if (fieldLabel == 'uploadLegal') {
                this.legalUploadMsg = fileName;
            }
            else if (fieldLabel == 'uploadCompliance') {
                this.complianceMsg = fileName;
            }
            else if (fieldLabel == 'uploadOtherFile') {
                this.otherFileMsg = fileName;
            }
        }
    }
    handleFileInput(event) {
        try {
            const file = event.target.files[0];
            if (!file) {
                return;
            }
            const fieldLabel = event.target.name;
            const maxSizeInBytes = this.appSettings.pds_maximum_file_size_allowed__c;
            const fileExtension = file.name.split('.').pop().toLowerCase();
                     
            // Check file size
            if (file.size > maxSizeInBytes) {
                this[fieldLabel] = '';
                this.fileTypeError(fieldLabel, true, file.name, 'File size exceeds the maximum allowed size');
                return;
            }

            // Check file type
            console.log('File type:', event.target.name);
            if (!this.fileFormats.includes(fileExtension)) {
                this[fieldLabel] = '';
                console.error('Invalid file type.');
                this.fileTypeError(fieldLabel, true, file.name, '');
                return;
            }

            // Handle specific field actions
            if (fieldLabel === 'mdFile') {
                this.mdFilename = file.name;
                this.mdFileConfirmation = true;
            }
            if (fieldLabel === 'uploadLegal') {
                this.uploadLegalname = file.name;
                this.legalConfirmation = true;
            }
            if (fieldLabel === 'uploadCompliance') {
                this.uploadCompliancename = file.name;
                this.complianceConfirmation = true;
            }
            if (fieldLabel === 'uploadOtherFile') {
                this.uploadOtherFilename = file.name;
                this.otherFileConfirmation = true;
            }
            // Read the file
            const reader = new FileReader();
            reader.onload = () => {
                const fileContents = reader.result;
                const base64String = btoa(new Uint8Array(fileContents)
                    .reduce((data, byte) => data + String.fromCharCode(byte), ''));
                this[fieldLabel] = base64String;
                this.fileTypeError(fieldLabel, false, file.name, '');
                event.target.value = null;
            };
            reader.onerror = () => {
                console.error('Error reading file');
                this.fileTypeError(fieldLabel, true, file.name, 'Error reading file');
                event.target.value = null;
            };

            reader.readAsArrayBuffer(file);
        } catch (e) {
            this.mdFileConfirmation = false;
            this.legalConfirmation = false;
            this.complianceConfirmation = false;
            this.otherFileConfirmation = false;
            console.error('File Read Error', e);
        }
    }

    handleprodChange(event) {
        const { value, name, dataset } = event.target;
        const productId = dataset.id;

        this.products = this.products.map(product =>
            product.id === productId ? { ...product, [name]: value } : product
        );
    }

    removeProduct(event) {
        const productId = String(event.currentTarget.dataset.id); // Ensure ID is a string

        console.log('Removing product with ID:', productId);
        console.log('Before removal:', JSON.stringify(this.products));

        if (this.products.length === 1) {
            this.products = [{
                id: this.products[0].id, // Retain same ID
                name: '',
                size: '',
                marketValue: '',
                quantity: '',
                expirationDate: ''
            }];
        } else {
            // Filter out the product to remove
            this.products = [...this.products.filter(product => product.id !== productId)];
        }
    }


    generateUniqueId() {
        return 'lineItem_' + Math.random().toString(36).substr(2, 9);
    }
    handleOrgChange(event) {
        const { value, name } = event.target;
        this.selectedOrganization = value;
        this.entityRequestObj[name] = this.selectedOrganization;
        this.isOtherOrg = this.selectedOrganization === 'Other';
    }
    get taxOptions() {
        return [
            { label: 'Yes', value: 'Yes' },
            { label: 'No', value: 'No' },
        ];
    }
    get prodOptions() {
        return [
            { label: 'I acknowledge and understand', value: 'I acknowledge and understand' },
            { label: 'Not Applicable', value: 'Not Applicable' }
        ];
    }
    fetchCountryValues() {
        const objectApiName = 'PDS_Donation_Request__c';
        const fieldApiName = 'PDS_Country__c';

        getPicklistValues({ objectApiName, fieldApiName })
            .then((result) => {
                this.countryOptions = result.map((item) => ({
                    label: item.label,
                    value: item.value,
                }));
            })
            .catch((error) => {
                this.error = error;
                console.error('Error fetching picklist values:', error);
            });
    }
    fetchRegionValues() {
        const objectApiName = 'PDS_Donation_Request__c';
        const fieldApiName = 'PDS_Region__c';

        getPicklistValues({ objectApiName, fieldApiName })
            .then((result) => {
                this.regionOptions = result.map((item) => ({
                    label: item.label,
                    value: item.value,
                }));
            })
            .catch((error) => {
                this.error = error;
                console.error('Error fetching picklist values:', error);
            });
    }
    fetchOrganizationValues() {
        const objectApiName = 'PDS_Donation_Request__c';
        const fieldApiName = 'PDS_Organization_Type__c';

        getPicklistValues({ objectApiName, fieldApiName })
            .then((result) => {
                this.orgnizationOptions = result.map((item) => ({
                    label: item.label,
                    value: item.value,
                }));
            })
            .catch((error) => {
                this.error = error;
                console.error('Error fetching picklist values:', error);
            });
    }

    handleChange(event) {
        const selectedOption = event.detail.value;
        const dataName = event.target.dataset.name;
        this.entityRequestObj[dataName] = selectedOption;
        console.log('Current state of entityRequestObj:', JSON.stringify(this.entityRequestObj));
        if (dataName === 'mdApp' && selectedOption === 'No') {
            this.mDshowSection = true;
            this.mdFilesection = false;
            console.log('this.mDshowSection:', this.mDshowSection);
        } else if (dataName === 'mdApp' && selectedOption === 'Yes') {
            this.mdFilesection = true;
            console.log('this.mdFilesection:', this.mdFilesection);
        } else {
            this.mDshowSection = false;
            // this.mdFilesection = false;
        }
        if (dataName === 'legalApp' && selectedOption === 'No') {
            this.legalshowSection = true;
            this.approverFilesection = false;
        } else if (dataName === 'legalApp' && selectedOption === 'Yes') {
            this.approverFilesection = true;
        } else {
            this.legalshowSection = false;
            // this.approverFilesection = false;
        }
        if (dataName === 'comApp' && selectedOption === 'No') {
            this.compshowSection = true;
            this.comFilesection = false;
        } else if (dataName === 'comApp' && selectedOption === 'Yes') {
            this.comFilesection = true;
        } else {
            this.compshowSection = false;
            // this.comFilesection = false;
        }
        if(dataName === 'allApprovers' && selectedOption === 'No'){
            this.confirmSection = true;
            console.log('this.confirmSection:', this.confirmSection);
        } else {
            this.confirmSection = false;
            // this.comFilesection = false;
        }
    }

    onOkclick(event) {
        const dataName = event.target.dataset.name;
        console.log('dataName:', dataName);
        if (dataName === 'mdsection') {
            this.mDshowSection = false;
            const radioGroup = this.template.querySelector('.form-radio-md');
            console.log('radioGroup' + JSON.stringify(radioGroup));
            if (radioGroup) {
                radioGroup.value = '';
            }
        }
        else if (dataName === 'legalsection') {
            this.legalshowSection = false;
            const radioGroup = this.template.querySelector('.form-radio-legal');
            console.log('radioGroup' + JSON.stringify(radioGroup));
            if (radioGroup) {
                radioGroup.value = '';
            }
        }
        else if (dataName === 'comsection') {
            this.compshowSection = false;
            const radioGroup = this.template.querySelector('.form-radio-comp');
            console.log('radioGroup' + JSON.stringify(radioGroup));
            if (radioGroup) {
                radioGroup.value = '';
            }
        }
        else if (dataName === 'onConfirmSection') {
            this.confirmSection = false;
            const radioGroup = this.template.querySelector('.form-radio-approver');
            console.log('radioGroup' + JSON.stringify(radioGroup));
            if (radioGroup) {
                radioGroup.value = '';
            }
        }
    }

    entityDonation() {
        const userName = `${this.userDetails?.given_name || ''} ${this.userDetails?.family_name || ''}`.trim();
        const entityReq = {
            ...this.entityRequestObj,
            recordTypeName: 'EDP',
            approver: this.appSettings.pds_approver_username__c,
            reviewer: this.appSettings.pds_reviewer_username__c,
            regionalManager: this.regionalManagerName,
            regionalManagerEmail: this.regionalManagerEmail,
            donationType: this.donationType ?? '',
            mdFile: this.mdFile || '',
            mdFilename: this.mdFilename || '',
            uploadLegal: this.uploadLegal || '',
            uploadLegalname: this.uploadLegalname || '',
            uploadCompliance: this.uploadCompliance || '',
            uploadCompliancename: this.uploadCompliancename || '',
            uploadOtherFile: this.uploadOtherFile || '',
            uploadOtherFilename: this.uploadOtherFilename || '',

            productLineItems: this.products.map(product => ({
                name: product.name,
                size: product.size,
                marketValue: product.marketValue,
                quantity: product.quantity,
                expirationDate: product.expirationDate,
                productId: product.productId
            })),

            userDetails: {
                // isid: this.userDetails?.isid || '',
                userEmail: this.userDetails?.email || '',
                // givenName: this.userDetails?.given_name || '',
                // familyName: this.userDetails?.family_name || '',
                userName: userName
                // sub: this.userDetails?.sub || ''
            }

        };
        return entityReq;
    }
    
    async handleSubmit() {
        try {
            // const accessToken = sessionStorage.getItem('access_token');
            // this.userDetails = await this.getUserDetails(accessToken);
            this.userDetails = true;

            if (this.userDetails) {
                this.allValid = [
                    ...this.template.querySelectorAll('lightning-input, lightning-combobox, lightning-textarea, lightning-radio-group'),
                ].reduce((validSoFar, inputCmp) => {
                    inputCmp.reportValidity();
                    return validSoFar && inputCmp.checkValidity();
                }, true);

                let filesValid = true;
                let firstMissingInput = null;

                if (!this.mdFile) {
                    this.mdFileConfirmation = false; 
                    this.mdMsg = 'Please upload a file';
                    this.fileTypeError('mdFile', true, '', this.mdMsg);
                    const mdFileInput = this.template.querySelector('[data-id="mdFile"]');
                    if (mdFileInput && !firstMissingInput) firstMissingInput = mdFileInput;
                    filesValid = false;
                }

                if (!this.uploadLegal) {
                    this.legalConfirmation = false;
                    this.legalUploadMsg = 'Please upload a file';
                    this.fileTypeError('uploadLegal', true, '', this.legalUploadMsg);
                    const legalInput = this.template.querySelector('[data-id="uploadLegal"]');
                    if (legalInput && !firstMissingInput) firstMissingInput = legalInput;
                    filesValid = false;
                }

                if (!this.uploadCompliance) {
                    this.complianceConfirmation = false;
                    this.complianceMsg = 'Please upload a file';
                    this.fileTypeError('uploadCompliance', true, '', this.complianceMsg);
                    const complianceInput = this.template.querySelector('[data-id="uploadCompliance"]');
                    if (complianceInput && !firstMissingInput) firstMissingInput = complianceInput;
                    filesValid = false;
                }

                if (firstMissingInput) {
                    firstMissingInput.scrollIntoView({ behavior: 'smooth', block: 'center' });
                    firstMissingInput.focus();
                }

                if (this.allValid && filesValid) {
                    console.log('All inputs are valid.');
                    const edpRequest = this.entityDonation();
                    const requestString = JSON.stringify(edpRequest);
                    console.log('Payload to submit:', requestString);
                    await this.handleSave(requestString);
                } else {
                    const firstInvalidField = [...this.template.querySelectorAll('lightning-input, lightning-combobox, lightning-textarea, lightning-radio-group')]
                        .find(inputCmp => !inputCmp.checkValidity());
                    if (firstInvalidField) {
                        firstInvalidField.focus();
                    }
                }
            } else {
                this.redirectToLogin();
                window.location.href = await this.getLoginDetails();
            }
        } catch (error) {
            console.error('Error in handleSubmit:', error);
        }
    }

    get successMessage() {
        return successMsg.replace('{0}', this.submittedName);
    }

    // async handleSubmit() {
    //     const isValid = true;
        
    //     if (isValid) {
    //         this.allValid = [
    //             ...this.template.querySelectorAll(
    //                 'lightning-input, lightning-combobox, lightning-textarea, lightning-radio-group'
    //             ),
    //         ].reduce((validSoFar, inputCmp) => {
    //             inputCmp.reportValidity();
    //             return validSoFar && inputCmp.checkValidity();
    //         }, true);
    //         let fileError = false;
    //         let firstMissingInput = null;

    //         if (!this.mdFile) {
    //             this.mdFileConfirmation = false;
    //             this.mdMsg = 'Please upload a file';
    //             fileError = true;
    //             if (!firstMissingInput) {
    //                 firstMissingInput = this.template.querySelector('[name="mdFile"]');
    //             }
    //         }

    //         if (!this.uploadLegal) {
    //             this.legalConfirmation = false;
    //             this.legalUploadMsg = 'Please upload a file';
    //             fileError = true;
    //             if (!firstMissingInput) {
    //                 firstMissingInput = this.template.querySelector('[name="uploadLegal"]');
    //             }
    //         }

    //         if (!this.uploadCompliance) {
    //             this.complianceConfirmation = false;
    //             this.complianceMsg = 'Please upload a file';
    //             fileError = true;
    //             if (!firstMissingInput) {
    //                 firstMissingInput = this.template.querySelector('[name="uploadCompliance"]');
    //             }
    //         }

    //         if (!this.allValid || fileError) {
    //             if (firstMissingInput) {
    //                 firstMissingInput.focus();
    //             }
    //             console.log('files missing.');
    //             return;
    //         }
    //         console.log('ALL Valid — Submitting...');
    //         const edpRequest = this.entityDonation();
    //         const requestString = JSON.stringify(edpRequest);
    //         console.log('Payload to submit:', requestString);

    //         this.handleSave(requestString);
    //     } 
    //     else {
    //         this.redirectToLogin();
    //     }
    // }




    async handleSave(requestString) {
        try {
            console.log('Apex Response:', requestString);
            this.showSpinner = true;
            const response = await submitDonationRequest({ requestString: requestString });
            console.log('Apex Response:', JSON.stringify(response));
            this.showSpinner = false;
            this.successScreen = true;
            sessionStorage.removeItem('access_token');
            if (response && response.donationRequest) {
                this.submittedName = response.donationRequest.Name;
            }
        } catch (error) {
            console.error('Error submitting request:', error);
        }
    }

    async getUserDetails(accessToken) {
        let responseBody = '';
        try {
            const userInfoServiceUrl = this.userInfoServiceUrl;

            if (userInfoServiceUrl) {
                const response = await fetch(userInfoServiceUrl, {
                    method: 'GET', // Adjusted to GET as in Apex
                    headers: {
                        'Content-Type': 'application/json',
                        'Authorization': `Bearer ${accessToken.trim()}`
                    }
                });

                if (response.status === 200) {
                    responseBody = await response.json(); // Return the JSON response
                    console.log('Response Body:', responseBody);
                } else {
                    window.location.href = await this.getLoginDetails();
                    console.error(`Failed to fetch access token. Status: ${response.status}, Response: ${await response.text()}`);
                    throw new Error(`Failed to fetch access token. Status: ${response.status}`);

                }
            }
        } catch (error) {
            console.error('Error:', error.message);
            throw new Error(`An error occurred: ${error.message}`);
        }
        return responseBody;
    }


}