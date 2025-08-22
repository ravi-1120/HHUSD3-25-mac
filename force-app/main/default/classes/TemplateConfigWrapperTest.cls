@isTest
private class TemplateConfigWrapperTest {
    
    @testSetup  
    static void setupTestData() {
        // Create Language Mapper
        MSD_CORE_HEQ_Template_Language_Mapper__c languageMapper = new MSD_CORE_HEQ_Template_Language_Mapper__c(
            Name = 'Test Language Mapper',
            MSD_CORE_HEQ_Languages_Supported__c = 'English;Spanish'
        );
        insert languageMapper;
        
        // Create Template File Metadata
        MSD_CORE_HEQ_Template_File_Metadata__c templateMetadata = new MSD_CORE_HEQ_Template_File_Metadata__c(
            Name = 'Test Template',
            MSD_CORE_Job_Code__c = 'TEST001',
            MSD_CORE_User_Id__c = '12345',
            MSD_CORE_HEQ_Template_Language__c = 'English',
            MSD_CORE_Status__c = 'Draft',
            MSD_CORE_Thumbnail_URL__c = 'http://test.com/thumbnail.jpg',
            MSD_CORE_Template_Author_Name__c = 'Test Author',
            MSD_CORE_Template_Approver__c = 'Test Approver',
            Template_Approved_Date__c = String.valueOf(Date.today()),
            MSD_CORE_HEQ_Template_Language_Mapper__c = languageMapper.Id,
            MSD_CORE_HEQ_Template_Type__c = 'Picklist'
        );
        insert templateMetadata;
        
        // Create Template File Sections
        MSD_CORE_HEQ_Template_File_Section__c section = new MSD_CORE_HEQ_Template_File_Section__c(
            MSD_CORE_HEQ_Template_File_Metadata__c = templateMetadata.Id,
            MSD_CORE_HEQ_Type__c = 'Text',
            MSD_CORE_HEQ_X_Coordinate__c = '10.5',
            MSD_CORE_HEQ_Y_Coordinate__c = '20.5',
            MSD_CORE_HEQ_Element_Name__c = 'Test Element',
            MSD_COR_HEQ_Element_URL__c = 'http://test.com/element',
            MSD_CORE_HEQ_Width__c = '100.0',
            MSD_CORE_HEQ_Height__c = '50.0',
            MSD_CORE_Page_Number__c = '1',
            MSD_CORE_HEQ_Text_Placeholder__c = 'Test Placeholde {med_legal_code} Test {customization_id}'
        );
        insert section;
        
        // Create Template File Mapping
        MSD_CORE_HEQ_Template_File_Mapping__c mapping = new MSD_CORE_HEQ_Template_File_Mapping__c(
            MSD_CORE_HEQ_Template_File_Section__c = section.Id,
            MSD_CORE_HEQ_Zone_Id__c = 'ZONE001',
            MSD_CORE_Module_Configuration_Id__c = 'CONFIG001',
            MSD_CORE_HEQ_Module_Name__c = 'Test Module'
        );
        insert mapping;
        
        // Create Template Module Config
        MSD_CORE_HEQ_Template_Module_Config__c moduleConfig = new MSD_CORE_HEQ_Template_Module_Config__c(
            MSD_CORE_Template_File_Metadata__c = templateMetadata.Id,
            MSD_CORE_Label__c = 'Test Config',
            MSD_CORE_Type__c = 'Text'
        );
        insert moduleConfig;
        
        // Create Template Module Options
        MSD_CORE_HEQ_Template_Module_Options__c moduleOption = new MSD_CORE_HEQ_Template_Module_Options__c(
            MSD_CORE_Label__c = 'Test Option',
            MSD_CORE_Checked__c = true,
            MSD_CORE_Thumbnail__c = 'http://test.com/thumbnail.jpg',
            MSD_CORE_Template_Module_Configuration__c = moduleConfig.id
        );
        insert moduleOption;
    }
      
    @isTest
    static void testCreateListOfLanguageWrapper() {
        List<MSD_CORE_HEQ_Template_File_Metadata__c> templateMetadataList = [
            SELECT Id, Name, MSD_CORE_HEQ_Template_Language__c, 
            MSD_CORE_HEQ_Template_Language_Mapper__c,
            MSD_CORE_HEQ_Template_Language_Mapper__r.Name
            FROM MSD_CORE_HEQ_Template_File_Metadata__c
        ];
        
        Test.startTest();
        String result = TemplateConfigWrapper.createListOfLanguageWrapper(templateMetadataList);
        Test.stopTest();
    }
    
    @isTest
    static void testGetPlaceHolderTextValue() {
        MSD_CORE_HEQ_Template_File_Metadata__c templateMetadata = [
            SELECT Id 
            FROM MSD_CORE_HEQ_Template_File_Metadata__c 
            LIMIT 1
        ];
        
        Test.startTest();
        String result = TemplateConfigWrapper.getPlaceHolderTextValue('Test {{PLACEHOLDER}}', templateMetadata.Id);
        Test.stopTest();
    }
    
    
    @isTest
    static void testCreateWrapperMethod() {
        MSD_CORE_HEQ_Template_Language_Mapper__c languageMapper = new MSD_CORE_HEQ_Template_Language_Mapper__c(
            Name = 'Test Language Mapper',
            MSD_CORE_HEQ_Languages_Supported__c = 'English;Spanish'
        );
        insert languageMapper;
        
        // Create Template File Metadata
        MSD_CORE_HEQ_Template_File_Metadata__c templateMetadata = new MSD_CORE_HEQ_Template_File_Metadata__c(
            Name = 'Test Template',
            MSD_CORE_Job_Code__c = 'TEST001',
            MSD_CORE_User_Id__c = '12345',
            MSD_CORE_HEQ_Template_Language__c = 'English',
            MSD_CORE_Status__c = 'Draft',
            MSD_CORE_Thumbnail_URL__c = 'http://test.com/thumbnail.jpg',
            MSD_CORE_Template_Author_Name__c = 'Test Author',
            MSD_CORE_Template_Approver__c = 'Test Approver',
            Template_Approved_Date__c = String.valueOf(Date.today()),
            MSD_CORE_HEQ_Template_Language_Mapper__c = languageMapper.Id,
            MSD_CORE_HEQ_Template_Type__c = 'Picklist'
        );
        insert templateMetadata;
        
        // Create Template File Metadata
        MSD_CORE_HEQ_Template_File_Metadata__c templateMetadata2 = new MSD_CORE_HEQ_Template_File_Metadata__c(
            Name = 'Test Template',
            MSD_CORE_Job_Code__c = 'TEST0012',
            MSD_CORE_User_Id__c = '123452',
            MSD_CORE_HEQ_Template_Language__c = 'Spanish',
            MSD_CORE_Status__c = 'Draft',
            MSD_CORE_Thumbnail_URL__c = 'http://test.com/thumbnail.jpg',
            MSD_CORE_Template_Author_Name__c = 'Test Author',
            MSD_CORE_Template_Approver__c = 'Test Approver',
            Template_Approved_Date__c = String.valueOf(Date.today()),
            MSD_CORE_HEQ_Template_Type__c = 'Picklist'
        );
        insert templateMetadata2;
        
        
        
        // Create Template File Sections
        MSD_CORE_HEQ_Template_File_Section__c section = new MSD_CORE_HEQ_Template_File_Section__c(
            MSD_CORE_HEQ_Template_File_Metadata__c = templateMetadata.Id,
            MSD_CORE_HEQ_Type__c = 'Text',
            MSD_CORE_HEQ_X_Coordinate__c = '10.5',
            MSD_CORE_HEQ_Y_Coordinate__c = '20.5',
            MSD_CORE_HEQ_Element_Name__c = 'Test Element',
            MSD_COR_HEQ_Element_URL__c = 'http://test.com/element',
            MSD_CORE_HEQ_Width__c = '100.0',
            MSD_CORE_HEQ_Height__c = '50.0',
            MSD_CORE_Page_Number__c = '1',
            MSD_CORE_HEQ_Text_Placeholder__c = 'Test Placeholde {med_legal_code} Test {customization_id}'
        );
        insert section;
        
        
        
        // Create Template Module Config
        MSD_CORE_HEQ_Template_Module_Config__c moduleConfig = new MSD_CORE_HEQ_Template_Module_Config__c(
            MSD_CORE_Template_File_Metadata__c = templateMetadata.Id,
            MSD_CORE_Label__c = 'Test Config',
            MSD_CORE_Type__c = 'Text'
        );
        insert moduleConfig;

		// Create Template File Mapping
        MSD_CORE_HEQ_Template_File_Mapping__c mapping = new MSD_CORE_HEQ_Template_File_Mapping__c(
            MSD_CORE_HEQ_Template_File_Section__c = section.Id,
            MSD_CORE_HEQ_Zone_Id__c = 'ZONE001',
            MSD_CORE_Module_Configuration_Id__c = moduleConfig.Id,
            MSD_CORE_HEQ_Module_Name__c = 'Test Module'
        );
        insert mapping;		
        
        // Create Template Module Options
        MSD_CORE_HEQ_Template_Module_Options__c moduleOption = new MSD_CORE_HEQ_Template_Module_Options__c(
            MSD_CORE_Label__c = 'Test Option',
            MSD_CORE_Checked__c = true,
            MSD_CORE_Thumbnail__c = 'http://test.com/thumbnail.jpg',
            MSD_CORE_Template_Module_Configuration__c = moduleConfig.id
        );
        insert moduleOption;
        
        MSD_CORE_HEQ_Template_Module__c recModuleToBeCreated = new MSD_CORE_HEQ_Template_Module__c();
        recModuleToBeCreated.Name = 'Test Name';
        recModuleToBeCreated.MSD_CORE_HEQ_Resource_Type__c = 'Test';
        recModuleToBeCreated.MSD_CORE_HEQ_Asset_Links__c = 'Test';
        recModuleToBeCreated.MSD_CORE_Is_Deleted__c = false;
        recModuleToBeCreated.HEQ_Template_Module_Configuration__c = moduleConfig.Id;
        insert recModuleToBeCreated;
        
        List<MSD_CORE_HEQ_Template_Module_Config__c> lstTest = new List<MSD_CORE_HEQ_Template_Module_Config__c>();
        lstTest = [SELECT MSD_CORE_Template_File_Metadata__c, MSD_CORE_Label__c, MSD_CORE_HEQ_Template_Module_Config_Id__c, 
                                    MSD_CORE_Type__c, MSD_CORE_Has_Images__c, MSD_CORE_Help_Text__c, MSD_CORE_HEQ_Number_Of_Selection__c, 
                                    MSD_CORE_Validation_Error__c, Id, (SELECT Id, MSD_CORE_Checked__c, MSD_CORE_Label__c, 
                                                                       Order__c, MSD_CORE_HEQ_Option_Id__c, MSD_CORE_Thumbnail__c FROM 
                                                                       HEQ_Template_Module_Options__r WHERE MSD_CORE_Is_Deleted__c = false), (SELECT Id, MSD_CORE_HEQ_Module_Id__c, MSD_CORE_HEQ_Resource_Type__c, Name, MSD_CORE_HEQ_Asset_Links__c  FROM Template_Modules__r WHERE MSD_CORE_Is_Deleted__c = false) 
                                    FROM MSD_CORE_HEQ_Template_Module_Config__c where id =: moduleConfig.id ];
        
        
        
        
        String reqJSON = TemplateConfigWrapper.createWrapper(new List<MSD_CORE_HEQ_Template_File_Metadata__c> {templateMetadata}, new List<MSD_CORE_HEQ_Template_File_Section__c> {section}, new List<MSD_CORE_HEQ_Template_File_Mapping__c>() , lstTest);
        TemplateConfigWrapper.createListOfWrapper(new Map<Id, MSD_CORE_HEQ_Template_File_Metadata__c> {templateMetadata.Id =>templateMetadata}, new Map<String, MSD_CORE_HEQ_Template_File_Section__c>  {section.Id =>section}, new Map<String, MSD_CORE_HEQ_Template_File_Mapping__c> (), new Map<String, MSD_CORE_HEQ_Template_Module_Config__c> {lstTest[0].Id=> lstTest[0]});
        
        MSD_CORE_HEQ_Design_Metadata__c testDesign = new MSD_CORE_HEQ_Design_Metadata__c(
            MSD_CORE_Job_Code__c = 'TEST001',
            MSD_CORE_User_Id__c = 'USER123',
            Name = 'Test Design',
            MSD_CORE_Thumbnail__c = 'http://example.com/thumb.jpg',
            MSD_CORE_HEQ_Template_Type__c = 'Picklist',
            MSD_CORE_HEQ_Language__c = 'English',
            MSD_CORE_Status__c = 'IN_USE'
        ); 
        
        insert testDesign;
        
        Map<string, object> requestParamsMap = new Map<string, object>();
        requestParamsMap.put('job_code', 'TEST001');
        requestParamsMap.put('user_id', 'TEST001');
        requestParamsMap.put('template_name', 'TEST001');
        MSD_CORE_HEQ_TBTTemplateServiceHandler.createTemplate(requestParamsMap);
        
        Map<string, object> requestParamsMap1 = new Map<string, object>();
        requestParamsMap1.put('user_id', '12345');
        requestParamsMap1.put('role', '');
        MSD_CORE_HEQ_TBTTemplateServiceHandler.getListOfTemplates(requestParamsMap1);
        
        Map<string, object> requestParamsMap2 = new Map<string, object>();
        requestParamsMap2.put('template_id', templateMetadata.Id);
        MSD_CORE_HEQ_TBTTemplateServiceHandler.getTemplateById(requestParamsMap2);
        
        MSD_CORE_HEQ_TBTTemplateServiceHandler.updateTemplate(reqJSON);
        MSD_CORE_HEQ_TBTTemplateServiceHandler.cloneTemplate(templateMetadata.Id, UserInfo.getUserId());
        MSD_CORE_HEQ_TBTTemplateServiceHandler.updateTemplateResource(reqJSON);
        System.debug('$$$ '+section.Id+ ' '+reqJSON);
        MSD_CORE_HEQ_TBTTemplateServiceHandler.updateTemplateResource(reqJSON.replace('"is_dirty:"','true'));
        
        Map<string, object> requestParamsMap3 = new Map<string, object>();
        requestParamsMap3.put('template_ids', templateMetadata.Id+','+templateMetadata2.Id);
		requestParamsMap3.put('template_name', 'Test Name');
        MSD_CORE_HEQ_TBTTemplateServiceHandler.createLanguageMapper(requestParamsMap3);
        
        
        Map<string, object> requestParamsMap4 = new Map<string, object>();
        requestParamsMap4.put('master_template_id', templateMetadata.Id);
		requestParamsMap4.put('user_id', '12345');
        requestParamsMap4.put('language_selected','Spanish');
        MSD_CORE_HEQ_TBTTemplateServiceHandler.updateLangageByCustomer(requestParamsMap4);
        
        
        Map<string, object> requestParamsMap5 = new Map<string, object>();
        requestParamsMap5.put('master_template_id', templateMetadata2.Id);
		requestParamsMap5.put('user_id', '12345');
        requestParamsMap5.put('language_selected','English');
        MSD_CORE_HEQ_TBTTemplateServiceHandler.updateLangageByCustomer(requestParamsMap5);
        
        MSD_CORE_HEQ_TBTTemplateServiceHandler.getListOfLanguageMapper();
    }
}