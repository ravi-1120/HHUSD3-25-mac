import VeevaPageController from 'c/veevaPageController';
import DocumentedInterestCategoryController from "c/documentedInterestCategoryController";
import DocumentedInterestExpirationDateController from 'c/documentedInterestExpirationDateController';
import CALCULATED_EXPIRATION_DATE_FIELD from '@salesforce/schema/Documented_Interest_vod__c.Calculated_Expiration_Date_vod__c';
import EXPIRATION_DATE_FIELD from '@salesforce/schema/Documented_Interest_vod__c.Expiration_Date_vod__c';
import SCIENTIFIC_INTEREST_FIELD from '@salesforce/schema/Documented_Interest_vod__c.Scientific_Interest_vod__c';
import STATUS_FIELD from '@salesforce/schema/Documented_Interest_vod__c.Status_vod__c';
import INTEREST_CATEGORY_FIELD from '@salesforce/schema/Documented_Interest_vod__c.Interest_Category_vod__c';
import VERBAL_ACKNOWLEDGEMENT_FIELD from '@salesforce/schema/Documented_Interest_vod__c.Verbal_Acknowledgment_vod__c';

import getActiveScientificInterests from '@salesforce/apex/VeevaScientificInterest.getActiveScientificInterests';

export default class DocumentedInterestController extends VeevaPageController {
    _renewalRecord = null;

    constructor(dataSvc, userInterface, messageSvc, metaStore, appMetricsSvc) {
        super(dataSvc, userInterface, messageSvc, metaStore, appMetricsSvc);
        
        this.messageSvc.loadVeevaMessageCategories(['Medical']);
    }

    setRenewalRecord(renewalRecord) {
        this._renewalRecord = renewalRecord;
    }

    getRenewalRecord() {
        return this._renewalRecord;
    }

    canEdit() {
        return this.objectInfo.isUpdatable;
    }

    getRedirectPageRef() {
        return null;
    }

    initItemController(meta, record) {
        if (meta.field) {
            const field = this.objectInfo.getFieldInfo(meta.field);
            switch (meta.field) {
                case STATUS_FIELD.fieldApiName:
                    if (this.isNew) {
                        this.setFieldValue(STATUS_FIELD.fieldApiName, 'New_vod');
                    }
                    return super.initItemController({...meta, disabled: meta.disabled || this.isView || !this.record.isEditable}, record);
                case VERBAL_ACKNOWLEDGEMENT_FIELD.fieldApiName:
                    return super.initItemController({...meta, editable: meta.editable && !this.isView && this.record.isEditable}, record);
                case SCIENTIFIC_INTEREST_FIELD.fieldApiName:
                    return super.initItemController({...meta, disabled: meta.disabled || this.isView || !this.record.isEditable}, record);
                case INTEREST_CATEGORY_FIELD.fieldApiName:
                    field.controllerName = SCIENTIFIC_INTEREST_FIELD.fieldApiName;
                    return new DocumentedInterestCategoryController({...meta, editable: meta.editable && !this.isView && this.record.isEditable}, this, field, record);
                case EXPIRATION_DATE_FIELD.fieldApiName:
                    return new DocumentedInterestExpirationDateController(meta, this, field, record);
                default:
                    return super.initItemController({...meta, disabled: meta.disabled || this.isView || !this.record.isEditable}, record);
            }
        }
     
        return super.initItemController({...meta, disabled: meta.disabled || this.isView || !this.record.isEditable}, record);
    }
     
    get isView() {
        return !this.isNew && !this.isEdit;
    }

    async addDefaultFieldValues(state, record) {
        const recordToUpdate = record || this.record;
    
        if (state.inContextOfRef?.state?.defaultFieldValues) {
          const values = state.inContextOfRef.state.defaultFieldValues;
          Object.entries(values).forEach(([key, value]) => {
            if (recordToUpdate.fields[key] || this.objectInfo.getFieldInfo(key)) {
              recordToUpdate.fields[key] = value;
              if (key === 'RecordTypeId' && value && value.value) {
                recordToUpdate.recordTypeId = value.value;
              }
            } else {
              recordToUpdate[key] = value;
            }
          });
        }

        await this.populateScientificInterest(recordToUpdate);
    }

    async populateScientificInterest() {
        /**
         * Auto-populate Scientific Interest lookup if there is only one applicable record when 
         * creating a Documented Interest record.
         */
        if (this.isNew) {
            // Lookup search results
            const results = await getActiveScientificInterests();
            if (results?.length === 1) {
                const scientificInterestRecord = results[0];
                // Retrieve full record to pre-calculate the Expiration Date to populate in the New form
                this.record.setFieldValue(SCIENTIFIC_INTEREST_FIELD.fieldApiName, scientificInterestRecord.Id, scientificInterestRecord);
                if (scientificInterestRecord.DI_Expiration_Duration_vod__c) {
                    const today = new Date();
                    const expiration = today.setMonth(today.getMonth() + scientificInterestRecord.DI_Expiration_Duration_vod__c);
                    this.record.setFieldValue(CALCULATED_EXPIRATION_DATE_FIELD.fieldApiName, new Date(expiration).toISOString());
                    this.record.setFieldValue(EXPIRATION_DATE_FIELD.fieldApiName, new Date(expiration).toISOString());
                }
            }
        }
    }

    getHeaderButtons() {
        // Controls Edit/Delete button visibility
        const buttons = super.getHeaderButtons();
     
        // Unlock button - updates Lock_vod__c to false
        if (this.record.isLocked && this.objectInfo.updateableField('Lock_vod__c')) {
            buttons.push({ name: 'Unlock', standard: true });
        }
     
        return buttons;
    }

    async getEditPageTitle() {
        if(this.objectInfo.fields.Expiration_Date_vod__c.updateable) {
            return this.getMessageWithDefault('MANAGE_DOCUMENTED_INTEREST', 'Medical', 'Manage Documented Interest');
        }
        return this.getMessageWithDefault('DOCUMENTED_INTEREST', 'Medical', 'Documented Interest');
    }

    async getPicklistValues(field, recordTypeId) {
        if (field === 'Interest_Category_vod__c') {
            if (this.record.rawValue(SCIENTIFIC_INTEREST_FIELD.fieldApiName)) {
                const value = this.record.rawValue(SCIENTIFIC_INTEREST_FIELD.fieldApiName);
                return this.uiApi.getRecord(value, ['Scientific_Interest_vod__c.Interest_Category_vod__c']).then(record => {
                    const displayValues = record.fields?.Interest_Category_vod__c?.displayValue?.split(';') || [];
                    const rawValues = record.fields?.Interest_Category_vod__c?.value?.split(';') || [];
                    const values = [];
                    for (let i = 0; i < displayValues.length; i++) {
                        values.push(
                            { label: displayValues[i], value: rawValues[i], validFor: [1]}
                        );
                    }
                    return { controllerValues: {[value] : 1}, values };
                });
            }

            const picklistsMap = await this.uiApi.getPicklistValuesMap(recordTypeId, this.objectApiName);
            picklistsMap[field].controllerValues = { 'Scientific_Interest_vod__c': 1 };
            picklistsMap[field].values.map(v => v.validFor.push(1));
            return (picklistsMap && picklistsMap[field]) || { values: [] };
        }
        return super.getPicklistValues(field, recordTypeId);
    }

    async getModalButtons() {
        const buttonPromises = [this.createCancelButton()];

        const expirationDateEditable = this.objectInfo.fields.Expiration_Date_vod__c.updateable;
        const expDateLockCheck = this.record.fields.Lock_vod__c?.value || this.record.fields.Lock_vod__c === undefined;
        if (this.action === 'New' || (this.action === 'Edit' && (this.record.fields.Lock_vod__c?.value === false || (expDateLockCheck && expirationDateEditable)))) {
            buttonPromises.push(this.createSaveButton());
        }

        return Promise.all(buttonPromises);
    }

    async save(value = {}) {
        return super.save(value)
          .then(savedRecord => { 
            if (this._renewalRecord) {
                const renewalSave = super.save({
                    submit: value.submit, 
                    data: this._renewalRecord
                });
                this._renewalRecord = null;
                return renewalSave;
            }
            return savedRecord;
          });
    }
}