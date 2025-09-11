import { LightningElement, track, wire } from 'lwc';
import { NavigationMixin } from 'lightning/navigation';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import { IsConsoleNavigation, getFocusedTabInfo, closeTab } from 'lightning/platformWorkspaceApi';

import getScriptQuestions from '@salesforce/apex/MSD_CORE_PQC_ProductComplaintController.getScriptQuestions';
import getCaseNumber from '@salesforce/apex/MSD_CORE_PQC_ProductComplaintController.getCaseNumber';
import submitScript from '@salesforce/apex/MSD_CORE_PQC_ProductComplaintController.submitScript';
import checkJobStatus from '@salesforce/apex/MSD_CORE_PQC_PDFGenerationQueueable.checkJobStatus';

// Custom Labels
import caseDetailSection from '@salesforce/label/c.MSD_CORE_PQC_Case_Details_Section';
import caseNumberLabel from '@salesforce/label/c.MSD_CORE_PQC_Case_Number_Label';
import countryLabel from '@salesforce/label/c.MSD_CORE_PQC_Country_Label';
import scriptDetailsSection from '@salesforce/label/c.MSD_CORE_PQC_Script_Details_Section';
import scriptResponsesLabel from '@salesforce/label/c.MSD_CORE_PQC_Script_Responses_Label';
import productTypeLabel from '@salesforce/label/c.MSD_CORE_PQC_Script_Product_Type_Label';
import scriptQuestionsSection from '@salesforce/label/c.MSD_CORE_PQC_Script_Questions_Section';
import recommendedScriptLabel from '@salesforce/label/c.MSD_CORE_PQC_Recommended_Script_Label';

import submitButtonLabel from '@salesforce/label/c.MSD_CORE_PQC_Submit_Button_Label';
import submitSuccessLabel from '@salesforce/label/c.MSD_CORE_PQC_Script_Submission_Message';
import submitErrorLabel from '@salesforce/label/c.MSD_CORE_PQC_Script_Submission_Err_Message';
import pdfErrorLabel from '@salesforce/label/c.MSD_CORE_PQC_PDF_Generation_Err_Message';

export default class MSD_CORE_PQC_ProductComplaintScript extends NavigationMixin(LightningElement) {
    // Core data properties
    @track surveyData;
    @track questions = [];
    @track responses = {};
    @track surveyAnswersFormatted = [];

    // Configuration properties
    scriptType;
    scriptid;
    caseId;
    productType;
    caseNumber;

    // State management
    @track isReadOnlyMode = false;
    @track isLoading = false;
    @track questionVisibility = {};

    @track scriptSubmission = false;
    @track scriptSubmissionSuccessMsg = '';
    @track scriptSubmissionErrorMsg = '';
    @track pdfGenerationErrorMsg = '';

    // Internal maps for optimization
    @track surveyAnswers = {};
    @track dependencyMap = {};
    @track questionKeyMap = {};
    @track activeSections = ['caseDetails'];

    labels = {
        caseDetailSection,
        caseNumberLabel,
        countryLabel,
        scriptDetailsSection,
        scriptResponsesLabel,
        productTypeLabel,
        scriptQuestionsSection,
        recommendedScriptLabel,
        submitButtonLabel,
        submitSuccessLabel,
        submitErrorLabel,
        pdfErrorLabel
    };

    /**
    * Component initialization lifecycle hook
    * Loads survey data from session storage when component is connected to DOM
    */
    connectedCallback() {
        this.loadSurveyData();
    }
    
    @wire(IsConsoleNavigation) isConsoleNavigation;

    /**
     * Closes the current tab
     */
    async closeCurrentTab() {
        if (this.isConsoleNavigation) {
            try {
                const tabInfo = await getFocusedTabInfo();
                await closeTab(tabInfo.tabId);
                console.log('Tab closed successfully');
            } catch (error) {
                console.error('Error closing tab:', error);
            }
        } else {
            console.log('Not in console - cannot close tab');
            window.close();
        }
    }



    /**
     * Loads and parses survey data from browser session storage
     * Extracts survey properties and formats answers for display
     */
    loadSurveyData() {
        const data = sessionStorage.getItem('surveyData');
        if (!data) {
            console.warn('No survey data found in sessionStorage.');
            return;
        }

        try {
            this.surveyData = JSON.parse(data);
            this.extractSurveyProperties();
            this.formatSurveyAnswers();
            console.log('Formatted survey answers:', JSON.stringify(this.surveyAnswersFormatted, null, 2));
        } catch (error) {
            console.error('Error parsing survey data from sessionStorage:', error);
        }
    }

    /**
     * Extracts key properties from survey data object
     * Maps survey data fields to component properties
     */
    extractSurveyProperties() {
        const { selectedScript, selectedScriptId, selectedProduct, recordId, answers } = this.surveyData;
        this.scriptType = selectedScript;
        this.scriptid = selectedScriptId;
        this.productType = selectedProduct;
        this.caseId = recordId;
        this.surveyAnswers = answers || {};
    }

    /**
     * Formats survey answers for display in the UI
     * Converts raw survey data into structured format with proper styling classes
     */
    formatSurveyAnswers() {
        if (!this.surveyAnswers || typeof this.surveyAnswers !== 'object') return;

        this.surveyAnswersFormatted = Object.entries(this.surveyAnswers).map(([key, data], index) => {
            const isObject = typeof data === 'object' && data !== null;
            const rawAnswer = isObject ? (data.response || data.answer || data.value || 'Not Applicable') : (data || 'Not Applicable');
            const formattedAnswer = rawAnswer ? rawAnswer.toString().charAt(0).toUpperCase() + rawAnswer.toString().slice(1).toLowerCase() : 'Not Applicable';
            const answerClass = this.getAnswerClass(formattedAnswer);

            return {
                key: `survey-${index}`,
                questionNumber: index + 1,
                questionId: isObject ? (data.questionId || data.id || key) : key,
                question: isObject ? (data.questionText || data.question || `Question ${index + 1}`) : this.formatQuestionKey(key),
                answer: formattedAnswer,
                answerClass: answerClass
            };
        });
    }

    /**
     * Returns CSS class based on answer value for styling purposes
     * @param {string} answer - The answer value to classify
     * @returns {string} CSS class name for styling
     */
    getAnswerClass(answer) {
        if (!answer) return 'Not Applicable';
        if (answer === 'Yes') return 'survey-answer survey-answer-yes';
        if (answer === 'No') return 'survey-answer survey-answer-no';
        return 'survey-answer';
    }

    /**
     * Formats camelCase or underscore keys into readable question text
     * @param {string} key - The raw key to format
     * @returns {string} Formatted question text
     */
    formatQuestionKey(key) {
        return key
            .replace(/([A-Z])/g, ' $1')
            .replace(/_/g, ' ')
            .replace(/^\w/, c => c.toUpperCase())
            .trim();
    }

    /**
     * Wire service to fetch script questions from Apex controller
     * Processes and initializes questions with field types and dependencies
     */
    @wire(getScriptQuestions, { scriptType: '$scriptType' })
    wiredQuestions({ data, error }) {
        console.log('Wire method called with scriptType:', this.scriptType);

        if (data) {
            this.questions = data.map(q => {
                const fieldType = q.MSD_CORE_PQC_Field_Type__c || '';
                const isPicklist = fieldType.toLowerCase() === 'picklist';
                const picklistValues = isPicklist && q.MSD_CORE_PQC_Picklist_Values__c
                    ? q.MSD_CORE_PQC_Picklist_Values__c.split('~').map(val => val.trim())
                    : [];

                return {
                    ...q,
                    isTextarea: fieldType.includes('1500'),
                    isText: fieldType.includes('Text') && !fieldType.includes('1500'),
                    isPicklist: isPicklist,
                    response: '',
                    picklistOptions: picklistValues,
                    isVisible: true
                };
            });

            this.buildQuestionKeyMap();
            this.buildDependencyMap();
            this.initializeQuestionVisibility();
            this.initializeResponses();
            this.updateQuestionVisibilityInArray();
        } else if (error) {
            this.error = error;
            this.questions = [];
        }
    }

    /**
     * Builds mapping between question IDs and their keys for quick lookup
     * Used for efficient question identification during processing
     */
    buildQuestionKeyMap() {
        this.questionKeyMap = {};
        this.questions.forEach(question => {
            this.questionKeyMap[question.Id] = question.MSD_CORE_PQC_Question_Key__c;
        });
        console.log('Question Key Map:', JSON.stringify(this.questionKeyMap));
    }

    /**
     * Parses and builds dependency relationships between questions
     * Creates mapping for conditional question visibility logic
     */

    buildDependencyMap() {
        this.dependencyMap = {};
        this.questions.forEach(question => {
            const dependency = question.MSD_CORE_PQC_Dependency__c;
            const questionKey = question.MSD_CORE_PQC_Question_Key__c;

            if (this.isValidDependency(dependency)) {
                this.dependencyMap[questionKey] = this.parseDependency(dependency);
            }
        });
        console.log('Dependency Map:', JSON.stringify(this.dependencyMap, null, 2));
    }

    /**
    * Validates if a dependency string is properly formatted
    * @param {string} dependency - Dependency string to validate
    * @returns {boolean} True if dependency is valid
    */
    isValidDependency(dependency) {
        return dependency &&
            dependency !== 'N/A' &&
            dependency.trim() !== '' &&
            dependency.includes('=');
    }

    /**
     * Parses dependency string into structured object
     * @param {string} dependencyString - Raw dependency string from database
     * @returns {Object|null} Parsed dependency object or null if invalid
     */
    parseDependency(dependencyString) {
        try {
            const normalizedDependency = dependencyString.replace(/\s+/g, ' ').trim();
            const parts = normalizedDependency.split('=');
            if (parts.length !== 2) {
                console.error('Invalid dependency format:', dependencyString);
                return null;
            }
            const parentKey = parts[0].trim();
            const valuesString = parts[1].trim();
            // Split by '||' 
            const values = valuesString.split('||').map(value => value.trim());
            console.log(`Parsed dependency - Parent: ${parentKey}, Values: [${values.join(', ')}]`);

            return {
                parentKey: parentKey,
                requiredValues: values
            };
        } catch (error) {
            console.error('Error parsing dependency:', dependencyString, error);
            return null;
        }
    }

    /**
     * Initializes visibility state for all questions based on dependencies
     * Shows independent questions, hides dependent questions initially
    */
    initializeQuestionVisibility() {
        this.questionVisibility = {};
        this.questions.forEach(question => {
            const questionKey = question.MSD_CORE_PQC_Question_Key__c;
            const dependency = question.MSD_CORE_PQC_Dependency__c;
            if (this.isValidDependency(dependency)) {
                this.questionVisibility[questionKey] = false;
                console.log(`Hiding dependent question: ${questionKey} (dependency: ${dependency})`);
            } else {
                this.questionVisibility[questionKey] = true;
                console.log(`Showing independent question: ${questionKey}`);
            }
        });
        console.log('Initial Question Visibility:', JSON.stringify(this.questionVisibility));
    }

    /**
     * Initializes response array structure for data collection
     * Creates structured array to store question responses
     */
    initializeResponses() {
        this.responsesArray = [];

        this.questions.forEach(question => {
            this.responsesArray.push({
                header: question.MSD_CORE_PQC_Section_Header__c,
                questionId: question.Id,
                questionKey: question.MSD_CORE_PQC_Question_Key__c,
                questionText: question.MSD_CORE_PQC_Question__c,
                questionNumber: question.MSD_CORE_PQC_Question_Number__c,
                helpText: question.MSD_CORE_PQC_Help_Text__c || '',
                answer: ''
            });
        });
        console.log('Initialized responses as array:', JSON.stringify(this.responsesArray));
    }

    /**
     * Wire service to fetch case number from Apex controller
     * Updates case number property for display
     */
    @wire(getCaseNumber, { caseId: '$caseId' })
    wiredCaseNumber({ data, error }) {
        if (data) {
            console.log('Fetched Case Number:', data);
            this.caseNumber = data;
            this.error = undefined;
        } else if (error) {
            this.error = error;
            this.caseNumber = '';
        }
    }

    /**
     * Handles input events for character limit enforcement
     * Prevents exceeding maximum character limit for text inputs
     * @param {Event} event - Input event from form element
     */
    handleInput(event) {
        const max = 1500;
        let value = event.target.value;

        if (value.length > max) {
            event.target.value = value.slice(0, max);
        }

        const questionId = event.target.dataset.questionId;
        // Update the corresponding question value
        this.questions = this.questions.map(q => {
            if (q.Id === questionId) {
                return { ...q, response: value };
            }
            return q;
        });
    }

    /**
     * Handles input change events and updates response data
     * Triggers dependency evaluation for conditional question visibility
     * @param {Event} event - Change event from form element
     */
    handleInputChange(event) {
        const questionId = event.target.dataset.questionId;
        const value = event.target.value;

        const questionIndex = this.responsesArray.findIndex(q => q.questionId === questionId);
        if (questionIndex !== -1) {
            const questionKey = this.responsesArray[questionIndex].questionKey;
            this.responsesArray[questionIndex].answer = value;
            console.log(`Updated response for question ${questionKey} to: ${value}`);

            // Also update the questions array for UI display
            this.questions = this.questions.map(q => {
                if (q.Id === questionId) {
                    return { ...q, response: value };
                }
                return q;
            });

            this.evaluateDependencies(questionKey, value);
        }

        this.handleInput(event);
    }

    /**
     * Evaluates question dependencies and updates visibility
     * Shows/hides dependent questions based on parent question responses
     * @param {string} changedQuestionKey - Key of question that changed
     * @param {string} newValue - New value of the changed question
     */
    evaluateDependencies(changedQuestionKey, newValue) {
        let visibilityChanged = false;

        // Check all dependent questions
        Object.keys(this.dependencyMap).forEach(dependentQuestionKey => {
            const dependency = this.dependencyMap[dependentQuestionKey];

            if (dependency && dependency.parentKey === changedQuestionKey) {
                // USER SELECTS ONE VALUE - CHECK AGAINST MULTIPLE OR VALUES
                // The user's single selection (newValue) is compared against each possible value in the OR condition
                const shouldBeVisible = dependency.requiredValues.some(requiredValue => {
                    const cleanRequired = requiredValue.trim().toLowerCase();
                    const cleanSelected = newValue.trim().toLowerCase();

                    console.log('391 Clean Required', cleanRequired);
                    console.log('392 Clean Selected', cleanSelected);

                    // const match = cleanSelected === cleanRequired || cleanSelected.includes(cleanRequired);
                    const match = cleanSelected === cleanRequired;
                    console.log(`  395 Checking: "${newValue}" contains "${requiredValue.trim()}"? ${match}`);
                    return match;
                });

                const currentVisibility = this.questionVisibility[dependentQuestionKey];

                console.log(`Question ${dependentQuestionKey} dependency evaluation:`);
                console.log(`Parent question: ${dependency.parentKey}`);
                console.log(`Possible trigger values: [${dependency.requiredValues.map(v => `"${v}"`).join(', ')}]`);
                console.log(`User selected: "${newValue}"`);
                console.log(`Should show dependent question: ${shouldBeVisible}`);

                if (currentVisibility !== shouldBeVisible) {
                    this.questionVisibility[dependentQuestionKey] = shouldBeVisible;
                    visibilityChanged = true;

                    console.log(`Visibility changed for ${dependentQuestionKey}: ${currentVisibility} -> ${shouldBeVisible}`);

                    // Clear answer if question is being hidden
                    if (!shouldBeVisible) {
                        this.clearQuestionAnswer(dependentQuestionKey);
                        console.log(`Cleared answer for hidden question: ${dependentQuestionKey}`);
                    }
                } else {
                    console.log(`No visibility change needed for ${dependentQuestionKey}`);
                }
            }
        });

        // Update the UI if visibility changed
        if (visibilityChanged) {
            this.updateQuestionVisibilityInArray();
            console.log('✓ UI updated with new question visibility');
        }
    }

    /**
     * Clears answer for hidden questions
     * Removes response data when question becomes invisible
     * @param {string} questionKey - Key of question to clear
     */
    clearQuestionAnswer(questionKey) {
        // Clear from array response
        const questionIndex = this.responsesArray.findIndex(q => q.questionKey === questionKey);
        if (questionIndex !== -1) {
            this.responsesArray[questionIndex].answer = '';

            const questionId = this.responsesArray[questionIndex].questionId;

            // Clear UI element
            const questionElement = this.template.querySelector(`[data-question-id="${questionId}"]`);
            if (questionElement) {
                questionElement.value = '';
            }
        }
    }

    /**
     * Updates question visibility in the questions array
     * Synchronizes visibility state with UI rendering
     */
    updateQuestionVisibilityInArray() {
        // Update visibility in the questions array
        this.questions = this.questions.map(question => ({
            ...question,
            isVisible: this.questionVisibility[question.MSD_CORE_PQC_Question_Key__c] === true
        }));
    }

    /**
     * Handles review button click
     * Switches to read-only mode and expands all accordion sections
     */
    handleReviewClick() {
        this.isReadOnlyMode = true;
        this.activeSections = ['caseDetails', 'pqcscriptDetails', 'scriptDetails'];
    }

    /**
     * Handles back button click from review mode
     * Returns to edit mode and restores form values
     */
    handleBackClick() {
        this.isReadOnlyMode = false;

        // Restore values from responses back to the question objects
        this.questions = this.questions.map(question => {
            const responseEntry = this.responsesArray.find(
                r => r.questionId === question.Id
            );
            return {
                ...question,
                response: responseEntry?.answer || ''
            };
        });

        // Force reactivity by creating new array reference
        this.questions = [...this.questions];

        setTimeout(() => {
            this.template.querySelectorAll('input, textarea, select').forEach(element => {
                const questionId = element.dataset.questionId;
                if (questionId) {
                    const question = this.questions.find(q => q.Id === questionId);
                    if (question && question.response) {
                        element.value = question.response;
                    }
                }
            });
        }, 100);
    }

    /**
     * Handles form submission
     * Collects all responses, submits to server, and monitors PDF generation status
     */
    handleSubmit() {
        this.isLoading = true;
        this.scriptSubmissionSuccessMsg = this.labels.submitSuccessLabel;
        this.scriptSubmissionErrorMsg = this.labels.submitErrorLabel;
        this.pdfGenerationErrorMsg = this.labels.pdfErrorLabel;

        this.scriptSubmission = true;

        // Sort by question number
        const sortedResponses = [...this.responsesArray].sort((a, b) => a.questionNumber - b.questionNumber);

        console.log('Sorted responses for submission:', JSON.stringify(sortedResponses, null, 2));

        console.log('Check Survey Responses:', JSON.stringify(this.surveyAnswers));

        // Format the data with extracted properties instead of nested JSON
        const scriptData = {
            caseId: this.caseId,
            caseNumber: this.caseNumber,
            productType: this.productType,
            scriptType: this.scriptType,
            scriptid: this.scriptid,
            surveyAnswers: this.surveyAnswers,
            scriptAnswers: sortedResponses
        };
        console.log('Formatted Data:', JSON.stringify(scriptData, null, 2));

        submitScript({ scriptData: JSON.stringify(scriptData) })
            .then((result) => {
                console.log('Case Script ID:', result.caseScriptId);
                console.log('Job ID:', result.jobId);
                console.log('Initiated Job Status:', result.jobStatus);

                if (result.caseScriptId) {
                    const url = `/apex/MSD_CORE_PQC_PDFScriptPage?` +
                        `caseId=${this.caseId}` +
                        `&caseNumber=${encodeURIComponent(this.caseNumber)}` +
                        `&scriptid=${encodeURIComponent(this.scriptid)}` +
                        `&scriptType=${encodeURIComponent(this.scriptType)}` +
                        `&productType=${encodeURIComponent(this.productType)}` +
                        `&caseScriptId=${encodeURIComponent(result.caseScriptId)}`;
                    console.log('PDF URL:', url);
                }

                // Check if there's a job and its status
                if (result.jobId && result.jobStatus) {
                    const statusInterval = setInterval(() => {
                        checkJobStatus({ jobId: result.jobId })
                            .then((status) => {
                                console.log('Polled Job Status:', status);
                                if (status === 'Completed') {
                                    clearInterval(statusInterval);
                                    this[NavigationMixin.Navigate]({
                                        type: 'standard__recordPage',
                                        attributes: {
                                            recordId: this.caseId,
                                            objectApiName: 'Case',
                                            actionName: 'view'
                                        }
                                    });
                                    this.closeCurrentTab();
                                } else if (status === 'Failed' || status === 'Aborted') {
                                    clearInterval(statusInterval);
                                    this.showToast('Error', this.labels.pdfErrorLabel, 'error');
                                }
                            })
                            .catch(err => {
                                console.error('Error checking job status:', err);
                                clearInterval(statusInterval);
                            });
                    }, 1000);
                }
            })
            .catch(error => {
                console.error('Error saving script responses:', error);
                this.isLoading = false;
                this.scriptSubmission = false;
                this.showToast('Error', this.labels.submitErrorLabel, 'error');
            });
    }

    showToast(title, message, variant) {
        this.dispatchEvent(
            new ShowToastEvent({
                title: title,
                message: message,
                variant: variant
            })
        );
    }
}