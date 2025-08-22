import { LightningElement, track, wire, api } from 'lwc';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import { NavigationMixin } from 'lightning/navigation';

// Apex Methods
import getQuestionBank from '@salesforce/apex/MSD_CORE_PQC_ProductComplaintController.getQuestionBank';
import getProductList from '@salesforce/apex/MSD_CORE_PQC_ProductComplaintController.getProductList';
import getMatchingScriptTemplates from '@salesforce/apex/MSD_CORE_PQC_ProductComplaintController.getMatchingScriptTemplates';

// Custom labels 
import nextButtonLabel from '@salesforce/label/c.MSD_CORE_PQC_Next_Button_Label';
import overlayHeaderLabel from '@salesforce/label/c.MSD_CORE_PQC_Overlay_Header';
import previousButtonLabel from '@salesforce/label/c.MSD_CORE_PQC_Previous_Button_label';
import selectProductTypeLabel from '@salesforce/label/c.MSD_CORE_PQC_Select_Product_Label';
import submitButtonLabel from '@salesforce/label/c.MSD_CORE_PQC_Submit_Button_Label';
import recommendedScriptLabel from '@salesforce/label/c.MSD_CORE_PQC_Recommended_Script_Label';

export default class MSD_CORE_PQC_ProductComplaintSurvey extends NavigationMixin(LightningElement) {
    @track currentPageNumber = 1;
    @track isLoading = true;
    @track isLoadingScripts = false;
    @track questions = [];
    @track selectedProduct;
    @track selectedScript;
    @track selectedScriptId;
    @track scriptsLoaded = false;
    @api recordId;

    productOptions = [];
    scriptOptions = [];

    labels = {
        nextButtonLabel,
        overlayHeaderLabel,
        previousButtonLabel,
        selectProductTypeLabel,
        submitButtonLabel,
        recommendedScriptLabel
    };

    get totalPages() {
        return 3;
    }
    get isQuestionsPage() {
        return this.currentPageNumber === 1;
    }
    get isProductSelectionPage() {
        return this.currentPageNumber === 2;
    }
    get isLastPage() {
        return this.currentPageNumber === 3;
    }
    get isFirstPage() {
        return this.currentPageNumber === 1;
    }
    get nextButtonLabel() {
        return this.isLastPage ? this.labels.submitButtonLabel : this.labels.nextButtonLabel;
    }
    get pageIndicators() {
        let indicators = [];
        for (let i = 1; i <= this.totalPages; i++) {
            indicators.push({
                page: i,
                class: i === this.currentPageNumber ? 'pagination-dot active' : 'pagination-dot',
                title: `Page ${i}`
            });
        }
        return indicators;
    }
    get hasScripts() {
        return this.scriptsLoaded && this.scriptOptions && this.scriptOptions.length > 0;
    }

    @wire(getQuestionBank)
    wiredQuestionHandler({ error, data }) {
        if (data) {
            this.processQuestionData(data);
        } else if (error) {
            this.handleError('Error loading questions', error);
        }
    }

    @wire(getProductList)
    wiredProductHandler({ error, data }) {
        if (data) {
            this.productOptions = data.map(product => ({
                label: product.MSD_CORE_PQC_Product_Name__c,
                value: product.MSD_CORE_PQC_Product_Name__c,
                helpText: product.MSD_CORE_PQC_Help_Text__c || '',
                isSelected: false
            }));
        } else if (error) {
            this.handleError('Error loading products', error);
        }
    }

    processQuestionData(data) {
        try {
            // Format questions from metadata
            const formattedQuestions = data.map((question, index) => {
                // Parse options for picklist type questions
                let options = [];
                if (question.MSD_CORE_PQC_Answer_Type__c === 'Other' && question.MSD_CORE_PQC_Answer_Value__c) {
                    options = question.MSD_CORE_PQC_Answer_Value__c.split(',').map(value => {
                        const trimmedValue = value.trim();
                        return {
                            label: trimmedValue,
                            value: trimmedValue.toLowerCase().replace(/\s+/g, '_')
                        };
                    });
                }
                return {
                    id: index + 1,
                    key: question.MSD_CORE_PQC_Key__c,
                    questionText: question.MSD_CORE_PQC_Question__c,
                    label: `Q${index + 1}. ${question.MSD_CORE_PQC_Question__c}`,
                    options: options,
                    selectedOption: '',
                    mandatory: question.MSD_CORE_PQC_Mandatory__c,
                    answerType: question.MSD_CORE_PQC_Answer_Type__c,
                    informationText: question.MSD_CORE_PQC_Help_Text__c,
                    showDivider: true
                };
            });
            // Filter only questions with options
            let filteredQuestions = formattedQuestions.filter(q => q.options.length > 0);
            // Remove divider from the last question
            if (filteredQuestions.length > 0) {
                filteredQuestions[filteredQuestions.length - 1].showDivider = false;
            }
            this.questions = filteredQuestions;
            this.isLoading = false;
        } catch (error) {
            this.handleError('Error processing question data', error);
        }
    }

    handleOptionChange(event) {
        const questionId = parseInt(event.target.dataset.id, 10);
        const questionIndex = this.questions.findIndex(q => q.id === questionId);
        if (questionIndex !== -1) {
            this.questions = this.questions.map((question, index) =>
                index === questionIndex
                    ? { ...question, selectedOption: event.detail.value }
                    : question
            );
        }
    }

    handleProductChange(event) {
        const selectedValue = event.target.value;
        const isChecked = event.target.checked;
        this.productOptions = this.productOptions.map(product => ({
            ...product,
            isSelected: product.value === selectedValue ? isChecked : false
        }));
        this.selectedProduct = isChecked ? selectedValue : null;
        console.log('Selected Product -->', this.selectedProduct);
    }

    handleNextOrSubmit() {
        if (!this.validateCurrentPage()) return;
        if (this.isProductSelectionPage) this.routingLogicMethod();
        this.isLastPage ? this.handleSubmit() : this.currentPageNumber++;
    }

    handlePrevious() {
        if (this.currentPageNumber > 1) this.currentPageNumber--;
    }

    handlePageIndicatorClick(event) {
        const clickedPage = parseInt(event.currentTarget.dataset.page, 10);
        if (this.validateCurrentPage()) this.currentPageNumber = clickedPage;
    }

    validateCurrentPage() {
        if (this.isQuestionsPage) {
            const mandatoryQuestions = this.questions.filter(q => q.mandatory);
            const answeredMandatoryQuestions = mandatoryQuestions.filter(q =>
                q.selectedOption && q.selectedOption.trim() !== ''
            );

            if (answeredMandatoryQuestions.length < mandatoryQuestions.length) {
                const missingCount = mandatoryQuestions.length - answeredMandatoryQuestions.length;
                this.showToast(
                    'Incomplete Survey',
                    `Please answer all ${mandatoryQuestions.length} mandatory questions before proceeding. ${missingCount} remaining.`,
                    'warning'
                );
                return false;
            }
        }
        if (this.isProductSelectionPage && !this.selectedProduct) {
            this.showToast('Required Field', 'Please select a product before proceeding.', 'warning');
            return false;
        }

        if (this.isLastPage && !this.selectedScript) {
            this.showToast('Required Field', 'Please select a script before submitting.', 'warning');
            return false;
        }

        return true;
    }

    routingLogicMethod() {
        try {
            const selectedData = this.prepareScriptMatchingInput();
            console.log('Selected Data:', JSON.stringify(selectedData, null, 2));
            this.storedFormData = selectedData;
            this.isLoadingScripts = true;
            this.scriptsLoaded = false;

            getMatchingScriptTemplates({ inputJson: JSON.stringify(selectedData) })

                .then(result => {
                    console.log('Matched Script Template:', result);

                    if (result && result.length > 0) {
                        this.scriptOptions = result.map(script => ({
                            label: script.MSD_CORE_PQC_Script_Name__c,
                            value: script.MSD_CORE_PQC_Script_Name__c,
                            id: script.Id
                        }));
                    } else {
                        this.scriptOptions = [];
                    }
                    this.scriptsLoaded = true;
                    this.isLoadingScripts = false;
                })
                .catch((error) => {
                    this.scriptOptions = [];
                    this.scriptsLoaded = true;
                    this.isLoadingScripts = false;
                    console.error('Error in routingLogicMethod:', error);
                    this.showToast('Error', 'Unable to determine matching script.', 'error');
                });

        } catch (error) {
            console.error('Error in routingLogicMethod:', error);
            throw error;
        }
    }

    prepareScriptMatchingInput() {
        const questionsObj = {};
        const questionStringParts = [];

        // Build questions object and string with only answered questions
        if (this.questions && this.questions.length > 0) {
            this.questions.forEach((question, index) => {
                if (question.selectedOption && question.selectedOption !== '') {
                    const questionKey = `Q${index + 1}`;

                    // Get the response text from the selected option
                    let responseText = question.selectedOption;
                    if (question.options) {
                        const selectedOption = question.options.find(opt => opt.value === question.selectedOption);
                        if (selectedOption) {
                            responseText = selectedOption.label || question.selectedOption;
                        }
                    }

                    questionsObj[questionKey] = responseText;
                    questionStringParts.push(`${questionKey}:${responseText}`);
                }
            });
        }

        // Get selected product label
        let selectedProductLabel = '';
        if (this.selectedProduct && this.productOptions) {
            const selectedProductOption = this.productOptions.find(
                product => product.value === this.selectedProduct
            );
            selectedProductLabel = selectedProductOption ? selectedProductOption.label : this.selectedProduct;
        }

        // Return the selectedData object in the required format
        return {
            questions: questionsObj,
            selectedProductType: selectedProductLabel,
            questionsstring: questionStringParts.join(';')
        };
    }


    handleScriptChange(event) {
        this.selectedScript = event.detail.value;
        // Find the corresponding ID
        const selectedOption = this.scriptOptions.find(option => option.value === this.selectedScript);
        this.selectedScriptId = selectedOption ? selectedOption.id : null;

        console.log('Selected Script ID -->', this.selectedScriptId);
        console.log('Selected Script -->', this.selectedScript);
    }

    handleSubmit() {
        this.isLoading = true;
        console.log('Submitting survey...');

        if (!this.validateCurrentPage()) {
            this.isLoading = false;
            return;
        }

        this.answers = this.questions.map(q => {
            return {
                questionId: q.id,
                questionKey: q.key,
                questionText: q.questionText,
                response: q.selectedOption
            };
        });

        console.log('Survey Answers:', JSON.stringify(this.answers, null, 2));

        const surveyData = {
            selectedScript: this.selectedScript,
            selectedScriptId: this.selectedScriptId,
            selectedProduct: this.selectedProduct,
            recordId: this.recordId,
            answers: this.answers
        };
        console.log('Survey Data:', JSON.stringify(surveyData, null, 2));

        this.showToast('Success', 'Survey submitted successfully', 'success');
        this.isLoading = false;
        sessionStorage.setItem('surveyData', JSON.stringify(surveyData));


        this[NavigationMixin.Navigate]({
            type: 'standard__navItemPage',
            attributes: {
                apiName: 'MSD_CORE_PQC_Script_Page'
            }
        });

        console.log('Script:', this.selectedScript);
        console.log('Product:', this.selectedProduct);
        console.log('Record:', this.recordId);

        setTimeout(() => {
            this.handleClose();
        }, 100);
    }

    handleClose() {
        this.dispatchEvent(new CustomEvent('close', {
            bubbles: true,
            composed: true,
            detail: { close: true }
        }));
    }

    showToast(title, message, variant) {
        this.dispatchEvent(new ShowToastEvent({ title, message, variant }));
    }

    handleError(title, error) {
        console.error(`${title}:`, error);
        this.showToast(title, error.message || 'Unknown error occurred', 'error');
        this.isLoading = false;
    }
}