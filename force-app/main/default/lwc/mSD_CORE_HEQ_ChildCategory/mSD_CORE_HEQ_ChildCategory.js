import { LightningElement, api, track, wire } from 'lwc';

export default class MSD_CORE_HEQ_ChildCategory extends LightningElement {

    // @api category;
    @api isDotsSpinner;
    @track childCategory;

    connectedCallback() {
        // this.childCategory = this.category;
    }

    @api
    get category() {
        return this.category;
    }

    set category(value) {
        console.log('category value in child category:' +JSON.stringify(value));
        this.childCategory = value;
    }

    toggleSection(event) {
        const sectionName = event.currentTarget.dataset.id;
        this.dispatchEvent(new CustomEvent('passcategoryid', {
            detail: sectionName,
            bubbles: true,
            composed: true
        }));
    }

    handleCheck(event) {
        const categoryName = event.currentTarget.dataset.id;
        const isChecked = event.currentTarget.dataset.checked == 'true' ? true : false;
        const customEvent = (new CustomEvent('handlecheck', {
            detail: {
                categoryName : categoryName,
                isChecked : isChecked
            }, 
            bubbles: true,
            composed: true
        }));
        this.dispatchEvent(customEvent);
    }
}