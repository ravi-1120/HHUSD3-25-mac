import { LightningElement, track, wire } from 'lwc';
import { NavigationMixin } from 'lightning/navigation';
import { getRecord } from 'lightning/uiRecordApi';

import USER_Id from '@salesforce/user/Id';
import Name from '@salesforce/schema/User.Name';
import Email from '@salesforce/schema/User.Email';

//Apex Classes
import getCustomerPrintOrders from '@salesforce/apex/MSD_CORE_HEQ_ResourceController.getCustomerPrintOrders';

//Custom Labels
import thumbURL from '@salesforce/label/c.MSD_CORE_HEQ_SandboxURL';
import resourceName from '@salesforce/label/c.MSD_CORE_HEQ_Resource_name';
import resourceID from '@salesforce/label/c.MSD_CORE_HEQ_Resource_ID';
import orderConfirmMsg from '@salesforce/label/c.MSD_CORE_HEQ_Order_Confirmation_msg';

//Static Resources
import noImage from '@salesforce/resourceUrl/MSD_CORE_HEQ_No_Image';


export default class MSD_CORE_HEQ_OrderConfirmation extends NavigationMixin(LightningElement) {


    @track customerOrders = [];
    @track userName;
    @track userEmail;
    @track opId;

    labels = {
        resourceName,
        resourceID,
        orderConfirmMsg
    }

    @wire(getRecord, { recordId: USER_Id, fields: [Name, Email] })
    userDetails({ error, data }) {
        if (error) {
            this.error = error;
        } else if (data) {
            if (data.fields.Name.value != null) {
                this.userName = data.fields.Name.value;
            }
            if (data.fields.Email.value != null) {
                this.userEmail = data.fields.Email.value;
            }
        }
    }

    getUrlParamValue(url, key) {
        return new URL(url).searchParams.get(key);
    }

    connectedCallback() {
        this.opId = this.getUrlParamValue(window.location.href, 'opId');
        this.getPrintOrdersList();
    }

    handleKeystroke(event) {
        var eleId = event.currentTarget.dataset.id;
        if (event.keyCode === 13) {
            this.template.querySelector(`[data-id="${eleId}"]`).click();
        }
    }

    renderedCallback() {
        setTimeout(() => {
            this.updateCartCountEvent();
        }, 250);
    }

    getPrintOrders(data) {
        console.log('Confirmation data >>>', data);
        this.customerOrders = data.map((order, index) => {
            console.log('Entered customerOrders>>', order);
            console.log('Entered customerOrders>>', JSON.stringify(order));
            for (let key in order) {

                const orderId = order[key]?.MSD_CORE_Cust_Order_Number__c || order[key].Name?.split('-')[1]?.trim();
                const orderStatus = order[key]?.MSD_CORE_Integration_Status__c || '';
                const rawCreatedDate = order[key]?.CreatedDate || '';
                const formattedCreatedDate = rawCreatedDate
                    ? new Intl.DateTimeFormat('en-US', {
                        year: 'numeric',
                        month: '2-digit',
                        day: '2-digit',
                        hour: '2-digit',
                        minute: '2-digit',
                        hour12: true,
                        timeZone: 'America/New_York',
                    }).format(new Date(rawCreatedDate))
                    : '';


                // const firstName = order[key]?.MSD_CORE_Customer__r?.FirstName || '';
                // const lastName = order[key]?.MSD_CORE_Customer__r?.LastName || '';
                // const email = order[key]?.MSD_CORE_Customer__r?.Email || this.userEmail || '';
                const firstName = order[key]?.MSD_CORE_Customer__r?.FirstName || order[key]?.MSD_CORE_Account__r?.FirstName || '';
                const lastName = order[key]?.MSD_CORE_Customer__r?.LastName || order[key]?.MSD_CORE_Account__r?.LastName || '';
                const email = order[key]?.MSD_CORE_Customer__r?.Email || order[key]?.MSD_CORE_Account__r?.MSD_CORE_HEQ_Email__c || '';
                const customerName = `${firstName} ${lastName}`.trim() || this.userName || '';

                const addressParts = [
                    order[key]?.MSD_CORE_HEQ_Address__r?.MSD_CORE_HEQ_Address_1__c || '',
                    order[key]?.MSD_CORE_HEQ_Address__r?.MSD_CORE_HEQ_Address_2__c || '',
                    order[key]?.MSD_CORE_HEQ_Address__r?.MSD_CORE_HEQ_City__c || '',
                    order[key]?.MSD_CORE_HEQ_Address__r?.MSD_CORE_HEQ_State__c || '',
                    order[key]?.MSD_CORE_HEQ_Address__r?.MSD_CORE_HEQ_Zip_Code__c || ''
                ];

                const address = addressParts.filter(part => part).join(', ') || '';

                let updatedURL = this.getThumbnailURL('Thumb') || '';

                const orderItems = (order[key]?.HEQ_Order_Items__r || []).map(item => ({
                    thumbnailUrl: item?.MSD_CORE_Resource_Id__c ? `${updatedURL}${item.MSD_CORE_Resource_Id__c}` : noImage,
                    printFileName: item?.MSD_CORE_Print_File_Name__c || '',
                    itemCode: item?.MSD_CORE_HEQ_ItemCode__c || '',
                    resourceId: item?.MSD_CORE_Resource_Id__c || '',
                    itemQuantity: item?.MSD_CORE_Item_Quantity__c || 0
                }));

                console.log('Order Items>>>', orderItems);
                console.log('Order Items>>>', JSON.stringify(orderItems));

                const updatedOrderItems = order.orderItems
                    .filter(item => item.showReorderLink)
                    .map(item => ({
                        thumbnailUrl: item.orderItem?.MSD_CORE_Resource_Id__c
                            ? `${updatedURL}${item.orderItem.MSD_CORE_Resource_Id__c}`
                            : noImage,
                        resourceId: item.orderItem?.MSD_CORE_Resource_Id__c || '',
                        itemQuantity: item.orderItem?.MSD_CORE_Item_Quantity__c || 0,
                        printFileName: item.orderItem?.MSD_CORE_Print_File_Name__c || '',
                        itemCode: item.orderItem?.MSD_CORE_HEQ_ItemCode__c || ''
                    }));

                console.log('Updated Order Items>>>', updatedOrderItems);
                console.log('Updated Order Items>>>', JSON.stringify(updatedOrderItems));

                return {
                    orderId: orderId,
                    orderStatus: orderStatus,
                    customerName: customerName,
                    email: email,
                    address: address,
                    CreatedDate: formattedCreatedDate,
                    // orderItems: updatedOrderItems
                    orderItems: orderItems
                };
            }
        });

        console.log('Customer Orders>>>', JSON.stringify(this.customerOrders));
        this.customerOrders = this.customerOrders.filter(order => order.orderItems && order.orderItems.length > 0);

        console.log('Print Data>>>', JSON.stringify(this.customerOrders));
        console.log('Print Data data>>>', JSON.stringify(this.data.orderItems));
    }


    async getPrintOrdersList() {
        try {
            let data = await getCustomerPrintOrders({ isConfirmationPage: true, parentId: this.opId });
            if (data) {
                console.log('Data>>>', data);
                this.customerOrders = data;
                this.getPrintOrders(data);
            }
        } catch (e) {
            console.log('Errorror>>>',e);
            console.log('Error>>>' + JSON.stringify(e));
            console.error('Error>>>', e.message);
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

    redirectHomePage(event) {
        this[NavigationMixin.Navigate]({
            type: 'standard__webPage',
            attributes: {
                url: '/home'
            }
        });
    }

    updateCartCountEvent() {
        this.dispatchEvent(new CustomEvent('updateCartCount', {
            detail: '',
            bubbles: true,
            composed: true,
        }));
    }
}