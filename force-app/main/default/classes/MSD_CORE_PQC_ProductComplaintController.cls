/**
 * @description Controller class for Product Quality Complaint (PQC) functionality
 * @author Charan Bhagavathi
 * @date 2024-06-12
 * 
 * This class handles all server-side operations for the Product Quality Complaint
 * Lightning Web Components, including retrieving question banks, product lists,
 * matching script templates, and managing case information.
 * 
 * Key Features:
 * - Onboarding question management
 * - Product catalog retrieval
 * - Dynamic script template matching
 * - Script question configuration
 * - Case number retrieval
 * 
 * Security: Uses 'with sharing' to ensure consistent data access across user profiles
 * 
 * @see MSD_CORE_PQC_Onboarding_Question__mdt
 * @see MSD_CORE_PQC_Product_List__mdt
 * @see MSD_CORE_PQC_Script_Template__c
 * @see MSD_CORE_PQC_Script_Questions__c
 * @see MSD_CORE_PQC_Script_Keys__c 
 */
public with sharing class MSD_CORE_PQC_ProductComplaintController { 

    /**
     * @description Retrieves all active onboarding questions from custom metadata
     * 
     * This method fetches question bank data used for the PQC onboarding process.
     * Only active questions are returned, ordered by their key for consistent display.
     * 
     * @return List<MSD_CORE_PQC_Onboarding_Question__mdt> List of active onboarding questions
     * 
     * @throws AuraHandledException When database query fails or system error occurs
     * 
     */

    @AuraEnabled(cacheable=true)
    public static List<MSD_CORE_PQC_Onboarding_Question__mdt> getQuestionBank() {
        try {
            return [SELECT MSD_CORE_PQC_Question__c, MSD_CORE_PQC_Mandatory__c, MSD_CORE_PQC_Active__c,
                	 MSD_CORE_PQC_Answer_Value__c, MSD_CORE_PQC_Key__c, MSD_CORE_PQC_Answer_Type__c, MSD_CORE_PQC_Help_Text__c
                    FROM MSD_CORE_PQC_Onboarding_Question__mdt 
                    WHERE MSD_CORE_PQC_Active__c = true 
                    ORDER BY MSD_CORE_PQC_Key__c ASC];
        } catch (Exception e) {
            throw new AuraHandledException('Error retrieving questions: ' + e.getMessage());
        }
    }

    /**
     * @description Retrieves all active product list records from custom metadata
     * 
     * This method fetches active product information used for PQC product selection.
     * Only active products are returned with their associated help text.
     * 
     * @return List<MSD_CORE_PQC_Product_List__mdt> List of active products
     * 
     * @throws AuraHandledException When database query fails or system error occurs
     * 
     */
    @AuraEnabled(cacheable=true)
    public static List<MSD_CORE_PQC_Product_List__mdt> getProductList() {
        try {
            return [SELECT MSD_CORE_PQC_Product_Name__c, MSD_CORE_PQC_Product_Number__c, MSD_CORE_PQC_Is_Active__c ,MSD_CORE_PQC_Help_Text__c
                    FROM MSD_CORE_PQC_Product_List__mdt WHERE MSD_CORE_PQC_Is_Active__c = true];
        } catch (Exception e) {
            throw new AuraHandledException('Error retrieving products: ' + e.getMessage());
        }
    }

    /**
     * @description Matches and retrieves script templates based on input criteria
     * 
     * This method performs dynamic matching of script templates based on product type
     * and other criteria provided in JSON format. It uses a two-step process:
     * 1. Find matching script keys based on criteria
     * 2. Retrieve corresponding script templates
     * 
     * @param inputJson JSON string containing search criteria (e.g., selectedProductType)
     * @return List<MSD_CORE_PQC_Script_Template__c> List of matching script templates
     * 
     * @throws AuraHandledException When JSON parsing fails, query errors, or system errors
     * 
     */


    // @AuraEnabled
    // public static List<MSD_CORE_PQC_Script_Template__c> getMatchingScriptTemplates(String inputJson) {
    //     try {
    //         if (String.isBlank(inputJson)) {
    //             throw new AuraHandledException('Input JSON cannot be null or empty');
    //         }

    //         Map<String, Object> inputData = (Map<String, Object>) JSON.deserializeUntyped(inputJson);

    //         if (inputData == null) {
    //             throw new AuraHandledException('Parsed JSON data is null');
    //         }

    //         // Extract product type from input data
    //         String userSelectedProductType = null;
    //         if (inputData != null && inputData.containsKey('selectedProductType')) {
    //             Object productTypeObj = inputData.get('selectedProductType');
    //             if (productTypeObj != null) {
    //                 userSelectedProductType = String.valueOf(productTypeObj).trim();
    //             }
    //         }

    //         List<MSD_CORE_PQC_Script_Keys__c> scriptKeys;

    //         String queryString = 'SELECT Id, MSD_CORE_PQC_Response_Key__c, MSD_CORE_PQC_Product_Type__c, MSD_CORE_PQC_Script_Template__c ' +
    //                         'FROM MSD_CORE_PQC_Script_Keys__c';

    //         Map<String, Object> bindVars = new Map<String, Object>();
            
    //         if (String.isNotBlank(userSelectedProductType)) {
    //             queryString += ' WHERE MSD_CORE_PQC_Product_Type__c = :productType';
    //             bindVars.put('productType', userSelectedProductType);
    //         }
            
    //         queryString += ' ORDER BY MSD_CORE_PQC_Priority__c ASC NULLS LAST';

    //         scriptKeys = Database.queryWithBinds(queryString, bindVars, AccessLevel.USER_MODE);

    //         // Extract template IDs
    //         Set<Id> templateIds = new Set<Id>();
    //         for (MSD_CORE_PQC_Script_Keys__c key : scriptKeys) {
    //             if (key.MSD_CORE_PQC_Script_Template__c != null) {
    //                 templateIds.add(key.MSD_CORE_PQC_Script_Template__c);
    //             }
    //         }

    //         if (templateIds.isEmpty()) {
    //             return new List<MSD_CORE_PQC_Script_Template__c>();
    //         }

    //         // Query full template records
    //         List<MSD_CORE_PQC_Script_Template__c> templates = [
    //             SELECT Id, Name, MSD_CORE_PQC_Script_Name__c, MSD_CORE_PQC_Key__c
    //             FROM MSD_CORE_PQC_Script_Template__c
    //             WHERE Id IN :templateIds
    //         ];
    //         return templates;

    //     } catch (Exception e) {
    //         throw new AuraHandledException('Error matching script templates: ' + e.getMessage());
    //     }
    // }old

    @AuraEnabled
    public static List<MSD_CORE_PQC_Script_Template__c> getMatchingScriptTemplates(String inputJson) {
        try {
            if (String.isBlank(inputJson)) {
                throw new AuraHandledException('Input JSON cannot be null or empty');
            }
            
            Map<String, Object> inputData = (Map<String, Object>)JSON.deserializeUntyped(inputJson);
            if (inputData == null) {
                throw new AuraHandledException('Parsed JSON data is null');
            }

            // Get ProductType
            String selectedProductType = (String)inputData.get('selectedProductType');
            System.debug('166 Selected Product Type ' + selectedProductType);

            // Get the questions map
            Map<String, Object> questionsObject = (Map<String, Object>)inputData.get('questions');
            Map<String, String> questionResponses = new Map<String, String>();

            // Convert the questions object to a Map<String, String>
            for (String key : questionsObject.keySet()) {
                String value = (String)questionsObject.get(key);
                questionResponses.put(key, value);
            }
            System.debug('177 Question Responses  ' + questionResponses);




            // String userSelectedProductType = null;
            // String allquestionsstring = null;

            // if (inputData.containsKey('selectedProductType') && inputData.containsKey('questionsstring')) {
            //     Object productTypeObj = inputData.get('selectedProductType');
            //     Object allquestionsObj = inputData.get('questionsstring');
            //     if (productTypeObj != null) {
            //         userSelectedProductType = String.valueOf(productTypeObj).trim();
            //     }
            //     if (allquestionsObj != null) {
            //         allquestionsstring = String.valueOf(allquestionsObj).trim();
            //     }
            // }

            // List<MSD_CORE_PQC_Script_Keys__c> scriptKeys;

            // String queryString = 'SELECT Id, MSD_CORE_PQC_Response_Key__c, MSD_CORE_PQC_Product_Type__c, MSD_CORE_PQC_Script_Template__c ' +
            //                     'FROM MSD_CORE_PQC_Script_Keys__c';

            // Map<String, Object> bindVars = new Map<String, Object>();
            // Boolean hasProductTypeFilter = false;

            // if (String.isNotBlank(userSelectedProductType)) {
            //     queryString += ' WHERE MSD_CORE_PQC_Product_Type__c = :productType';
            //     bindVars.put('productType', userSelectedProductType);
            //     hasProductTypeFilter = true;
            // }

            // queryString += ' ORDER BY MSD_CORE_PQC_Priority__c ASC NULLS LAST';

            // List<MSD_CORE_PQC_Script_Keys__c> allScriptKeys = Database.queryWithBinds(queryString, bindVars, AccessLevel.USER_MODE);

            // scriptKeys = new List<MSD_CORE_PQC_Script_Keys__c>();
            // for (MSD_CORE_PQC_Script_Keys__c key : allScriptKeys) {
            //     if (String.isNotBlank(allquestionsstring) && key.MSD_CORE_PQC_Response_Key__c == allquestionsstring) {
            //         scriptKeys.add(key);
            //     } else if (String.isBlank(allquestionsstring)) {
            //         scriptKeys.add(key);
            //     }
            // }

            // if (scriptKeys.isEmpty()) {
            //     queryString = 'SELECT Id, MSD_CORE_PQC_Response_Key__c, MSD_CORE_PQC_Product_Type__c, MSD_CORE_PQC_Script_Template__c ' +
            //                 'FROM MSD_CORE_PQC_Script_Keys__c';

            //     bindVars.clear();

            //     if (String.isNotBlank(userSelectedProductType)) {
            //         queryString += ' WHERE MSD_CORE_PQC_Product_Type__c = :productType';
            //         bindVars.put('productType', userSelectedProductType);
            //     }

            //     queryString += ' ORDER BY MSD_CORE_PQC_Priority__c ASC NULLS LAST';

            //     List<MSD_CORE_PQC_Script_Keys__c> firstFallbackKeys = Database.queryWithBinds(queryString, bindVars, AccessLevel.USER_MODE);

            //     scriptKeys = new List<MSD_CORE_PQC_Script_Keys__c>();
            //     String fallbackQuestions = 'Q1:Any;Q2:Any;Q3:Any;Q4:Any;Q5:Any';
            //     for (MSD_CORE_PQC_Script_Keys__c key : firstFallbackKeys) {
            //         if (key.MSD_CORE_PQC_Response_Key__c == fallbackQuestions) {
            //             scriptKeys.add(key);
            //         }
            //     }

            //     if (scriptKeys.isEmpty()) {
            //         queryString = 'SELECT Id, MSD_CORE_PQC_Response_Key__c, MSD_CORE_PQC_Product_Type__c, MSD_CORE_PQC_Script_Template__c ' +
            //                     'FROM MSD_CORE_PQC_Script_Keys__c';

            //         bindVars.clear();
            //         queryString += ' WHERE MSD_CORE_PQC_Product_Type__c = :productType';
            //         bindVars.put('productType', 'Any');

            //         queryString += ' ORDER BY MSD_CORE_PQC_Priority__c ASC NULLS LAST';

            //         List<MSD_CORE_PQC_Script_Keys__c> secondFallbackKeys = Database.queryWithBinds(queryString, bindVars, AccessLevel.USER_MODE);

            //         scriptKeys = new List<MSD_CORE_PQC_Script_Keys__c>();
            //         for (MSD_CORE_PQC_Script_Keys__c key : secondFallbackKeys) {
            //             if (key.MSD_CORE_PQC_Response_Key__c == allquestionsstring) {
            //                 scriptKeys.add(key);
            //             }
            //         }
            //     }
            // }

            List<MSD_CORE_PQC_Script_Keys__c> scriptKeys = MSD_CORE_PQC_ScriptSelector.getMatchingScripts(selectedProductType,questionResponses);
            
            Set<Id> templateIds = new Set<Id>();
            for (MSD_CORE_PQC_Script_Keys__c key : scriptKeys) {
                if (key.MSD_CORE_PQC_Script_Template__c != null) {
                    templateIds.add(key.MSD_CORE_PQC_Script_Template__c);
                }
            }

            if (templateIds.isEmpty()) {
                return new List<MSD_CORE_PQC_Script_Template__c>();
            }

            List<MSD_CORE_PQC_Script_Template__c> templates = [
                SELECT Id, Name, MSD_CORE_PQC_Script_Name__c, MSD_CORE_PQC_Key__c
                FROM MSD_CORE_PQC_Script_Template__c
                WHERE Id IN :templateIds
            ];

            return templates;

        } catch (Exception e) {
            throw new AuraHandledException('Error matching script templates: ' + e.getMessage());
        }
    }


    /**
     * @description Retrieves script template records by their IDs
     * 
     * This method fetches complete script template information based on provided IDs.
     * It validates input IDs and filters out invalid ones to prevent exceptions.
     * 
     * @param scriptTemplateIds List of script template ID strings to retrieve
     * @return List<MSD_CORE_PQC_Script_Template__c> List of script templates matching the IDs
     * 
     * @throws AuraHandledException When query fails or system error occurs
     * 
     */
    @AuraEnabled(cacheable=true)
    public static List<MSD_CORE_PQC_Script_Template__c> getScripts(List<String> scriptTemplateIds) {
        try {

            if (scriptTemplateIds == null || scriptTemplateIds.isEmpty()) {
                return new List<MSD_CORE_PQC_Script_Template__c>();
            }

            List<MSD_CORE_PQC_Script_Template__c> results = [
                SELECT Id, Name, MSD_CORE_PQC_Script_Name__c, MSD_CORE_PQC_Key__c 
                FROM MSD_CORE_PQC_Script_Template__c 
                WHERE Id IN :scriptTemplateIds
            ];
        
            return results;


        } catch (Exception e) {
            throw new AuraHandledException('Error retrieving scripts: ' + e.getMessage());
        }
    }

    /**
     * @description Retrieves all questions associated with a specific script template
     * 
     * This method finds a script template by name and returns all associated questions
     * ordered by question number. It's used to build dynamic forms based on script type.
     * 
     * @param scriptType The script name/type to find questions for
     * @return List<MSD_CORE_PQC_Script_Questions__c> List of questions for the script, ordered by number
     * 
     * @throws AuraHandledException When query fails or system error occurs
     * 
     */

   @AuraEnabled(cacheable=true)
    public static List<MSD_CORE_PQC_Script_Questions__c> getScriptQuestions(String scriptType) {
    
        try {
            // Input validation
            if (String.isBlank(scriptType)) {
                throw new AuraHandledException('Script type cannot be null or empty.');
            }

            // Fetch the script record based on script type
            List<MSD_CORE_PQC_Script_Template__c> scripts = [
                SELECT Id, Name, MSD_CORE_PQC_Script_Name__c, MSD_CORE_PQC_Key__c 
                FROM MSD_CORE_PQC_Script_Template__c 
                WHERE MSD_CORE_PQC_Script_Name__c = :scriptType 
                LIMIT 1
            ];

            if (scripts == null || scripts.isEmpty()) {
                return new List<MSD_CORE_PQC_Script_Questions__c>();
            }

            MSD_CORE_PQC_Script_Template__c script = scripts[0];
            
            if (script == null || script.Id == null) {
                return new List<MSD_CORE_PQC_Script_Questions__c>();
            }
            
            // Fetch all questions related to the script
            List<MSD_CORE_PQC_Script_Questions__c> scriptQuestions = [
                SELECT Id, Name, MSD_CORE_PQC_Script_Template__c, MSD_CORE_PQC_Dependency__c,
                    MSD_CORE_PQC_Field_Type__c, MSD_CORE_PQC_Help_Text__c, MSD_CORE_PQC_Language__c,
                    MSD_CORE_PQC_Picklist_Values__c, MSD_CORE_PQC_Question__c, MSD_CORE_PQC_Question_Key__c, 
                    MSD_CORE_PQC_Question_Number__c, MSD_CORE_PQC_Section_Header__c
                FROM MSD_CORE_PQC_Script_Questions__c
                WHERE MSD_CORE_PQC_Script_Template__c = :script.Id
                ORDER BY MSD_CORE_PQC_Question_Number__c ASC
            ];

            return scriptQuestions;

        } catch (QueryException queryEx) {
            throw new AuraHandledException('Database error occurred while retrieving script questions: ' + queryEx.getMessage());
        } catch (Exception e) {
            throw new AuraHandledException('Error retrieving script questions: ' + e.getMessage());
        }
    }

     /**
     * @description Retrieves the case number for a given case ID
     * 
     * This method fetches the case number field from a case record using its ID.
     * It's commonly used in UI components to display user-friendly case references.
     * 
     * @param caseId The Salesforce ID of the case record
     * @return String The case number (e.g., "00001234")
     * 
     * @throws AuraHandledException When case ID is invalid, case not found, or system error occurs
     * 
     */
     @AuraEnabled(cacheable=true)
    public static String getCaseNumber(String caseId) {
        try {
            if (String.isBlank(caseId)) {
                throw new AuraHandledException('Case ID cannot be null or empty.');
            }

            String trimmedCaseId = caseId.trim();

            if (trimmedCaseId.length() != 15 && trimmedCaseId.length() != 18) {
                throw new AuraHandledException('Invalid Case ID format. Case ID must be 15 or 18 characters long.');
            }
            
            if (!trimmedCaseId.startsWith('500')) {
                throw new AuraHandledException('Invalid Case ID format. Case ID must start with "500".');
            }
            
            List<Case> cases = [SELECT CaseNumber FROM Case WHERE Id = :trimmedCaseId LIMIT 1];
        
            if (cases.isEmpty()) {
                throw new AuraHandledException('Case not found with ID: ' + trimmedCaseId + '. Please verify the Case ID and try again.');
            }
            return cases[0].CaseNumber;

        } catch (Exception e) {
            throw new AuraHandledException('Error retrieving case number: ' + e.getMessage());
        }
    }


    // @AuraEnabled
    // public static Map<String, Object> submitScript(String scriptData) {
    //     try {
    //         // Parse the incoming JSON data
    //         Map<String, Object> dataMap = (Map<String, Object>) JSON.deserializeUntyped(scriptData);
            
    //         // Extract values from the parsed data  
    //         String caseId = (String) dataMap.get('caseId');
    //         String caseNumber = (String) dataMap.get('caseNumber');
    //         String productType = (String) dataMap.get('productType');
    //         String scriptType = (String) dataMap.get('scriptType');
    //         String scriptId = (String) dataMap.get('scriptid');

    //         // Extract survey answers and script answers
    //         List<Object> surveyAnswers = (List<Object>) dataMap.get('surveyAnswers');
    //         Map<String, Object> scriptAnswers = (Map<String, Object>) dataMap.get('scriptAnswers');
            
    //         // Validate required fields
    //         if (String.isBlank(caseId) || String.isBlank(productType) || String.isBlank(scriptId)) {
    //             throw new AuraHandledException('Required fields are missing: caseId, productType, or scriptId');
    //         }
            
    //         // Step 1: Insert MSD_CORE_PQC_Case_Script__c record
    //         MSD_CORE_PQC_Case_Script__c caseScript = new MSD_CORE_PQC_Case_Script__c();
    //         caseScript.MSD_CORE_PQC_Case__c = caseId;
    //         caseScript.MSD_CORE_PQC_Product_Type_Selected__c = productType;
    //         caseScript.MSD_CORE_PQC_Script_Template__c = scriptId;
            
    //         insert caseScript;
    //         String caseScriptId = caseScript.Id;
    //         System.debug('Inserted Case Script ID: ' + caseScriptId);
            
    //         // Step 2: Prepare list for MSD_CORE_PQC_Script_Answers__c records
    //         List<MSD_CORE_PQC_Script_Answers__c> scriptAnswersList = new List<MSD_CORE_PQC_Script_Answers__c>();
            
    //         String formattedContent = 'Script Type: ' + scriptType.toUpperCase() + '\n\n';
    //         formattedContent += 'Product Type: ' + productType + '\n\n';

    //         // Step 3: Process survey answers (Onboarding Questions)
    //         if (surveyAnswers != null && !surveyAnswers.isEmpty()) {
    //             formattedContent += '=== ONBOARDING QUESTIONS ===\n\n';
                
    //             for (Object surveyAnswerObj : surveyAnswers) {
    //                 Map<String, Object> surveyAnswer = (Map<String, Object>) surveyAnswerObj;
    //                 String questionText = (String) surveyAnswer.get('questionText');
    //                 String responseValue = (String) surveyAnswer.get('response');
    //                 Integer questionId = (Integer) surveyAnswer.get('questionId');
    //                 String questionKey = (String) surveyAnswer.get('questionKey');
                    
    //                 if (String.isNotBlank(questionText)) {
    //                     // Add to formatted content
    //                     formattedContent += 'Q: ' + questionText + '\n';
    //                     formattedContent += 'A: ' + (String.isNotBlank(responseValue) ? responseValue : 'No response') + '\n\n';

    //                     MSD_CORE_PQC_Script_Answers__c scriptSurveyAnswer = new MSD_CORE_PQC_Script_Answers__c();
    //                     scriptSurveyAnswer.MSD_CORE_PQC_Case_Script__c = caseScript.Id;
    //                     scriptSurveyAnswer.MSD_CORE_PQC_Question_Text__c = questionText;
    //                     scriptSurveyAnswer.MSD_CORE_PQC_Type__c = 'Onboarding Questions';
    //                     scriptSurveyAnswer.MSD_CORE_PQC_Onboarding_Question_Key__c = questionKey;
    //                     scriptSurveyAnswer.MSD_CORE_PQC_Answer__c = responseValue;

    //                     scriptAnswersList.add(scriptSurveyAnswer);
    //                 }
    //             }
    //         }
            
    //         // Step 4: Process script answers (Script) - Handle nested structure
    //         if (scriptAnswers != null && !scriptAnswers.isEmpty()) {
    //             boolean hasAnyAnsweredQuestions = false;
    //             String scriptQuestionsContent = '';

    //             // Iterate through each category in scriptAnswers
    //             for (String category : scriptAnswers.keySet()) {
    //                 List<Object> categoryQuestions = (List<Object>) scriptAnswers.get(category);
                    
    //                 if (categoryQuestions != null && !categoryQuestions.isEmpty()) {
    //                     // Check if category has at least one answered question
    //                     boolean hasAnsweredQuestions = false;
    //                     List<Map<String, Object>> answeredQuestions = new List<Map<String, Object>>();
                        
    //                     // First pass: Check for answered questions and collect them
    //                     for (Object questionObj : categoryQuestions) {
    //                         Map<String, Object> question = (Map<String, Object>) questionObj;

    //                         String questionText = (String) question.get('questionText');
    //                         String answerValue = (String) question.get('answer');

    //                         if (String.isNotBlank(questionText) && String.isNotBlank(answerValue)) {
    //                             hasAnsweredQuestions = true;
    //                             answeredQuestions.add(question);
    //                         }
    //                     }

    //                     // Only display category if it has at least one answered question
    //                     if (hasAnsweredQuestions) {
    //                         hasAnyAnsweredQuestions = true;
    //                         // scriptQuestionsContent  += '--- ' + category.toUpperCase() + ' ---\n\n';

    //                         // Second pass: Process only the answered questions
    //                         for (Map<String, Object> question : answeredQuestions) {
    //                             String questionText = (String) question.get('questionText');
    //                             String answerValue = (String) question.get('answer');
    //                             String questionId = (String) question.get('questionId');
    //                             String questionKey = (String) question.get('questionKey');
    //                             Integer questionNumber = (Integer) question.get('questionNumber');
                                
    //                             // Add to formatted content
    //                             String questionNumberStr = questionNumber != null ? questionNumber + '. ' : '';
    //                             scriptQuestionsContent  += 'Q' + questionNumberStr + questionText + '\n';
    //                             scriptQuestionsContent  += 'A: ' + answerValue + '\n\n';

    //                             MSD_CORE_PQC_Script_Answers__c scriptAnswer = new MSD_CORE_PQC_Script_Answers__c();
    //                             scriptAnswer.MSD_CORE_PQC_Case_Script__c = caseScript.Id;
    //                             scriptAnswer.MSD_CORE_PQC_Question_Text__c = questionText;
    //                             scriptAnswer.MSD_CORE_PQC_Type__c = 'Script';
    //                             scriptAnswer.MSD_CORE_PQC_Script_Question_Key__c = questionKey;
    //                             scriptAnswer.MSD_CORE_PQC_Answer__c = answerValue;
    //                             scriptAnswer.MSD_CORE_PQC_Script_Section_Header__c = category;
    //                             scriptAnswer.MSD_CORE_PQC_Script_Question_Number__c = questionNumber;

    //                             scriptAnswersList.add(scriptAnswer);
    //                         }
    //                     }
    //                 }
    //             }
    //             // Only add the header and content if there are answered questions
    //             if (hasAnyAnsweredQuestions) {
    //                 formattedContent += '=== SCRIPT QUESTIONS ===\n\n';
    //                 formattedContent += scriptQuestionsContent;
    //             }
    //         }
            
    //         // Step 5: Insert all script answers records
    //         if (!scriptAnswersList.isEmpty()) {
    //             insert scriptAnswersList;

    //             System.debug('Inserted ' + scriptAnswersList.size() + ' script answer records');
    //         }

    //         // Step 6: Create and insert MSD_CORE_Note__c record
    //         MSD_CORE_Note__c noteRecord = new MSD_CORE_Note__c();
    //         noteRecord.MSD_CORE_Case__c = caseId;
    //         noteRecord.MSD_CORE_Note__c = formattedContent;

    //         if (caseId != null && String.isNotBlank(formattedContent)) {
    //             insert noteRecord;
    //         }

    //         String jobId = null;
    //         String jobStatus = null;
    //         if (!scriptAnswersList.isEmpty()) {
    //             // Get the inserted record IDs
    //             List<Id> answerIds = new List<Id>();
    //             for (MSD_CORE_PQC_Script_Answers__c answer : scriptAnswersList) {
    //                 answerIds.add(answer.Id);
    //             }
                
    //             // Create PDF generation parameters
    //             Map<String, Object> pdfParams = new Map<String, Object>{
    //                 'caseId' => caseId,
    //                 'scriptId' => scriptId,
    //                 'productType' => productType,
    //                 'scriptType' => scriptType,
    //                 'caseNumber' => caseNumber,
    //                 'caseScriptId' => caseScriptId,
    //                 'answerIds' => answerIds
    //             };
                
    //             // Enqueue the PDF generation job

    //             // System.enqueueJob(new MSD_CORE_PQC_PDFGenerationQueueable(pdfParams));

    //             MSD_CORE_PQC_PDFGenerationQueueable queueable = new MSD_CORE_PQC_PDFGenerationQueueable(pdfParams);
    //             jobId = System.enqueueJob(queueable);
    //             System.debug('Enqueued PDF Generation Job with ID: ' + jobId);
    //             List<AsyncApexJob> jobs = [SELECT Id, JobType, ApexClass.Name, Status FROM AsyncApexJob WHERE JobType = 'Queueable' AND ApexClass.Name = 'MSD_CORE_PQC_PDFGenerationQueueable' AND Id = :jobId LIMIT 1];
    //                 if (!jobs.isEmpty()) {
    //                     AsyncApexJob job = jobs[0];
    //                     jobStatus = job.Status;
    //                 }

    //         }   

    //         // Return both caseScriptId and jobId
    //         Map<String, Object> result = new Map<String, Object>{
    //             'caseScriptId' => caseScriptId,
    //             'jobId' => jobId,
    //             'jobStatus' => jobStatus
    //         };
        
    //         return result;
    //         // return caseScriptId;
            
    //     } catch (Exception e) {
    //         throw new AuraHandledException('Error processing script submission: ' + e.getMessage());
    //     }
    // }

    @AuraEnabled
    public static Map<String, Object> submitScript(String scriptData) {
        try {
            // Parse the incoming JSON data
            Map<String, Object> dataMap = (Map<String, Object>) JSON.deserializeUntyped(scriptData);
            
            // Extract values from the parsed data  
            String caseId = (String) dataMap.get('caseId');
            String caseNumber = (String) dataMap.get('caseNumber');
            String productType = (String) dataMap.get('productType');
            String scriptType = (String) dataMap.get('scriptType');
            String scriptId = (String) dataMap.get('scriptid');

            // Extract survey answers and script answers
            List<Object> surveyAnswers = (List<Object>) dataMap.get('surveyAnswers');
            List<Object> scriptAnswers = (List<Object>) dataMap.get('scriptAnswers');
            
            // Validate required fields
            if (String.isBlank(caseId) || String.isBlank(productType) || String.isBlank(scriptId)) {
                throw new AuraHandledException('Required fields are missing: caseId, productType, or scriptId');
            }
            
            // Step 1: Insert MSD_CORE_PQC_Case_Script__c record
            MSD_CORE_PQC_Case_Script__c caseScript = new MSD_CORE_PQC_Case_Script__c();
            caseScript.MSD_CORE_PQC_Case__c = caseId;
            caseScript.MSD_CORE_PQC_Product_Type_Selected__c = productType;
            caseScript.MSD_CORE_PQC_Script_Template__c = scriptId;
            
            insert caseScript;
            String caseScriptId = caseScript.Id;
            System.debug('Inserted Case Script ID: ' + caseScriptId);
            
            // Step 2: Prepare list for MSD_CORE_PQC_Script_Answers__c records
            List<MSD_CORE_PQC_Script_Answers__c> scriptAnswersList = new List<MSD_CORE_PQC_Script_Answers__c>();
            
            String formattedContent = 'Script Type: ' + scriptType.toUpperCase() + '\n\n';
            formattedContent += 'Product Type: ' + productType + '\n\n';

            // Step 3: Process survey answers (Onboarding Questions)
            if (surveyAnswers != null && !surveyAnswers.isEmpty()) {
                formattedContent += '*** ONBOARDING QUESTIONS ***\n\n';
                
                for (Object surveyAnswerObj : surveyAnswers) {
                    Map<String, Object> surveyAnswer = (Map<String, Object>) surveyAnswerObj;
                    String questionText = (String) surveyAnswer.get('questionText');
                    String responseValue = (String) surveyAnswer.get('response');
                    Integer questionId = (Integer) surveyAnswer.get('questionId');
                    String questionKey = (String) surveyAnswer.get('questionKey');
                    
                    if (String.isNotBlank(questionText)) {
                        // Add to formatted content
                        formattedContent += questionId +'. ' + questionText + '\n';
                        formattedContent += (String.isNotBlank(responseValue) ? responseValue : 'No response') + '\n\n';

                        MSD_CORE_PQC_Script_Answers__c scriptSurveyAnswer = new MSD_CORE_PQC_Script_Answers__c();
                        scriptSurveyAnswer.MSD_CORE_PQC_Case_Script__c = caseScript.Id;
                        scriptSurveyAnswer.MSD_CORE_PQC_Question_Text__c = questionText;
                        scriptSurveyAnswer.MSD_CORE_PQC_Type__c = 'Onboarding Questions';
                        scriptSurveyAnswer.MSD_CORE_PQC_Onboarding_Question_Key__c = questionKey;
                        scriptSurveyAnswer.MSD_CORE_PQC_Answer__c = responseValue;

                        scriptAnswersList.add(scriptSurveyAnswer);
                    }
                }
            }
            
            // Step 4: Process script answers (Script) - Handle nested structure
            if (scriptAnswers != null && !scriptAnswers.isEmpty()) { 
                boolean hasAnyAnsweredQuestions = false;
                String scriptQuestionsContent = '';

                // Iterate through each questions directly        
                for (Object questionObj : scriptAnswers) {
                    Map<String, Object> question = (Map<String, Object>) questionObj;

                    String questionText = (String) question.get('questionText');
                    String answerValue = (String) question.get('answer');

                    if (String.isNotBlank(questionText) && String.isNotBlank(answerValue)) {
                        hasAnyAnsweredQuestions = true;

                            String questionId = (String) question.get('questionId');
                            String questionKey = (String) question.get('questionKey');
                            String category = (String) question.get('category');
                            Integer questionNumber = (Integer) question.get('questionNumber');
                            
                            // Add to formatted content
                            String questionNumberStr = questionNumber != null ? questionNumber + '. ' : '';
                            scriptQuestionsContent  += questionNumberStr + questionText + '\n';
                            scriptQuestionsContent  += answerValue + '\n\n';

                            MSD_CORE_PQC_Script_Answers__c scriptAnswer = new MSD_CORE_PQC_Script_Answers__c();
                            scriptAnswer.MSD_CORE_PQC_Case_Script__c = caseScript.Id;
                            scriptAnswer.MSD_CORE_PQC_Question_Text__c = questionText;
                            scriptAnswer.MSD_CORE_PQC_Type__c = 'Script';
                            scriptAnswer.MSD_CORE_PQC_Script_Question_Key__c = questionKey;
                            scriptAnswer.MSD_CORE_PQC_Answer__c = answerValue;
                            scriptAnswer.MSD_CORE_PQC_Script_Section_Header__c = category;
                            scriptAnswer.MSD_CORE_PQC_Script_Question_Number__c = questionNumber;

                            scriptAnswersList.add(scriptAnswer);
                    }
                }
                
                // Only add the header and content if there are answered questions
                if (hasAnyAnsweredQuestions) {
                    formattedContent += '*** SCRIPT QUESTIONS ***\n\n';
                    formattedContent += scriptQuestionsContent;
                }
            }

            // Step 5: Insert all script answers records
            if (!scriptAnswersList.isEmpty()) {
                insert scriptAnswersList;
                System.debug('Inserted ' + scriptAnswersList.size() + ' script answer records');
            }

            // Step 6: Create and insert MSD_CORE_Note__c record
            MSD_CORE_Note__c noteRecord = new MSD_CORE_Note__c();
            noteRecord.MSD_CORE_Case__c = caseId;
            noteRecord.MSD_CORE_Note__c = formattedContent;

            if (caseId != null && String.isNotBlank(formattedContent)) {
                insert noteRecord;
            }

            String jobId = null;
            String jobStatus = null;
            if (!scriptAnswersList.isEmpty()) {
                // Get the inserted record IDs
                List<Id> answerIds = new List<Id>();
                for (MSD_CORE_PQC_Script_Answers__c answer : scriptAnswersList) {
                    answerIds.add(answer.Id);
                }
                
                // Create PDF generation parameters
                Map<String, Object> pdfParams = new Map<String, Object>{
                    'caseId' => caseId,
                    'scriptId' => scriptId,
                    'productType' => productType,
                    'scriptType' => scriptType,
                    'caseNumber' => caseNumber,
                    'caseScriptId' => caseScriptId,
                    'answerIds' => answerIds
                };
                
                // Enqueue the PDF generation job

                // System.enqueueJob(new MSD_CORE_PQC_PDFGenerationQueueable(pdfParams));

                MSD_CORE_PQC_PDFGenerationQueueable queueable = new MSD_CORE_PQC_PDFGenerationQueueable(pdfParams);
                jobId = System.enqueueJob(queueable);
                System.debug('Enqueued PDF Generation Job with ID: ' + jobId);
                
                List<AsyncApexJob> jobs = [SELECT Id, JobType, ApexClass.Name, Status FROM AsyncApexJob WHERE JobType = 'Queueable' AND ApexClass.Name = 'MSD_CORE_PQC_PDFGenerationQueueable' AND Id = :jobId LIMIT 1];
                    if (!jobs.isEmpty()) {
                        AsyncApexJob job = jobs[0];
                        jobStatus = job.Status;
                    }

            }   

            // Return both caseScriptId and jobId
            Map<String, Object> result = new Map<String, Object>{
                'caseScriptId' => caseScriptId,
                'jobId' => jobId,
                'jobStatus' => jobStatus
            };
        
            return result;
            // return caseScriptId;
            
        } catch (Exception e) {
            throw new AuraHandledException('Error processing script submission: ' + e.getMessage());
        }
    }
}