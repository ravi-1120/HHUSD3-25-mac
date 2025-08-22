import { LightningElement, track, wire, api } from 'lwc';
import MSD_CORE_Close from '@salesforce/resourceUrl/MSD_CORE_Close';
import getFilterdata from '@salesforce/apex/MSD_CORE_ProductList.getmfeeFilter';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import USER_ID from "@salesforce/user/Id";

export default class MSD_CORE_MFR_Dropdown extends LightningElement {

    @track label;
    inputValue = '';
    dropDownInFocus = false;
    @track selectedvalue = [];
    @track handleselectvalue;
    closeicon = MSD_CORE_Close;
    @track allrecord = [];
    @api type;
    @api disease;
    @track oncology = false;
    @track nononcology = false;
    firstRun = true;
    @track contactrole = '';
    @api compoundvalue;
    @track inputOptions = [];
    @track inputOptions2 = [];

    @track isOpen = false;
    @track groupedTopics = [
        {
            topicType: 'Business Review',
            topics: [
                { id: '1', name: 'Full Merck Product Portfolio' },
                { id: '2', name: 'Merck Oncology Only' },
                { id: '3', name: 'Merck Vaccines Only' }
            ]
        },
        {
            topicType: 'Contracts',
            topics: [
                { id: '4', name: 'Eligibility' },
                { id: '5', name: 'Location Management' },
                { id: '6', name: 'Performance and Discount Review' }
            ]
        },
        {
            topicType: 'Others',
            topics: [
                { id: '7', name: 'Economic Modeling' },
                { id: '8', name: 'Pricing Inquiry' },
                { id: '9', name: 'Product Availability' }
            ]
        }
    ];
    @track selectedOptions = [];

    handleCheckboxChange(event) {
        const id = event.target.dataset.id;
        const name = event.target.label;

        if (event.target.checked) {
            this.selectedOptions = [...this.selectedOptions, { id, name }];
        } else {
            this.selectedOptions = this.selectedOptions.filter(opt => opt.id !== id);
        }
    }

    toggleDropdown() {
        this.isOpen = !this.isOpen;
    }

    get selectedLabels() {
        const count = this.selectedOptions.length;
        if (count === 1) {
            return this.selectedOptions[0].name;
        } else if (count > 1) {
            return count + ' topics selected';
        } else {
            return 'Select';
        }
    }

    /*
        // Fetch grouped topics from Apex
        @wire(getGroupedTopics)
        wiredTopics({ error, data }) {
            if (data) {
                this.groupedTopics = data;
            } else if (error) {
                console.error('Error fetching grouped topics:', error);
            }
        }
    
        // Toggle dropdown visibility
        toggleDropdown() {
            this.isOpen = !this.isOpen;
        }
    
        // Handle checkbox change (select/unselect)
        handleCheckboxChange(event) {
            const id = event.target.dataset.id;
            const name = event.target.label;
    
            // Add or remove from selected options
            if (event.target.checked) {
                this.selectedOptions = [...this.selectedOptions, { id, name }];
            } else {
                this.selectedOptions = this.selectedOptions.filter(option => option.id !== id);
            }
        }
    
        // Get selected labels for display in the dropdown input
        get selectedLabels() {
            return this.selectedOptions.map(opt => opt.name).join(', ') || 'Select Topics';
        }
        /*
            @wire(getFilterdata, { type: '$type' })
            wirefilter(result) {
                if (result.error) {
                    this.error = result.error;
                }
                else if (result.data) {
                    let phases = [];
                    if (this.type == 'nononcology') {
                        phases = [];
                        for (let i = 0; i < result.data.length; i++) {
                            if (!(phases.includes(result.data[i].MSD_CORE_Phase__c))) {
                                phases.push(result.data[i].MSD_CORE_Phase__c)
                            }
                        }
                        for (let i = 0; i < phases.length; i++) {
                            let studydetails = result.data.filter(e => e.MSD_CORE_Phase__c == phases[i]);
                            let studydetailoption = {};
                            studydetailoption.label = phases[i];
                            studydetailoption.value = phases[i];
        
                            studydetailoption.checked = false;
                            studydetailoption.partialchecked = false;
                            let subrecords = [];
                            for (let j = 0; j < studydetails.length; j++) {
                                let subrecord = {};
                                subrecord.label = studydetails[j].Name;
                                subrecord.value = studydetails[j].Name;
                                if (studydetails[j].Name == this.disease) {
                                    subrecord.checked = true;
        
                                    studydetailoption.checked = true;
                                    studydetailoption.partialchecked = true;
                                    if (!(this.selectedvalue.includes(this.disease))) {
                                        this.selectedvalue.push(this.disease);
                                        console.log('this.selectedvalue-->', this.selectedvalue);
                                    }
                                } else {
        
                                    subrecord.checked = false;
                                }
        
                                subrecords.push(subrecord);
                            }
                            studydetailoption.subdata = subrecords;
                            this.inputOptions2.push(studydetailoption);
                        }
                    }
                    if (this.type == 'oncology') {
                        phases = [];
                        for (let i = 0; i < result.data.length; i++) {
                            if (result.data[i].MSD_CORE_Parent_Tumor__r) {
                                if (!(phases.includes(result.data[i].MSD_CORE_Parent_Tumor__r.Name))) {
                                    phases.push(result.data[i].MSD_CORE_Parent_Tumor__r.Name)
                                }
                            } else {
                                if (!(phases.includes(result.data[i].Name))) {
                                    phases.push(result.data[i].Name)
                                }
                            }
        
                        }
                        for (let i = 0; i < phases.length; i++) {
                            let tumordetails = result.data.filter(e => { return e.MSD_CORE_Parent_Tumor__r && e.MSD_CORE_Parent_Tumor__r.Name == phases[i] });
                            let tumordetailoption = {};
                            tumordetailoption.label = phases[i];
                            tumordetailoption.value = phases[i];
                            tumordetailoption.checked = false;
                            tumordetailoption.partialchecked = false;
                            let subrecords = [];
                            for (let j = 0; j < tumordetails.length; j++) {
                                let subrecord = {};
                                subrecord.label = tumordetails[j].Name;
                                subrecord.value = tumordetails[j].Name;
                                if (tumordetails[j].Name == this.disease) {
                                    subrecord.checked = true;
                                    tumordetailoption.checked = true;
                                    tumordetailoption.partialchecked = true;
                                    if (!(this.selectedvalue.includes(this.disease))) {
                                        this.selectedvalue.push(this.disease);
                                    }
                                } else {
        
                                    subrecord.checked = false;
                                }
                                subrecords.push(subrecord);
                            }
                            tumordetailoption.subdata = subrecords;
                            this.inputOptions.push(tumordetailoption);
                        }
                    }
                }
            }
        
        
            connectedCallback() {
        
                if (this.type == 'oncology') {
                    this.oncology = true;
                    this.label = 'Select cancer types you would like to discuss';
                } else {
                    this.nononcology = true;
                    this.label = 'Select topics you would like to discuss';
                }
                this.contactrole = sessionStorage.getItem("SFMC_Audience");
            }
        
            renderedCallback() {
                this.handleEvent();
            }
        
            handleClick() {
                let sldsCombobox = this.template.querySelector(".slds-combobox");
                sldsCombobox.classList.toggle("slds-is-open");
            }
            handleMouseleave() {
                this.dropDownInFocus = false;
                this.closeDropbox();
            }
            handleMouseEnter() {
                this.dropDownInFocus = true;
            }
            handleBlur() {
                if (!this.dropDownInFocus) {
                    this.closeDropbox();
                }
            }
            closeDropbox() {
                let sldsCombobox = this.template.querySelector(".slds-combobox");
                sldsCombobox.classList.remove("slds-is-open");
            }
        
            handleClickMob() {
                let sldsCombobox = this.template.querySelector(".slds-combobox");
                sldsCombobox.classList.remove("slds-is-open");
                if (screen.width < 768) {
                    this.dropDownInFocus = false;
                }
            }
        
            handleonClickMob() {
                if (screen.width < 768) {
                    this.dropDownInFocus = true;
                }
            }
        
            handleSelection(event) {
                let selectvalue = event.currentTarget.dataset.value;
                this.fireDataLayerEvent('filter', 'step_1', selectvalue, 'form', 'ScheduleAppointment__c', '/scheduleappointment'); //Event Added
                let headvalues = [];
                let checkboxselect = this.template.querySelector('[data-id="' + selectvalue + '"]');
                checkboxselect.firstChild.classList.toggle("slds-is-selected");
        
                if (checkboxselect.firstChild.classList.contains('slds-is-selected')) {
        
                    if (this.type == 'nononcology') {
                        for (let i = 0; i < this.inputOptions2.length; i++) {
                            headvalues.push(this.inputOptions2[i].label);
                        }
                        for (let i = 0; i < this.inputOptions2.length; i++) {
                            if (this.inputOptions2[i].label == selectvalue) {
                                this.inputOptions2[i].checked = true;
                                this.inputOptions2[i].partialchecked = false;
                                for (let j = 0; j < this.inputOptions2[i].subdata.length; j++) {
                                    if (!(this.selectedvalue.includes(this.inputOptions2[i].subdata[j].value))) {
        
                                        let checkboxselectSub = this.template.querySelector('[data-id="' + this.inputOptions2[i].subdata[j].value + '"]');
                                        if (!(checkboxselectSub.firstChild.classList.contains('slds-is-selected'))) {
                                            checkboxselectSub.firstChild.classList.toggle("slds-is-selected");
                                            this.selectedvalue.push(this.inputOptions2[i].subdata[j].value);
                                            this.inputOptions2[i].subdata[j].checked = true;
                                            this.inputOptions2[i].partialchecked = false;
                                        }
                                    }
                                }
        
                            }
                        }
        
                        if (!(headvalues.includes(selectvalue))) {
        
                            this.selectedvalue.push(selectvalue);
                            for (let i = 0; i < this.inputOptions2.length; i++) {
                                for (let j = 0; j < this.inputOptions2[i].subdata.length; j++) {
                                    if (this.inputOptions2[i].subdata[j].label == selectvalue) {
        
                                        this.inputOptions2[i].subdata[j].checked = true;
                                        this.inputOptions2[i].partialchecked = true;
                                        let checkboxselectParent = this.template.querySelector('[data-id="' + this.inputOptions2[i].label + '"]');
                                        if (!(checkboxselectParent.firstChild.classList.contains('slds-is-selected'))) {
                                            checkboxselectParent.firstChild.classList.toggle("slds-is-selected");
                                        }
        
                                    }
                                }
                            }
        
                            for (let i = 0; i < this.inputOptions2.length; i++) {
                                let checkedSubValues = [];
                                for (let j = 0; j < this.inputOptions2[i].subdata.length; j++) {
                                    if (this.inputOptions2[i].subdata[j].checked) {
                                        checkedSubValues.push(this.inputOptions2[i].subdata[j].label);
                                    }
        
                                }
                                for (let j = 0; j < this.inputOptions2[i].subdata.length; j++) {
        
                                    if (this.inputOptions2[i].subdata.length == checkedSubValues.length) {
        
                                        this.inputOptions2[i].checked = true;
                                        this.inputOptions2[i].partialchecked = false;
                                        let checkboxselectParent = this.template.querySelector('[data-id="' + this.inputOptions2[i].label + '"]');
                                        if (!(checkboxselectParent.firstChild.classList.contains('slds-is-selected'))) {
                                            checkboxselectParent.firstChild.classList.toggle("slds-is-selected");
                                        }
                                    }
                                    else if (checkedSubValues.length == 0) {
                                        this.inputOptions2[i].checked = false;
                                        this.inputOptions2[i].partialchecked = false;
                                        let checkboxselectParent = this.template.querySelector('[data-id="' + this.inputOptions2[i].label + '"]');
                                        if ((checkboxselectParent.firstChild.classList.contains('slds-is-selected'))) {
                                            checkboxselectParent.firstChild.classList.toggle("slds-is-selected");
                                        }
                                    }
                                    else {
                                        this.inputOptions2[i].checked = false;
                                        this.inputOptions2[i].partialchecked = true;
                                        let checkboxselectParent = this.template.querySelector('[data-id="' + this.inputOptions2[i].label + '"]');
                                        if (!(checkboxselectParent.firstChild.classList.contains('slds-is-selected'))) {
                                            checkboxselectParent.firstChild.classList.toggle("slds-is-selected");
                                        }
                                    }
                                }
                            }
        
        
                        }
                    }
                    else if (this.type == 'oncology') {
                        for (let i = 0; i < this.inputOptions.length; i++) {
                            headvalues.push(this.inputOptions[i].label);
                        }
                        for (let i = 0; i < this.inputOptions.length; i++) {
                            if (this.inputOptions[i].label == selectvalue) {
                                this.inputOptions[i].checked = true;
                                this.inputOptions[i].partialchecked = false;
                                for (let j = 0; j < this.inputOptions[i].subdata.length; j++) {
                                    if (!(this.selectedvalue.includes(this.inputOptions[i].subdata[j].value))) {
        
                                        let checkboxselectSub = this.template.querySelector('[data-id="' + this.inputOptions[i].subdata[j].value + '"]');
                                        if (!(checkboxselectSub.firstChild.classList.contains('slds-is-selected'))) {
                                            checkboxselectSub.firstChild.classList.toggle("slds-is-selected");
                                            this.selectedvalue.push(this.inputOptions[i].subdata[j].value);
                                            this.inputOptions[i].subdata[j].checked = true;
                                            this.inputOptions[i].partialchecked = false;
                                        }
                                    }
                                }
        
                            }
                        }
        
                        if (!(headvalues.includes(selectvalue))) {
        
                            this.selectedvalue.push(selectvalue);
                            for (let i = 0; i < this.inputOptions.length; i++) {
                                for (let j = 0; j < this.inputOptions[i].subdata.length; j++) {
                                    if (this.inputOptions[i].subdata[j].label == selectvalue) {
        
                                        this.inputOptions[i].subdata[j].checked = true;
                                        this.inputOptions[i].partialchecked = true;
                                        let checkboxselectParent = this.template.querySelector('[data-id="' + this.inputOptions[i].label + '"]');
                                        if (!(checkboxselectParent.firstChild.classList.contains('slds-is-selected'))) {
                                            checkboxselectParent.firstChild.classList.toggle("slds-is-selected");
                                        }
        
                                    }
                                }
                            }
        
                            for (let i = 0; i < this.inputOptions.length; i++) {
                                let checkedSubValues = [];
                                for (let j = 0; j < this.inputOptions[i].subdata.length; j++) {
                                    if (this.inputOptions[i].subdata[j].checked) {
                                        checkedSubValues.push(this.inputOptions[i].subdata[j].label);
                                    }
        
                                }
                                for (let j = 0; j < this.inputOptions[i].subdata.length; j++) {
        
                                    if (this.inputOptions[i].subdata.length == checkedSubValues.length) {
        
                                        this.inputOptions[i].checked = true;
                                        this.inputOptions[i].partialchecked = false;
                                        let checkboxselectParent = this.template.querySelector('[data-id="' + this.inputOptions[i].label + '"]');
                                        if (!(checkboxselectParent.firstChild.classList.contains('slds-is-selected'))) {
                                            checkboxselectParent.firstChild.classList.toggle("slds-is-selected");
                                        }
                                    }
                                    else if (checkedSubValues.length == 0) {
                                        this.inputOptions[i].checked = false;
                                        this.inputOptions[i].partialchecked = false;
                                        let checkboxselectParent = this.template.querySelector('[data-id="' + this.inputOptions[i].label + '"]');
                                        if ((checkboxselectParent.firstChild.classList.contains('slds-is-selected'))) {
                                            checkboxselectParent.firstChild.classList.toggle("slds-is-selected");
                                        }
                                    }
                                    else {
                                        this.inputOptions[i].checked = false;
                                        this.inputOptions[i].partialchecked = true;
                                        let checkboxselectParent = this.template.querySelector('[data-id="' + this.inputOptions[i].label + '"]');
                                        if (!(checkboxselectParent.firstChild.classList.contains('slds-is-selected'))) {
                                            checkboxselectParent.firstChild.classList.toggle("slds-is-selected");
                                        }
                                    }
                                }
                            }
                        }
                    }
                    else {
        
                    }
                }
                else {
                    this.selectedvalue = this.selectedvalue.filter(value => value !== selectvalue);
                    if ((this.type == 'nononcology')) {
                        for (let i = 0; i < this.inputOptions2.length; i++) {
                            //parent
                            if (this.inputOptions2[i].label == selectvalue) {
                                for (let j = 0; j < this.inputOptions2[i].subdata.length; j++) {
                                    this.selectedvalue = this.selectedvalue.filter(value => value !== this.inputOptions2[i].subdata[j].value);
                                    let checkboxselectSub = this.template.querySelector('[data-id="' + this.inputOptions2[i].subdata[j].value + '"]');
                                    if ((checkboxselectSub.firstChild.classList.contains('slds-is-selected'))) {
                                        checkboxselectSub.firstChild.classList.toggle("slds-is-selected");
                                        this.inputOptions2[i].subdata[j].checked = false;
                                        this.inputOptions2[i].partialchecked = false;
                                        this.inputOptions2[i].checked = false;
                                    }
                                }
                            }//subdata
                            else {
        
                                for (let j = 0; j < this.inputOptions2[i].subdata.length; j++) {
                                    if (this.inputOptions2[i].subdata[j].value == selectvalue) {
                                        this.inputOptions2[i].subdata[j].checked = false;
                                        this.inputOptions2[i].partialchecked = true;
        
                                    }
        
        
                                }
                                let checkedSubValues = [];
                                let headvalue;
                                for (let j = 0; j < this.inputOptions2[i].subdata.length; j++) {
                                    if (this.inputOptions2[i].subdata[j].checked) {
                                        checkedSubValues.push(this.inputOptions2[i].subdata[j].label);
                                    }
                                    if (this.inputOptions2[i].subdata[j].value == selectvalue) {
                                        headvalue = this.inputOptions2[i].label;
                                    }
                                }
                                if (checkedSubValues.length == 0) {
                                    if (headvalue == this.inputOptions2[i].label) {
                                        let checkboxselectParent = this.template.querySelector('[data-id="' + this.inputOptions2[i].label + '"]');
                                        if ((checkboxselectParent.firstChild.classList.contains('slds-is-selected'))) {
                                            checkboxselectParent.firstChild.classList.toggle("slds-is-selected");
                                            this.inputOptions2[i].checked = false;
                                            this.inputOptions2[i].partialchecked = false;
                                        }
                                    }
                                }
        
        
                            }
                        }
        
                    }
                    if ((this.type == 'oncology')) {
                        for (let i = 0; i < this.inputOptions.length; i++) {
                            //parent
                            if (this.inputOptions[i].label == selectvalue) {
                                for (let j = 0; j < this.inputOptions[i].subdata.length; j++) {
                                    this.selectedvalue = this.selectedvalue.filter(value => value !== this.inputOptions[i].subdata[j].value);
                                    let checkboxselectSub = this.template.querySelector('[data-id="' + this.inputOptions[i].subdata[j].value + '"]');
                                    if ((checkboxselectSub.firstChild.classList.contains('slds-is-selected'))) {
                                        checkboxselectSub.firstChild.classList.toggle("slds-is-selected");
                                        this.inputOptions[i].subdata[j].checked = false;
                                        this.inputOptions[i].partialchecked = false;
                                        this.inputOptions[i].checked = false;
                                    }
                                }
                            }//subdata
                            else {
        
                                for (let j = 0; j < this.inputOptions[i].subdata.length; j++) {
                                    if (this.inputOptions[i].subdata[j].value == selectvalue) {
                                        this.inputOptions[i].subdata[j].checked = false;
                                        this.inputOptions[i].partialchecked = true;
        
                                    }
        
        
                                }
                                let checkedSubValues = [];
                                let headvalue;
                                for (let j = 0; j < this.inputOptions[i].subdata.length; j++) {
                                    if (this.inputOptions[i].subdata[j].checked) {
                                        checkedSubValues.push(this.inputOptions[i].subdata[j].label);
                                    }
                                    if (this.inputOptions[i].subdata[j].value == selectvalue) {
                                        headvalue = this.inputOptions[i].label;
                                    }
                                }
                                if (checkedSubValues.length == 0) {
                                    if (headvalue == this.inputOptions[i].label) {
                                        let checkboxselectParent = this.template.querySelector('[data-id="' + this.inputOptions[i].label + '"]');
                                        if ((checkboxselectParent.firstChild.classList.contains('slds-is-selected'))) {
                                            checkboxselectParent.firstChild.classList.toggle("slds-is-selected");
                                            this.inputOptions[i].checked = false;
                                            this.inputOptions[i].partialchecked = false;
                                        }
                                    }
                                }
        
                            }
                        }
        
                    }
                    else {
        
                    }
                }
        
                this.handleEvent();
        
            }
        
            handleremove(event) {
                this.handleselectvalue = event.currentTarget.dataset.value;
                let checkboxselect = this.template.querySelector('[data-id="' + this.handleselectvalue + '"]');
                checkboxselect.firstChild.classList.toggle("slds-is-selected");
                this.selectedvalue = this.selectedvalue.filter(value => value !== this.handleselectvalue);
                if ((this.type == 'nononcology')) {
                    for (let i = 0; i < this.inputOptions2.length; i++) {
                        let headEmpty = true;
                        let headVal;
                        for (let j = 0; j < this.inputOptions2[i].subdata.length; j++) {
        
                            if (this.inputOptions2[i].subdata[j].label == this.handleselectvalue) {
                                this.inputOptions2[i].subdata[j].checked = false;
                                this.inputOptions2[i].subdata[j].partialchecked = false;
                                this.inputOptions2[i].checked = false;
                                this.inputOptions2[i].partialchecked = true;
                                headVal = this.inputOptions2[i].label;
                            }
                        }
                        for (let j = 0; j < this.inputOptions2[i].subdata.length; j++) {
        
                            if (this.inputOptions2[i].label == headVal) {
                                if (this.inputOptions2[i].subdata[j].checked && this.inputOptions2[i].subdata[j].label != this.handleselectvalue) {
                                    headEmpty = false;
                                }
                            }
                        }
                        if (headEmpty && this.inputOptions2[i].label == headVal) {
                            this.inputOptions2[i].checked = false;
                            this.inputOptions2[i].partialchecked = false;
                        }
                    }
                }
                if ((this.type == 'oncology')) {
                    for (let i = 0; i < this.inputOptions.length; i++) {
                        let headEmpty = true;
                        let headVal;
                        for (let j = 0; j < this.inputOptions[i].subdata.length; j++) {
        
                            if (this.inputOptions[i].subdata[j].label == this.handleselectvalue) {
                                this.inputOptions[i].subdata[j].checked = false;
                                this.inputOptions[i].subdata[j].partialchecked = false;
                                this.inputOptions[i].checked = false;
                                this.inputOptions[i].partialchecked = true;
                                headVal = this.inputOptions[i].label;
                            }
                        }
                        for (let j = 0; j < this.inputOptions[i].subdata.length; j++) {
        
                            if (this.inputOptions[i].label == headVal) {
                                if (this.inputOptions[i].subdata[j].checked && this.inputOptions[i].subdata[j].label != this.handleselectvalue) {
                                    headEmpty = false;
                                }
                            }
                        }
                        if (headEmpty && this.inputOptions[i].label == headVal) {
                            this.inputOptions[i].checked = false;
                            this.inputOptions[i].partialchecked = false;
                        }
                    }
                }
        
                this.handleEvent();
            }
        
            selectall() {
                let checkboxselect = this.template.querySelectorAll('.slds-listbox__item');
                console.log({ checkboxselect });
                checkboxselect.forEach((item) =>
                    item.firstChild.classList.add("slds-is-selected"),
                );
                if ((this.type == 'nononcology')) {
                    for (let i = 0; i < this.inputOptions2.length; i++) {
                        for (let j = 0; j < this.inputOptions2[i].subdata.length; j++) {
                            this.inputOptions2[i].subdata[j].checked = true;
                            this.inputOptions2[i].partialchecked = false;
                            this.inputOptions2[i].checked = true;
                            if (!(this.selectedvalue.includes(this.inputOptions2[i].subdata[j].value))) {
                                this.selectedvalue.push(this.inputOptions2[i].subdata[j].value);
                            }
        
                        }
                    }
                }
                if ((this.type == 'oncology')) {
                    for (let i = 0; i < this.inputOptions.length; i++) {
                        for (let j = 0; j < this.inputOptions[i].subdata.length; j++) {
                            this.inputOptions[i].subdata[j].checked = true;
                            this.inputOptions[i].partialchecked = false;
                            this.inputOptions[i].checked = true;
                            if (!(this.selectedvalue.includes(this.inputOptions[i].subdata[j].value))) {
                                this.selectedvalue.push(this.inputOptions[i].subdata[j].value);
                            }
        
                        }
                    }
                }
                this.handleEvent();
            }
        
            clearall() {
                let checkboxselect = this.template.querySelectorAll('.slds-listbox__item');
                checkboxselect.forEach((item) =>
                    item.firstChild.classList.remove("slds-is-selected"),
                );
        
                if ((this.type == 'nononcology')) {
                    for (let i = 0; i < this.inputOptions2.length; i++) {
                        for (let j = 0; j < this.inputOptions2[i].subdata.length; j++) {
                            this.inputOptions2[i].subdata[j].checked = false;
                            this.inputOptions2[i].partialchecked = false;
                            this.inputOptions2[i].checked = false;
                        }
                    }
                    this.selectedvalue = [];
                }
                if ((this.type == 'oncology')) {
                    for (let i = 0; i < this.inputOptions.length; i++) {
                        for (let j = 0; j < this.inputOptions[i].subdata.length; j++) {
                            this.inputOptions[i].subdata[j].checked = false;
                            this.inputOptions[i].partialchecked = false;
                            this.inputOptions[i].checked = false;
                        }
                    }
                    this.selectedvalue = [];
                }
        
                this.handleEvent();
            }
        
            handleEvent() {
                const custEvent = new CustomEvent('selectedoptions', {
                    detail: [...this.selectedvalue].join(', ')
                });
                this.dispatchEvent(custEvent);
            }
            */

}