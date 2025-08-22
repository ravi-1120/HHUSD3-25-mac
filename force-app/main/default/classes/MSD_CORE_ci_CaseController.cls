public without sharing class MSD_CORE_ci_CaseController {

    private static final String RECORD_TYPE_DEV_NAME_PARENT = 'Interaction_MVN';
    private static final String RECORD_TYPE_DEV_NAME_CHILD = 'Request_MVN';
    private static final String S_OBJECT_TYPE_CASE = 'Case';
    private static final String CASE_ORIGIN = 'Web/Portal';
    private static final String CASE_TYPE = 'Request';
    private static final String CONTACT_RELATED_TO = 'Request';
    private static final String NOT_APPLICABLE = 'Not Applicable';
    private static final String CLASS_NAME = 'MSD_CORE_RequestCaseController';

    public class CaseResponse {
        @AuraEnabled
        public Boolean isSuccess;
        @AuraEnabled
        public String errorMessage;
        @AuraEnabled
        public String caseId;
        @AuraEnabled
        public String caseNumber;

        public CaseResponse(Boolean isSuccess, String caseId, String caseNumber) {
            this.isSuccess = isSuccess;
            this.caseId = caseId;
            this.caseNumber = caseNumber;
        }

        public CaseResponse(Boolean isSuccess, String errorMessage) {
            this.isSuccess = isSuccess;
            this.errorMessage = errorMessage;
        }
    }

    public class FileData {
        public Blob fileBlob;
        public String fileName;
        public String size;
    }

    @AuraEnabled
    public static CaseResponse createRequestCase(Map<String, Object> caseDetails) {
        Savepoint sp = Database.setSavepoint();
        
        try {
            System.debug('Processing request case details for interaction case creation.');
            String userChoice = 'Employee';
            Id parentId = createInteractionCase(caseDetails, userChoice);
            System.debug('Interaction case created with Id: ' + parentId);
            Case childCase = new Case();
            childCase.Origin = CASE_ORIGIN;
            childCase.ParentId = parentId;
            childCase.Type = CASE_TYPE;
            childCase.MSD_CORE_Source__c = getSourceId('Competitive Information Portal');
            childCase.Customer_Type_MVN__c = 'EMPLOYEE';
            Map<Object, Object> stage1Details = (Map<Object, Object>) caseDetails.get('stage1');
            childCase.RecordTypeId = getRecordTypeId(RECORD_TYPE_DEV_NAME_CHILD, S_OBJECT_TYPE_CASE);
            childCase = setupCaseDetails(childCase, caseDetails);
            System.debug('Final child case details: ' + childCase);
            insert childCase;
            System.debug('Child case inserted with Id: ' + childCase.Id);
            String caseNumber = 'NA';
            List<Case> caseList = [SELECT CaseNumber FROM Case WHERE Id = :childCase.Id];
            if (caseList.size() > 0) {
                caseNumber = caseList[0].CaseNumber;
            }
            //Feedback FBK Regarding Field First Support Line (M)
            //Feedback FBK Competitive Intelligence CI (M)
            KnowledgeArticleToCase(childCase.Id, 'Competitive Information CI Feedback (M)');

            Map<Object, Object> stage3Details = (Map<Object, Object>) caseDetails.get('stage3');
            List<Object> uploadedFiles = (List<Object>) stage3Details.get('uploadedFiles');
            if (uploadedFiles != null && !uploadedFiles.isEmpty()) {
                uploadAttachments(childCase.Id, uploadedFiles);
            }

            System.debug('Creating CaseResponse with success.');
            return new CaseResponse(true, childCase.Id, caseNumber);
        } catch (Exception ex) {
            Database.rollback(sp);
            System.debug('Exception in createRequestCase: ' + ex);
            AMOExceptionHandler.logException(ex, CLASS_NAME, 'createRequestCase', null, 'Error');
            System.debug(LoggingLevel.ERROR, 'createRequestCase - Exception: ' + ex.getMessage());
            sendErrorEmail(ex.getTypeName() + ' - ' + ex.getMessage());
            return new CaseResponse(false, 'Error: ' + ex.getTypeName() + ' - ' + ex.getMessage());
        } finally {
            System.debug('Exiting createRequestCase');
        }
    }

public static Case setupCaseDetails(Case cs, Map<String, Object> caseDetails) {
    Map<Object, Object> stage1Details = (Map<Object, Object>) caseDetails.get('stage1');
    Map<Object, Object> stage2Details = (Map<Object, Object>) caseDetails.get('stage2');
    Map<Object, Object> stage3Details = (Map<Object, Object>) caseDetails.get('stage3');
    Map<Object, Object> stage4Details = (Map<Object, Object>) caseDetails.get('stage4');
    Map<Object, Object> EmpDetails = (Map<Object, Object>) caseDetails.get('employeeDetails');
    
    // Handle Product Information
    if (stage2Details.containsKey('ProductId') && String.isNotBlank((String) stage2Details.get('ProductId'))) {
        String productId = (String) stage2Details.get('ProductId');
        if (productId == 'OTHER COMPANY PRODUCT') {
            List<Product_vod__c> otherProducts = [SELECT Id, Name, Product_Type_vod__c 
                                                  FROM Product_vod__c 
                                                  WHERE Product_Type_vod__c = 'OTHER' 
                                                  AND Name = 'OTHER COMPANY\'S PRODUCT' LIMIT 1];
            if (!otherProducts.isEmpty()) {
                cs.Product_MVN__c = otherProducts[0].Id;
            } else {
                System.debug('No product found with type OTHER and name OTHER COMPANY\'S PRODUCT.');
            }
        } else {
            cs.Product_MVN__c = productId;
        }
    } else {
        System.debug('ProductId is missing or blank.');
    }

    if (stage2Details.containsKey('ProductCatalogId') && String.isNotBlank((String) stage2Details.get('ProductCatalogId'))) {
        cs.MSD_CORE_Product_Indication__c = (String) stage2Details.get('ProductCatalogId');
    } else {
        System.debug('ProductCatalogId is missing or blank.');
    }

    // Handle details with multiple stages
    String details = '';

    // Stage 2: Product & Competitive Source
    String competitiveSource = stage2Details.containsKey('CompetitiveSource') && String.isNotBlank((String) stage2Details.get('CompetitiveSource'))
        ? Label.MSD_CORE_ci_OrgCompe  + ' ' +  (String) stage2Details.get('CompetitiveSource') + '\n'
        : '';
    // Stage 3: Type of Information Received
    String summary = stage3Details.containsKey('summary') && String.isNotBlank((String) stage3Details.get('summary'))
        ? Label.MSD_CORE_ci_sumCompInfo  + ' ' +  (String) stage3Details.get('summary') + '\n'
        : ''; 
    String typeOfInformation = stage3Details.containsKey('typeOfInformation') && String.isNotBlank((String) stage3Details.get('typeOfInformation'))
        ? Label.MSD_CORE_typeofInfo  + ' ' +  (String) stage3Details.get('typeOfInformation') + '\n'
        : '';

    // Add Stage 2 and Stage 3 sections to details
    details += '\n Competitive Information reported via CI Portal. \n';
    details += '\n--------------------------Competitive Information Source------------------------\n' + competitiveSource;
        if(competitiveSource!=null ||competitiveSource.equals('Other') ){
        String OtherDetails = stage2Details.containsKey('OtherDetails') && String.isNotBlank((String) stage2Details.get('OtherDetails'))
           ? Label.MSD_CORE_ci_OthDetails  + ' ' +  (String) stage2Details.get('OtherDetails') + '\n'
           : '';
        details += OtherDetails;
    }
    
    details += '\n--------------------------Type of Information Received--------------------------\n' + summary + typeOfInformation;

    // Handle typeOfInformation specific sections
    String typeofInfo = (String) stage3Details.get('typeOfInformation');
    
    if (typeofInfo != null && typeofInfo.equals('Verbal')) {
String infoTiming = stage3Details.containsKey('InfoTiming') && String.isNotBlank((String) stage3Details.get('InfoTiming'))
    ? Label.MSD_CORE_ci_hearinfo + ' ' + (String) stage3Details.get('InfoTiming') + '\n'
    : '';
        String mainMessage = stage3Details.containsKey('MainMessage') && String.isNotBlank((String) stage3Details.get('MainMessage'))
            ? Label.MSD_CORE_ci_mainmessage  + ' ' +  (String) stage3Details.get('MainMessage') + '\n'
            : '';
        details += infoTiming + mainMessage;
    }
    if (typeofInfo != null && typeofInfo.equals('Salesforce Activity')) {
        String employeeCount = stage3Details.containsKey('EmployeeCount') && String.isNotBlank((String) stage3Details.get('EmployeeCount'))
            ? Label.MSD_CORE_ci_EmployeeCount + ' ' +  (String) stage3Details.get('EmployeeCount') + '\n'
            : '';
        String region = stage3Details.containsKey('Region') && String.isNotBlank((String) stage3Details.get('Region'))
            ? Label.MSD_CORE_ci_region  + ' ' +  (String) stage3Details.get('Region') + '\n'
            : '';
        details += employeeCount + region;
    }
    if (typeofInfo != null && typeofInfo.equals('Educational Program')) {
        String programTiming = stage3Details.containsKey('ProgramTiming') && String.isNotBlank((String) stage3Details.get('ProgramTiming'))
            ? Label.MSD_CORE_ci_ProgramTiming + (String) stage3Details.get('ProgramTiming') + '\n'
            : '';
        String programSponsor = stage3Details.containsKey('ProgramSponsor') && String.isNotBlank((String) stage3Details.get('ProgramSponsor'))
            ? Label.MSD_CORE_ci_ProgramSponsor  + ' ' +  (String) stage3Details.get('ProgramSponsor') + '\n'
            : '';
        String companyName = stage3Details.containsKey('CompanyName') && String.isNotBlank((String) stage3Details.get('CompanyName'))
            ? Label.MSD_CORE_ci_CompanyName  + ' ' +  (String) stage3Details.get('CompanyName') + '\n'
            : '';
        String programAttendees = stage3Details.containsKey('ProgramAttendees') && String.isNotBlank((String) stage3Details.get('ProgramAttendees'))
            ? Label.MSD_CORE_ci_ProgramAttendees  + ' ' +  (String) stage3Details.get('ProgramAttendees') + '\n'
            : '';
        String programTopic = stage3Details.containsKey('ProgramTopic') && String.isNotBlank((String) stage3Details.get('ProgramTopic'))
            ? Label.MSD_CORE_ci_ProgramTopic  + ' ' +  (String) stage3Details.get('ProgramTopic') + '\n'
            : '';
        details += programTiming + programSponsor + companyName + programAttendees + programTopic;
    }
    if (typeofInfo != null && typeofInfo.equals('Other')) {
        String otherInfo = stage3Details.containsKey('OtherInfo') && String.isNotBlank((String) stage3Details.get('OtherInfo'))
            ? Label.MSD_CORE_ci_OtherInfo  + ' ' +  (String) stage3Details.get('OtherInfo') + '\n'
            : '';
        details += otherInfo;
    }
    if (typeofInfo != null && typeofInfo.equals('Detail piece/Aid/Document/Email')) {
        String itemTiming = stage3Details.containsKey('ItemTiming') && String.isNotBlank((String) stage3Details.get('ItemTiming'))
            ? Label.MSD_CORE_ci_ItemTiming  + ' ' +  (String) stage3Details.get('ItemTiming') + '\n'
            : '';
        String vmainMessage = stage3Details.containsKey('VmainMessage') && String.isNotBlank((String) stage3Details.get('VmainMessage'))
            ? Label.MSD_CORE_ci_VmainMessage  + ' ' +  (String) stage3Details.get('VmainMessage') + '\n'
            : '';
        String permissionGranted = stage3Details.containsKey('VpermissionGranted') && String.isNotBlank((String) stage3Details.get('VpermissionGranted'))
            ? Label.MSD_CORE_ci_VpermissionGranted  + ' ' +  (String) stage3Details.get('VpermissionGranted') + '\n'
            : '';
        String vpermissionGranted = (String) stage3Details.get('VpermissionGranted');
        if (vpermissionGranted != null && vpermissionGranted.equals('Yes')) {
            String whoGavePermission = stage3Details.containsKey('WhoGavePermission') && String.isNotBlank((String) stage3Details.get('WhoGavePermission'))
                ? Label.MSD_CORE_ci_WhoGavePermission  + ' ' +  (String) stage3Details.get('WhoGavePermission') + '\n'
                : '';
            String roleOfPermissionGiver = stage3Details.containsKey('RoleOfPermissionGiver') && String.isNotBlank((String) stage3Details.get('RoleOfPermissionGiver'))
                ? Label.MSD_CORE_ci_RoleOfPermissionGiver  + ' ' +  (String) stage3Details.get('RoleOfPermissionGiver') + '\n'
                : '';
            String titleOfItem = stage3Details.containsKey('titleOfItem') && String.isNotBlank((String) stage3Details.get('titleOfItem'))
                ? Label.MSD_CORE_ci_titleOfItem  + ' ' +  (String) stage3Details.get('titleOfItem') + '\n'
                : '';
             
            details += whoGavePermission + roleOfPermissionGiver + titleOfItem ;
            
        }
        String uploadFile = stage3Details.containsKey('uploadFile') && String.isNotBlank((String) stage3Details.get('uploadFile'))
                 ? Label.MSD_CORE_ci_uploadFile  + ' ' +  (String) stage3Details.get('uploadFile') + '\n'
                 : '';
        details += itemTiming + vmainMessage + uploadFile + permissionGranted;
        if(uploadFile != null || uploadFile.equals('Yes')){
                 String otherSendOptions = stage3Details.containsKey('otherSendOptions') && String.isNotBlank((String) stage3Details.get('otherSendOptions'))
                    ? Label.MSD_CORE_ci_otherSendOptions  + ' ' +  (String) stage3Details.get('otherSendOptions') + '\n'
                    : '';  
                 details += otherSendOptions;
            }
    }

    if (typeofInfo != null && typeofInfo.equals('Vaccines/Pricing/Contracts')) {
        String vaccineCompetitor = stage3Details.containsKey('VaccineCompetitor') && String.isNotBlank((String) stage3Details.get('VaccineCompetitor'))
            ? Label.MSD_CORE_ci_VaccineCompetitor  + ' ' +  (String) stage3Details.get('VaccineCompetitor') + '\n'
            : '';
        String vaccineCustomer = stage3Details.containsKey('VaccineCustomer') && String.isNotBlank((String) stage3Details.get('VaccineCustomer'))
            ? Label.MSD_CORE_ci_VaccineCustomer  + ' ' +  (String) stage3Details.get('VaccineCustomer') + '\n'
            : '';
        String VaccineInfo = stage3Details.containsKey('VaccineInfo') && String.isNotBlank((String) stage3Details.get('VaccineInfo'))
            ? Label.MSD_CORE_ci_VaccineInfo  + ' ' +  (String) stage3Details.get('VaccineInfo') + '\n'
            : '';
        String mainMessage = stage3Details.containsKey('mainMessage') && String.isNotBlank((String) stage3Details.get('mainMessage'))
            ? Label.MSD_CORE_ci_VacmainMessage  + ' ' +  (String) stage3Details.get('mainMessage') + '\n'
            : '';
        String permissionGranted = stage3Details.containsKey('VpermissionGranted') && String.isNotBlank((String) stage3Details.get('VpermissionGranted'))
            ? Label.MSD_CORE_ci_VpermissionGranted  + ' ' +  (String) stage3Details.get('VpermissionGranted') + '\n'
            : '';
        String uploadFile = stage3Details.containsKey('uploadFile') && String.isNotBlank((String) stage3Details.get('uploadFile'))
                 ? Label.MSD_CORE_ci_uploadFile + ' ' +(String) stage3Details.get('uploadFile') + '\n'
                 : '';
        details += vaccineCompetitor + vaccineCustomer + VaccineInfo + mainMessage + permissionGranted + uploadFile; 
        String vpermissionGranted = (String) stage3Details.get('VpermissionGranted');
        if (vpermissionGranted != null && vpermissionGranted.equals('Yes')) {
            String whoGavePermission = stage3Details.containsKey('WhoGavePermission') && String.isNotBlank((String) stage3Details.get('WhoGavePermission'))
                ? Label.MSD_CORE_ci_WhoGavePermission  + ' ' +  (String) stage3Details.get('WhoGavePermission') + '\n'
                : '';
            String roleOfPermissionGiver = stage3Details.containsKey('RoleOfPermissionGiver') && String.isNotBlank((String) stage3Details.get('RoleOfPermissionGiver'))
                ? Label.MSD_CORE_ci_RoleOfPermissionGiver  + ' ' +  (String) stage3Details.get('RoleOfPermissionGiver') + '\n'
                : '';
            String titleOfItem = stage3Details.containsKey('titleOfItem') && String.isNotBlank((String) stage3Details.get('titleOfItem'))
                ? Label.MSD_CORE_ci_titleOfItem  + ' ' +  (String) stage3Details.get('titleOfItem') + '\n'
                : '';
             
             details +=  whoGavePermission + roleOfPermissionGiver + titleOfItem;
             
        }
        if(uploadFile != null || uploadFile.equals('Yes')){
                 String otherSendOptions = stage3Details.containsKey('otherSendOptions') && String.isNotBlank((String) stage3Details.get('otherSendOptions'))
                    ? Label.MSD_CORE_ci_otherSendOptions + ' ' + (String) stage3Details.get('otherSendOptions') + '\n'
                    : '';  
                 details += otherSendOptions;
        }
    }
    /*String VpermissionGranted = (String)stage3Details.get('VpermissionGranted');
    if(VpermissionGranted != null || VpermissionGranted.equals('Yes')){
         String uploadFile = stage3Details.containsKey('uploadFile') && String.isNotBlank((String) stage3Details.get('uploadFile'))
            ? 'Are you in possession or have a copy of the Competitive information? : ' + (String) stage3Details.get('uploadFile') + '\n'
            : '';
         details += uploadFile;
    if(uploadFile != null || uploadFile.equals('Yes')){
            String otherSendOptions = stage3Details.containsKey('otherSendOptions') && String.isNotBlank((String) stage3Details.get('otherSendOptions'))
            ? 'Other option to send document below : ' + (String) stage3Details.get('otherSendOptions') + '\n'
            : '';  
         details += otherSendOptions;
       }
    }*/

    // Stage 4: Adverse Event Check
    String adverse = stage4Details.containsKey('adverse') && String.isNotBlank((String) stage4Details.get('adverse'))
        ? Label.MSD_CORE_ci_adverse  + ' ' +  (String) stage4Details.get('adverse') + '\n'
        : '';
    details += '\n--------------------------Adverse Event Check--------------------------\n' + adverse;

   // Stage 1: Representative Information Check
    // String repManagerFName = stage1Details.containsKey('RepManagerFName') && String.isNotBlank((String) stage1Details.get('RepManagerFName'))
    //     ? Label.MSD_CORE_manFirstName  + '' +  (String) stage1Details.get('RepManagerFName') + '\n'
    //     : '';        
    // String repManagerLName = stage1Details.containsKey('RepManagerLName') && String.isNotBlank((String) stage1Details.get('RepManagerLName'))
    //     ? Label.ManLastName   + '' +  (String) stage1Details.get('RepManagerLName') + '\n'
    //     : '';
    // details += '\n--------------------------Representative Information--------------------------\n' + repManagerFName + repManagerLName;

    cs.Details_MVN__c = details;
    cs.Type = 'Non-Medical Product Information';
    cs.Category_MVN__c = 'Feedback';
    cs.AccountId = (String) EmpDetails.get('EmployeeId');
    //cs.Referred_By_MVN__c = (String) EmpDetails.get('EmployeeId');   
    cs.Customer_Type_MVN__c = 'EMPLOYEE';
    cs.Description = 'Request case created for an employee from the portal.';  
    return cs;
}

public static void KnowledgeArticleToCase(Id caseId, String articleTitle) {
    try {
        // Query for the knowledge article by its title
        Case_Document_MVN__c knowledgeArticle = [
            SELECT Id, Document_ID_MVN__c, Document_Title_MVN__c 
            FROM Case_Document_MVN__c 
            WHERE Document_Title_MVN__c = :articleTitle 
            LIMIT 1
        ];

        if (knowledgeArticle != null) {
            // Create a new Case_Document_MVN__c record to link the article to the case
            Case_Document_MVN__c caseDocument = new Case_Document_MVN__c();
            caseDocument.Case_MVN__c = caseId;
            caseDocument.Document_ID_MVN__c = knowledgeArticle.Document_ID_MVN__c;
            caseDocument.Document_Title_MVN__c = knowledgeArticle.Document_Title_MVN__c;

            // Insert the link between the case and the article
            insert caseDocument;

            System.debug('Knowledge article attached successfully to case: ' + caseId);
        } else {
            System.debug('No article found with the title: ' + articleTitle);
        }
    } catch (Exception ex) {
        System.debug('Error attaching article to case: ' + ex.getMessage());
        throw new AuraHandledException('Error attaching article: ' + ex.getMessage());
    }
}

    public static Id createInteractionCase(Map<String, Object> caseDetails, String userChoice) {
        try {
            Id recId = getRecordTypeId(RECORD_TYPE_DEV_NAME_PARENT, S_OBJECT_TYPE_CASE);
            Case interactionCase = new Case();
            Map<Object, Object> stage1Details = (Map<Object, Object>) caseDetails.get('stage1');
            Map<Object, Object> EmpDetails = (Map<Object, Object>) caseDetails.get('employeeDetails');
            //interactionCase.Referred_By_MVN__c = (String)EmpDetails.get('EmployeeId');
            interactionCase.RecordTypeId = recId;
            interactionCase.Origin = CASE_ORIGIN;
            interactionCase.MSD_CORE_Referred_By_Customer_Type__c = 'EMPLOYEE';
            interactionCase.Customer_Type_MVN__c = userChoice;
            interactionCase.AccountId = (String) EmpDetails.get('EmployeeId');
            interactionCase.MSD_CORE_Source__c = getSourceId('Competitive Information Portal');
            //interactionCase.MSD_CORE_Source__c = getSourceId('Request Self Service Portal');           
            insert interactionCase;
            System.debug('Exiting createInteractionCase with Id: ' + interactionCase.Id);
            return interactionCase.Id;
        } catch (Exception ex) {
            System.debug(LoggingLevel.ERROR, 'createInteractionCase - Exception: ' + ex.getMessage());
            AMOExceptionHandler.logException(ex, CLASS_NAME, 'createInteractionCase', null, 'Error');
            return null;
        }
    }

public static List<FileData> uploadAttachments(Id childCaseId, List<Object> uploadedFilesObjList) {
    List<FileData> fileDataList = new List<FileData>();
    Savepoint sp = Database.setSavepoint();
    
    try {
        if (uploadedFilesObjList.isEmpty()) {
            System.debug('Error: No files provided for upload.');
            return null;
        }
        Case childCase  = [SELECT Id, MSD_CORE_Attachment_Count__c, MSD_CORE_Attachment_Size__c FROM Case WHERE Id = :childCaseId FOR UPDATE];
        Decimal attachmentCount = (childCase.MSD_CORE_Attachment_Count__c == null ? 0 : childCase.MSD_CORE_Attachment_Count__c);
        Decimal attachmentSize = (childCase.MSD_CORE_Attachment_Size__c == null ? 0 : childCase.MSD_CORE_Attachment_Size__c);

        for (Object uploadedFileObj : uploadedFilesObjList) {
            Map<Object, Object> fileDetails = (Map<Object, Object>) uploadedFileObj;
            FileData fileData = new FileData();
            fileData.fileBlob = EncodingUtil.base64Decode((String) fileDetails.get('base64'));
            fileData.fileName = (String) fileDetails.get('filename');
            fileData.size = (String) fileDetails.get('size');
            Decimal fileSize = Decimal.valueOf(fileData.size);
            attachmentCount += 1;
            attachmentSize += fileSize;
            Attachment attachment = new Attachment();
            attachment.Name = fileData.fileName;
            attachment.Body = fileData.fileBlob;
            attachment.ParentId = childCase.Id;

            insert attachment;
            fileDataList.add(fileData);
        }
        childCase.MSD_CORE_Attachment_Count__c = attachmentCount;
        childCase.MSD_CORE_Attachment_Size__c = attachmentSize;
        update childCase;

        System.debug('Child case updated successfully with new attachment count and size.');
    } catch (Exception ex) {
        Database.rollback(sp);
        System.debug('Error during file upload: ' + ex.getMessage());
        AMOExceptionHandler.logException(ex, CLASS_NAME, 'uploadAttachments', null, 'Error');
        return null;
    }

    return fileDataList;
}


    @AuraEnabled(cacheable=true)
    public static String getRecordTypeId(String devName, String sObjectType) {
        List<RecordType> recordTypes = [SELECT Id FROM RecordType WHERE DeveloperName = :devName AND SObjectType = :sObjectType LIMIT 1];
        if (recordTypes.size() > 0) {
            return recordTypes[0].Id;
        }
        return null;
    }

    public static Id getSourceId(String sourceName) {
        List<MSD_CORE_Source__c> sources = [SELECT Id FROM MSD_CORE_Source__c WHERE Name = :sourceName LIMIT 1];
        if (sources.size() > 0) {
            return sources[0].Id;
        }
        return null;
    }

    public static void sendErrorEmail(String errorMessage) {
        try {
            OrgWideEmailAddress owea = [SELECT Id FROM OrgWideEmailAddress WHERE DisplayName = 'Request Self-Service Portal' LIMIT 1];
            MSD_CORE_ae_PortalSetting__mdt setting = [SELECT Support_Email__c FROM MSD_CORE_ae_PortalSetting__mdt LIMIT 1];

            if (owea == null || setting == null || String.isEmpty(setting.Support_Email__c)) {
                system.debug('Org Wide Address or Portal Setting Missing');
                return;
            }

            List<String> emailAddresses = setting.Support_Email__c.split(';');
            String emailBody = 'Hello,\n\nThere was a failure in creating a request case through the Request Self-Service Portal.\n\nError Details: '
                            + errorMessage + '\nPlease review the issue to prevent future occurrences.\n\nRegards,\nRequest Self-Service Portal Team';

            Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
            mail.setToAddresses(emailAddresses);
            mail.setSubject('Request Portal: Case Creation Failure Notification');
            mail.setPlainTextBody(emailBody);
            mail.setOrgWideEmailAddressId(owea.Id);
            mail.setSaveAsActivity(false);

            Messaging.SendEmailResult[] results = Messaging.sendEmail(new Messaging.SingleEmailMessage[] { mail });
            if (results.size() > 0 && !results[0].isSuccess() && results[0].getErrors().size() > 0) {
                System.debug('Email sending error: ' + results[0].getErrors()[0].getMessage());
            }
        } catch (Exception ex) {
            AMOExceptionHandler.logException(ex, CLASS_NAME, 'sendErrorEmail', null, 'Error');
        }
    }
}