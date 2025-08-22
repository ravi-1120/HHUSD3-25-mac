import { LightningElement, api, track, wire } from 'lwc';
import { loadStyle, loadScript } from 'lightning/platformResourceLoader';

import multiSelectSearchCSS from '@salesforce/resourceUrl/MSD_CORE_MultiSelectSearch_Lightning_CSS';
import dropdown from '@salesforce/resourceUrl/MSD_CORE_Contracr_dropdown_CSS';
import getContactRole from '@salesforce/apex/MSD_CORE_ProductList.getContactRole';
import USER_ID from "@salesforce/user/Id";

export default class MSD_CORE_MultiSelectSearch extends LightningElement {

    @api selectedValues = [];

    @track groupedTopics = [];
    topicTypes = [];  // To hold all topicType values
    allTopics = [];   // To hold all topics as flat list
    @track trackedSelectedValues = [];
    @track contactrole = '';

    @api label = "Default label";
    @api
    get disabled() {
        return this._disabled;
    }
    set disabled(value) {
        this._disabled = value;
        this.handleDisabled();
    }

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
    @track inputOptions;
    @api
    get options() {
        return this.inputOptions.filter(option => option.name !== 'All');
    }

    @api
    clear() {
        // this.handleAllOption();
    }

    @api optiondata = [];
    @track value = [];
    @track inputValue = 'Select';
    @track updatedValue = 'Select';
    @track isTopicsRequired = false;
    _disabled = false;
    hasRendered;
    comboboxIsRendered;
    dropDownInFocus = false;
    dropdownicon = dropdown;

    connectedCallback() {
        this.inputOptions = this.optiondata;
        this.setPreselectedValues();
    }

    renderedCallback() {
        if (!this.hasRendered) {
            this.handleDisabled();
            this.markPreSelectedCheckboxes();
        }
        this.hasRendered = true;

        Promise.all([
            loadStyle(this, multiSelectSearchCSS),
        ]).then(() => {
            console.log('Files loaded');
        })
            .catch(error => {
                console.log(error.body.message);
            });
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

    handleDisabled() {
        let input = this.template.querySelector("input");
        if (input) {
            input.disabled = this.disabled;
        }
    }

    handleClick() {
        this.fireDataLayerEvent("Select a topic", '', "Select a topic", "Scheduled business review", 'Dashboard__c', '/dashboard', '');
        this.handleload();
        let sldsCombobox = this.template.querySelector(".slds-combobox");
        sldsCombobox.classList.toggle("slds-is-open");

        if (sldsCombobox.classList.contains("slds-is-open")) {
            this.inputValue = 'Select';
        }
        else {
            this.handleBlur();
        }

        if (!this.comboboxIsRendered) {
            this.comboboxIsRendered = true;
        }
    }

    handleload() {
        this.options = this.inputOptions.filter(option => option.name !== 'All');
    }

    handleSelection(event) {
        const selectedOption = event.currentTarget;
        const value = selectedOption.dataset.value;
        const topicType = selectedOption.dataset.topicType;

        // Check if already selected in internal state
        const isSelected = this.trackedSelectedValues.some(
            item => item.name === value && item.topicType === topicType
        );

        if (isSelected) {
            // Remove
            this.trackedSelectedValues = this.trackedSelectedValues.filter(
                item => !(item.name === value && item.topicType === topicType)
            );
        } else {
            // Add
            this.trackedSelectedValues.push({ name: value, topicType });
        }

        // Update checkbox UI
        this.updateCheckboxVisualState(value, !isSelected);

        // Update display value
        this.updateInputDisplayValue();

        // Update input field immediately if dropdown stays open
        this.inputValue = this.updatedValue;

        this.sendValues();

        // Validation
        this.isTopicsRequired = this.trackedSelectedValues.length === 0;

        // Keep focus on input field
        let input = this.template.querySelector("input");
        let scrollPosition = window.scrollY;
        input.focus();
        window.scrollTo(0, scrollPosition);
    }


    updateCheckboxVisualState(name, shouldSelect) {
        const listItems = this.template.querySelectorAll('li');
        listItems.forEach(li => {
            if (li.dataset.value === name) {
                const innerDiv = li.querySelector('.slds-listbox__option');
                if (innerDiv) {
                    if (shouldSelect) {
                        innerDiv.classList.add('slds-is-selected');
                    } else {
                        innerDiv.classList.remove('slds-is-selected');
                    }
                }
            }
        });
    }


    updateInputDisplayValue() {
        const count = this.trackedSelectedValues.length;

        if (count === 1) {
            this.updatedValue = this.trackedSelectedValues[0].name;
        } else if (count > 1) {
            this.updatedValue = `${count} topics selected`;
        } else {
            this.updatedValue = 'Select';
        }
    }

    sendValues() {
        const grouped = {};

        if (Array.isArray(this.trackedSelectedValues)) {
            this.trackedSelectedValues.forEach(item => {
                if (!grouped[item.topicType]) {
                    grouped[item.topicType] = [];
                }
                grouped[item.topicType].push(item.name);
            });
        }

        this.dispatchEvent(new CustomEvent("valuechange", {
            detail: grouped
        }));
    }

    handleAllOption() {
        this.value = [];
        this.inputValue = 'All';
        let listBoxOptions = this.template.querySelectorAll('.slds-is-selected');
        for (let option of listBoxOptions) {
            option.classList.remove("slds-is-selected");
        }
        let allOption = this.template.querySelector('[data-id="All"]');
        allOption.firstChild.classList.add("slds-is-selected");
        this.closeDropbox();
    }

    handleOption(event, value) {
        let listBoxOption = event.currentTarget.firstChild;
        if (listBoxOption.classList.contains("slds-is-selected")) {
            this.value = this.value.filter(option => option.name !== value);
        }
        else {
            let option = this.options.find(option => option.name === value);
            this.value.push(option);
        }

        if (this.trackedSelectedValues && this.trackedSelectedValues.length === 1) {
            this.updatedValue = this.trackedSelectedValues[0].name;
        } else if (this.trackedSelectedValues && this.trackedSelectedValues.length > 1) {
            this.updatedValue = `${this.trackedSelectedValues.length} topics selected`;
        } else {
            this.updatedValue = 'Select';
            this.isTopicsRequired = true;
        }

        listBoxOption.classList.toggle("slds-is-selected");
    }

    handleBlur() {
        setTimeout(() => {
            if (!this.dropDownInFocus) {
                this.inputValue = this.updatedValue;
                this.closeDropbox();

                if (!this.trackedSelectedValues || this.trackedSelectedValues.length === 0) {
                    this.isTopicsRequired = true;
                } else {
                    this.isTopicsRequired = false;
                }
            }
        }, 100); // Small delay ensures selection has finished
    }


    handleMouseleave() {
        this.dropDownInFocus = false;
    }

    handleMouseEnter() {
        this.dropDownInFocus = true;
    }

    closeDropbox() {
        let sldsCombobox = this.template.querySelector(".slds-combobox");
        sldsCombobox.classList.remove("slds-is-open");
    }

    setPreselectedValues() {
        if (!Array.isArray(this.selectedValues)) return;

        this.trackedSelectedValues = this.selectedValues.map(sel => {
            const match = this.groupedTopics.flatMap(g => g.topics)
                .find(t => t.name === sel.topicName);

            return match ? { name: match.name, topicType: this.getTopicTypeByName(match.name) } : null;
        }).filter(Boolean);

        this.value = [...this.trackedSelectedValues];

        if (this.trackedSelectedValues.length > 0) {
            this.sendValues();
            this.markPreSelectedCheckboxes();
        }
    }

    getTopicTypeByName(name) {
        for (let group of this.groupedTopics) {
            if (group.topics.some(topic => topic.name === name)) {
                return group.topicType;
            }
        }
        return null;
    }

    markPreSelectedCheckboxes() {
        const selectedNames = this.trackedSelectedValues.map(item => item.name);
        const listItems = this.template.querySelectorAll('li');

        listItems.forEach(li => {
            const val = li.dataset.value;
            if (selectedNames.includes(val)) {
                const innerDiv = li.querySelector('.slds-listbox__option');
                if (innerDiv) {
                    innerDiv.classList.add('slds-is-selected');
                }
            }
        });

        if (selectedNames.length === 1) {
            this.inputValue = selectedNames[0];
            this.updatedValue = selectedNames[0];
        } else if (selectedNames.length > 1) {
            this.inputValue = `${selectedNames.length} topics selected`;
            this.updatedValue = `${selectedNames.length} topics selected`;
        }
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