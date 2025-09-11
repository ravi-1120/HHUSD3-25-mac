import { LightningElement, track, api } from 'lwc';
import { NavigationMixin } from 'lightning/navigation';

// Apex Method
import getCartItems from '@salesforce/apex/MSD_CORE_HEQ_CartController.getCartRecords';
import getUserProfileName from '@salesforce/apex/MSD_CORE_HEQ_HeaderController.getUserProfileName';
import updateCartQuantity from '@salesforce/apex/MSD_CORE_HEQ_CartController.updateCartQuantity';
import deleteCartItem from '@salesforce/apex/MSD_CORE_HEQ_CartController.deleteCartItem';
import addOrUpdateCartRecords from '@salesforce/apex/MSD_CORE_HEQ_CartController.addOrUpdateCartRecords';
import submitPrintOrder from '@salesforce/apex/MSD_CORE_HEQ_CartController.submitPrintOrder';
import clearCartItems from '@salesforce/apex/MSD_CORE_HEQ_CartController.clearCartItems';
import placePrintOrder from '@salesforce/apex/MSD_CORE_HEQ_Print_IntegrationHandler.submitOrder';

//Custom Labels
import thumbURL from '@salesforce/label/c.MSD_CORE_HEQ_SandboxURL';
import customerProfileName from '@salesforce/label/c.MSD_CORE_HEQ_CustomerProfile';
import noAddressError from '@salesforce/label/c.MSD_CORE_HEQ_Print_Error_Msg';
import Close from '@salesforce/label/c.MSD_CORE_Close_Btn';
import errorMsg1 from '@salesforce/label/c.MSD_CORE_HEQ_Cart_error_msg1';
import errorMsg2 from '@salesforce/label/c.MSD_CORE_HEQ_Cart_error_msg2';
import printfilemisstext from '@salesforce/label/c.MSD_CORE_HEQ_PrintFileText';
import errormissingfileheader from '@salesforce/label/c.MSD_CORE_HEQ_MissingFileErrorHeader';
import maxPrintQuantityLabel from '@salesforce/label/c.MSD_CORE_HEQ_MAX_RESOURCE_ADD_TO_CART_QUANTITY';

import formfactor from '@salesforce/client/formFactor';

//Static Resources
import noImage from '@salesforce/resourceUrl/MSD_CORE_HEQ_No_Image';

export default class MSD_CORE_HEQ_Cart extends NavigationMixin(LightningElement) {

    @track showSpinner = false;
    @track showResourceSelector = false;
    @track displayedData = [];
    @track profileName;
    @track quantityValue;
    @track currentCartId;
    @track isSelfPrint = false;
    @track selfPrintAddress = false;
    @track deleteConfirmation = false;
    @track showOtherAddress = false;
    @track accountId = '';
    @track selectedCustomer;
    @track delCurrentName;
    @track isAddressEmpty = false;
    @track showPopup = false;
    decrementFillColor = '#A4A4A4';
    @track formfactorvalMob;
    @track popupMessage = '';
    @track confirmationId;
    @track showErrorPopup = false;
    @track errorMessage = '';
    @track isprintbtndisable = false;

    maxPrintQuantity;

    label = {
        Close,
        errorMsg1,
        errorMsg2,
        errormissingfileheader
    }

    connectedCallback() {
        this.showSpinner = true;
        this.getUserData();
        this.getCartRecords();
        this.updateCartCountEvent();
        this.formfactorvalMob = formfactor == "Small" ? true : false;
        this.maxPrintQuantity = parseInt(maxPrintQuantityLabel, 10);
    }

    handleKeystroke(event) {
        var eleId = event.currentTarget.dataset.id;
        if (event.keyCode === 13) {
            this.template.querySelector(`[data-id="${eleId}"]`).click();
        }
    }

    get maxQntyValue() {
        return `Max Quantity: ${this.maxPrintQuantity}`;
    }  

    handleKeystrokes(event) {
        var eleId = event.currentTarget.dataset.keyid;
        console.log('eleId:', eleId);
        if((eleId == 'del-btn' || eleId == 'del-mb-btn') && event.keyCode === 13){
            this.currentItemToDelete = '';
            this.currentItemToDelete = event.currentTarget.dataset.id;
            this.delCurrentName = event.currentTarget.dataset.name;
            this.deleteConfirmation = true;
        }else{
            if (event.keyCode === 13) {
                this.template.querySelector(`[data-keyid="${eleId}"]`).click();
            }
        }
    }

    renderedCallback() {
        this.displayedData = this.displayedData?.length && this.displayedData.some(item => item.resources?.length > 0) ? this.displayedData : undefined;
    }

    getUserData() {
        getUserProfileName()
            .then(profileName => {
                this.profileName = profileName;
                if (this.profileName == customerProfileName) {
                    this[NavigationMixin.Navigate]({
                        type: 'standard__webPage',
                        attributes: {
                            url: '/error'
                        }
                    });
                }
                console.log('Profile Name:', this.profileName);
            })
            .catch(error => console.error('Error getting profile name:', error));
    }

    showPopupWithMessage(message) {
        this.popupMessage = message;
        this.showPopup = true;
    }

    closePopup() {
        const Messages = [
            this.label.errorMsg2    
        ];

        if (Messages.includes(this.popupMessage)) {
            this.showResourceSelector = false;  
        } else {
            this.showResourceSelector = true; 
        }
        this.showPopup = false;
        this.popupMessage = '';
    }

    handleSelectedResources(event) {
        console.log('handleSelectedResources', JSON.stringify(event.detail.itemIds));

        const customerIds = this.currentCartId ? [this.currentCartId] : [];
        let itemIds = event.detail.itemIds;
        console.log('currentCartId', JSON.stringify(customerIds));

        // Check if no item is selected
        if (!itemIds?.length) {
            this.showResourceSelector = false;
            this.showPopupWithMessage(this.label.errorMsg1);
            return;
        }

        // Proceed with adding or updating cart records if items are selected
        addOrUpdateCartRecords({
            customerIds: customerIds,
            resourceIds: itemIds,
            selfPrint: this.isSelfPrint,
            addmore: true
        }).then((result) => {
            if (result === 'Success') {
                this.showResourceSelector = false;
                this.currentCartId = '';
                this.isSelfPrint = false;
                this.getCartRecords();
                this.updateCartCountEvent();
            }
            console.log('result of addOrUpdateCartRecords>>', result);
            this.showSpinner = false;
        }).catch(error => {
            console.error('Error in addOrUpdateCartRecords: ' + JSON.stringify(error));
            this.showSpinner = false;
        });
    }


    get decrementFillColor() {
        const resourceId = event.currentTarget.dataset.id;
        let currentQuantity = this.getQuantityByResourceId(resourceId);
        console.log('currentQuantity------> 1 ' + JSON.stringify(currentQuantity));

        return this.resource.currentQuantity > 1 ? '#333333' : '#A4A4A4';
    }

    getCartRecords() {
        this.showSpinner = true;

        getCartItems({
        }).then((result) => {
            console.log('getCartItems>>', result);
            console.log('getCartItems>>', result.length);
            if (result) {
                let updatedURL = this.getThumbnailURL('THUMB');
                this.displayedData = result.map(item => ({
                    ...item,
                    resources: item.resources.map(resource => ({
                        ...resource,
                        ThumbnailUrl: resource.resourceId ? `${updatedURL}${resource.resourceId}` : noImage
                    }))
                }));
                this.isAddressEmpty = this.displayedData.some(entry => !entry.customerAddress || entry.customerAddress.trim() === '');
                console.log('result of getCartRecords>>', JSON.stringify(this.displayedData));
                this.showSpinner = false;
            }

            if(result.length == 0 || result == null || result == undefined) {
                this.isprintbtndisable = true;
            } else {
                this.isprintbtndisable = false;
            }
        }).catch(error => {
            console.error('Error in getCartRecords: ', error);
            this.showSpinner = false;
        });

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

    redirectToHome() {
        this.showSpinner = true;
        this[NavigationMixin.Navigate]({
            type: 'standard__webPage',
            attributes: {
                url: '/home'
            }
        });
    }

    handleContinuebrowsing() {
        this.showSpinner = true;
        this[NavigationMixin.Navigate]({
            type: 'standard__webPage',
            attributes: {
                url: '/resources?type=' + encodeURIComponent('Browse All')
            }
        });
    }

    handleAddmoreItems(event) {
        this.currentCartId = event.currentTarget.dataset.id;
        this.isSelfPrint = event.currentTarget.dataset.isselfprint
        console.log('current Id>>', this.currentCartId);
        console.log('current isSelfPrint>>', this.isSelfPrint);
        this.showResourceSelector = true;
    }

    handleQuantity(event) {
        const resourceId = event.currentTarget.dataset.id;
        let newQuantity = parseInt(event.target.value, 10);
        console.log('newQuantitymanually------>' + JSON.stringify(newQuantity));
        this.decrementFillColor = newQuantity > 1 ? '#333333' : '#A4A4A4';

        if (isNaN(newQuantity) || newQuantity < 1) {
            newQuantity = 1;
        } else if (newQuantity > this.maxPrintQuantity) {
            newQuantity = this.maxPrintQuantity;
        }

        event.target.value = newQuantity
        this.validateInput(event.target);

        this.handleChangeQty(resourceId, newQuantity);
        console.log(`Quantity for resource ${resourceId}:`, newQuantity);
    }

    handleIncrement(event) {
        const resourceId = event.currentTarget.dataset.id;
        let currentQuantity = this.getQuantityByResourceId(resourceId);
        console.log('currentQuantity1234---->' + JSON.stringify(currentQuantity));
        let newQuantity = Math.min(currentQuantity + 1, this.maxPrintQuantity);
        console.log('newQuantity1234---->' + JSON.stringify(newQuantity));
        


        this.handleChangeQty(resourceId, newQuantity);

        this.decrementFillColor = newQuantity > 1 ? '#333333' : '#A4A4A4';


        console.log(`Incremented quantity for resource ${resourceId}:`, newQuantity);

    }

    handleDecrement(event) {
        const resourceId = event.currentTarget.dataset.id;
        let currentQuantity = this.getQuantityByResourceId(resourceId);
        console.log('currentQuantity------> 2 ' + JSON.stringify(currentQuantity));

        if (currentQuantity > 1) {
            let newQuantity = Math.max(currentQuantity - 1, 1);
            this.handleChangeQty(resourceId, newQuantity);

            this.decrementFillColor = newQuantity > 1 ? '#333333' : '#A4A4A4';

        }
    }

    handleChangeQty(resourceId, newQuantity) {
        this.displayedData = this.displayedData.map(item => ({
            ...item,
            resources: item.resources.map(resource =>
                resource.cartId === resourceId
                    ? { ...resource, quantity: newQuantity }
                    : resource
            )
        }));

        updateCartQuantity({
            recordId: resourceId,
            newQuantity: newQuantity
        }).then((result) => {
            console.log('updateCartQuantity>>', result);
            if (result) {
                this.showSpinner = false;
            }
            this.updateCartCountEvent();
        }).catch(error => {
            console.error('Error in updateCartQuantity: ' + JSON.stringify(error));
            this.showSpinner = false;
        });
    }

    getQuantityByResourceId(resourceId) {
        for (let item of this.displayedData) {
            for (let resource of item.resources) {
                if (resource.cartId === resourceId) {
                    return resource.quantity;
                }
            }
        }
        return 1;
    }

    handleDeleteItem(event) {
        this.currentItemToDelete = '';
        this.currentItemToDelete = event.currentTarget.dataset.id;
        this.delCurrentName = event.currentTarget.dataset.name;
        this.deleteConfirmation = true;
    }

    handleClosePopup() {
        this.deleteConfirmation = false;
    }

    // closePopup() {
    //     this.showPopup = false;
    // }

    handleDeleteCartItem() {
        this.showSpinner = true;
        deleteCartItem({
            cartItemId: this.currentItemToDelete
        }).then((result) => {
            console.log('handleDeleteItem>>', result);
            if (result) {
                this.getCartRecords();
                this.updateCartCountEvent();
                this.currentItemToDelete = '';
                this.deleteConfirmation = false;
                this.showSpinner = false;
            }
        }).catch(error => {
            console.error('Error in handleDeleteCartItem: ' + JSON.stringify(error));
            this.showSpinner = false;
        });
    }

    validateInput(inputElement) {
        inputElement.setCustomValidity("");
        inputElement.reportValidity();
    }

    handleCloseSelector() {
        this.showResourceSelector = false;
        this.currentCartId = '';
        this.isSelfPrint = false;
    }

    handleCloseOtherAddress() {
        this.showOtherAddress = false;
    }

    handleAddressRefresh() {
        this.showSpinner = true;
        this.getCartRecords();
        this.showSpinner = false;
    }

    handleSaveRefresh() {
        this.showSpinner = true;
        this.getCartRecords();
        this.showOtherAddress = false;
        this.showSpinner = false;
    }

    handleChangeAddress(event) {
        const { account, selfprint, customer } = event.currentTarget.dataset;
        this.accountId = account;
        this.selfPrintAddress = selfprint;
        this.showOtherAddress = true;
        this.selectedCustomer = customer;
    }

    handlePrintOrder() {
        if (this.displayedData && !this.isAddressEmpty) {
            this.showSpinner = true;
            submitPrintOrder({})
                .then((result) => {
                    console.log('submitPrintOrder>>', result);
                    if(result.startsWith(printfilemisstext)){
                        this.showSpinner = false;
                        this.showErrorPopup = true;
                        this.errorMessage = result;
                    }else if(result) {
                        this.confirmationId = result;
                        this.showSpinner = false;
                        console.log('Result>>>', result.length);
                        if (result?.length) {
                            console.log('Result entered>>>', result?.length);
                            console.log('Result entered>>>', result?.length);
                            // placePrintOrder({ lstOrderId: result })
                            //     .then((result) => {
                            //         console.log('Result>>>', result);
                            //         if (result) {
                            //             console.log('Result>>>', result);
                            //         }
                            //     }).catch(error => {
                            //         console.error('Error in submitPrintOrder: ' + JSON.stringify(error));
                            //         this.showSpinner = false;
                            //     });

                            clearCartItems({})
                                .then((result) => {
                                    console.log('Result>>>>', result);
                                    if (result) {
                                        console.log('Result>>>###', result);
                                    }
                                    this.updateCartCountEvent();

                                    this[NavigationMixin.Navigate]({
                                        type: 'standard__webPage',
                                        attributes: {
                                            url: '/order-confirmation?opId=' + this.confirmationId
                                        }
                                    });
                                }).catch(error => {
                                    console.log('Error in Clear Cart>>>>', error);
                                    console.error('Error in submitPrintOrder: ' + JSON.stringify(error));
                                    this.showSpinner = false;
                                });
                        }
                    }
                }).catch(error => {
                    console.error('Error in submitPrintOrder: ' + JSON.stringify(error));
                    this.showSpinner = false;
                });
        }
        if (this.isAddressEmpty) {
            // this.template.querySelector('c-custom-toast').showToast('error', noAddressError);
            //this.showPopup = true;
            this.showPopupWithMessage(this.label.errorMsg2);
        }
    }

    handleCloseErrorPopup() {
        this.showErrorPopup = false;
    }

    handleCloseKeyDown(){
        this.handleCloseErrorPopup();
    }

    updateCartCountEvent() {
        this.dispatchEvent(new CustomEvent('updateCartCount', {
            detail: '',
            bubbles: true,
            composed: true,
        }));
    }
}