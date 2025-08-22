import { LightningElement, track, wire } from 'lwc';
import { NavigationMixin } from 'lightning/navigation';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
 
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
import submitNotificationLabel from '@salesforce/label/c.MSD_CORE_PQC_Script_Submission_Message';

export default class MSD_CORE_PQC_ProductComplaintScript extends NavigationMixin(LightningElement) {
    // Core data properties
    @track surveyData;
    @track questions = [];
    @track groupedQuestions = [];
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
    @track openHeadsUp = false;
    @track overlayMessage = '';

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
        submitNotificationLabel
    };

    connectedCallback() {
        this.loadSurveyData();
    }

    loadSurveyData() {
        const data = sessionStorage.getItem('surveyData');
        if (!data) {
            console.warn('No survey data found in sessionStorage.');
            return;
        }

        try {
            this.surveyData = JSON.parse(data);
            console.log('Raw survey data from sessionStorage:', JSON.stringify(this.surveyData, null, 2));

            this.extractSurveyProperties();
            console.log('Extracted survey properties:', {
                scriptType: this.scriptType,
                productType: this.productType,
                caseId: this.caseId,
                surveyAnswers: JSON.stringify(this.surveyAnswers, null, 2)
            });

            this.formatSurveyAnswers();
            console.log('Formatted survey answers:', JSON.stringify(this.surveyAnswersFormatted, null, 2));
            console.log('Survey data loaded successfully');
        } catch (error) {
            console.error('Error parsing survey data from sessionStorage:', error);
        }
    }


    extractSurveyProperties() {
        const { selectedScript, selectedScriptId, selectedProduct, recordId, answers } = this.surveyData;
        this.scriptType = selectedScript;
        this.scriptid = selectedScriptId;
        this.productType = selectedProduct;
        this.caseId = recordId;
        this.surveyAnswers = answers || {};
    }


    formatSurveyAnswers() {
        if (!this.surveyAnswers || typeof this.surveyAnswers !== 'object') return;

        this.surveyAnswersFormatted = Object.entries(this.surveyAnswers).map(([key, data], index) => {
            const isObject = typeof data === 'object' && data !== null;
            const rawAnswer = isObject ? (data.response || data.answer || data.value || 'Not Applicable') : (data || 'Not Applicable');

            const formattedAnswer = rawAnswer ? rawAnswer.toString().charAt(0).toUpperCase() + rawAnswer.toString().slice(1).toLowerCase() : 'Not Applicable';
            const answerClass  = this.getAnswerClass(formattedAnswer );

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
        
    getAnswerClass(answer) {

        if (!answer) return 'Not Applicable';

        if (answer === 'Yes') return 'survey-answer survey-answer-yes';
        if (answer === 'No') return 'survey-answer survey-answer-no';
        return 'survey-answer';
    }

    formatQuestionKey(key) {
        return key
            .replace(/([A-Z])/g, ' $1')  // Add space before capital letters
            .replace(/_/g, ' ')  // Replace underscores with spaces
            .replace(/^\w/, c => c.toUpperCase()) // Capitalize first letter
            .trim();  // Remove extra spaces
    }

    @wire(getScriptQuestions, { scriptType: '$scriptType' })
    wiredQuestions({ data, error }) {
        console.log('Wire method called with scriptType:', this.scriptType);

        if (data) {
            // Process questions and add field type indicators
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
                    picklistOptions: picklistValues
                };
            });

            this.buildQuestionKeyMap();
            this.buildDependencyMap();
            this.initializeQuestionVisibility();
            this.groupQuestionsByHeader();
            this.initializeResponses();
        } else if (error) {
            this.error = error;
            this.questions = [];
            this.groupedQuestions = [];
        }
    }

    buildQuestionKeyMap() {
        this.questionKeyMap = {};
        this.questions.forEach(question => {
            this.questionKeyMap[question.Id] = question.MSD_CORE_PQC_Question_Key__c;
        });
        console.log('Question Key Map:', JSON.stringify(this.questionKeyMap));
    }

    buildDependencyMap() {
        this.dependencyMap = {};

        this.questions.forEach(question => {
            const dependency = question.MSD_CORE_PQC_Dependency__c;
            const questionKey = question.MSD_CORE_PQC_Question_Key__c;

            if (this.isValidDependency(dependency)) {
                console.log(`Processing dependency for ${questionKey}: ${dependency}`);
                this.dependencyMap[questionKey] = this.parseDependency(dependency);
            }
        });

        console.log('Dependency Map:', JSON.stringify(this.dependencyMap, null, 2));
    }

    isValidDependency(dependency) {
        return dependency &&
            dependency !== 'N/A' &&
            dependency.trim() !== '' &&
            dependency.includes('=');
    }

    parseDependency(dependencyString) {
        try {
            // FIXED: Normalize the dependency string to handle extra spaces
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

    initializeQuestionVisibility() {
        this.questionVisibility = {};

        this.questions.forEach(question => {
            const questionKey = question.MSD_CORE_PQC_Question_Key__c;
            const dependency = question.MSD_CORE_PQC_Dependency__c;

            // Show only questions that don't have dependencies or have dependency = 'N/A'
            // Hide all questions with valid dependencies initially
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

    groupQuestionsByHeader() {
        const grouped = {};

        this.questions.forEach(q => {
            const header = q.MSD_CORE_PQC_Section_Header__c;
            if (!grouped[header]) {
                grouped[header] = [];
            }

            const questionKey = q.MSD_CORE_PQC_Question_Key__c;
            // FIXED: Now visibility is properly initialized before this method is called
            const isVisible = this.questionVisibility[questionKey] === true;

            grouped[header].push({
                ...q,
                isVisible: isVisible
            });
        });

        this.groupedQuestions = Object.keys(grouped).map(header => ({
            header,
            questions: grouped[header]
        }));

        console.log('Grouped questions with visibility:', JSON.stringify(this.groupedQuestions, null, 2));
    }

    initializeResponses() {
        // const formattedResponses = {};

        // this.groupedQuestions.forEach(group => {
        //     const headerKey = group.header;
        //     formattedResponses[headerKey] = [];

        //     group.questions.forEach(question => {
        //         formattedResponses[headerKey].push({
        //             questionId: question.Id,
        //             questionKey: question.MSD_CORE_PQC_Question_Key__c,
        //             questionText: question.MSD_CORE_PQC_Question__c,
        //             questionNumber: question.MSD_CORE_PQC_Question_Number__c,
        //             helpText: question.MSD_CORE_PQC_Help_Text__c || '',
        //             answer: ''
        //         });
        //     });
        // });

        // this.responses = formattedResponses;
        // console.log('Initialized responses:', JSON.stringify(this.responses));
        this.responsesArray = [];

        this.groupedQuestions.forEach(group => {
            const header = group.header;

            group.questions.forEach(question => {
                this.responsesArray.push({
                    header: header,
                    questionId: question.Id,
                    questionKey: question.MSD_CORE_PQC_Question_Key__c,
                    questionText: question.MSD_CORE_PQC_Question__c,
                    questionNumber: question.MSD_CORE_PQC_Question_Number__c,
                    helpText: question.MSD_CORE_PQC_Help_Text__c || '',
                    answer: ''
                });
            });
        });

        console.log('Initialized responses as array:', JSON.stringify(this.responsesArray));

    }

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

    handleInput(event) {
        const max = 1500;
        let value = event.target.value;

        if (value.length > max) {
            event.target.value = value.slice(0, max);
        }

        const questionId = event.target.dataset.questionId;
        //const value = event.target.value;

        // Update the corresponding question value
        this.groupedQuestions = this.groupedQuestions.map(group => {
            return {
                ...group,
                questions: group.questions.map(q => {
                    if (q.Id === questionId) {
                        return { ...q, response: value };
                    }
                    return q;
                })
            };
        });

    }

    // handleInputChange(event) {
    //     const questionId = event.target.dataset.questionId;
    //     const header = event.target.dataset.header || 'General';
    //     const questionText = event.target.dataset.question;
    //     const value = event.target.value;

    //     const questionKey = this.questionKeyMap[questionId];

    //     if (this.responses[header]) {
    //         const questionIndex = this.responses[header].findIndex(q => q.questionId === questionId);
    //         if (questionIndex !== -1) {
    //             this.responses[header][questionIndex].answer = value;
    //             console.log(`Updated response for "${questionText}" (${questionKey}) under "${header}" to: ${value}`);

    //             // Evaluate dependencies after updating the response
    //             this.evaluateDependencies(questionKey, value);
    //         }
    //     }

    //     this.handleInput(event); // Reuse logic to store values
    // }
    handleInputChange(event) {
        const questionId = event.target.dataset.questionId;
        const value = event.target.value;

        // Update the array response
        const questionIndex = this.responsesArray.findIndex(q => q.questionId === questionId);
        if (questionIndex !== -1) {
            const questionKey = this.responsesArray[questionIndex].questionKey;
            this.responsesArray[questionIndex].answer = value;
            console.log(`Updated response for question ${questionKey} to: ${value}`);

            // Also update the groupedQuestions for UI display
            this.updateGroupedQuestionResponse(questionId, value);

            // Evaluate dependencies
            this.evaluateDependencies(questionKey, value);
        }

        this.handleInput(event);
    }

    updateGroupedQuestionResponse(questionId, value) {
        this.groupedQuestions = this.groupedQuestions.map(group => ({
            ...group,
            questions: group.questions.map(q => {
                if (q.Id === questionId) {
                    return { ...q, response: value };
                }
                return q;
            })
        }));
    }


    evaluateDependencies(changedQuestionKey, newValue) {
        console.log(`Evaluating dependencies for ${changedQuestionKey} = "${newValue}"`);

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

                    const match = cleanSelected === cleanRequired || cleanSelected.includes(cleanRequired);

                    console.log(`  Checking: "${newValue}" contains "${requiredValue.trim()}"? ${match}`);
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
            this.updateQuestionVisibility();
            console.log('✓ UI updated with new question visibility');
        }
    }

    // clearQuestionAnswer(questionKey) {
    //     // Clear from responses object
    //     Object.keys(this.responses).forEach(headerKey => {
    //         const questionIndex = this.responses[headerKey].findIndex(q => q.questionKey === questionKey);
    //         if (questionIndex !== -1) {
    //             this.responses[headerKey][questionIndex].answer = '';
    //             console.log(`Cleared answer for hidden question: ${questionKey}`);

    //             // Clear UI element
    //             const questionId = this.responses[headerKey][questionIndex].questionId;
    //             const questionElement = this.template.querySelector(`[data-question-id="${questionId}"]`);
    //             if (questionElement) {
    //                 questionElement.value = '';
    //             }
    //         }
    //     });
    // }

    clearQuestionAnswer(questionKey) {
        // Clear from array response
        const questionIndex = this.responsesArray.findIndex(q => q.questionKey === questionKey);
        if (questionIndex !== -1) {
            this.responsesArray[questionIndex].answer = '';
            
            // Also clear from groupedQuestions for UI
            const questionId = this.responsesArray[questionIndex].questionId;
            this.updateGroupedQuestionResponse(questionId, '');

            // Clear UI element
            const questionElement = this.template.querySelector(`[data-question-id="${questionId}"]`);
            if (questionElement) {
                questionElement.value = '';
            }
        }
    }

    updateQuestionVisibility() {
        // Update the grouped questions with new visibility
        this.groupedQuestions = this.groupedQuestions.map(group => ({
            ...group,
            questions: group.questions.map(question => ({
                ...question,
                isVisible: this.questionVisibility[question.MSD_CORE_PQC_Question_Key__c] === true
            }))
        }));

        console.log('Updated question visibility');

        // Force reactivity by creating new array reference
        this.groupedQuestions = [...this.groupedQuestions];
    }

    handleReviewClick() {
        this.isReadOnlyMode = true;
        this.activeSections = ['caseDetails', 'pqcscriptDetails', 'scriptDetails'];
    }

    // handleBackClick() {
    //     this.isReadOnlyMode = false;

    //     // Now this will work, because `responses` is kept updated
    //     this.groupedQuestions = this.groupedQuestions.map(group => {
    //         const updatedQuestions = group.questions.map(question => {
    //             const responseEntry = this.responses[group.header]?.find(
    //                 r => r.questionId === question.Id
    //             );

    //             return {
    //                 ...question,
    //                 response: responseEntry?.answer || ''
    //             };
    //         });

    //         return {
    //             ...group,
    //             questions: updatedQuestions
    //         };
    //     });

    //     this.groupedQuestions = [...this.groupedQuestions];
    // }

    handleBackClick(event) {
        this.isReadOnlyMode = false;
        // Restore values from responses back to the question objects
        this.groupedQuestions = this.groupedQuestions.map(group => {
            const updatedQuestions = group.questions.map(question => {
                // Find the stored response for this question
                const responseEntry = this.responses[group.header]?.find(
                    r => r.questionId === question.Id
                );
                return {
                    ...question,
                    response: responseEntry?.answer || '' // Restore the stored value
                };
            });

            return {
                ...group,
                questions: updatedQuestions
            };
        });

        // Force reactivity by creating new array reference
        this.groupedQuestions = [...this.groupedQuestions];
        // Optional: Force UI refresh after a brief delay to ensure DOM is updated
        setTimeout(() => {
            this.template.querySelectorAll('input, textarea, select').forEach(element => {
                const questionId = element.dataset.questionId;
                if (questionId) {
                    // Find the question and set its value
                    const question = this.findQuestionById(questionId);
                    if (question && question.response) {
                        element.value = question.response;
                    }
                }
            });
        }, 100);
    }

    // Helper method to find question by ID
    findQuestionById(questionId) {
        for (let group of this.groupedQuestions) {
            const question = group.questions.find(q => q.Id === questionId);
            if (question) return question;
        }
        return null;
    }

    handleSubmit() {
            this.isLoading = true;
            this.overlayMessage = this.labels.submitNotificationLabel;
            this.openHeadsUp = true;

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
           console.log('Formatted Data:', JSON.stringify(scriptData , null, 2));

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
                                    this.isLoading = false;
                                    this.openHeadsUp = false;
                                } else if (status === 'Failed' || status === 'Aborted') {
                                    clearInterval(statusInterval);
                                    this.isLoading = false;
                                    this.openHeadsUp = false;
                                    this.showToast('Error', 'PDF generation failed. Please try again.', 'error');
                                }
                            })
                            .catch(err => {
                                console.error('Error checking job status:', err);
                                clearInterval(statusInterval);
                                this.isLoading = false;
                                this.openHeadsUp = false;
                                this.showToast('Error', 'Failed to check job status.', 'error');
                            });
                    }, 1000);
                }
            })
            .catch(error => {
                console.error('Error saving responses:', error);
                this.isLoading = false;
                this.openHeadsUp = false;
                this.showToast('Error', 'Failed to save responses. Please try again.', 'error');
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