import { LightningElement, track } from 'lwc';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';

//Apex
import getFilterOptions from '@salesforce/apex/MSD_CORE_HEQ_ContentVersionController.getFilterOptions';
import searchContentVersions from '@salesforce/apex/MSD_CORE_HEQ_ContentVersionController.searchContentVersions';
import getCollaborationGroups from '@salesforce/apex/MSD_CORE_HEQ_ContentVersionController.getCollaborationGroups';
import getColumnConfig from '@salesforce/apex/MSD_CORE_HEQ_ContentVersionController.getColumnConfig';
import getPrintFileColumnConfig from '@salesforce/apex/MSD_CORE_HEQ_ContentVersionController.getPrintFileColumnConfig';
import getRecordsByResourceCode from '@salesforce/apex/MSD_CORE_HEQ_ContentVersionController.getRecordsByResourceCode';
import updateResource from '@salesforce/apex/MSD_CORE_HEQ_ContentVersionController.updateResource';

//Custom Labels
import noResults from '@salesforce/label/c.MSD_CORE_HEQ_NoSearchResults';
import comboboxFiltersLabel from '@salesforce/label/c.MSD_CORE_HEQ_Combobox_Value';
import linkButtonLabel from '@salesforce/label/c.MSD_CORE_HEQ_Link_Button';
import printFileOverlayHeader from '@salesforce/label/c.MSD_CORE_HEQ_Print_File_Header';
import noPrintFilesMessage from '@salesforce/label/c.MSD_CORE_HEQ_No_Print_File_Message';
import searchPageOptions from '@salesforce/label/c.MSD_CORE_HEQ_Search_Page_Size_Options';
import endOfResults from '@salesforce/label/c.MSD_CORE_HEQ_FileSearch_EOResults';

export default class MSD_CORE_HEQ_FileSearcher extends LightningElement {

    @track filters = {
        contentType: '',
        status: '',
        title: '',
        isActive: 'Both',
        channel: 'Both',
        isPrintFileReady: false,
        fulfillmentMethod: '',
        isManualUploaded: false
    };
    @track contentTypesList = [];
    @track fileStatusList = [];
    @track fulfilmentMethodList = [];
    @track isActiveList = [
        { label: 'Active', value: 'Active' },
        { label: 'Inactive', value: 'Inactive' },
        { label: 'Both', value: 'Both' }
    ];
     @track channelOptions = [
        { label: 'Digital', value: 'Digital' },
        { label: 'Print', value: 'Print' },
        { label: 'Both', value: 'Both' }
    ];
    @track contentVersions = [];
    @track allcontentVersions = [];
    @track matchingRecords = [];
    @track hasSearched = false;
    @track useDefaultSearch = false;
    @track isLoading = false;
    @track sortedBy = 'CreatedDate';
    @track sortDirection = 'desc';
    @track showModal = false;
    @track selectedRecord = null;

    secondRowContentDocId;

    @track pageSize = 10;
    @track pageNumber = 1;
    @track isEndOfResults = false;
    @track hasSearched = false;
    @track pageSizeOptions;
    @track showCollaborationGroups = false;

    columns;
    modalColumns;
    resultMessage;
    label = {
        noResults,
        comboboxFiltersLabel,
        linkButtonLabel,
        printFileOverlayHeader,
        noPrintFilesMessage
    };


    get disablePrevious() {
        return !this.hasSearched || this.pageNumber === 1;
    }

    get disableNext() {
        return !this.hasSearched || this.contentVersions.length === 0 || this.isEndOfResults;
    }

    connectedCallback() {
        this.updateColumns();
        this.updatePrintScreenColumns();

        this.pageSizeOptions = searchPageOptions.split(';').map(val => parseInt(val, 10));
        this.pageSize = this.pageSizeOptions[0];

        const fieldApiNames = ['MSD_CORE_HEQ_Content_Type__c', 'MSD_CORE_Status__c', 'MSD_CORE_Fulfillment_Method__c'];
        getFilterOptions({ fieldApiNames })
            .then((result) => {
                this.contentTypesList = [{ label: this.label.comboboxFiltersLabel, value: '' }]
                    .concat(result.MSD_CORE_HEQ_Content_Type__c.map(val => ({ label: val, value: val })));

                this.fileStatusList = [{ label: this.label.comboboxFiltersLabel, value: '' }]
                    .concat(result.MSD_CORE_Status__c.map(val => ({ label: val, value: val })));

                this.fulfilmentMethodList = [{ label: this.label.comboboxFiltersLabel, value: '' }]
                    .concat(result.MSD_CORE_Fulfillment_Method__c.map(val => ({ label: val, value: val })));
            })
            .catch((error) => {


                console.error('Error fetching picklist values', error);
            });
    }


    getMatchingRecords(resourceCode) {
        getRecordsByResourceCode({ resourceCode })
            .then((result) => {
                console.log('Matching records:', result);
                this.matchingRecords = result.map(version => {
                    return {
                        ...version,
                        titleText: version.Title,
                        titleLink: `/lightning/r/ContentDocument/${version.ContentDocumentId}/view`,
                        OwnerName: version.Owner?.Name || '',
                        Title: version.Title,
                        CreatedDate: version.CreatedDate
                    };
                });
                this.showModal = true;
            })
            .catch((error) => {
                console.error('Error retrieving matching records:', error);
            });
    }

    get hasMatchingRecords() {
        return this.matchingRecords && this.matchingRecords.length > 0;
    }

    get isLinkDisabled() {
        return !this.hasMatchingRecords || !this.secondRowContentDocId;
    }

    updateColumns() {
        getColumnConfig()
            .then(result => {
                console.log('result of column>>>',result);
                this.columns = result
                    .filter(col => {
                        // Exclude 'linkButton' column when isPrintFileReady is true
                        if (this.filters.isPrintFileReady === true && col.Field_Name__c === 'linkButton') {
                            return false;
                        }
                        return true;
                    })
                    .map(col => {
                        let column = {
                            label: col.Label__c,
                            fieldName: col.Field_Name__c,
                            type: col.Data_Type__c,
                            sortable: col.Sortable__c,
                            wrapText: col.Wrap_Text__c
                        };

                        if (col.Data_Type__c === 'url') {
                            if(col.Field_Name__c === 'titleLink') {
                                column.typeAttributes = {
                                    label: { fieldName: 'titleText' },
                                    target: '_blank'
                                };
                            } else if(col.Field_Name__c === 'linkedFile') {
                                column.typeAttributes = {
                                    label: { fieldName: 'linkedFileText' },
                                    target: '_blank'
                                };
                            } 
                        }
                        
                        if(col.Data_Type__c === 'date') {
                            if(col.Field_Name__c === 'MSD_CORE_Expiration_Date__c') {
                                column.type = 'string';
                            }
                        }

                        if (this.filters.isPrintFileReady === false && col.Field_Name__c === 'linkButton') {
                            column.type = 'button';
                            column.typeAttributes = {
                                //label: this.label.linkButtonLabel,
                                label: { fieldName: 'showButtonLabel' },
                                name: 'openLink',
                                variant: 'hidden',
                                disabled: { fieldName: 'disableButton' }
                            };
                            column.cellAttributes = {
                                class: { fieldName: 'buttonCssClass' }
                            }
                        }

                        return column;
                    });
            })
            .catch(error => {
                console.error('Error fetching column config:', error);
            });

    }

    updatePrintScreenColumns() {
        getPrintFileColumnConfig()
            .then(result => {
                console.log('Column config result from Apex:', result);
                this.modalColumns = result.map(col => {
                    let column = {
                        label: col.label,
                        fieldName: col.fieldName,
                        type: col.columnType
                    };

                    if (col.columnType === 'url') {
                        if(col.fieldName === 'titleLink') {
                            column.typeAttributes = {
                                label: { fieldName: 'titleText' },
                                target: '_blank'
                            };
                        } else if(col.fieldName === 'linkedFile') {
                            column.typeAttributes = {
                                label: { fieldName: 'linkedFileText' },
                                target: '_blank'
                            };
                        }
                        console.log('Added typeAttributes for URL column:', column);
                    }

                    return column;
                });
                console.log('Final modalColumns for datatable:', this.modalColumns);
            })
            .catch(error => {
                console.error('Error loading column config', error);
            });
    }


    handleFirstId(event) {
        try {
            const action = event.detail.action;
            const row = event.detail.row;

            console.log('Row action triggered:', action.name);
            console.log('Row 1 Data:', JSON.stringify(row));

            this.showModal = true;
            this.firstRowSourcePath = row.MSD_CORE_Resource_Code__c;
            this.firstRowContentDocId = row.ContentDocumentId;

            // Optional log
            console.log('Source Path:', this.firstRowSourcePath);
            console.log('First ContentDocumentId:', this.firstRowContentDocId);

            // Call Apex method
            this.getMatchingRecords(this.firstRowSourcePath);
        } catch (error) {
            console.error('Error handling row action:', error);
        }
    }

    handleSecondId(event) {
        try {
            const selectedRows = event.detail.selectedRows;
            if (selectedRows.length > 0) {
                const row = selectedRows[0];
                console.log('Row 2 Data:', JSON.stringify(row));

                this.secondRowContentDocId = row.ContentDocumentId;
                console.log('Second ContentDocumentId:', this.secondRowContentDocId);
            } else {
                this.secondRowContentDocId = null;
                console.log('No row selected');
            }
        } catch (error) {
            console.error('Error handling row selection:', error);
        }
    }
    handleSubmit() {
        try {

            this.isLoading = true;

            // Ensuring both values are available
            if (!this.firstRowContentDocId || !this.secondRowContentDocId) {
                console.error('Both ContentDocumentIds must be selected before submitting.');

                return;
            }

            console.log('191 First ContentDocumentId:', this.firstRowContentDocId);
            console.log('192 Second ContentDocumentId:', this.secondRowContentDocId);

            updateResource({
                firstId: this.firstRowContentDocId,
                secondId: this.secondRowContentDocId
            })
                .then((result) => {
                    console.log('Apex call result:', result);
                    this.dispatchEvent(
                        new ShowToastEvent({
                            title: 'Success',
                            message: 'Resource Linked Successfully',
                            variant: 'success'
                        })
                    );
                    this.showModal = false;
                    this.isLoading = false;
                    this.secondRowContentDocId = '';
                    // setTimeout(() => {
                    //     window.location.reload();
                    // }, 2000); 
                })
                .catch((error) => {
                    console.error('Apex call failed:', error);
                    this.dispatchEvent(
                        new ShowToastEvent({
                            title: 'Error',
                            message: error.body ? error.body.message : 'An error occurred',
                            variant: 'error'
                        })
                    );
                });

        } catch (error) {
            console.error('Error during submit:', error);

        }
    }

    closeModal() {
        this.showModal = false;
        this.secondRowContentDocId = '';
    }

    get isExportDisabled() {
        return !(this.contentVersions && this.contentVersions.length > 0);
    }

    handleFilterChange(event) {
        const { name, type, value, checked } = event.target;

        if (type === 'checkbox') {
            this.filters[name] = checked;

            if (name === 'useDefaultSearch') {
                this.useDefaultSearch = checked;
                this.filters.status = 'Approved for Distribution';
                this.filters.isActive = 'Active';
                this.filters.channel = 'Digital';
                this.filters.isPrintFileReady = false;
            }
        } else {
            this.filters[name] = value;
        }
        console.log('Filters updated:', JSON.stringify(this.filters));

    }

    handleManualUploadChange(event) {
        const { name, type, value, checked } = event.target;
        
        if (type === 'checkbox') {
            this.filters[name] = checked;
        }
        else {
            this.filters[name] = value;
        }
        console.log('Manual Upload Filter updated:', JSON.stringify(this.filters));
    }

    // Used for get all the collaboration Groups for the resources
    handelGetCollaborationGroups(event) {
        const { name, type, value, checked } = event.target;
        console.log({checked});
        if (type === 'checkbox') {
            this.showCollaborationGroups = checked;
        }
        console.log('this.showCollaborationGroups>>'+JSON.stringify(this.showCollaborationGroups))
        console.log('this.:showCollaborationGroups>>'+JSON.stringify(this.contentVersions.length))

        if(this.showCollaborationGroups && this.contentVersions.length != 0){
            this.isLoading = true;
            let versiondocIds = [];
            this.contentVersions.forEach(item => {
                versiondocIds.push(item.ContentDocumentId);
            });
            console.log({versiondocIds});

            getCollaborationGroups({docIds: versiondocIds})
                .then(result => {
                    console.log('Result of GetCollaborationGroups:::>>',result);
                    if(result) {
                        let updatedData = this.contentVersions.map(item => {
                            return { ...item, GroupNames: result[item.ContentDocumentId] || '' };
                        });

                        this.contentVersions = [];  
                        this.contentVersions = updatedData;

                        console.log('this.contentVersions>>'+JSON.stringify(this.contentVersions));
                        this.isLoading = false;
                    }
                })
                .catch(error =>{
                    console.log('Error of GetCollaborationGroups:::>>',error);
                    this.isLoading = false;
                });
        } else {
            this.isLoading = true;
            let updatedData = this.contentVersions.map(item => {
                return { ...item, GroupNames: '' };
            });

            this.contentVersions = [];  
            this.contentVersions = updatedData;
            this.isLoading = false;
        }
    }

    resetFilters() {
        this.filters = {
            contentType: '',
            status: '',
            title: '',
            isActive: 'Active',
            channel: 'Both',
            isPrintFileReady: false,
            fulfillmentMethod: ''
        };
    }

    handleKeyPress(event) {
        if (event.key === 'Enter') {
            event.preventDefault();
            this.handleSearchClick();
        }
    }

    handleSearchClick(){

        this.pageNumber = 1;
        this.handleSearch();
    }

    get showResultMessage() {
        const results = this.contentVersions || [];
        const isSearched = this.hasSearched;
        const isFirstPage = this.pageNumber === 1;

        if (!isSearched) {
            this.resultMessage = '';
            return false;
        }

        if (results.length === 0 && isFirstPage) {
            this.resultMessage = noResults;
            return true;
        }

        if (results.length === 0 && this.pageNumber > 1) {
            this.resultMessage = endOfResults;
            return true;
        }

        this.resultMessage = '';
        return false;
    }


    handleSearch() {
        this.isLoading = true;
        this.showCollaborationGroups = false;
        console.log('Filters Sent >>>', JSON.stringify(this.filters));

        this.updateColumns();

        searchContentVersions({
            filters: this.filters,
            defaultSearch: this.useDefaultSearch,
            // pageSize: this.pageSize,
            // pageNumber: this.pageNumber
        })
            .then(result => {
                console.log('result>>>>',result);
                console.log('Search Result >>>', JSON.stringify(result));

                this.allcontentVersions = result.map(row => {
                    const version = row.version;
                    return {
                        ...version,
                        titleText: version.Title,
                        titleLink: `/lightning/r/ContentDocument/${version.ContentDocumentId}/view`,
                        OwnerName: row.ownerName || '',
                        Channel: row.channel,
                        isActive: row.isActive,
                        linkedFileText: row.printVersionFileName,
                        showButtonLabel: row.channel!= 'Print' ? 'View' : '   ',
                        disableButton: row.channel === 'Print' ? true : false,
                        buttonCssClass: row.channel === 'Print' ? 'hide-button-cell' : '',
                        linkedFile: (row.printDocFileId != undefined || row.printDocFileId != null) ?`/lightning/r/ContentDocument/${row.printDocFileId}/view` : null
                    };
                });
                
                this.allcontentVersions.forEach(row => {
                    if(row.MSD_CORE_Expiration_Date__c) {
                        row.MSD_CORE_Expiration_Date__c = this.formateDateToString(row.MSD_CORE_Expiration_Date__c);
                    }
                })

                this.pageNumber = 1;
                this.updatePaginatedContent();
                this.hasSearched = true;

                console.log('Result >>> ' + JSON.stringify(this.contentVersions));
                console.log('Result Count>>> ' + this.contentVersions.length);
            })
            .catch(error => {
                console.error('Search error:', error);
            })
            .finally(() => {
                this.isLoading = false;
            });

    }

    handleSort(event) {
        const { fieldName, sortDirection } = event.detail;
        const sortField = fieldName === 'titleLink' ? 'titleText' : fieldName;

        this.sortedBy = fieldName;
        this.sortDirection = sortDirection;
        console.log('Sorting by:', fieldName, 'Direction:', sortDirection);

        this.allcontentVersions.sort((a, b) => {
            let valA = a[sortField] || '';
            let valB = b[sortField] || '';

            if (sortField === 'MSD_CORE_Expiration_Date__c') {
                valA = valA ? new Date(valA) : new Date(0);
                valB = valB ? new Date(valB) : new Date(0);
            }

            if (typeof valA === 'string' && typeof valB === 'string') {
                return sortDirection === 'asc'
                    ? valA.localeCompare(valB)
                    : valB.localeCompare(valA);
            }

            return sortDirection === 'asc'
                ? valA > valB ? 1 : (valA < valB ? -1 : 0)
                : valA < valB ? 1 : (valA > valB ? -1 : 0);
        });

        this.updatePaginatedContent();
    }



    handleExport() {
        if (!this.contentVersions || this.contentVersions.length === 0) {
            return;
        }

        let csvContent = '';
        const visibleColumns = this.columns
            .filter(col => col.fieldName !== 'linkButton')
            .map(col => col.fieldName);

        const headerRow = this.columns
            .filter(col => col.fieldName !== 'linkButton')
            .map(col => `"${col.label}"`).join(',');
        csvContent += headerRow + '\n';

        const dateFields = this.columns
            .filter(col => col.type === 'date' || col.fieldName.toLowerCase().includes('date'))
            .map(col => col.fieldName);

            
        this.contentVersions.forEach(row => {
            const rowData = visibleColumns.map(field => {
                let value = row[field];

                if (dateFields.includes(field) && value) {
                    console.log('field-->>' + field);
                    if(field === 'MSD_CORE_Expiration_Date__c'){
                        // value = this.formateDateToString(value);
                        value = value;
                    }
                    else{
                        value = this.formatDateMMDDYYYY(value, false);
                    }
                    
                    console.log('After-->>' + value);
                }

                if (field === 'titleLink' && row['titleText']) {
                    value = row['titleText'];
                }
                if (typeof value === 'string') {
                    value = value.replace(/"/g, '""');
                }
                return `"${value != null ? value : ''}"`;
            }).join(',');
            csvContent += rowData + '\n';
        });
        console.log('csvContent>>',csvContent);

        const csvData = 'data:text/csv;charset=utf-8,\uFEFF' + encodeURIComponent(csvContent);
        console.log('csvData>>',csvData);
        const downloadLink = document.createElement('a');
        downloadLink.href = csvData;
        downloadLink.download = 'Results.csv';
        document.body.appendChild(downloadLink);
        downloadLink.click();
        document.body.removeChild(downloadLink);
    }
    
    updatePaginatedContent() {
        this.showCollaborationGroups = false;
        const startIndex = (this.pageNumber - 1) * this.pageSize;
        const endIndex = startIndex + this.pageSize;
        this.contentVersions = this.allcontentVersions.slice(startIndex, endIndex);
        this.isEndOfResults = endIndex >= this.allcontentVersions.length;
    }

    handlePageSizeChange(event) {
        this.pageSize = parseInt(event.target.value, 10);
        this.pageNumber = 1;
        this.updatePaginatedContent();
    }

    handlePreviousPage() {
        if (this.pageNumber > 1) {
            this.pageNumber--;
            this.updatePaginatedContent();
        }
    }

    handleNextPage() {
        if (!this.isEndOfResults) {
            this.pageNumber++;
            this.updatePaginatedContent();
        }
    }

    formatDateMMDDYYYY(dateStr, isExpiry) {
        const date = new Date(dateStr);
        console.log('Before Formatting--->>>' + dateStr);
        if (!isNaN(date.getTime())) {
            const month = String(date.getMonth() + 1).padStart(2, '0');
            const day = isExpiry ? String(date.getDate()-1).padStart(2, '0') : String(date.getDate()).padStart(2, '0');
            const year = date.getFullYear();
            console.log('After Formatting--->>>' + `${month}-${day}-${year}`);
            return `${month}-${day}-${year}`;
        }
        return '';
    }

    formateDateToString(dateStr) {
        const [year, month, day] = dateStr.split('-');
        const date = new Date(`${year}-${month}-01`);

        if (isNaN(date.getTime())) {
            return '';
        }

        const monthName = date.toLocaleString('en-US', { month: 'short' });

        const formattedDay = parseInt(day, 10);

        return `${monthName} ${formattedDay}, ${year}`;
    }
}