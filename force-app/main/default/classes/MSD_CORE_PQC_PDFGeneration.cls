/**
 * @description Controller class for MSD_CORE_PQC_PDFScriptPage Visualforce page
 *              Handles PDF generation for Product Quality Complaint (PQC) case scripts
 * @author      Charan Bhagavathi
 * @created     22-06-2025
 * @modified    25-06-2025
 */

public class MSD_CORE_PQC_PDFGeneration {

    // Public properties for Visualforce page binding
    public String caseNumber { get; set; }
    public String productType { get; set; }
    public String scriptType { get; set; }
    public String caseId { get; set; }
    public String scriptId { get; set; }
    public String casescriptId { get; set; }
    public List<SurveyAnswerWrapper> surveyAnswers { get; set; }
    public List<ScriptSection> scriptResponses { get; set; } 

    /**
     * @description Wrapper class for survey answer data
     */
    public class SurveyAnswerWrapper {
        public String questionId { get; set; }
        public String question { get; set; }
        public String answer { get; set; }
    }

    /**
     * @description Wrapper class for individual script response
     */
    public class ScriptResponse {
        public String questionNumber { get; set; }
        public String questionText { get; set; }
        public String questionHeader { get; set; }
        public String answer { get; set; }
    }

    /**
     * @description Wrapper class for script section containing multiple responses
     */
    public class ScriptSection {
        public String header { get; set; }
        public List<ScriptResponse> questions { get; set; }
    }

     /**
     * @description Constructor - initializes the controller with URL parameters
     *              Fetches case script data and populates survey answers and script responses
     */
    public MSD_CORE_PQC_PDFGeneration() {
        try {
                caseId = ApexPages.currentPage().getParameters().get('caseId');
                caseNumber = ApexPages.currentPage().getParameters().get('caseNumber');
                scriptType = ApexPages.currentPage().getParameters().get('scriptType');
                scriptId = ApexPages.currentPage().getParameters().get('scriptId');
                productType = ApexPages.currentPage().getParameters().get('productType');
                casescriptId = ApexPages.currentPage().getParameters().get('caseScriptId');

                System.debug('Received Params: ' + caseId + ', ' + scriptType + ', ' + productType  + ', ' + casescriptId);
                     // Fetch survey answers (Onboarding Questions)
                    fetchSurveyAnswers();
                    // Fetch script responses
                    fetchScriptResponses();
 
        } catch (Exception e) {
            System.debug('Error in MSD_CORE_PQC_PDFGeneration: ' + e.getMessage());
        }
    }

    /**
     * @description Fetches survey answers (onboarding questions) for the case script
     */
    private void fetchSurveyAnswers() {
        try {
            surveyAnswers = new List<SurveyAnswerWrapper>();
            
            //Query for Onboarding Questions
            List<MSD_CORE_PQC_Script_Answers__c> onboardingQuestions = [
                SELECT Id, MSD_CORE_PQC_Onboarding_Question_Key__c, MSD_CORE_PQC_Question_Text__c, MSD_CORE_PQC_Answer__c  
                FROM MSD_CORE_PQC_Script_Answers__c 
                WHERE MSD_CORE_PQC_Type__c = 'Onboarding Questions' 
                AND MSD_CORE_PQC_Case_Script__c = :casescriptId
                ORDER BY MSD_CORE_PQC_Onboarding_Question_Key__c
            ];
            
            System.debug('Found onboarding questions: ' + onboardingQuestions.size());
            
            for (MSD_CORE_PQC_Script_Answers__c record : onboardingQuestions) {
                SurveyAnswerWrapper entry = new SurveyAnswerWrapper();
                entry.questionId = record.MSD_CORE_PQC_Onboarding_Question_Key__c;
                entry.question = record.MSD_CORE_PQC_Question_Text__c;
                String answer = record.MSD_CORE_PQC_Answer__c;
                entry.answer = String.isNotBlank(answer) ? 
                    answer.trim().substring(0,1).toUpperCase() + answer.trim().substring(1).toLowerCase() : 
                    answer;
                surveyAnswers.add(entry);
            }
            
            System.debug('Final surveyAnswers list size: ' + surveyAnswers.size());
        } catch (Exception e) {
            System.debug('Error fetching survey answers: ' + e.getMessage());
        }
    }
    /**
     * @description Fetches script responses for the case script
     */
    private void fetchScriptResponses() {
        try {
            scriptResponses = new List<ScriptSection>();
            
           // Query for Script Questions
            List<MSD_CORE_PQC_Script_Answers__c> scriptQuestions = [
                SELECT Id, MSD_CORE_PQC_Question_Text__c, MSD_CORE_PQC_Answer__c, MSD_CORE_PQC_Script_Section_Header__c,MSD_CORE_PQC_Script_Question_Number__c  
                FROM MSD_CORE_PQC_Script_Answers__c 
                WHERE MSD_CORE_PQC_Type__c = 'Script' 
                AND MSD_CORE_PQC_Case_Script__c = :casescriptId
                ORDER BY MSD_CORE_PQC_Script_Question_Number__c ASC
            ];
            
            System.debug('Found script questions: ' + scriptQuestions.size());
            
            if (!scriptQuestions.isEmpty()) {
                // List<ScriptResponse> questionObjects = new List<ScriptResponse>();
                Map<String, List<ScriptResponse>> questionsBySection = new Map<String, List<ScriptResponse>>();
                
                for (MSD_CORE_PQC_Script_Answers__c record : scriptQuestions) {
                    if (String.isNotBlank(record.MSD_CORE_PQC_Answer__c)) {
                        ScriptResponse q = new ScriptResponse();
                        q.questionNumber = String.valueOf(record.MSD_CORE_PQC_Script_Question_Number__c);
                        q.questionText = record.MSD_CORE_PQC_Question_Text__c;
                        q.answer = record.MSD_CORE_PQC_Answer__c;
                        q.questionHeader = record.MSD_CORE_PQC_Script_Section_Header__c;
                        // questionObjects.add(q);
                       String sectionHeader = record.MSD_CORE_PQC_Script_Section_Header__c;
                    
                        if (!questionsBySection.containsKey(sectionHeader)) {
                            questionsBySection.put(sectionHeader, new List<ScriptResponse>());
                        }
                        questionsBySection.get(sectionHeader).add(q);
                        System.debug('Added script question: ' + q.questionNumber + '-'+ q.questionText + ' to section: ' + sectionHeader);
                    }
                }
                
                // if (!questionObjects.isEmpty()) {
                //     ScriptSection section = new ScriptSection();
                //     section.questions = questionObjects;
                //     scriptResponses.add(section);
                // }
                for (String sectionHeader : questionsBySection.keySet()) {
                    ScriptSection section = new ScriptSection();
                    section.questions = questionsBySection.get(sectionHeader);
                    section.header = sectionHeader; 
                    scriptResponses.add(section);
                }
            }
            
            System.debug('Final scriptResponses sections: ' + scriptResponses.size());
        } catch (Exception e) {
            System.debug('Error fetching script responses: ' + e.getMessage());
        }
    }

    /**
     * @description Generates PDF from Visualforce page and attaches it to the case
     *              This method is called from Lightning components
     * @param caseId The case ID to attach the PDF to
     * @param scriptId The script template ID
     * @param productType The product type selected
     * @param scriptType The type of script
     * @param caseNumber The case number for reference
     */

    @AuraEnabled
    public static void generateAndAttachPDF(String caseId, String scriptId, String productType, String scriptType, String caseNumber, String caseScriptId) {
        
        if (String.isBlank(caseId)) {
            throw new AuraHandledException('Case ID is required for PDF generation.');
        }
        try {
            // Create reference to the Visualforce page
            PageReference pdfPage = Page.MSD_CORE_PQC_PDFScriptPage;

            // Set page parameters
            pdfPage.getParameters().put('caseId', caseId);
            pdfPage.getParameters().put('scriptId', scriptId);
            pdfPage.getParameters().put('productType', productType);
            pdfPage.getParameters().put('scriptType', scriptType);
            pdfPage.getParameters().put('caseNumber', caseNumber);
            pdfPage.getParameters().put('caseScriptId', caseScriptId); 

            // Generate PDF content
            Blob pdfBlob = pdfPage.getContentAsPDF();
          
            PDS_DocGenController.stopFileTriggers = true; 

            // Create and insert attachment
            Attachment pdfAttachment = new Attachment();
            pdfAttachment.ParentId = caseId;
            pdfAttachment.Name = 'PQC-ScriptResponse.pdf';
            pdfAttachment.Body = pdfBlob;
            pdfAttachment.ContentType = 'application/pdf';
            insert pdfAttachment;

            System.debug(LoggingLevel.INFO, 'PDF successfully attached to case: ' + caseId);
        } catch (Exception e) {
            System.debug('Error generating or attaching PDF: ' + e.getMessage());
            throw new AuraHandledException('Error attaching PDF to Case.');
        }
    }
}