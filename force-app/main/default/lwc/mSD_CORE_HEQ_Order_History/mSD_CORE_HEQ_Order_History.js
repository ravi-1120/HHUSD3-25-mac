import { LightningElement, track, wire } from 'lwc';
import { NavigationMixin } from 'lightning/navigation';

// Custom Labels
import home from '@salesforce/label/c.MSD_CORE_HEQ_Home';
import thumbURL from '@salesforce/label/c.MSD_CORE_HEQ_SandboxURL';
import Close from '@salesforce/label/c.MSD_CORE_Close_Btn';
import recordsperpage from '@salesforce/label/c.MSD_CORE_HEQ_OrderHistoryRecordPerPage';
import recordperpageoption from '@salesforce/label/c.MSD_CORE_HEQ_OrderHistoryrecordsPerPageOptions';
import orderhistory from '@salesforce/label/c.MSD_CORE_HEQ_Order_History';
import print from '@salesforce/label/c.MSD_CORE_HEQ_Print';
import edelivery from '@salesforce/label/c.MSD_CORE_HEQ_e_Delivery';
import orderID from '@salesforce/label/c.MSD_CORE_HEQ_Order_ID';
import orderStatus from '@salesforce/label/c.MSD_CORE_HEQ_Order_status';
import orderPlaced from '@salesforce/label/c.MSD_CORE_HEQ_Order_placed';
import deliveryAddress from '@salesforce/label/c.MSD_CORE_HEQ_Delivery_address';
import trackingNumber from '@salesforce/label/c.MSD_CORE_HEQ_Tracking_number';
import trackOrder from '@salesforce/label/c.MSD_CORE_HEQ_Track_order';
import trackingStatus from '@salesforce/label/c.MSD_CORE_HEQ_Tracking_Status';
import resourceName from '@salesforce/label/c.MSD_CORE_HEQ_Resource_name';
import resourceID from '@salesforce/label/c.MSD_CORE_HEQ_Resource_ID';
import itemQuantity from '@salesforce/label/c.MSD_CORE_HEQ_Item_Quantity';
import lastShared from '@salesforce/label/c.MSD_CORE_HEQ_Last_shared';
import reShare from '@salesforce/label/c.MSD_CORE_HEQ_Re_share';
import reSend from '@salesforce/label/c.MSD_CORE_HEQ_Re_send';
import successfullySent from '@salesforce/label/c.MSD_CORE_HEQ_Successfully_sent';
import carrier from '@salesforce/label/c.MSD_CORE_HEQ_Print_Delivery_Carrier';
import noOrders from '@salesforce/label/c.MSD_CORE_HEQ_No_Orders';
import noResources from '@salesforce/label/c.MSD_CORE_HEQ_No_resources';
import orderStatusvalues from '@salesforce/label/c.MSD_CORE_HEQ_OrderStatus';

// Static Resources
import MSD_CORE_HEQ_Thumbnail from '@salesforce/resourceUrl/MSD_CORE_HEQ_Thumbnail';
import noImage from '@salesforce/resourceUrl/MSD_CORE_HEQ_No_Image';

// Apex
import getCustomerResources from '@salesforce/apex/MSD_CORE_HEQ_ResourceController.getCustomerResources';
import resendEmailNotification from '@salesforce/apex/MSD_CORE_HEQ_ResourceController.resendEmailNotification';
import getUser from '@salesforce/apex/MSD_CORE_HEQ_HeaderController.getuser';
import getCustomerPrintOrders from '@salesforce/apex/MSD_CORE_HEQ_ResourceController.getCustomerPrintOrders';
import addOrUpdateCartRecords from '@salesforce/apex/MSD_CORE_HEQ_CartController.addOrUpdateCartRecords';
import updateCartQuantity from '@salesforce/apex/MSD_CORE_HEQ_CartController.updateCartQuantity';  // Make sure the import is correct

import USER_ID from '@salesforce/user/Id';


export default class MSD_CORE_HEQ_Order_History extends NavigationMixin(LightningElement) {

    @track activeTab = 'print';
    @track deliveryDetails = [];
    @track error;
    @track resources;
    @track expandedRowId;
    @track customerResourceList = [];
    @track customerOrders = [];
    expandedCustomers = {};
    @track searchKey = '';
    @track showPopup = false;
    @track popupCustomerName = '';
    @track popupResourceName = '';
    @track customerIds = [];
    @track resourceIds = [];
    @track showdetailpage = false;
    @track customerResourceListtemp = [];
    @track paginatedPrintTopics;
    @track showSpinner = false;
    selfPrint = false;

    labels = {
        home,
        Close,
        orderhistory,
        print,
        edelivery,
        orderID,
        orderStatus,
        orderPlaced,
        deliveryAddress,
        trackingNumber,
        carrier,
        trackOrder,
        trackingStatus,
        resourceName,
        resourceID,
        itemQuantity,
        lastShared,
        reShare,
        reSend,
        successfullySent,
        noResources,
        noOrders
    }

    MSD_CORE_HEQ_Thumbnail = MSD_CORE_HEQ_Thumbnail;

    // Pagination
    @track totalRecords = 0;
    @track totalPages = 1;
    @track currentPage = 1;
    @track totalPrintRecords = 0;
    @track totalPrintPages = 1;
    @track currentPrintPage = 1;
    @track recordsPerPage = recordsperpage;
    @track recordsPerPageOptions = [];
    @track searchCategory = [];
    @track mobilescreen;
    @track isSearchCategory = false;

    @track mobilehistorydetail;
    @track mobilehistoryprintdetail;
    @track noResources = false;
    @track noOrders = false;
    @track calledFromResend = false;

    connectedCallback() {
        this.fetchCustomerResources();
        this.handleGetCustomerPrintOrders();

        const paramValue = this.getUrlParamValue(window.location.href, 'Id');
        console.log("Extracted paramValue (Id): " + paramValue);

        getUser({ userId: paramValue })
            .then(result => {
                this.userVar = result;
                this.userId = paramValue;
                const firstName = this.userVar.FirstName || '';
                const lastName = this.userVar.LastName || '';
                this.fullName = `${firstName} ${lastName}`.trim();
                console.log("getUser generic tiles==>: " + JSON.stringify(this.fullName));
            })
            .catch(error => {
                console.log("getUser error==>: " + JSON.stringify(error));
            });


        // Pagination
        this.recordsPerPageOptions = recordperpageoption.split(',').map(option => parseInt(option.trim()));
    }

    getUrlParamValue(url, key) {
        return new URL(url).searchParams.get(key);
    }

    handleGetCustomerPrintOrders() {
        getCustomerPrintOrders({ isConfirmationPage: false })
            .then(data => {
                console.log('Raw data received from Apex:', data);
                console.log('data I need for account name------>' + JSON.stringify(data));
                if (!data || data.length === 0) {
                    console.log('No Orders resources available for this user.');
                    this.noOrders = true;
                    this.activeTab === 'print';
                }

                // this.noOrders = false;
                this.customerOrders = data.map((order, index) => {
                    console.log(`Processing order at index ${index}:`, JSON.stringify(order, null, 2));
                    console.log('order???>>>>>>> : ' + JSON.stringify(order.orderItems));
                    const showReorderLinks = order.orderItems && order.orderItems.length > 0 ? order.orderItems[0].showReorderLink : false;

                    console.log('Item Show>>>' + showReorderLinks);

                    for (let key in order) {

                        const orderId = order[key]?.MSD_CORE_Cust_Order_Number__c || order[key].Name?.split('-')[1]?.trim();
                        let orderStatus = order[key].MSD_CORE_Order_Status__c || order[key].MSD_CORE_Integration_Status__c || 'N/A';
                        console.log('orderStatus>>>>>>' + orderStatus);

                        let orderstatusupdated = orderStatusvalues.split(', ').map(s => s.trim());

                        if(orderStatus && orderstatusupdated.includes(orderStatus)){
                            orderStatus = 'Order placed successfully';
                        }

                        console.log('orderstatusupdated>>>>>>' + orderStatus);

                        const trackingNumber = order[key].MSD_CORE_HEQ_Tracking_Number__c || 'Unassigned';
                        console.log('trackingNumber--------->' + trackingNumber);
                        const carrier = order[key].MSD_CORE_HEQ_Carrier__c || 'Unassigned';
                        console.log('carrier--------->', carrier);
                        const CreatedDate = order[key].CreatedDate || '';
                        // const customerId = order[key].MSD_CORE_Customer__c ? order[key].MSD_CORE_Customer__c : USER_ID;
                        const customerId = order[key].MSD_CORE_Customer__c ? order[key].MSD_CORE_Customer__c : order[key].MSD_CORE_Account__c ? order[key].MSD_CORE_Account__c : USER_ID;
                        if (!order[key].MSD_CORE_Customer__c) {
                            console.warn(`Customer data missing for order at index ${index}:`, JSON.stringify(order[key], null, 2));
                        }

                        let customerName = '';
                        let accountName = '';
                        let customerEmail = '';
                        //if (order[key].MSD_CORE_Customer__c) {

                            const firstName = order[key].MSD_CORE_Customer__r?.FirstName || order[key].MSD_CORE_Account__r.FirstName;
                            const lastName = order[key].MSD_CORE_Customer__r?.LastName || order[key].MSD_CORE_Account__r.LastName;
                            //const Name = order[key].MSD_CORE_Customer__r?.Name || order[key].MSD_CORE_Account__r?.Name;
                            customerName = `${firstName} ${lastName}`.trim() || N/A;
                            accountName = order[key].MSD_CORE_Customer__r?.Account?.MSD_CORE_HEQ_Parent_Account_Name__c || 'N/A';
                            customerEmail = order[key].MSD_CORE_Customer__r?.Email || order[key].MSD_CORE_Account__r?.MSD_CORE_HEQ_Email__c || "N/A";
                        //}
                        console.log('accountName>>', accountName);

                        console.log(`Order Index ${index} Account Information:`);
                        console.log('Customer Record:', JSON.stringify(order[key].MSD_CORE_Customer__r, null, 2));
                        console.log('Account Name:', order[key].MSD_CORE_Customer__r?.Account?.Name || 'No Account Name');

                        const addressParts = [
                            order[key].MSD_CORE_HEQ_Address__r?.MSD_CORE_HEQ_Address_1__c || '',
                            order[key].MSD_CORE_HEQ_Address__r?.MSD_CORE_HEQ_Address_2__c || '',
                            order[key].MSD_CORE_HEQ_Address__r?.MSD_CORE_HEQ_City__c || '',
                            order[key].MSD_CORE_HEQ_Address__r?.MSD_CORE_HEQ_State__c || '',
                            order[key].MSD_CORE_HEQ_Address__r?.MSD_CORE_HEQ_Zip_Code__c || ''
                        ];

                        const address = addressParts.filter(part => part).join(', ') || '';

                        const updatedURL = this.getThumbnailURL('Thumb');
                        const orderItems = order.orderItems || [];

                        return {
                            orderId,
                            orderStatus,
                            trackingNumber,
                            carrier,
                            customerName,
                            customerEmail,
                            accountName,
                            customerId,
                            address,
                            CreatedDate: this.formatDate(CreatedDate),
                            orderItems: order.orderItems.map(item => ({
                                thumbnailUrl: item.orderItem.MSD_CORE_Resource_Id__c ? `${updatedURL}${item.orderItem.MSD_CORE_Resource_Id__c}` : this.noImage,
                                resourceId: item.orderItem.MSD_CORE_Resource_Id__c || '',
                                itemQuantity: item.orderItem.MSD_CORE_Item_Quantity__c || 0,
                                printFileName: item.orderItem.MSD_CORE_Print_File_Name__c || '',
                                itemCode: item.orderItem.MSD_CORE_HEQ_ItemCode__c || '',
                                detailsKey: `${orderId}-details-${item.orderItem.Id}`,
                                showReorderLink: item.showReorderLink
                            })),
                            isExpanded: false,
                            statusKey: `${orderId}-status`
                        };
                    }
                });

                this.customerOrders.sort((a, b) => new Date(b.CreatedDate) - new Date(a.CreatedDate));

                // Pagination
                this.allRecordsPrint = this.customerOrders;
                this.totalPrintRecords = this.allRecordsPrint.length;
                this.totalPrintPages = Math.ceil(this.allRecordsPrint.length / parseInt(this.recordsPerPage));
                console.log('TotalPrintPages>>', this.totalPrintPages);
                console.log('totalPrintRecords>>', this.totalPrintRecords);
                console.log('totalPrintRecords,recordsPerPage>>', this.recordsPerPage);
                this.printUpdatePagination();

                console.log('Processed customer orders:' + JSON.stringify(this.customerOrders));
            })
            .catch(error => {
                console.error('Error fetching orders:' + error);
                console.error('Error fetching orders:' + JSON.stringify(error));
                console.error('Error fetching orders:' + error.message);
                console.error('Error fetching orders:', error.body.message);
            });
    }

    keydownhandlePrintIconClick(event) {
        if (event.key === 'Enter') {
            this.handlePrintIconClick(event);
        }
    }


    handlePrintIconClick(event) {
        const orderId = event.currentTarget.dataset.orderId;
        const isview = event.currentTarget.dataset.view;
        console.log(`Clicked order ID: ${orderId}`);

        if (isview == 'true') {
            this.showdetailpage = true;
            this.mobilehistoryprintdetail = [];
            this.mobilehistoryprintdetail = this.customerOrders.filter(order =>
                order.orderId == orderId
            );
        } else {
            this.showdetailpage = false;
            const order = this.customerOrders.find(order => order.orderId === orderId);
            if (order) {
                order.isExpanded = !order.isExpanded;
                const svgElement = event.currentTarget.querySelector('path');
                if (order.isExpanded) {
                    // Change to arrow-up
                    svgElement.setAttribute("d", "M15.8838 8.83998L8.42044 0.18579C8.20681 -0.06192 7.79546 -0.06192 7.57956 0.18579L0.11623 8.83998C-0.161031 9.16269 0.0889585 9.6354 0.536668 9.6354H15.4633C15.911 9.6354 16.161 9.16269 15.8838 8.83998Z");
                } else {
                    // Change to arrow-down
                    svgElement.setAttribute("d", "M15.8838 1.16002L8.42044 9.81421C8.20681 10.0619 7.79546 10.0619 7.57956 9.81421L0.11623 1.16002C-0.161031 0.837306 0.0889585 0.364598 0.536668 0.364598H15.4633C15.911 0.364598 16.161 0.837306 15.8838 1.16002Z");
                }
                console.log(`Order ${orderId} expanded state: ${order.isExpanded}`);
            } else {
                console.warn(`Order with ID ${orderId} not found.`);
            }
        }

        this.customerOrders = [...this.customerOrders];
    }

    keydownhandleReshareClick(event) {
        if (event.key === 'Enter') {
            this.handleReshareClick(event);
        }
    }


    async handleReshareClick(event) {
        console.log('Event Target:', event.target);

        const customerId = event.target.dataset.customerId;
        const resourceId = event.target.dataset.resourceId;
        const recordID = event.target.dataset.resourceId;

        const rowElement = event.target.closest('tr');
        const quantityElement = rowElement ? rowElement.querySelector('.resourceQuantity') : null;

        // const itemQuantity = quantityElement ? parseInt(quantityElement.textContent, 10) : null;

        const itemQuantity = event.target.dataset.itemQuantity
            ? parseInt(event.target.dataset.itemQuantity, 10)
            : (quantityElement ? parseInt(quantityElement.textContent, 10) : null);


        console.log('Extracted Customer ID:', customerId);
        console.log('Extracted Resource ID:', resourceId);
        console.log('Extracted Item Quantity:', itemQuantity);
        console.log('Extracted recordID:', recordID);

        if (itemQuantity === null || isNaN(itemQuantity)) {
            console.error('Failed to retrieve item quantity.');
            return;
        }

        if (customerId) {
            if (!this.customerIds.includes(customerId)) {
                this.customerIds.push(customerId);
            }
        } else {
            console.warn('Customer ID is null or undefined');
        }

        this.resourceIds.push({ resourceId, quantity: itemQuantity });
        //this.resourceIds.push(resourceId);
        console.log('this.selfPrint>>>>'+JSON.stringify(this.selfPrint));
        console.log('this.customerIds>>>>'+JSON.stringify(this.customerIds));
        console.log('this.resourceIds>>>>'+JSON.stringify(this.resourceIds));
        console.log('this.resourceIds >>>>'+JSON.stringify(this.resourceIds.map(({ resourceId }) => resourceId)));
        console.log('itemQuantity>>>>'+itemQuantity);
        console.log('itemQuantity>>>>'+JSON.stringify(itemQuantity));
        try {
            const result = await addOrUpdateCartRecords({
                customerIds: this.customerIds,
                resourceIds: this.resourceIds.map(({ resourceId }) => resourceId),
                selfPrint: this.selfPrint,
                quantity: itemQuantity
            });

            if (result === 'Success') {
                this[NavigationMixin.Navigate]({
                    type: 'standard__webPage',
                    attributes: {
                        url: '/cart'
                    }
                });
            }

            console.log('AddorUpdate Reorder>>>', JSON.stringify(result));
        } catch (e) {
            console.error('ReOrder>>>', e.message);
        }

        //this.callAddOrUpdateCartRecords();
    }

    async callAddOrUpdateCartRecords() {
        try {
            console.log('Calling addOrUpdateCartRecords with:');
            console.log('Customer IDs:', JSON.stringify(this.customerIds));
            console.log('Resource IDs:', JSON.stringify(this.resourceIds));
            console.log('Self Print:', this.selfPrint);

            const updatePromises = this.resourceIds.map(resource => {
                const recordId = this.getRecordIdForResource(resource.resourceId); // Get the recordId for the resource
                const newQuantity = resource.itemQuantity; // Get the desired quantity from the resource

                if (!recordId || newQuantity === undefined) {
                    console.warn(`Skipping update for resource ${resource.resourceId}: Invalid recordId or quantity.`);
                    return Promise.resolve(); // Skip this resource if invalid
                }

                console.log(`Updating resource ${resource.resourceId} with recordId ${recordId} and newQuantity ${newQuantity}`);

                return updateCartQuantity({ recordId, newQuantity })
                    .catch(error => {
                        console.error(`Failed to update quantity for resource ${resource.resourceId}:`, error);
                        throw error;
                    });
            });

            await Promise.all(updatePromises);

            const result = await addOrUpdateCartRecords({
                customerIds: this.customerIds,
                resourceIds: this.resourceIds.map(({ resourceId }) => resourceId),
                selfPrint: this.selfPrint
            });

            console.log('Apex Method Result:', result);

            if (result === 'Success') {
                this[NavigationMixin.Navigate]({
                    type: 'standard__webPage',
                    attributes: {
                        url: '/cart'
                    }
                });
            }

            this.customerIds = [];
            this.resourceIds = [];
        } catch (error) {
            console.error('Error calling addOrUpdateCartRecords method:', error);
        }
    }



    getRecordIdForResource(resourceId) {
        const resource = this.resourceIds.find(res => res.resourceId === resourceId);
        return resource ? resource.recordId : null;
    }


    get filteredCustomerOrders() {
        if (!this.searchKey) return this.customerOrders;
        const lowerCaseSearchKey = this.searchKey.toLowerCase();
        return this.customerOrders.filter(order => {
            return order.customerName.toLowerCase().includes(lowerCaseSearchKey) ||
                order.orderId.toLowerCase().includes(lowerCaseSearchKey) ||
                order.orderStatus.toLowerCase().includes(lowerCaseSearchKey);
        });
    }




    async fetchCustomerResources() {
        try {
            const responseData = await getCustomerResources();
            console.log('Response Data:', responseData);
            const data = JSON.parse(responseData);

            if (!data || data.length === 0) {
                // If no customers are returned
                console.log('No customer resources available for this user.');
                this.noResources = true;
                this.customerResourceListtemp = [];
                return;
            }

            this.customerResourceListtemp = data.map(customer => {
                let updatedURL = this.getThumbnailURL('THUMB');
                const resources = customer.resources.map(resource => ({
                    ...resource,
                    lastShared: this.formatDate(resource.lastShared),
                    ThumbnailUrl: resource.resourceId ? `${updatedURL}${resource.resourceId}` : noImage,
                    showReshareLink: resource.showReshareLink,
                    externalLink: resource.externalLink,
                }));
                resources.sort((a, b) => new Date(b.lastShared) - new Date(a.lastShared));

                // Extract the last shared date
                const lastSharedDateStr = resources.length > 0
                    ? resources.reduce((latest, resource) => {
                        return new Date(resource.lastShared) > new Date(latest) ? resource.lastShared : latest;
                    }, resources[0].lastShared)
                    : null;
                console.log('%%% this.expandedCustomers Value ' + this.expandedCustomers[customer.customerName]);
                return {
                    ...customer,
                    resources,
                    lastSharedDateStr: this.formatDate(lastSharedDateStr),
                    isExpanded: this.expandedCustomers[customer.customerName] || false,
                };
            });

            this.noResources = this.customerResourceListtemp.every(customer => customer.resources.length === 0);

            this.customerResourceListtemp.sort((a, b) => {
                const dateA = new Date(a.lastSharedDateStr);
                const dateB = new Date(b.lastSharedDateStr);
                return dateB - dateA;
            });

            // Initialize expandedCustomers map
            if (!this.calledFromResend) {
                this.customerResourceListtemp.forEach(customer => {
                    this.expandedCustomers[customer.customerName] = false;
                });
            }


            // Pagination
            this.allRecords = this.customerResourceListtemp;
            this.totalRecords = this.allRecords.length;
            this.totalPages = Math.ceil(this.allRecords.length / parseInt(this.recordsPerPage));
            this.updatePagination();

            console.log('Customer resource list:', JSON.stringify(this.customerResourceListtemp, null, 2));
        } catch (error) {
            console.error('Error fetching customer resources:', error.message);
        }
    }



    getThumbnailURL(fileType) {
        console.log('ThumbURL Return ' + fileType);
        let updatedThumbURL;

        switch (fileType.toUpperCase()) {
            case 'JPG':
                updatedThumbURL = thumbURL.replace('rendition=ORIGINAL_png', 'rendition=ORIGINAL_Jpg');
                console.log('Updated ThumbURL for JPG:', updatedThumbURL);
                break;
            case 'PNG':
                updatedThumbURL = thumbURL.replace('rendition=ORIGINAL_png', 'rendition=ORIGINAL_Png');
                console.log('Updated ThumbURL for PNG:', updatedThumbURL);
                break;
            case 'PDF':
                updatedThumbURL = thumbURL.replace('rendition=ORIGINAL_png', 'rendition=SVGZ');
                break;
            default:
                updatedThumbURL = thumbURL.replace('rendition=ORIGINAL_png', 'rendition=THUMB720BY480');
        }

        console.log('Updated ThumbURL:', updatedThumbURL);
        return updatedThumbURL;
    }



    // Pagination
    updatePagination() {
        const startIndex = (this.currentPage - 1) * parseInt(this.recordsPerPage);
        const endIndex = startIndex + parseInt(this.recordsPerPage);
        console.log('All Records>>', this.allRecords);
        if (this.allRecords != false) {
            this.paginatedTopics = this.allRecords.slice(startIndex, endIndex);
            this.customerResourceListtemp = this.paginatedTopics;
        } else {
            this.customerResourceListtemp = [];
        }
        console.log('All paginatedTopics>>', this.paginatedTopics);
        console.log('All Params paginatedTopics>>>', this.currentPage + ' ' + this.totalRecords + ' ' + this.totalPages)

        let pagination = this.template.querySelectorAll('c-m-s-d_-c-o-r-e_-h-e-q_-pagination');
        for (let index = 0; index < pagination.length; index++) {
            pagination[index].updatecurrentpage(this.currentPage, this.totalRecords, this.totalPages);
        }
    }

    printUpdatePagination() {
        console.log('Print Current Page Update Pagination>>>', this.currentPrintPage);
        const startIndex1 = (this.currentPrintPage - 1) * parseInt(this.recordsPerPage);
        const endIndex1 = startIndex1 + parseInt(this.recordsPerPage);
        if (this.allRecordsPrint != false) {
            this.paginatedPrintTopics = this.allRecordsPrint.slice(startIndex1, endIndex1);
            this.customerOrders = this.paginatedPrintTopics;
        } else {
            this.customerOrders = [];
        }

        let pagination1 = this.template.querySelectorAll('c-m-s-d_-c-o-r-e_-h-e-q_-pagination');
        console.log('All Params>>>', this.currentPrintPage + ' ' + this.totalPrintRecords + ' ' + this.totalPrintPages)
        for (let index = 0; index < pagination1.length; index++) {
            pagination1[index].updatecurrentpage(this.currentPrintPage, this.totalPrintRecords, this.totalPrintPages);
        }
    }

    // Pagination
    handlePageOptionChange(event) {
        if (!this.isEDeliveryTabActive) {
            console.log('Print Current Page>>>', this.currentPrintPage);
            this.currentPrintPage = 1;
            this.recordsPerPage = event.detail.recordsPerPage;
            this.totalPrintPages = Math.ceil(this.allRecordsPrint.length / parseInt(this.recordsPerPage));
            this.printUpdatePagination();
        } else {
            this.currentPage = 1;
            this.recordsPerPage = event.detail.recordsPerPage;
            this.totalPages = Math.ceil(this.allRecords.length / parseInt(this.recordsPerPage));
            this.updatePagination();
        }
    }

    // Pagination
    handlePageChange(event) {
        if (!this.isEDeliveryTabActive) {

            console.log('Print Current Page>>>', this.currentPrintPage);

            this.currentPrintPage = event.detail.currentPage;
            this.recordsPerPage = event.detail.recordsPerPage;
            this.totalPrintPages = Math.ceil(this.allRecordsPrint.length / parseInt(this.recordsPerPage));
            this.printUpdatePagination();
        } else {
            this.currentPage = event.detail.currentPage;
            this.recordsPerPage = event.detail.recordsPerPage;
            this.totalPages = Math.ceil(this.allRecords.length / parseInt(this.recordsPerPage));
            this.updatePagination();
        }
    }

    handleSearchKeyChange(event) {
        this.searchKey = event.target.value;
    }



    get filteredCustomerResourceList() {
        // Check if searchKey is provided
        const customerList = this.searchKey
            ? this.customerResourceListtemp.filter(customer => {
                const customerName = customer.customerName ? customer.customerName.toLowerCase() : '';
                const email = customer.email ? customer.email.toLowerCase() : '';
                const lowerCaseSearchKey = this.searchKey.toLowerCase();

                return customerName.includes(lowerCaseSearchKey) || email.includes(lowerCaseSearchKey);
            })
            : this.customerResourceListtemp;

        // Update lastSharedDateStr for each customer
        return customerList.map(customer => {
            if (customer.resources && Array.isArray(customer.resources) && customer.resources.length > 0) {
                // Safely check if resources exist and are an array
                const latestDate = customer.resources
                    .map(resource => new Date(resource.lastShared))
                    .sort((a, b) => b - a)[0]; // Get the most recent date

                customer.lastSharedDateStr = latestDate ? this.formatDateTime(latestDate) : 'N/A'; // Default to 'N/A' if no valid date
            } else {
                customer.lastSharedDateStr = 'N/A'; // If no resources, set to 'N/A'
            }

            return customer;
        });
    }



    formatDateTime(date) {
        const options = {
            year: 'numeric',
            month: '2-digit',
            day: '2-digit',
            hour: '2-digit',
            minute: '2-digit',
            hour12: true // Set to false for 24-hour format
        };
        return date.toLocaleString('en-US', options); // Customize locale if needed
    }



    renderedCallback() {
        console.log('Filtered Customer Resource List:', JSON.stringify(this.filteredCustomerResourceList));
    }


    keydownHandleIconClick(event) {
        if (event.key === 'Enter') {
            this.handleIconClick(event);
        }
    }


    handleIconClick(event) {

        const customerName = event.currentTarget.dataset.customerName;
        const isview = event.currentTarget.dataset.view;
        // Toggle the expanded state for the clicked customer
        this.expandedCustomers = {
            ...this.expandedCustomers,
            [customerName]: !this.expandedCustomers[customerName] // Toggle true/false
        };
        // Update the isExpanded property in customerResourceList to reflect the changes
        this.customerResourceListtemp = this.customerResourceListtemp.map(customer => ({
            ...customer,
            isExpanded: this.expandedCustomers[customer.customerName]
        }));
        if (isview == 'true') {
            this.showdetailpage = true;
            this.mobilehistorydetail = [];
            this.mobilehistorydetail = this.customerResourceListtemp.filter(customer =>
                customer.customerName == customerName
            );
        } else {
            this.showdetailpage = false
            // Force the reactivity update by assigning the updated customerResourceList
            this.customerResourceListtemp = [...this.customerResourceListtemp];
            const svgElement = event.currentTarget.querySelector('path');
            if (this.expandedCustomers[customerName]) {
                // Change to arrow-up
                svgElement.setAttribute("d", "M15.8838 8.83998L8.42044 0.18579C8.20681 -0.06192 7.79546 -0.06192 7.57956 0.18579L0.11623 8.83998C-0.161031 9.16269 0.0889585 9.6354 0.536668 9.6354H15.4633C15.911 9.6354 16.161 9.16269 15.8838 8.83998Z");
            } else {
                // Change to arrow-down
                svgElement.setAttribute("d", "M15.8838 1.16002L8.42044 9.81421C8.20681 10.0619 7.79546 10.0619 7.57956 9.81421L0.11623 1.16002C-0.161031 0.837306 0.0889585 0.364598 0.536668 0.364598H15.4633C15.911 0.364598 16.161 0.837306 15.8838 1.16002Z");
            }
        }
    }

    handlehistoryback() {
        this.showdetailpage = false
    }

    // handlePrintIconClick(event) {
    //     const orderId = event.currentTarget.dataset.orderId; // Get the order ID from the data attribute

    //     // Find the order in customerOrders and toggle its isExpanded property
    //     const order = this.customerOrders.find(order => order.orderId === orderId);

    //     if (order) {
    //         order.isExpanded = !order.isExpanded; // Toggle the isExpanded state
    //         console.log(`Order ${orderId} expanded state: ${order.isExpanded}`); // Log the expanded state for debugging
    //     }

    //     // Force a re-render if necessary
    //     this.customerOrders = [...this.customerOrders]; // Create a new array to trigger reactivity
    // }

    // handleReshareClick(event) {
    //     const resourceId = event.currentTarget.dataset.resourceId;
    //     const customerName = event.currentTarget.dataset.customerName;
    //     const resourceName = event.currentTarget.dataset.resourceName;
    //     console.log(`Re-order for Resource ID: ${resourceId}, Customer: ${customerName}, Resource Name: ${resourceName}`);
    //     // Add your re-order logic here
    // }




    formatDate(dateString) {
        const formattedCreatedDate = dateString
            ? new Intl.DateTimeFormat('en-US', {
                year: 'numeric',
                month: '2-digit',
                day: '2-digit',
                hour: '2-digit',
                minute: '2-digit',
                hour12: true,
                timeZone: 'America/New_York',
            }).format(new Date(dateString))
            : '';
        return formattedCreatedDate;
    }


    handleTabClick(event) {
        this.activeTab = event.target.dataset.tab;
        if (this.activeTab == 'print') {
            this.handleGetCustomerPrintOrders();
        } else {
            this.fetchCustomerResources();
        }
    }


    get printTabClass() {
        return `tab-button ${this.activeTab === 'print' ? 'active' : 'inactive'}`;
    }

    get eDeliveryTabClass() {
        return `tab-button ${this.activeTab === 'eDelivery' ? 'active' : 'inactive'}`;
    }

    get isPrintTabActive() {
        return this.activeTab === 'print';
    }

    get isEDeliveryTabActive() {
        return this.activeTab === 'eDelivery';
    }

    keydownhandleResendClick(event) {
        if (event.key === 'Enter') {
            this.handleResendClick(event);
        }
    }

    async handleResendClick(event) {
        this.showSpinner = true;
        // Extract parameters from data attributes
        const customername = event.currentTarget.dataset.customerName;
        const customerEmail = event.currentTarget.dataset.customerEmail;
        const resourceId = event.currentTarget.dataset.resourceId;
        const resourceName = event.currentTarget.dataset.resourceName;
        const recordID = event.currentTarget.dataset.resourceId;
        const orderNum = event.currentTarget.dataset.resourceId;
        const resourceCode = event.currentTarget.dataset.resourceCode;
        const externalLink = event.currentTarget.dataset.externalLink;
        const isSelf = event.currentTarget.dataset.isSelf === 'true';

        const username = this.fullName;

        console.log('Extracted values from data attributes:');
        console.log(`UserName: ${username}`);
        console.log(`Customer Email: ${customerEmail}`);
        console.log(`Resource ID: ${resourceId}`);
        console.log(`Resource Name: ${resourceName}`);
        console.log(`Record Id: ${recordID}`);
        console.log(`Order Number: ${orderNum}`);
        console.log(`resourceCode: ${resourceCode}`);
        console.log(`External Link: ${externalLink}`);
        console.log('this.userID==>', USER_ID);

        try {
            console.log(`Resource ID==> try : ${resourceId}`);
            const result = await resendEmailNotification({
                username: username,
                email: customerEmail,
                resourceId: resourceCode,
                resourceName: resourceName,
                orderNum: orderNum,
                userId: USER_ID,
                recordID: recordID,
                customername: customername,
                externalLink: externalLink,
                self: isSelf,
                // resourceCode
            });

            console.log('### this.expandedCustomers ' + this.expandedCustomers);
            this.calledFromResend = true;
            await this.fetchCustomerResources();
            this.calledFromResend = false;
            console.log(`Email successfully resent to ${customerEmail} for resource ${resourceName}`);
            console.log('Apex method result:', result);
            this.popupCustomerName = customername;
            this.popupResourceName = resourceName;
            console.log('popupCustomerName', this.popupCustomerName);
            console.log('popupResourceName', this.popupResourceName);
            this.showSpinner = false;
            this.showPopup = true;

        } catch (error) {
            // Log the error if something goes wrong
            console.error('Error resending email:' + error);
            console.error('Error resending email:' + JSON.stringify(error));
            console.error('Error resending email:' + JSON.stringify(error.message));
        }
    }

    closePopup() {
        this.showPopup = false;
    }

    keydownclosePopup(event) {
        if (event.key === 'Enter') {
            this.closePopup();
        }
    }

    redirectToHome() {
        this[NavigationMixin.Navigate]({
            type: 'standard__webPage',
            attributes: {
                url: '/home'
            }
        });
    }

    keydownredirectToHome(event) {
        if (event.key === 'Enter') {
            this.redirectToHome();
        }
    }

}