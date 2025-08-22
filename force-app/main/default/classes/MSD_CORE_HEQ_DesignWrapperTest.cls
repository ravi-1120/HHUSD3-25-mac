@IsTest
private class MSD_CORE_HEQ_DesignWrapperTest {
     
    @IsTest
    static void testParse() { 
        // Create a sample JSON string to test parsing
        String testJson = '{' +
            '"job_code": "TEST001",' +
            '"user_id": "USER123",' +
            '"design_name": "Test Design",' +
            '"thumbnail": "http://example.com/thumb.jpg",' +
            '"design_file": [' +
                '{' +
                    '"idml": "http://example.com/design.idml",' +
                    '"indd": "http://example.com/design.indd",' +
                    '"links": ["link1", "link2"],' +
                    '"fonts": ["font1", "font2"]' +
                '}' +
            ']' +
        '}';
        
        Test.startTest();
        MSD_CORE_HEQ_DesignWrapper parsedWrapper = MSD_CORE_HEQ_DesignWrapper.parse(testJson);
        Test.stopTest();
        
        // Assertions
        System.assertEquals('TEST001', parsedWrapper.job_code, 'Job code should match');
        System.assertEquals('USER123', parsedWrapper.user_id, 'User ID should match');
        System.assertEquals('Test Design', parsedWrapper.design_name, 'Design name should match');
        System.assertEquals(1, parsedWrapper.design_file.size(), 'Should have one design file');
        System.assertEquals('http://example.com/design.idml', parsedWrapper.design_file[0].idml, 'IDML link should match');
        System.assertEquals(2, parsedWrapper.design_file[0].links.size(), 'Should have two links');
    }
    
    @IsTest
    static void testCreateWrapper() {
        // Prepare test data
        List<MSD_CORE_HEQ_Design_Metadata__c> testDesigns = new List<MSD_CORE_HEQ_Design_Metadata__c>();
        MSD_CORE_HEQ_Design_Metadata__c testDesign = new MSD_CORE_HEQ_Design_Metadata__c(
            MSD_CORE_Job_Code__c = 'TEST001',
            MSD_CORE_User_Id__c = 'USER123',
            Name = 'Test Design',
            MSD_CORE_Thumbnail__c = 'http://example.com/thumb.jpg',
            MSD_CORE_HEQ_Template_Type__c = 'Picklist',
            MSD_CORE_HEQ_Language__c = 'English',
            MSD_CORE_Status__c = 'IN_USE'
        );
        
        // Create related objects for complete test coverage
        
        
        
        List<MSD_CORE_HEQ_Design_Link__c> designLinks = new List<MSD_CORE_HEQ_Design_Link__c>{
            new MSD_CORE_HEQ_Design_Link__c(
                MSD_CORE_HEQ_Type__c = 'Link',
                MSD_CORE_HEQ_Link__c = 'http://example.com/link1'
            ),
            new MSD_CORE_HEQ_Design_Link__c(
                MSD_CORE_HEQ_Type__c = 'Font',
                MSD_CORE_HEQ_Link__c = 'http://example.com/font1'
            )
        };
        
        
        
        
        List<MSD_CORE_HEQ_Template_Module__c> templateModules = new List<MSD_CORE_HEQ_Template_Module__c>{
            new MSD_CORE_HEQ_Template_Module__c(
                Name = 'Module 1',
                MSD_CORE_HEQ_Resource_Type__c = 'Text'
            )
        };
        
        testDesigns.add(testDesign);
        insert testDesigns;
        
        List<MSD_CORE_HEQ_Design_File__c> designFiles = new List<MSD_CORE_HEQ_Design_File__c>{
            new MSD_CORE_HEQ_Design_File__c(
                MSD_CORE_HEQ_INDD_Link__c = 'http://example.com/design.indd',
                MSD_CORE_HEQ_IDML_Link__c = 'http://example.com/design.idml',
                MSD_CORE_HEQ_Design_Metadata__c = testDesigns[0].Id
            )
        };
            
        Insert designFiles;
        
        List<MSD_CORE_HEQ_Static_File__c> staticFiles = new List<MSD_CORE_HEQ_Static_File__c>{
            new MSD_CORE_HEQ_Static_File__c(
                Name = 'Static File 1',
                MSD_CORE_HEQ_File_Type__c = 'Image',
                MSD_CORE_HEQ_URL__c = 'http://example.com/static1',
                MSD_CORE_HEQ_Order__c = 1,
                MSD_CORE_HEQ_Design_Metadata__c = testDesigns[0].Id
            )
        };
            
        Insert staticFiles;
        
        
        // Prepare maps for links and assets
        Map<Id, List<MSD_CORE_HEQ_Design_Link__c>> mapOfIdAndDesignLink = new Map<Id, List<MSD_CORE_HEQ_Design_Link__c>>{
            designFiles[0].Id => designLinks
        };
        
        List<MSD_CORE_HEQ_Asset__c> moduleAssets = new List<MSD_CORE_HEQ_Asset__c>{
            new MSD_CORE_HEQ_Asset__c(
                MSD_CORE_HEQ_Link__c = 'http://example.com/asset1'
            )
        };
        Map<Id, List<MSD_CORE_HEQ_Asset__c>> mapOfIdAndAssetLink = new Map<Id, List<MSD_CORE_HEQ_Asset__c>>{
            templateModules[0].Id => moduleAssets
        };
        
        List<MSD_CORE_HEQ_Design_Metadata__c> lstOfDesignsTest = new List<MSD_CORE_HEQ_Design_Metadata__c>();
        lstOfDesignsTest = [SELECT Id, MSD_CORE_Job_Code__c, MSD_CORE_User_Id__c, Name, MSD_CORE_Thumbnail__c, 
                                MSD_CORE_mapping_guidelines_file__c, MSD_CORE_combined_pdf__c, MSD_CORE_HEQ_Canvas_Properties__c,
                                MSD_CORE_HEQ_Template_Type__c, MSD_CORE_Status__c, MSD_CORE_HEQ_Language__c,
                                (SELECT Id, MSD_CORE_HEQ_Static_File_Id__c, Name, MSD_CORE_HEQ_URL__c, MSD_CORE_HEQ_Thumbnail__c,
                                 MSD_CORE_HEQ_Job_Code__c, MSD_CORE_HEQ_Order__c, MSD_CORE_HEQ_File_Type__c, MSD_CORE_HEQ_Is_Placeholder__c,
                                 MSD_CORE_HEQ_Properties__c, MSD_CORE_HEQ_Design_Metadata__c,
                                 MSD_CORE_HEQ_Design_Metadata__r.MSD_CORE_Job_Code__c, MSD_CORE_HEQ_Section_Id__c
                                 FROM Static_Files__r),
                                (SELECT Id, MSD_CORE_HEQ_IDML_Link__c, MSD_CORE_HEQ_INDD_Link__c, 
                                 MSD_CORE_HEQ_Design_Metadata__c, MSD_CORE_HEQ_Design_Metadata__r.MSD_CORE_Job_Code__c
                                 FROM Design_Files__r),
                                (SELECT Id, MSD_CORE_HEQ_Module_Id__c, Name, MSD_CORE_HEQ_Design_Metadata__c, 
                                 MSD_CORE_HEQ_Resource_Type__c, MSD_CORE_HEQ_Design_Metadata__r.MSD_CORE_Job_Code__c
                                 FROM Template_Modules__r)
                                FROM MSD_CORE_HEQ_Design_Metadata__c];
        
        Test.startTest();
        String jsonResult = MSD_CORE_HEQ_DesignWrapper.createWrapper(
            lstOfDesignsTest, 
            mapOfIdAndDesignLink, 
            mapOfIdAndAssetLink
        );
        Test.stopTest();
        
        // Parse the result to verify
        MSD_CORE_HEQ_DesignWrapper parsedWrapper = (MSD_CORE_HEQ_DesignWrapper) 
            System.JSON.deserialize(jsonResult, MSD_CORE_HEQ_DesignWrapper.class);
        
        Map<string, object> requestParamsMap = new Map<string, object>();
        requestParamsMap.put('job_code', 'TEST001');
        MSD_CORE_HEQ_TBTDesignServiceHandler.getDesignByJobCode(requestParamsMap);
        
        Map<string, object> requestParamsMap2 = new Map<string, object>();
        requestParamsMap2.put('status', 'IN_USE');
        MSD_CORE_HEQ_TBTDesignServiceHandler.getListOfDesigns(requestParamsMap2);
        
        Map<string, object> requestParamsMap3 = new Map<string, object>();
        requestParamsMap.put('job_code', 'TEST001');
        MSD_CORE_HEQ_TBTDesignServiceHandler.upsertDesign(jsonResult, requestParamsMap3);
        
        Map<string, object> requestParamsMap4 = new Map<string, object>();
        requestParamsMap.put('job_code', '');
        MSD_CORE_HEQ_TBTDesignServiceHandler.getDesignByJobCode(requestParamsMap4);
        
        Map<string, object> requestParamsMap5 = new Map<string, object>();
        requestParamsMap2.put('status', '');
        MSD_CORE_HEQ_TBTDesignServiceHandler.getListOfDesigns(requestParamsMap5);
        
    }
    
    @IsTest
    static void testCreateSingleWrapper() {
        // Prepare test data
        List<MSD_CORE_HEQ_Design_Metadata__c> testDesigns = new List<MSD_CORE_HEQ_Design_Metadata__c>{
            new MSD_CORE_HEQ_Design_Metadata__c(
                MSD_CORE_Job_Code__c = 'TEST001',
                MSD_CORE_User_Id__c = 'USER123',
                Name = 'Test Design',
                MSD_CORE_Thumbnail__c = 'http://example.com/thumb.jpg',
                MSD_CORE_HEQ_Template_Type__c = 'Template1',
                MSD_CORE_Status__c = 'Draft'
            )
        };
        
        Test.startTest();
        String jsonResult = MSD_CORE_HEQ_DesignWrapper.createSingleWrapper(testDesigns);
        Test.stopTest();
        
        // The result should be a list of wrappers
        List<MSD_CORE_HEQ_DesignWrapper> parsedWrappers = 
            (List<MSD_CORE_HEQ_DesignWrapper>) 
            System.JSON.deserialize(jsonResult, List<MSD_CORE_HEQ_DesignWrapper>.class);
        
        // Assertions
        System.assertEquals(1, parsedWrappers.size(), 'Should have one wrapper');
        System.assertEquals('TEST001', parsedWrappers[0].job_code, 'Job code should match');
        System.assertEquals('Test Design', parsedWrappers[0].design_name, 'Design name should match');
    }
    
    
}