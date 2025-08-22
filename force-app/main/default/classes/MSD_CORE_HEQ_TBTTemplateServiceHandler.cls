global without sharing class MSD_CORE_HEQ_TBTTemplateServiceHandler {
     
    global static void lockDesign(String jobCode) {
        List<MSD_CORE_HEQ_Design_Metadata__c> lstOfDesignUsed = new List<MSD_CORE_HEQ_Design_Metadata__c>();
        
        lstOfDesignUsed = [SELECT Id, MSD_CORE_Status__c FROM MSD_CORE_HEQ_Design_Metadata__c WHERE MSD_CORE_Job_Code__c =:jobCode];
        for(MSD_CORE_HEQ_Design_Metadata__c rec : lstOfDesignUsed ) {
            rec.MSD_CORE_Status__c = 'IN_USE'; 
        }
        UPDATE lstOfDesignUsed;
    } 
    
    global static MSD_CORE_HEQ_TemplateServiceDispatcher.ResponseWrapper getTemplateById(Map<string, object> requestParamsMap) {
        
        Boolean breakOut = false;
        MSD_CORE_HEQ_TemplateServiceDispatcher.ResponseWrapper res;
        String userId = requestParamsMap.get('user_id') != NULL? (String)requestParamsMap.get('user_id'):'';
        String templateId = requestParamsMap.get('template_id') != NULL? (String)requestParamsMap.get('template_id'):'';
        String whereClause = '';
        
        System.debug('### userId '+userId);
        System.debug('### templateId '+templateId);
        
        
        if (String.isNotBlank(templateId)) {            
            whereClause = 'Id = : templateId ';            
        } else {
            res = new MSD_CORE_HEQ_TemplateServiceDispatcher.ResponseWrapper(400, JSON.serialize(new Map<String, Object>{'error' => 'Missing required parameter: templateId'}));
            breakOut = true;
        } 
        
        if (String.isNotBlank(userId) && !breakOut) {
            whereClause += ' AND MSD_CORE_User_Id__c = : userId ';
        }
        
        System.debug('### whereClause '+whereClause);
        System.debug('### breakout '+breakout);
        
        if(!breakout && String.isNotBlank(whereClause) ) {
            
            try {
                String soqlQuery = 'SELECT Id, MSD_CORE_Job_Code__c, MSD_CORE_HEQ_Template_Type__c, MSD_CORE_User_Id__c, MSD_CORE_HEQ_Template_Id__c, MSD_CORE_Template_Author_Name__c, MSD_CORE_Template_Approver__c, Template_Approved_Date__c, MSD_CORE_HEQ_Template_Submitted_Date__c, MSD_CORE_HEQ_Template_Published_Date__c, ';
                soqlQuery += ' Name, MSD_CORE_HEQ_Template_Language__c, MSD_CORE_Template_State__c, MSD_CORE_HEQ_Cloned_User__c, MSD_CORE_HEQ_Customization_Id__c, MSD_CORE_Parent_Template__c, MSD_CORE_Parent_Template__r.MSD_CORE_HEQ_Template_Language_Mapper__c, MSD_CORE_HEQ_Template_Language_Mapper__c, MSD_CORE_Status__c, ';
                soqlQuery += ' MSD_CORE_HEQ_Comments__c, MSD_CORE_Thumbnail_URL__c, MSD_CORE_HEQ_Resource_Status__c, MSD_CORE_Expiration_Date__c';
                soqlQuery += ' FROM MSD_CORE_HEQ_Template_File_Metadata__c WHERE ' +whereClause;
                
                Set<Id> setOfTempMetadataIds = new Set<Id>();
                Set<Id> setOfTempModuleIds = new Set<Id>();
                List<MSD_CORE_HEQ_Template_File_Metadata__c> lstOfFileMetadata = new List<MSD_CORE_HEQ_Template_File_Metadata__c>();
                List<MSD_CORE_HEQ_Template_File_Section__c> lstOfSections = new List<MSD_CORE_HEQ_Template_File_Section__c>();
                List<MSD_CORE_HEQ_Template_File_Mapping__c> lstOfSectionModules = new List<MSD_CORE_HEQ_Template_File_Mapping__c>();
                List<MSD_CORE_HEQ_Template_Module_Config__c> lstOfConfigs =  new List<MSD_CORE_HEQ_Template_Module_Config__c>();
                System.debug('### soqlQuery '+soqlQuery);
                lstOfFileMetadata = Database.query(soqlQuery);
                
                System.debug('### lstOfFileMetadata '+lstOfFileMetadata);
                
                for(MSD_CORE_HEQ_Template_File_Metadata__c rec : lstOfFileMetadata ) {
                    setOfTempMetadataIds.add(rec.Id);
                }
                System.debug('### setOfTempMetadataIds '+setOfTempMetadataIds);
                if(setOfTempMetadataIds.size()>0) {
                    lstOfSections = [SELECT Id, MSD_CORE_HEQ_Section_Id__c, MSD_CORE_HEQ_TBT_Section_Id__c, MSD_CORE_HEQ_Type__c, MSD_COR_HEQ_Element_URL__c, MSD_CORE_HEQ_Original_Element_Url__c,
                                     MSD_CORE_HEQ_X_Coordinate__c, MSD_CORE_HEQ_Y_Coordinate__c, MSD_CORE_HEQ_Element_Name__c, 
                                     MSD_CORE_HEQ_Width__c, MSD_CORE_HEQ_Height__c, MSD_CORE_HEQ_Customizable__c, MSD_CORE_HEQ_Template_Module__c, 
                                     MSD_CORE_Page_Number__c, MSD_CORE_HEQ_Text_Placeholder__c,MSD_CORE_HEQ_Template_File_Metadata__c,
                                     MSD_CORE_Font_Size__c, MSD_CORE_Font_Family__c, MSD_CORE_Color__c, MSD_CORE_HEQ_Template_File_Metadata__r.MSD_CORE_HEQ_Template_Type__c, MSD_CORE_HEQ_Template_File_Metadata__r.MSD_CORE_HEQ_Type__c
                                     FROM MSD_CORE_HEQ_Template_File_Section__c
                                     WHERE MSD_CORE_Is_Deleted__c = false AND MSD_CORE_HEQ_Template_File_Metadata__c IN: setOfTempMetadataIds];
                    
                    lstOfSectionModules = [SELECT Id, MSD_CORE_HEQ_Template_Module__c, MSD_CORE_HEQ_Zone_Id__c, 
                                           MSD_CORE_HEQ_Template_File_Section__r.MSD_CORE_HEQ_Template_File_Metadata__c, 
                                           MSD_CORE_HEQ_Module_Name__c, MSD_CORE_HEQ_Asset_Link__c,
                                           MSD_CORE_HEQ_Template_Module__r.MSD_CORE_HEQ_Module_Id__c, MSD_CORE_Module_Configuration_Id__c 
                                           FROM MSD_CORE_HEQ_Template_File_Mapping__c
                                           WHERE MSD_CORE_Is_Deleted__c = false AND MSD_CORE_HEQ_Template_File_Section__r.MSD_CORE_HEQ_Template_File_Metadata__c IN: setOfTempMetadataIds];
                    
                    lstOfConfigs = [SELECT MSD_CORE_Template_File_Metadata__c, MSD_CORE_Label__c, MSD_CORE_HEQ_Template_Module_Config_Id__c, 
                                    MSD_CORE_Type__c, MSD_CORE_Has_Images__c, MSD_CORE_Help_Text__c, MSD_CORE_HEQ_Number_Of_Selection__c, 
                                    MSD_CORE_Validation_Error__c, Id, (SELECT Id, MSD_CORE_Checked__c, MSD_CORE_Label__c, 
                                                                       Order__c, MSD_CORE_HEQ_Option_Id__c, MSD_CORE_Thumbnail__c FROM 
                                                                       HEQ_Template_Module_Options__r WHERE MSD_CORE_Is_Deleted__c = false), (SELECT Id, MSD_CORE_HEQ_Module_Id__c, MSD_CORE_HEQ_Resource_Type__c, Name, MSD_CORE_HEQ_Asset_Links__c  FROM Template_Modules__r WHERE MSD_CORE_Is_Deleted__c = false) 
                                    FROM MSD_CORE_HEQ_Template_Module_Config__c 
                                    WHERE MSD_CORE_Template_File_Metadata__c IN: setOfTempMetadataIds]; 
                    System.debug('### lstOfFileMetadata '+lstOfFileMetadata);
                    System.debug('### lstOfSections '+lstOfSections);
                    System.debug('### lstOfSectionModules '+lstOfSectionModules);
                    System.debug('### lstOfConfigs '+lstOfConfigs);
                    res = new MSD_CORE_HEQ_TemplateServiceDispatcher.ResponseWrapper(200, TemplateConfigWrapper.createWrapper(lstOfFileMetadata, lstOfSections, lstOfSectionModules, lstOfConfigs));
                    
                } else {
                    res = new MSD_CORE_HEQ_TemplateServiceDispatcher.ResponseWrapper(200, JSON.serialize(new Map<String, Object>{'error' => 'No records found'}));
                }
                
            } catch(Exception ex) {
                // Handle any exceptions and return error response
                res = new MSD_CORE_HEQ_TemplateServiceDispatcher.ResponseWrapper(500, JSON.serialize(new Map<String, Object>{'error:' => ex.getMessage(),'\nerrorStackTrace:' => ex.getStackTraceString()}));
            }
        }        
        return res; 
    }
    
    global static MSD_CORE_HEQ_TemplateServiceDispatcher.ResponseWrapper createTemplate(Map<string, object> requestParamsMap) {
        
        // Parse the incoming request parameters
        
        MSD_CORE_HEQ_TemplateServiceDispatcher.ResponseWrapper res;
        
        String jobCode = requestParamsMap.get('job_code') != NULL? (String)requestParamsMap.get('job_code'):'';
        String userId  = requestParamsMap.get('user_id') != NULL? (String)requestParamsMap.get('user_id'):'';
        String templateName  = requestParamsMap.get('template_name' ) != NULL? (String)requestParamsMap.get('template_name'):'';
        
        if (String.isNotBlank(jobCode) && String.isNotBlank(userId)) {
            
            try {
                List<MSD_CORE_HEQ_Design_Metadata__c> lstOfDesignUsed = new List<MSD_CORE_HEQ_Design_Metadata__c>();
                lstOfDesignUsed = [SELECT Id, MSD_CORE_Status__c, MSD_CORE_HEQ_Template_Type__c, MSD_CORE_HEQ_Language__c FROM MSD_CORE_HEQ_Design_Metadata__c WHERE MSD_CORE_Job_Code__c =:jobCode AND MSD_CORE_Status__c != 'EXPIRED'];
                if(lstOfDesignUsed.size()>0 && lstOfDesignUsed[0].MSD_CORE_HEQ_Language__c != NULL) {
                    MSD_CORE_HEQ_Template_File_Metadata__c newTemplate = new MSD_CORE_HEQ_Template_File_Metadata__c();
                    newTemplate.MSD_CORE_Job_Code__c = jobCode;
                    newTemplate.MSD_CORE_Status__c = 'DRAFT';
                    newTemplate.MSD_CORE_User_Id__c = userId;
                    newTemplate.MSD_CORE_HEQ_Design_Metadata__c = lstOfDesignUsed[0].Id;//lstOfDesignUsed.size()>0?lstOfDesignUsed[0].Id:NULL;
                    newTemplate.Name = templateName;
                    newTemplate.MSD_CORE_HEQ_Template_Type__c = lstOfDesignUsed[0].MSD_CORE_HEQ_Template_Type__c;
                    newTemplate.MSD_CORE_HEQ_Type__c = 'MASTER';
                    newTemplate.MSD_CORE_HEQ_Template_Language__c = lstOfDesignUsed[0].MSD_CORE_HEQ_Language__c;
                    
                    INSERT newTemplate;
                    
                    MSD_CORE_HEQ_Template_File_Metadata__c templateRec = [SELECT Id, Name,
                                                                          MSD_CORE_Job_Code__c, 
                                                                          MSD_CORE_User_Id__c, 
                                                                          MSD_CORE_Status__c FROM MSD_CORE_HEQ_Template_File_Metadata__c
                                                                          WHERE Id=: newTemplate.Id]; 
                    
                    
                    Map<String, Object> response = new Map<String, Object>();
                    response.put('job_code', templateRec.MSD_CORE_Job_Code__c);
                    response.put('user_id', templateRec.MSD_CORE_User_Id__c);
                    response.put('template_id', templateRec.Id);                
                    response.put('template_status', templateRec.MSD_CORE_Status__c);
                    response.put('template_name', templateRec.Name);
                    
                    res = new MSD_CORE_HEQ_TemplateServiceDispatcher.ResponseWrapper(201, JSON.serialize(response));
                    lockDesign(jobCode);
                } else {
                    res = new MSD_CORE_HEQ_TemplateServiceDispatcher.ResponseWrapper(200, JSON.serialize(new Map<String, Object>{'error' => 'Please make sure the Design Job Code is Valid or if Valid then Design is not Expired! or Language is mapped to the Design'}));
                }
                
                
            } catch (Exception e) {
                res = new MSD_CORE_HEQ_TemplateServiceDispatcher.ResponseWrapper(500, JSON.serialize(new Map<String, Object>{'error' => e.getMessage()}));
            }
        } else {
            // Return error if parameters are missing
            res = new MSD_CORE_HEQ_TemplateServiceDispatcher.ResponseWrapper(400, JSON.serialize(new Map<String, Object>{'error' => 'Missing required parameters: job_code and/or user_id'}));
        }
        
        return res;
    }
    
    global static MSD_CORE_HEQ_TemplateServiceDispatcher.ResponseWrapper getListOfTemplates(Map<string, object> requestParamsMap) {
        
        MSD_CORE_HEQ_TemplateServiceDispatcher.ResponseWrapper res;
        String userId  = requestParamsMap.get('user_id') != NULL? (String)requestParamsMap.get('user_id'):'';
        String role = String.valueOf(requestParamsMap.get('role'));
        
        if (String.isNotBlank(userId)) {            
            try {
                
                List<MSD_CORE_HEQ_Template_File_Metadata__c> lstOfFileMetadata = new List<MSD_CORE_HEQ_Template_File_Metadata__c>();
                List<MSD_CORE_HEQ_Template_File_Mapping__c> lstOfMappings = new List<MSD_CORE_HEQ_Template_File_Mapping__c>();
                List<MSD_CORE_HEQ_Template_File_Section__c> lstOfSections = new List<MSD_CORE_HEQ_Template_File_Section__c>();
                List<MSD_CORE_HEQ_Template_Module_Config__c> lstOfConfigs = new List<MSD_CORE_HEQ_Template_Module_Config__c>();
                
                Set<Id> setOfTempMetadataIds = new Set<Id>();
                
                Map<Id, MSD_CORE_HEQ_Template_File_Metadata__c> mapOfFileMetadata = new Map<Id, MSD_CORE_HEQ_Template_File_Metadata__c>();
                Map<String, MSD_CORE_HEQ_Template_File_Section__c> mapOfSections = new Map<String, MSD_CORE_HEQ_Template_File_Section__c>();
                Map<String, MSD_CORE_HEQ_Template_File_Mapping__c> mapOfMappings = new Map<String, MSD_CORE_HEQ_Template_File_Mapping__c>();
                Map<String, MSD_CORE_HEQ_Template_Module_Config__c> mapOfConfigs = new Map<String, MSD_CORE_HEQ_Template_Module_Config__c>();
                
                if(String.isNotBlank(role) && role.equalsIgnoreCase('Approver'))
                {
                    lstOfFileMetadata = [SELECT Id, MSD_CORE_Job_Code__c, MSD_CORE_HEQ_Template_Type__c, MSD_CORE_User_Id__c, MSD_CORE_HEQ_Template_Id__c,MSD_CORE_Thumbnail_URL__c,
                                     Name, MSD_CORE_HEQ_Template_Language__c, MSD_CORE_Status__c, MSD_CORE_HEQ_Resource_Status__c, MSD_CORE_Template_State__c,
                                     MSD_CORE_Template_Author_Name__c, MSD_CORE_HEQ_Template_Language_Mapper__c, MSD_CORE_Template_Approver__c, Template_Approved_Date__c, MSD_CORE_HEQ_Template_Submitted_Date__c, MSD_CORE_HEQ_Template_Published_Date__c 
                                     FROM MSD_CORE_HEQ_Template_File_Metadata__c WHERE MSD_CORE_Template_Approver__c = : userId ORDER BY LASTMODIFIEDDATE DESC];
                }
                else{
                    lstOfFileMetadata = [SELECT Id, MSD_CORE_Job_Code__c, MSD_CORE_HEQ_Template_Type__c, MSD_CORE_User_Id__c, MSD_CORE_HEQ_Template_Id__c,MSD_CORE_Thumbnail_URL__c,
                                     Name, MSD_CORE_HEQ_Template_Language__c, MSD_CORE_Status__c, MSD_CORE_HEQ_Resource_Status__c, MSD_CORE_Template_State__c,
                                     MSD_CORE_Template_Author_Name__c, MSD_CORE_HEQ_Template_Language_Mapper__c, MSD_CORE_Template_Approver__c, Template_Approved_Date__c, MSD_CORE_HEQ_Template_Submitted_Date__c, MSD_CORE_HEQ_Template_Published_Date__c 
                                     FROM MSD_CORE_HEQ_Template_File_Metadata__c WHERE MSD_CORE_User_Id__c = : userId ORDER BY LASTMODIFIEDDATE DESC];
                }
                for(MSD_CORE_HEQ_Template_File_Metadata__c rec : lstOfFileMetadata) {
                    mapOfFileMetadata.put(rec.Id, rec);
                    setOfTempMetadataIds.add(rec.Id);
                }
                
                if(setOfTempMetadataIds.size()>0) {
                    lstOfSections = [SELECT Id, MSD_CORE_HEQ_Section_Id__c,MSD_CORE_HEQ_Type__c, MSD_COR_HEQ_Element_URL__c, MSD_CORE_HEQ_Original_Element_Url__c,
                                     MSD_CORE_HEQ_X_Coordinate__c, MSD_CORE_HEQ_Y_Coordinate__c, MSD_CORE_HEQ_Element_Name__c, MSD_CORE_HEQ_Template_File_Metadata__c,
                                     MSD_CORE_HEQ_Width__c, MSD_CORE_HEQ_Height__c, MSD_CORE_HEQ_Customizable__c, MSD_CORE_HEQ_Template_Module__c, 
                                     MSD_CORE_Page_Number__c, MSD_CORE_HEQ_Text_Placeholder__c,
                                     MSD_CORE_Font_Size__c, MSD_CORE_Font_Family__c, MSD_CORE_Color__c, MSD_CORE_HEQ_Template_File_Metadata__r.MSD_CORE_HEQ_Template_Type__c, MSD_CORE_HEQ_Template_File_Metadata__r.MSD_CORE_HEQ_Type__c
                                     FROM MSD_CORE_HEQ_Template_File_Section__c
                                     WHERE MSD_CORE_HEQ_Template_File_Metadata__c IN: setOfTempMetadataIds];
                    
                    lstOfMappings = [SELECT Id, MSD_CORE_HEQ_Template_Module__c, MSD_CORE_HEQ_Zone_Id__c, 
                                     MSD_CORE_HEQ_Template_File_Section__r.MSD_CORE_HEQ_Section_Id__c,
                                     MSD_CORE_HEQ_Template_File_Section__r.MSD_CORE_HEQ_Template_File_Metadata__c,
                                     MSD_CORE_HEQ_Module_Name__c, MSD_CORE_HEQ_Asset_Link__c,
                                     MSD_CORE_HEQ_Template_Module__r.MSD_CORE_HEQ_Module_Id__c, MSD_CORE_Module_Configuration_Id__c
                                     FROM MSD_CORE_HEQ_Template_File_Mapping__c
                                     WHERE MSD_CORE_HEQ_Template_File_Section__r.MSD_CORE_HEQ_Template_File_Metadata__c IN: setOfTempMetadataIds];
                    
                    for(MSD_CORE_HEQ_Template_File_Section__c rec : lstOfSections) {
                        mapOfSections.put(rec.MSD_CORE_HEQ_Section_Id__c, rec);
                    }
                    
                    for(MSD_CORE_HEQ_Template_File_Mapping__c rec : lstOfMappings) {
                        mapOfMappings.put(rec.MSD_CORE_HEQ_Template_File_Section__r.MSD_CORE_HEQ_Section_Id__c, rec);
                    }
                    
                    lstOfConfigs = [SELECT MSD_CORE_Template_File_Metadata__c, MSD_CORE_Label__c, 
                                    MSD_CORE_Type__c, MSD_CORE_Has_Images__c, MSD_CORE_Help_Text__c, MSD_CORE_HEQ_Number_Of_Selection__c,
                                    MSD_CORE_Validation_Error__c, Id, MSD_CORE_Template_File_Metadata__r.Id, 
                                    (SELECT Id, MSD_CORE_Checked__c, MSD_CORE_Label__c, Order__c, MSD_CORE_HEQ_Option_Id__c, 
                                     MSD_CORE_Thumbnail__c FROM HEQ_Template_Module_Options__r) 
                                    FROM MSD_CORE_HEQ_Template_Module_Config__c 
                                    WHERE MSD_CORE_Template_File_Metadata__c IN: setOfTempMetadataIds];     
                    
                    for(MSD_CORE_HEQ_Template_Module_Config__c rec : lstOfConfigs) {
                        mapOfConfigs.put(rec.MSD_CORE_Template_File_Metadata__r.Id, rec);
                    }
                    
                    res = new MSD_CORE_HEQ_TemplateServiceDispatcher.ResponseWrapper(200, TemplateConfigWrapper.createListOfWrapper(mapOfFileMetadata, mapOfSections, mapOfMappings, mapOfConfigs));
                    
                } else {
                    res = new MSD_CORE_HEQ_TemplateServiceDispatcher.ResponseWrapper(200, JSON.serialize(new Map<String, Object>{'error' => 'No records found'}));
                }
                
                
                
            } catch (Exception e) {
                res = new MSD_CORE_HEQ_TemplateServiceDispatcher.ResponseWrapper(500, JSON.serialize(new Map<String, Object>{'error' => e.getMessage()}));
            }
        } else {
            // Return error if parameters are missing
            res = new MSD_CORE_HEQ_TemplateServiceDispatcher.ResponseWrapper(400, JSON.serialize(new Map<String, Object>{'error' => 'Missing required parameters: job_code and/or user_id'}));
        }
        
        return res;
    }
    
    global static MSD_CORE_HEQ_TemplateServiceDispatcher.ResponseWrapper updateTemplate(String reqJSON) {
        
        MSD_CORE_HEQ_TemplateServiceDispatcher.ResponseWrapper res;
        TemplateConfigWrapper wrapperinstance = (TemplateConfigWrapper)JSON.deserialize(reqJSON, TemplateConfigWrapper.class);
        String sfTemplateId  = wrapperinstance.template_id!= NULL? wrapperinstance.template_id:'';
        
        if (String.isNotBlank(sfTemplateId)) {
            try {                
                List<MSD_CORE_HEQ_Template_File_Metadata__c> lstOfFileMetadata = new List<MSD_CORE_HEQ_Template_File_Metadata__c>();
                List<MSD_CORE_HEQ_Template_File_Mapping__c> lstOfMappings = new List<MSD_CORE_HEQ_Template_File_Mapping__c>();
                List<MSD_CORE_HEQ_Template_File_Section__c> lstOfSections = new List<MSD_CORE_HEQ_Template_File_Section__c>();
                List<MSD_CORE_HEQ_Template_Module_Config__c> lstModuleConfig = new List<MSD_CORE_HEQ_Template_Module_Config__c>();
                
                Set<String> setOfZoneIds = new Set<String>();
                Set<String> setOfModuleIds = new Set<String>();
                Set<String> setOfExistingSectionIds = new Set<String>();
                Map<String, String> mapOfZoneIdAndSectionIds = new Map<String, String>();
                Map<String, String> mapOfModuleIdAndModuleIds = new Map<String, String>();
                
                lstOfFileMetadata = [SELECT Id, MSD_CORE_Job_Code__c, MSD_CORE_HEQ_Template_Type__c, MSD_CORE_User_Id__c, MSD_CORE_HEQ_Template_Id__c,MSD_CORE_Template_State__c,
                                     Name, MSD_CORE_HEQ_Template_Language__c, MSD_CORE_Status__c, Template_Approved_Date__c, MSD_CORE_HEQ_Template_Submitted_Date__c, MSD_CORE_HEQ_Template_Published_Date__c,
                                     MSD_CORE_HEQ_Comments__c, MSD_CORE_Thumbnail_URL__c 
                                     FROM MSD_CORE_HEQ_Template_File_Metadata__c WHERE Id = :sfTemplateId ];
                
                System.debug('### sfTemplateId '+sfTemplateId);
                System.debug('### lstOfFileMetadata '+lstOfFileMetadata);
                
                if(lstOfFileMetadata.size()>0) {
                    
                    lstOfFileMetadata[0].MSD_CORE_Job_Code__c = wrapperinstance.job_code ;
                    lstOfFileMetadata[0].MSD_CORE_User_Id__c = wrapperinstance.user_id ;
                    lstOfFileMetadata[0].Name = wrapperinstance.design_name ;
                    //lstOfFileMetadata[0].MSD_CORE_HEQ_Template_Language__c = wrapperinstance.template_language ;
                    lstOfFileMetadata[0].MSD_CORE_Status__c = wrapperinstance.status ;
                    lstOfFileMetadata[0].MSD_CORE_HEQ_Comments__c = wrapperinstance.comments ;
                    lstOfFileMetadata[0].MSD_CORE_Thumbnail_URL__c = wrapperinstance.thumbnail ;
                    lstOfFileMetadata[0].MSD_CORE_Template_Author_Name__c = wrapperinstance.template_author ;
                    lstOfFileMetadata[0].MSD_CORE_Template_Approver__c = wrapperinstance.template_approver ;
                    lstOfFileMetadata[0].MSD_CORE_Template_State__c = wrapperinstance.template_state;
                    
                    if(wrapperinstance.status != NULL && wrapperinstance.status != '') {
                        lstOfFileMetadata[0].Template_Approved_Date__c =               (String.valueOf(wrapperinstance.status).toLowerCase() == 'approved'  && ( lstOfFileMetadata[0].Template_Approved_Date__c == ''|| lstOfFileMetadata[0].Template_Approved_Date__c == NULL)  )? String.valueOf((DateTime.now()).format('MM/dd/yyyy hh:mm a')): lstOfFileMetadata[0].Template_Approved_Date__c;
                        lstOfFileMetadata[0].MSD_CORE_HEQ_Template_Submitted_Date__c = (String.valueOf(wrapperinstance.status).toLowerCase() == 'submitted' && ( lstOfFileMetadata[0].MSD_CORE_HEQ_Template_Submitted_Date__c == ''|| lstOfFileMetadata[0].MSD_CORE_HEQ_Template_Submitted_Date__c == NULL))?String.valueOf((DateTime.now()).format('MM/dd/yyyy hh:mm a')): lstOfFileMetadata[0].MSD_CORE_HEQ_Template_Submitted_Date__c;
                        lstOfFileMetadata[0].MSD_CORE_HEQ_Template_Published_Date__c = (String.valueOf(wrapperinstance.status).toLowerCase() == 'published' && ( lstOfFileMetadata[0].MSD_CORE_HEQ_Template_Published_Date__c == ''|| lstOfFileMetadata[0].MSD_CORE_HEQ_Template_Published_Date__c == NULL))?String.valueOf((DateTime.now()).format('MM/dd/yyyy hh:mm a')): lstOfFileMetadata[0].MSD_CORE_HEQ_Template_Published_Date__c;
                    }                    
                    
                    System.debug('### lstOfFileMetadata[0] '+lstOfFileMetadata[0]);
                    UPDATE lstOfFileMetadata[0];                    
                    
                    //System.debug('### wrapperinstance.canvas_configuration size '+wrapperinstance.canvas_configuration.size());
                    System.debug('### wrapperinstance.canvas_configuration '+wrapperinstance.canvas_configuration);
                    
                    System.debug('### wrapperinstance.canvas_configuration '+wrapperinstance.canvas_configuration);
                    //System.debug('### wrapperinstance.canvas_configuration size '+wrapperinstance.canvas_configuration.size());
                    if(wrapperinstance.canvas_configuration != NULL && wrapperinstance.canvas_configuration.size() > 0){
                        for(TemplateConfigWrapper.Canvas_configuration rec : wrapperinstance.canvas_configuration) {
                            if(rec.id == NULL || (rec.is_dirty != NULL && Boolean.valueOf(rec.is_dirty) == true)){
                                
                                MSD_CORE_HEQ_Template_File_Section__c recToUpsert = new MSD_CORE_HEQ_Template_File_Section__c();
                                recToUpsert.MSD_CORE_HEQ_Type__c = String.ValueOf(rec.type);
                                recToUpsert.MSD_CORE_HEQ_X_Coordinate__c = String.ValueOf(rec.x);
                                recToUpsert.MSD_CORE_HEQ_Y_Coordinate__c = String.ValueOf(rec.y);
                                recToUpsert.MSD_CORE_HEQ_Element_Name__c = String.ValueOf(rec.element_name);
                                recToUpsert.MSD_COR_HEQ_Element_URL__c= String.ValueOf(rec.element_url);
                                recToUpsert.MSD_CORE_HEQ_Width__c= String.ValueOf(rec.width);
                                recToUpsert.MSD_CORE_HEQ_Height__c= String.ValueOf(rec.height);
                                recToUpsert.MSD_CORE_HEQ_Customizable__c= String.ValueOf(rec.customizable).toLowerCase() == 'true'?true:false;
                                recToUpsert.MSD_CORE_Page_Number__c= String.ValueOf(rec.page_number);
                                recToUpsert.MSD_CORE_HEQ_Template_File_Metadata__c = sfTemplateId;
                                recToUpsert.MSD_CORE_Is_Deleted__c = rec.is_deleted != NULL ? Boolean.valueOf(rec.is_deleted) : true;
                                recToUpsert.MSD_CORE_Font_Size__c = String.ValueOf(rec.font_size);
                                recToUpsert.MSD_CORE_Font_Family__c = String.ValueOf(rec.font_family);
                                recToUpsert.MSD_CORE_Color__c = String.ValueOf(rec.color);
                                recToUpsert.MSD_CORE_HEQ_TBT_Section_Id__c = String.ValueOf(rec.section_id);
                                recToUpsert.MSD_CORE_HEQ_Text_Placeholder__c = String.ValueOf(rec.text);
                                /*Update Case*/
                                if(rec.is_dirty != NULL && Boolean.valueOf(rec.is_dirty) == true){                              
                                    recToUpsert.Id = String.ValueOf(rec.id);
                                }
                                System.debug('### recToUpsert '+recToUpsert);
                                lstOfSections.add(recToUpsert);
                            }                            
                            
                        }
                        if(lstOfSections.size()>0) {
                            UPSERT lstOfSections;    
                        }
                        
                    }
                    System.debug('### lstOfSections size '+lstOfSections.size());
                    System.debug('### lstOfSections '+lstOfSections);
                    
                    System.debug('### wrapperinstance '+wrapperinstance);
                    System.debug('### wrapperinstance.module_configuration '+wrapperinstance.module_configuration);
                    //System.debug('### wrapperinstance.module_configuration size '+wrapperinstance.module_configuration.size());
                    
                    Map<String, String> mapOfConfigIdAndRecordId = new Map<String, String>();
                    Map<String, String> mapOfTemplateModuleIdAndRecordId = new Map<String, String>();
                    Map<String, String> mapOfOptionIdAndConfigId = new Map<String, String>();
                    Map<String, String> mapOfTemplateModuleIdAndConfigId = new Map<String, String>();
                    Map<String, List<String>> mapOfTemplateModuleIdAndAssetsId = new Map<String, List<String>>();
                    List<MSD_CORE_HEQ_Template_Module_Options__c> lstOptionsToCreate = new List<MSD_CORE_HEQ_Template_Module_Options__c>();
                    List<MSD_CORE_HEQ_Template_Module_Options__c> lstOptionsToDel = new List<MSD_CORE_HEQ_Template_Module_Options__c>();
                    List<MSD_CORE_HEQ_Template_Module_Options__c> lstOptionsToUpdate = new List<MSD_CORE_HEQ_Template_Module_Options__c>();

                    List<MSD_CORE_HEQ_Template_Module__c> lstOfModulesToBeCreated = new List<MSD_CORE_HEQ_Template_Module__c>();
                    List<MSD_CORE_HEQ_Template_Module_Config__c> lstOfModulesToDel = new List<MSD_CORE_HEQ_Template_Module_Config__c>();
                    if(wrapperinstance.module_configuration != NULL && wrapperinstance.module_configuration.size() > 0){                        
                        for(TemplateConfigWrapper.Module_Configuration moduleConfigRec : wrapperinstance.module_configuration) {
                            Boolean isModuleConfigDel = moduleConfigRec.is_deleted != NULL ? Boolean.valueOf(moduleConfigRec.is_deleted) : false;
                            if(isModuleConfigDel){
                                MSD_CORE_HEQ_Template_Module_Config__c recToBeDel = new MSD_CORE_HEQ_Template_Module_Config__c(Id = moduleConfigRec.Id);
                                lstOfModulesToDel.add(recToBeDel);
                                continue;
                            }
                            Boolean moduleConfigToBeInserted = true;
                            String moduleConfigId = '';
                            Boolean isDirty = moduleConfigRec.is_dirty != NULL ? Boolean.valueOf(moduleConfigRec.is_dirty) : false;
                            if(!isDirty) {
                                continue;
                            }
                            if(moduleConfigRec.id == NULL || isDirty){
                                MSD_CORE_HEQ_Template_Module_Config__c recToBeCreated = new MSD_CORE_HEQ_Template_Module_Config__c();
                                recToBeCreated.MSD_CORE_Label__c = moduleConfigRec.label;
                                recToBeCreated.MSD_CORE_Type__c = moduleConfigRec.type;
                                recToBeCreated.MSD_CORE_Help_Text__c = moduleConfigRec.helpText;
                                recToBeCreated.MSD_CORE_Validation_Error__c = moduleConfigRec.validationError;
                                recToBeCreated.MSD_CORE_Has_Images__c = moduleConfigRec.hasImages;
                                recToBeCreated.MSD_CORE_Template_File_Metadata__c = sfTemplateId;
                                //recToBeCreated.MSD_CORE_HEQ_Template_Module_Config_Id__c = moduleConfigRec.id;
                                recToBeCreated.MSD_CORE_HEQ_Number_Of_Selection__c = moduleConfigRec.noOfSelection;
                                //recToBeCreated.MSD_CORE_Is_Deleted__c = moduleConfigRec.is_deleted != NULL ? Boolean.valueOf(moduleConfigRec.is_deleted): true;                            
                                recToBeCreated.MSD_CORE_HEQ_Template_Module_Config_Id__c = moduleConfigRec.configuration_id;
                                System.debug('### recToBeCreated '+recToBeCreated);
                                /*
                                    DML is done inside the For Loop just because we are not having the Unique key on the 
                                    Module Config for identifier so that it can be moved to Module or Options records.
                                */
                                
                                System.debug('### isDirty '+isDirty);
                                
                                // Changed for moduleConfigRec.id Now
                                if(isDirty && moduleConfigRec.id != NULL){
                                    recToBeCreated.id = moduleConfigRec.id;
                                    moduleConfigToBeInserted = false;
                                    moduleConfigId = moduleConfigRec.id;
                                    UPDATE recToBeCreated;
                                    System.debug('### moduleConfigId Update '+moduleConfigId);
                                } else if(isDirty != NULL) {
                                    INSERT recToBeCreated;
                                    moduleConfigId = recToBeCreated.id;
                                    System.debug('### moduleConfigId Insert '+moduleConfigId);
                                }
                                
                                lstModuleConfig.add(recToBeCreated);
                            }
                            
                            if(moduleConfigRec.options == NULL || moduleConfigRec.options.size() < 1){
                                continue;
                            }

                            // We need this if condition because complete list is coming from the 
                            // Integration and it can be NULL and throw the NULL pointer exception in the
                            // For Loop Condition itself
                            
                            //System.debug('### moduleConfigRec.options.size '+moduleConfigRec.options.size());
                            System.debug('### moduleConfigRec.options '+moduleConfigRec.options);
                            
                            if(moduleConfigRec.options != NULL && moduleConfigRec.options.size() > 0) {
                                lstOptionsToCreate = new List<MSD_CORE_HEQ_Template_Module_Options__c>();
                                lstOptionsToUpdate = new List<MSD_CORE_HEQ_Template_Module_Options__c>();
                                lstOptionsToDel = new List<MSD_CORE_HEQ_Template_Module_Options__c>();

                                for(TemplateConfigWrapper.Options optionWrapperRec : moduleConfigRec.options){
                                    Boolean isOptionDirty = optionWrapperRec.is_dirty != NULL ? Boolean.valueOf(optionWrapperRec.is_dirty) : false;
                                    Boolean isOptionDel = optionWrapperRec.is_deleted != NULL ? Boolean.valueOf(optionWrapperRec.is_deleted) : false;
                                    if(isOptionDel){
                                        MSD_CORE_HEQ_Template_Module_Options__c optionDelRec = new MSD_CORE_HEQ_Template_Module_Options__c(Id = optionWrapperRec.id);
                                        lstOptionsToDel.add(optionDelRec);
                                        continue;
                                    }
                                    MSD_CORE_HEQ_Template_Module_Options__c optionRec = new MSD_CORE_HEQ_Template_Module_Options__c();
                                    optionRec.MSD_CORE_Checked__c = Boolean.ValueOf(optionWrapperRec.checked);
                                    optionRec.MSD_CORE_Label__c = optionWrapperRec.label;
                                    optionRec.Order__c = optionWrapperRec.order;
                                    optionRec.MSD_CORE_Thumbnail__c = optionWrapperRec.thumbnail;
                                    optionRec.MSD_CORE_Is_Deleted__c = optionWrapperRec.is_deleted != NULL ? Boolean.valueOf(optionWrapperRec.is_deleted): true;
                                    optionRec.MSD_CORE_Template_Module_Configuration__c = moduleConfigId;

                                    if(isOptionDirty && optionWrapperRec.id != Null){
                                        optionRec.Id = optionWrapperRec.id;
                                        optionRec.MSD_CORE_HEQ_Option_Id__c = optionWrapperRec.id;
                                        lstOptionsToUpdate.add(optionRec);
                                    }
                                    else{
                                        lstOptionsToCreate.add(optionRec);
                                    }
                                }
                            }                            
                            
                            System.debug('### moduleConfigRec.Module '+moduleConfigRec.Module);
                            
                            if(moduleConfigRec.Module != NULL){
                                Boolean isModuleDirty = moduleConfigRec.Module.is_dirty != NULL ? Boolean.valueOf(moduleConfigRec.Module.is_dirty) : false;
                                
                                if(moduleConfigRec.Module.id == NULL || isModuleDirty){
                                    MSD_CORE_HEQ_Template_Module__c recModuleToBeCreated = new MSD_CORE_HEQ_Template_Module__c();
                                    recModuleToBeCreated.Name = moduleConfigRec.Module.name;                                
                                    recModuleToBeCreated.MSD_CORE_HEQ_Resource_Type__c = moduleConfigRec.Module.resource_type;
                                    recModuleToBeCreated.MSD_CORE_HEQ_Asset_Links__c = String.join(moduleConfigRec.Module.assets, ';;');
                                    recModuleToBeCreated.MSD_CORE_Is_Deleted__c = moduleConfigRec.Module.is_deleted != NULL ? Boolean.valueOf(moduleConfigRec.Module.is_deleted): true;
                                    recModuleToBeCreated.HEQ_Template_Module_Configuration__c = moduleConfigId;
                                    mapOfTemplateModuleIdAndConfigId.put(moduleConfigRec.Module.id,moduleConfigRec.id);
                                    mapOfTemplateModuleIdAndAssetsId.put(moduleConfigRec.Module.id, moduleConfigRec.Module.assets);
                                    if(isModuleDirty){
                                        recModuleToBeCreated.MSD_CORE_HEQ_Module_Id__c = moduleConfigRec.Module.id;
                                        recModuleToBeCreated.Id = moduleConfigRec.Module.id;
                                    }
                                    lstOfModulesToBeCreated.add(recModuleToBeCreated);
                                    System.debug('### lstOfModulesToBeCreated '+lstOfModulesToBeCreated);
                                }
                            }
                        }
                        
                        if(lstOfModulesToDel.size()>0) {
                            DELETE lstOfModulesToDel;
                        }
                        
                        if(lstOptionsToCreate.size()>0) {
                            INSERT lstOptionsToCreate;
                        }

                        if(lstOptionsToUpdate.size()>0) {
                            UPDATE lstOptionsToUpdate;
                        }

                        if(lstOptionsToDel.size()>0) {
                            DELETE lstOptionsToDel;
                        }
                        
                        if(lstOfModulesToBeCreated.size()>0) {
                            UPSERT lstOfModulesToBeCreated;
                        }
                        
                        for(MSD_CORE_HEQ_Template_Module__c rec : lstOfModulesToBeCreated) {
                            mapOfTemplateModuleIdAndRecordId.put(rec.MSD_CORE_HEQ_Module_Id__c, rec.Id);
                        }
                        
                        List<MSD_CORE_HEQ_Asset__c> lstOfAssetsHEQToBeCreated = new List<MSD_CORE_HEQ_Asset__c>();
                        for(String assetWrapperRec : mapOfTemplateModuleIdAndAssetsId.keySet()) {
                            for(String recToBeCreatedAssets : mapOfTemplateModuleIdAndAssetsId.get(assetWrapperRec)) {
                                MSD_CORE_HEQ_Asset__c assetRecToBeCreated = new MSD_CORE_HEQ_Asset__c();
                                assetRecToBeCreated.MSD_CORE_HEQ_Link__c = recToBeCreatedAssets;
                                assetRecToBeCreated.MSD_CORE_HEQ_Template_Module__c = mapOfTemplateModuleIdAndRecordId.get(assetWrapperRec);
                                lstOfAssetsHEQToBeCreated.add(assetRecToBeCreated);
                            }
                        }
                        
                        System.debug('### lstOfAssetsHEQToBeCreated size '+lstOfAssetsHEQToBeCreated.size());
                        System.debug('### lstOfAssetsHEQToBeCreated '+lstOfAssetsHEQToBeCreated);
                        
                        if(lstOfAssetsHEQToBeCreated.size()>0) {
                            //INSERT lstOfModulesToBeCreated;
                            INSERT lstOfAssetsHEQToBeCreated;
                        }
                        
                        
                        /*if(lstModuleConfig.size() >0) {
                            UPSERT lstModuleConfig;
                            
                            for(MSD_CORE_HEQ_Template_Module_Config__c rec : lstModuleConfig) {
                            mapOfConfigIdAndRecordId.put(rec.MSD_CORE_HEQ_Template_Module_Config_Id__c, rec.Id);
                            }
                            for(MSD_CORE_HEQ_Template_Module_Options__c rec : lstOptions) {
                            rec.MSD_CORE_Template_Module_Configuration__c = mapOfConfigIdAndRecordId.get(mapOfOptionIdAndConfigId.get(rec.Id));
                            }
                            if(lstOptions.size()>0) {
                            UPSERT lstOptions;
                            } 
                            
                            for(MSD_CORE_HEQ_Template_Module__c rec : lstOfModulesToBeCreated) {
                            rec.HEQ_Template_Module_Configuration__c = mapOfConfigIdAndRecordId.get(mapOfTemplateModuleIdAndConfigId.get(rec.Id));
                            }
                            system.debug('lstOfModulesToBeCreated>>>>'+lstOfModulesToBeCreated);
                            if(lstOfModulesToBeCreated.size()>0) {
                            UPSERT lstOfModulesToBeCreated;
                            }
                            
                            for(MSD_CORE_HEQ_Template_Module__c rec : lstOfModulesToBeCreated) {
                            mapOfTemplateModuleIdAndRecordId.put(rec.MSD_CORE_HEQ_Module_Id__c, rec.Id);
                            }
                            List<MSD_CORE_HEQ_Asset__c> lstOfAssetsHEQToBeCreated = new List<MSD_CORE_HEQ_Asset__c>();
                            for(String assetWrapperRec : mapOfTemplateModuleIdAndAssetsId.keySet()) {
                            for(String recToBeCreatedAssets : mapOfTemplateModuleIdAndAssetsId.get(assetWrapperRec)) {
                            MSD_CORE_HEQ_Asset__c assetRecToBeCreated = new MSD_CORE_HEQ_Asset__c();
                            assetRecToBeCreated.MSD_CORE_HEQ_Link__c = recToBeCreatedAssets;
                            assetRecToBeCreated.MSD_CORE_HEQ_Template_Module__c = mapOfTemplateModuleIdAndRecordId.get(assetWrapperRec);
                            lstOfAssetsHEQToBeCreated.add(assetRecToBeCreated);
                            }
                            }
                            if(lstOfAssetsHEQToBeCreated.size()>0) {
                            //INSERT lstOfModulesToBeCreated;
                            INSERT lstOfAssetsHEQToBeCreated;
                            }
                        }  */                      
                    }  
                    
                    System.debug('### wrapperinstance.mappings '+wrapperinstance.mappings);
                    if(wrapperinstance != NULL && wrapperinstance.mappings != NULL){
                        for(TemplateConfigWrapper.Mappings recInnerTemp2 : wrapperinstance.mappings) {
                            setOfZoneIds.add(recInnerTemp2.zone_id);
                            setOfModuleIds.add(recInnerTemp2.module_id);
                        }                        
                    }
                    
                    for(MSD_CORE_HEQ_Template_File_Section__c rec : [SELECT id, MSD_CORE_HEQ_TBT_Section_Id__c FROM MSD_CORE_HEQ_Template_File_Section__c WHERE MSD_CORE_HEQ_TBT_Section_Id__c IN:setOfZoneIds ]) {
                        mapOfZoneIdAndSectionIds.put(rec.MSD_CORE_HEQ_TBT_Section_Id__c, rec.Id);
                    }
                    
                    for(MSD_CORE_HEQ_Template_Module__c rec : [SELECT id,  HEQ_Template_Module_Configuration__c, MSD_CORE_HEQ_Module_Id__c FROM MSD_CORE_HEQ_Template_Module__c WHERE HEQ_Template_Module_Configuration__c IN:setOfModuleIds ]) {
                        mapOfModuleIdAndModuleIds.put(rec.HEQ_Template_Module_Configuration__c, rec.Id);
                    }

                    System.debug('### mapOfZoneIdAndSectionIds '+mapOfZoneIdAndSectionIds);  
                    System.debug('### mapOfModuleIdAndModuleIds '+mapOfModuleIdAndModuleIds);  
                    
                    if(wrapperinstance != NULL && wrapperinstance.mappings != NULL){
                        for(TemplateConfigWrapper.Mappings recInnerTemp2 : wrapperinstance.mappings) {
                            system.debug('### recInnerTemp2.zone_id '+recInnerTemp2.zone_id);
                            system.debug('### recInnerTemp2.module_id '+recInnerTemp2.module_id);
                            system.debug('### recInnerTemp2.module_name '+recInnerTemp2.module_name);
                            
                            Boolean isModuleMappingDirty = recInnerTemp2.is_dirty != NULL ? Boolean.valueOf(recInnerTemp2.is_dirty) : false;
                            if(recInnerTemp2.id == NULL || isModuleMappingDirty){
                                MSD_CORE_HEQ_Template_File_Mapping__c recTemp = new MSD_CORE_HEQ_Template_File_Mapping__c();
                                recTemp.MSD_CORE_HEQ_Template_File_Section__c = mapOfZoneIdAndSectionIds.get(recInnerTemp2.zone_id); //recInnerTemp2.zone_id; //mapOfZoneIdAndSectionIds.get(recInnerTemp2.zone_id);
                                recTemp.MSD_CORE_HEQ_Zone_Id__c = recInnerTemp2.zone_id;
                                recTemp.MSD_CORE_HEQ_Template_Module__c = mapOfModuleIdAndModuleIds.get(recInnerTemp2.module_id);
                                recTemp.MSD_CORE_Module_Configuration_Id__c = recInnerTemp2.module_id;
                                recTemp.MSD_CORE_HEQ_Module_Name__c = recInnerTemp2.module_name;
                                recTemp.MSD_CORE_Is_Deleted__c = recInnerTemp2.is_deleted != NULL ? Boolean.valueOf(recInnerTemp2.is_deleted): true;
                                if(isModuleMappingDirty && recInnerTemp2.Id != NULL){
                                    recTemp.Id = recInnerTemp2.Id;
                                }
                                lstOfMappings.add(recTemp);
                            }
                        }
                    }
                    
                    System.debug('### lstOfMappings '+lstOfMappings);  
                    
                    UPSERT lstOfMappings;
                    
                    res = new MSD_CORE_HEQ_TemplateServiceDispatcher.ResponseWrapper(201, JSON.serialize('Success'));
                    System.debug('### res '+res);
                }  else {
                    res = new MSD_CORE_HEQ_TemplateServiceDispatcher.ResponseWrapper(200, JSON.serialize(new Map<String, Object>{'error' => 'No records found'}));
                }              
                
            } catch(Exception ex) {
                res = new MSD_CORE_HEQ_TemplateServiceDispatcher.ResponseWrapper(500, JSON.serialize(new Map<String, Object>{'error:' => ex.getMessage(),'\nerrorStackTrace:' => ex.getStackTraceString()}));
            }
        } else {
            // Return error if parameters are missing
            res = new MSD_CORE_HEQ_TemplateServiceDispatcher.ResponseWrapper(400, JSON.serialize(new Map<String, Object>{'error' => 'Missing required parameters: Template_Id'}));
        }
        return res;
    }
    
    global static String cloneTemplate(String customizeTemplateId, String userId) {
        system.debug('customizeTemplateId method start >>>>' +customizeTemplateId);
        system.debug('userId method start  >>>>' +userId);
        String returnValue = '';
        try {
            List<MSD_CORE_HEQ_Template_File_Mapping__c> lstOfMappings = new List<MSD_CORE_HEQ_Template_File_Mapping__c>();
            List<MSD_CORE_HEQ_Template_File_Section__c> lstOfSections = new List<MSD_CORE_HEQ_Template_File_Section__c>();
            List<MSD_CORE_HEQ_Template_File_Metadata__c> lstofFileMetadataCloned = new List<MSD_CORE_HEQ_Template_File_Metadata__c>();
            List<MSD_CORE_HEQ_Template_File_Metadata__c> lstofFileMetadataAvailable = new List<MSD_CORE_HEQ_Template_File_Metadata__c>();
            Map<String, String> mapOfZoneIdAndSectionIds = new Map<String, String>();
            Map<String, String> mapOfModuleIdAndModuleIds = new Map<String, String>();
            Set<String> setOfZoneIds = new Set<String>();
            Set<String> setOfModuleIds = new Set<String>();
            String jobCode = '';
            
            lstofFileMetadataCloned = [SELECT Id, Name, MSD_CORE_HEQ_Design_Metadata__r.Id, MSD_CORE_HEQ_Design_Metadata__r.MSD_CORE_HEQ_Template_Type__c, MSD_CORE_Job_Code__c,
                                       MSD_CORE_HEQ_Template_Language_Mapper__c, MSD_CORE_HEQ_Template_Language__c, MSD_CORE_HEQ_Comments__c,
                                       MSD_CORE_Thumbnail_URL__c, MSD_CORE_HEQ_Template_Type__c, MSD_CORE_Template_State__c
                                       FROM MSD_CORE_HEQ_Template_File_Metadata__c WHERE Id =:customizeTemplateId ];

            if(lstofFileMetadataCloned == NULL || lstofFileMetadataCloned.size() < 1){
                throw new GenericException('No Template found with this Id: ' + customizeTemplateId);
            }
            
            system.debug('customizeTemplateId >>>>' +customizeTemplateId);
            system.debug('userId >>>>' +userId);
            system.debug('MSD_CORE_HEQ_Template_Language__c >>>>' +lstofFileMetadataCloned[0].MSD_CORE_HEQ_Template_Language__c);
            
            lstofFileMetadataAvailable = [SELECT Id, Name, MSD_CORE_HEQ_Design_Metadata__r.Id, MSD_CORE_HEQ_Design_Metadata__r.MSD_CORE_HEQ_Template_Type__c,MSD_CORE_Job_Code__c,
                                          MSD_CORE_HEQ_Template_Language__c, MSD_CORE_HEQ_Comments__c,MSD_CORE_Thumbnail_URL__c, MSD_CORE_Template_State__c,
                                          MSD_CORE_HEQ_Customization_Id__c, MSD_CORE_HEQ_Template_Type__c
                                          FROM MSD_CORE_HEQ_Template_File_Metadata__c 
                                          WHERE Id =:customizeTemplateId
                                          AND MSD_CORE_HEQ_Cloned_User__c = :userId
                                          AND MSD_CORE_HEQ_Template_Language__c =:lstofFileMetadataCloned[0].MSD_CORE_HEQ_Template_Language__c
                                          AND MSD_CORE_HEQ_Resource_Status__c = 'DRAFT'];
            
            system.debug('lstofFileMetadataAvailable>>>>'+lstofFileMetadataAvailable);
            
            if(lstofFileMetadataAvailable.size()>0) {
                return String.valueOf(lstofFileMetadataAvailable[0].Id)+';'+lstofFileMetadataAvailable[0].MSD_CORE_Job_Code__c+';'+lstofFileMetadataAvailable[0].MSD_CORE_HEQ_Customization_Id__c;
            }
            
            MSD_CORE_HEQ_Template_File_Metadata__c newTemplate = new MSD_CORE_HEQ_Template_File_Metadata__c();
            newTemplate.MSD_CORE_Job_Code__c = lstofFileMetadataCloned.size()>0?lstofFileMetadataCloned[0].MSD_CORE_Job_Code__c:'';
            newTemplate.MSD_CORE_HEQ_Cloned_User__c = userId;
            newTemplate.MSD_CORE_HEQ_Type__c = 'Cloned';
            newTemplate.MSD_CORE_HEQ_Design_Metadata__c = lstofFileMetadataCloned.size()>0?lstofFileMetadataCloned[0].MSD_CORE_HEQ_Design_Metadata__r.Id:NULL;
            newTemplate.Name = lstofFileMetadataCloned.size()>0?lstofFileMetadataCloned[0].Name:'';
            newTemplate.MSD_CORE_Parent_Template__c = customizeTemplateId;
            newTemplate.MSD_CORE_HEQ_Resource_Status__c = 'DRAFT';
            newTemplate.MSD_CORE_HEQ_Template_Language__c = lstofFileMetadataCloned.size()>0?lstofFileMetadataCloned[0].MSD_CORE_HEQ_Template_Language__c:''; 
            newTemplate.MSD_CORE_HEQ_Comments__c = lstofFileMetadataCloned.size()>0?lstofFileMetadataCloned[0].MSD_CORE_HEQ_Comments__c:'';
            newTemplate.MSD_CORE_Thumbnail_URL__c = lstofFileMetadataCloned.size()>0?lstofFileMetadataCloned[0].MSD_CORE_Thumbnail_URL__c:'';
            newTemplate.MSD_CORE_HEQ_Template_Type__c = lstofFileMetadataCloned.size()>0 ? lstofFileMetadataCloned[0].MSD_CORE_HEQ_Template_Type__c: NULL;
            newTemplate.MSD_CORE_HEQ_Template_Language_Mapper__c = lstofFileMetadataCloned.size()>0 ? lstofFileMetadataCloned[0].MSD_CORE_HEQ_Template_Language_Mapper__c: NULL;
            newTemplate.MSD_CORE_Template_State__c = lstofFileMetadataCloned.size()>0?lstofFileMetadataCloned[0].MSD_CORE_Template_State__c:'';
            jobCode = lstofFileMetadataCloned.size()>0?lstofFileMetadataCloned[0].MSD_CORE_Job_Code__c:'';
            
            INSERT newTemplate;
           
            Map<String, Object> mapToBeSent = new Map<String, Object>();
            Object objRec = customizeTemplateId;
            Object objRec1 = '';
            mapToBeSent.put('template_id', objRec);
            mapToBeSent.put('user_id', objRec1);
            TemplateConfigWrapper wrapperinstance = (TemplateConfigWrapper)JSON.deserialize(getTemplateById(mapToBeSent).responseBody, TemplateConfigWrapper.class);//(TemplateConfigWrapper)JSON.deserialize(JSON.serialize(getTemplateById((Map<string, object>)JSON.deserializeUnTyped(reqStr)).responseBody), TemplateConfigWrapper.class);
            System.debug('### wrapperinstance '+wrapperinstance);
            if(wrapperinstance != NULL) {
                for(TemplateConfigWrapper.Canvas_configuration rec : wrapperinstance.canvas_configuration) {
                    System.debug('### rec '+rec);
                    MSD_CORE_HEQ_Template_File_Section__c recToBeCreated = new MSD_CORE_HEQ_Template_File_Section__c();
                    recToBeCreated.MSD_CORE_HEQ_Section_Id__c = String.ValueOf(rec.id);
                    recToBeCreated.MSD_CORE_HEQ_Type__c = String.ValueOf(rec.type);
                    recToBeCreated.MSD_CORE_HEQ_X_Coordinate__c = String.ValueOf(rec.x);
                    recToBeCreated.MSD_CORE_HEQ_Y_Coordinate__c = String.ValueOf(rec.y);
                    recToBeCreated.MSD_CORE_HEQ_Element_Name__c = String.ValueOf(rec.element_name);
                    recToBeCreated.MSD_COR_HEQ_Element_URL__c= String.ValueOf(rec.element_url);
                    recToBeCreated.MSD_CORE_HEQ_Width__c= String.ValueOf(rec.width);
                    recToBeCreated.MSD_CORE_HEQ_Height__c= String.ValueOf(rec.height);
                    recToBeCreated.MSD_CORE_HEQ_Customizable__c= String.ValueOf(rec.customizable).toLowerCase() == 'true'?true:false;
                    recToBeCreated.MSD_CORE_Page_Number__c= String.ValueOf(rec.page_number);
                    recToBeCreated.MSD_CORE_HEQ_TBT_Section_Id__c = String.ValueOf(rec.section_id);
                    recToBeCreated.MSD_CORE_HEQ_Template_File_Metadata__c = newTemplate.Id;
                    recToBeCreated.MSD_CORE_HEQ_Text_Placeholder__c = String.ValueOf(rec.text);
                    recToBeCreated.MSD_CORE_Font_Size__c = String.ValueOf(rec.font_size);
                    recToBeCreated.MSD_CORE_Font_Family__c = String.ValueOf(rec.font_family);
                    recToBeCreated.MSD_CORE_Color__c = String.ValueOf(rec.color);
                    lstOfSections.add(recToBeCreated);
                }
                INSERT lstOfSections;
                System.debug('### lstOfSections '+lstOfSections);
                
                for(MSD_CORE_HEQ_Template_File_Section__c rec : lstOfSections) {
                    mapOfZoneIdAndSectionIds.put(rec.MSD_CORE_HEQ_TBT_Section_Id__c, rec.Id);
                }
                
                System.debug('### mapOfZoneIdAndSectionIds '+mapOfZoneIdAndSectionIds);
                
                for(TemplateConfigWrapper.Mappings recInnerTemp2 : wrapperinstance.mappings) {
                    setOfModuleIds.add(recInnerTemp2.module_id);
                }
                
                System.debug('### setOfModuleIds '+setOfModuleIds);
                
                /*for(MSD_CORE_HEQ_Template_Module__c rec : [SELECT id, MSD_CORE_HEQ_Module_Id__c FROM MSD_CORE_HEQ_Template_Module__c WHERE MSD_CORE_HEQ_Module_Id__c IN:setOfModuleIds ]) {
                    mapOfModuleIdAndModuleIds.put(rec.MSD_CORE_HEQ_Module_Id__c, rec.Id);
                }*/
                
                /*for(MSD_CORE_HEQ_Template_Module__c rec : [SELECT id,  HEQ_Template_Module_Configuration__c, MSD_CORE_HEQ_Module_Id__c FROM MSD_CORE_HEQ_Template_Module__c WHERE HEQ_Template_Module_Configuration__c IN:setOfModuleIds ]) {
                    mapOfModuleIdAndModuleIds.put(rec.HEQ_Template_Module_Configuration__c, rec.Id);
                }*/
                
                System.debug('### mapOfModuleIdAndModuleIds '+mapOfModuleIdAndModuleIds);
                
                /*for(TemplateConfigWrapper.Mappings recInnerTemp2 : wrapperinstance.mappings) {                    
MSD_CORE_HEQ_Template_File_Mapping__c recTemp = new MSD_CORE_HEQ_Template_File_Mapping__c();
recTemp.MSD_CORE_HEQ_Zone_Id__c = recInnerTemp2.zone_id;
recTemp.MSD_CORE_HEQ_Template_Module__c = mapOfModuleIdAndModuleIds.get(recInnerTemp2.module_id);
recTemp.MSD_CORE_HEQ_Template_File_Section__c = mapOfZoneIdAndSectionIds.get(recInnerTemp2.zone_id);
recTemp.MSD_CORE_HEQ_Module_Name__c = recInnerTemp2.module_name;
lstOfMappings.add(recTemp);                    
}
INSERT lstOfMappings;*/
                
                List<MSD_CORE_HEQ_Template_Module_Config__c> lstOfModuleConfigs = new List<MSD_CORE_HEQ_Template_Module_Config__c>();
                lstOfModuleConfigs = [SELECT Id, MSD_CORE_Type__c, MSD_CORE_Help_Text__c, MSD_CORE_Validation_Error__c,
                                      MSD_CORE_Has_Images__c, MSD_CORE_Template_File_Metadata__c, MSD_CORE_HEQ_Template_Module_Config_Id__c,
                                      MSD_CORE_HEQ_Number_Of_Selection__c, MSD_CORE_Label__c                                      
                                      FROM MSD_CORE_HEQ_Template_Module_Config__c
                                      WHERE MSD_CORE_Template_File_Metadata__c =:customizeTemplateId];
                
                System.debug('### lstOfModuleConfigs '+lstOfModuleConfigs);
                
                Set<Id> setOfModuleConfigIds = new Set<Id>();
                List<MSD_CORE_HEQ_Template_Module_Config__c> lstOfModuleConfigsToBeCreated = new List<MSD_CORE_HEQ_Template_Module_Config__c>();
                
                for(MSD_CORE_HEQ_Template_Module_Config__c recToBeCloned : lstOfModuleConfigs) {
                    setOfModuleConfigIds.add(recToBeCloned.Id);
                    MSD_CORE_HEQ_Template_Module_Config__c recToBeCreated = new MSD_CORE_HEQ_Template_Module_Config__c();
                    recToBeCreated.MSD_CORE_Label__c = recToBeCloned.MSD_CORE_Label__c;
                    recToBeCreated.MSD_CORE_Type__c = recToBeCloned.MSD_CORE_Type__c;
                    recToBeCreated.MSD_CORE_Help_Text__c = recToBeCloned.MSD_CORE_Help_Text__c;
                    recToBeCreated.MSD_CORE_Validation_Error__c = recToBeCloned.MSD_CORE_Validation_Error__c;
                    recToBeCreated.MSD_CORE_Has_Images__c = recToBeCloned.MSD_CORE_Has_Images__c;
                    recToBeCreated.MSD_CORE_Template_File_Metadata__c = newTemplate.Id;
                    recToBeCreated.MSD_CORE_HEQ_Template_Module_Config_Id__c = recToBeCloned.MSD_CORE_HEQ_Template_Module_Config_Id__c;
                    recToBeCreated.MSD_CORE_HEQ_Number_Of_Selection__c = recToBeCloned.MSD_CORE_HEQ_Number_Of_Selection__c;
                    recToBeCreated.MSD_CORE_HEQ_Miscellaneous__c = recToBeCloned.Id;
                    lstOfModuleConfigsToBeCreated.add(recToBeCreated);
                }
                INSERT lstOfModuleConfigsToBeCreated;
                
                Map<Id, Id> mapOfOldAndNewConfigIds = new Map<Id, Id>();
                
                for(MSD_CORE_HEQ_Template_Module_Config__c recIterating : lstOfModuleConfigsToBeCreated) {
                    mapOfOldAndNewConfigIds.put(recIterating.MSD_CORE_HEQ_Miscellaneous__c, recIterating.Id);
                }
                
                
                List<MSD_CORE_HEQ_Template_Module__c> lstOfTemplateModules = new List<MSD_CORE_HEQ_Template_Module__c>();
                lstOfTemplateModules = [SELECT Id, Name, MSD_CORE_HEQ_Module_Id__c, MSD_CORE_HEQ_Design_Metadata__c, HEQ_Template_Module_Configuration__c, MSD_CORE_HEQ_Resource_Type__c, MSD_CORE_HEQ_Asset_Links__c
                                        FROM MSD_CORE_HEQ_Template_Module__c
                                        WHERE HEQ_Template_Module_Configuration__c IN:setOfModuleConfigIds];
                
                List<MSD_CORE_HEQ_Template_Module__c> lstOfTemplateModulesToBeCreated = new List<MSD_CORE_HEQ_Template_Module__c>();
                for(MSD_CORE_HEQ_Template_Module__c recToBeCloned : lstOfTemplateModules) {
                    MSD_CORE_HEQ_Template_Module__c recModuleToBeCreated = new MSD_CORE_HEQ_Template_Module__c();
                    recModuleToBeCreated.Name = recToBeCloned.Name;
                    recModuleToBeCreated.MSD_CORE_HEQ_Design_Metadata__c = recToBeCloned.MSD_CORE_HEQ_Design_Metadata__c;
                    recModuleToBeCreated.MSD_CORE_HEQ_Module_Id__c = recToBeCloned.MSD_CORE_HEQ_Module_Id__c;
                    recModuleToBeCreated.MSD_CORE_HEQ_Resource_Type__c =  recToBeCloned.MSD_CORE_HEQ_Resource_Type__c;
                    recModuleToBeCreated.MSD_CORE_HEQ_Asset_Links__c =  recToBeCloned.MSD_CORE_HEQ_Asset_Links__c;
                    recModuleToBeCreated.HEQ_Template_Module_Configuration__c = mapOfOldAndNewConfigIds.get(recToBeCloned.HEQ_Template_Module_Configuration__c);
                    lstOfTemplateModulesToBeCreated.add(recModuleToBeCreated);
                }
                INSERT lstOfTemplateModulesToBeCreated;
                
                for(MSD_CORE_HEQ_Template_Module__c rec : [SELECT id,  HEQ_Template_Module_Configuration__c, MSD_CORE_HEQ_Module_Id__c FROM MSD_CORE_HEQ_Template_Module__c WHERE HEQ_Template_Module_Configuration__c IN:mapOfOldAndNewConfigIds.values() ]) {
                    mapOfModuleIdAndModuleIds.put(rec.HEQ_Template_Module_Configuration__c, rec.Id);
                }
                
                List<MSD_CORE_HEQ_Template_Module_Options__c> lstOfModuleOptions = new List<MSD_CORE_HEQ_Template_Module_Options__c>();
                lstOfModuleOptions = [SELECT Id, MSD_CORE_Template_Module_Configuration__c, MSD_CORE_Checked__c,
                                      MSD_CORE_Label__c, Order__c, MSD_CORE_Thumbnail__c, MSD_CORE_HEQ_Option_Id__c
                                      FROM MSD_CORE_HEQ_Template_Module_Options__c
                                      WHERE MSD_CORE_Template_Module_Configuration__c IN:setOfModuleConfigIds];
                List<MSD_CORE_HEQ_Template_Module_Options__c> lstOfModuleOptionsToBeCreated = new List<MSD_CORE_HEQ_Template_Module_Options__c>();    
                
                Set<String> uniqueRecordId = new Set<String>();
                for(MSD_CORE_HEQ_Template_Module_Options__c recOption : lstOfModuleOptions){
                    /*Check added to prevent duplicates creation issue*/
                    string uniqueId = recOption.MSD_CORE_Template_Module_Configuration__c + '#' + recOption.MSD_CORE_Label__c;
                    if(uniqueRecordId.contains(uniqueId)){
                        continue;
                    }
                    MSD_CORE_HEQ_Template_Module_Options__c optionRec = new MSD_CORE_HEQ_Template_Module_Options__c();
                    optionRec.MSD_CORE_Checked__c = recOption.MSD_CORE_Checked__c;
                    optionRec.MSD_CORE_Label__c = recOption.MSD_CORE_Label__c;
                    optionRec.Order__c = recOption.Order__c;
                    optionRec.MSD_CORE_Thumbnail__c = recOption.MSD_CORE_Thumbnail__c;
                    optionRec.MSD_CORE_HEQ_Option_Id__c = recOption.Id;//recOption.MSD_CORE_HEQ_Option_Id__c;
                    optionRec.MSD_CORE_Template_Module_Configuration__c = mapOfOldAndNewConfigIds.get(recOption.MSD_CORE_Template_Module_Configuration__c);
                    uniqueRecordId.add(uniqueId);
                    lstOfModuleOptionsToBeCreated.add(optionRec);
                }                
                INSERT lstOfModuleOptionsToBeCreated;
                
                for(TemplateConfigWrapper.Mappings recInnerTemp2 : wrapperinstance.mappings) {                    
                    MSD_CORE_HEQ_Template_File_Mapping__c recTemp = new MSD_CORE_HEQ_Template_File_Mapping__c();
                    recTemp.MSD_CORE_HEQ_Zone_Id__c = recInnerTemp2.zone_id;//mapOfZoneIdAndSectionIds.get(recInnerTemp2.zone_id);
                    recTemp.MSD_CORE_HEQ_Template_Module__c = mapOfModuleIdAndModuleIds.get(mapOfOldAndNewConfigIds.get(recInnerTemp2.module_id));
                    recTemp.MSD_CORE_HEQ_Template_File_Section__c = mapOfZoneIdAndSectionIds.get(recInnerTemp2.zone_id);
                    recTemp.MSD_CORE_HEQ_Module_Name__c = recInnerTemp2.module_name;
                    recTemp.MSD_CORE_Module_Configuration_Id__c = mapOfOldAndNewConfigIds.get(recInnerTemp2.module_id);//recInnerTemp2.module_id; //mapOfOldAndNewConfigIds.get(recInnerTemp2.module_id);
                    lstOfMappings.add(recTemp); 
                    //recTemp.MSD_CORE_HEQ_Template_Module__c = recInnerTemp2.module_id;
                }
                INSERT lstOfMappings;
                
                returnValue = String.valueOf(newTemplate.Id)+';'+jobCode;
            }
        } catch (Exception e) {
            System.debug('### Exception Occured '+e.getMessage() + ' -- '+e.getLineNumber());
            throw e;
        }
        return returnValue;
    }
    
    global static MSD_CORE_HEQ_TemplateServiceDispatcher.ResponseWrapper updateTemplateResource(String reqJSON) {
        MSD_CORE_HEQ_TemplateServiceDispatcher.ResponseWrapper res;
        TemplateConfigWrapper wrapperinstance = (TemplateConfigWrapper)JSON.deserialize(reqJSON, TemplateConfigWrapper.class);
        String sfTemplateId  = wrapperinstance.template_id!= NULL? wrapperinstance.template_id:'';
        
        if (String.isNotBlank(sfTemplateId)) {
            try {
                List<MSD_CORE_HEQ_Template_File_Metadata__c> lstOfFileMetadata = new List<MSD_CORE_HEQ_Template_File_Metadata__c>();
                List<MSD_CORE_HEQ_Template_File_Mapping__c> lstOfMappings = new List<MSD_CORE_HEQ_Template_File_Mapping__c>();
                List<MSD_CORE_HEQ_Template_File_Section__c> lstOfSections = new List<MSD_CORE_HEQ_Template_File_Section__c>();
                Set<String> setOfZoneIds = new Set<String>();
                Set<String> setOfModuleIds = new Set<String>();
                Set<String> setOfExistingSectionIds = new Set<String>();
                Map<String, String> mapOfZoneIdAndSectionIds = new Map<String, String>();
                Map<String, String> mapOfModuleIdAndModuleIds = new Map<String, String>();
                
                lstOfFileMetadata = [SELECT Id, MSD_CORE_Job_Code__c, MSD_CORE_User_Id__c, MSD_CORE_HEQ_Template_Id__c,
                                     Name, MSD_CORE_HEQ_Template_Language__c, MSD_CORE_Status__c, MSD_CORE_Template_State__c,
                                     MSD_CORE_HEQ_Comments__c, MSD_CORE_Thumbnail_URL__c, MSD_CORE_HEQ_Resource_Status__c 
                                     FROM MSD_CORE_HEQ_Template_File_Metadata__c WHERE Id = :sfTemplateId ];
                
                System.debug('### sfTemplateId '+sfTemplateId);
                System.debug('### lstOfFileMetadata '+lstOfFileMetadata);
                
                if(lstOfFileMetadata.size()>0) {
                    lstOfFileMetadata[0].MSD_CORE_HEQ_Resource_Status__c = wrapperinstance.status;
                    lstOfFileMetadata[0].Name = wrapperinstance.design_name ;
                    lstOfFileMetadata[0].MSD_CORE_HEQ_Comments__c = wrapperinstance.comments ;
                    lstOfFileMetadata[0].MSD_CORE_Template_State__c = wrapperinstance.template_state;
                    
                    UPDATE lstOfFileMetadata[0];
                    
                    List<MSD_CORE_HEQ_Template_File_Section__c> lstOfFileSectionsToBeUpdated = new List<MSD_CORE_HEQ_Template_File_Section__c>();
                    List<MSD_CORE_HEQ_Template_File_Section__c> lstOfFileSectionsMain = new List<MSD_CORE_HEQ_Template_File_Section__c>();
                    lstOfFileSectionsMain = [SELECT Id, MSD_CORE_HEQ_Section_Id__c, MSD_CORE_HEQ_TBT_Section_Id__c, MSD_CORE_HEQ_Original_Element_Url__c,MSD_CORE_HEQ_Text_Placeholder__c,
                                             MSD_CORE_Font_Size__c, MSD_CORE_Font_Family__c, MSD_CORE_Color__c FROM MSD_CORE_HEQ_Template_File_Section__c where MSD_CORE_HEQ_Template_File_Metadata__c =:sfTemplateId];
                    
                    for(TemplateConfigWrapper.Canvas_configuration recInnerTemp3 : wrapperinstance.Canvas_configuration) {
                        for(MSD_CORE_HEQ_Template_File_Section__c recUpdate : lstOfFileSectionsMain) {
                            if(recUpdate.MSD_CORE_HEQ_TBT_Section_Id__c == recInnerTemp3.section_id) {
                                recUpdate.MSD_CORE_HEQ_Original_Element_Url__c = recInnerTemp3.placeholder;
                                recUpdate.MSD_COR_HEQ_Element_URL__c= String.ValueOf(recInnerTemp3.element_url);
                                recUpdate.MSD_CORE_HEQ_Text_Placeholder__c = String.ValueOf(recInnerTemp3.text);
                                lstOfFileSectionsToBeUpdated.add(recUpdate);
                                break;
                            }                            
                        }
                    }
                    
                    /*Joshi & Sai: Temp fix for duplicate Id issue, need to find the cause and fix --start--
                    set<MSD_CORE_HEQ_Template_File_Section__c> dupeRemoveSet = new set<MSD_CORE_HEQ_Template_File_Section__c>();
                    dupeRemoveSet.addAll(lstOfFileSectionsToBeUpdated);
                    lstOfFileSectionsToBeUpdated = new List<MSD_CORE_HEQ_Template_File_Section__c>();
                    lstOfFileSectionsToBeUpdated.addAll(dupeRemoveSet);
                     Temp fix for duplicate Id issue, need to find the cause and fix --start--*/
                    if(lstOfFileSectionsToBeUpdated.size()>0) {
                        UPDATE lstOfFileSectionsToBeUpdated;
                    }
                    
                    List<MSD_CORE_HEQ_Template_File_Mapping__c> lstOfFileMappingsToBeUpdated = new List<MSD_CORE_HEQ_Template_File_Mapping__c>();
                    lstOfFileMappingsToBeUpdated = [SELECT Id, MSD_CORE_HEQ_Zone_Id__c, MSD_CORE_HEQ_Template_Module__c, 
                                                    MSD_CORE_HEQ_Module_Name__c, MSD_CORE_HEQ_Template_Module__r.MSD_CORE_HEQ_Module_Id__c
                                                    FROM MSD_CORE_HEQ_Template_File_Mapping__c 
                                                    WHERE MSD_CORE_HEQ_Template_File_Section__r.MSD_CORE_HEQ_Template_File_Metadata__c = :sfTemplateId];
                    
                    
                    Integer index=0;
                    for(TemplateConfigWrapper.Mappings recInnerTemp2 : wrapperinstance.mappings) {
                        for(;index<lstOfFileMappingsToBeUpdated.size();) {
                            if(lstOfFileMappingsToBeUpdated[index].MSD_CORE_HEQ_Template_Module__r.MSD_CORE_HEQ_Module_Id__c == recInnerTemp2.module_id) {
                                lstOfFileMappingsToBeUpdated[index].MSD_CORE_HEQ_Asset_Link__c = recInnerTemp2.asset_link;
                                index++;
                                break;
                            }
                            index++;
                        }                        
                    }
                    
                    UPDATE lstOfFileMappingsToBeUpdated;
                    
                    res = new MSD_CORE_HEQ_TemplateServiceDispatcher.ResponseWrapper(201, JSON.serialize('Success'));
                    System.debug('### res '+res);
                }  else {
                    res = new MSD_CORE_HEQ_TemplateServiceDispatcher.ResponseWrapper(200, JSON.serialize(new Map<String, Object>{'error' => 'No records found'}));
                }              
                
            } catch(Exception ex) {
                res = new MSD_CORE_HEQ_TemplateServiceDispatcher.ResponseWrapper(500, JSON.serialize(new Map<String, Object>{'error:' => ex.getMessage(),'\nerrorStackTrace:' => ex.getStackTraceString()}));
            }
        } else {
            // Return error if parameters are missing
            res = new MSD_CORE_HEQ_TemplateServiceDispatcher.ResponseWrapper(400, JSON.serialize(new Map<String, Object>{'error' => 'Missing required parameters: Template_Id'}));
        }
        return res;
    }    
    
    global static MSD_CORE_HEQ_TemplateServiceDispatcher.ResponseWrapper updateLangageByCustomer(Map<string, object> requestParamsMap) {
        
        MSD_CORE_HEQ_TemplateServiceDispatcher.ResponseWrapper res;        
        
        try {            
            String master_template_id = requestParamsMap.get('master_template_id') != NULL? (String)requestParamsMap.get('master_template_id'):'';
            String user_id = requestParamsMap.get('user_id') != NULL? (String)requestParamsMap.get('user_id'):'';
            String language_selected = requestParamsMap.get('language_selected') != NULL? (String)requestParamsMap.get('language_selected'):'';
            
            System.debug('### master_template_id '+master_template_id);
            System.debug('### user_id '+user_id);
            System.debug('### language_selected '+language_selected);
            
            List<MSD_CORE_HEQ_Template_File_Metadata__c> lstOfFileMetadata = new List<MSD_CORE_HEQ_Template_File_Metadata__c>();
            List<MSD_CORE_HEQ_Template_File_Metadata__c> lstOfFileMetadataToBeChecked = new List<MSD_CORE_HEQ_Template_File_Metadata__c>();
            List<MSD_CORE_HEQ_Template_File_Metadata__c> lstOfFileMetadataToBeChecked1 = new List<MSD_CORE_HEQ_Template_File_Metadata__c>();
            Map<String, Object> mapToBeSent = new Map<String, Object>();
            
            // Here we are checking if any template is having the master template as parent be it of any language
            // After that we can also check
            lstOfFileMetadata = [SELECT Id, MSD_CORE_Job_Code__c, MSD_CORE_User_Id__c, MSD_CORE_HEQ_Template_Id__c, MSD_CORE_HEQ_Template_Type__c, MSD_CORE_Template_State__c,
                                 Name, MSD_CORE_HEQ_Template_Language__c, MSD_CORE_Status__c, MSD_CORE_Parent_Template__c, MSD_CORE_Parent_Template__r.MSD_CORE_HEQ_Template_Language_Mapper__c,
                                 MSD_CORE_HEQ_Comments__c, MSD_CORE_Thumbnail_URL__c, MSD_CORE_HEQ_Template_Language_Mapper__c
                                 FROM MSD_CORE_HEQ_Template_File_Metadata__c 
                                 WHERE MSD_CORE_Parent_Template__c = :master_template_id 
                                 AND MSD_CORE_HEQ_Cloned_User__c =:user_id];
            
            System.debug('### lstOfFileMetadata '+lstOfFileMetadata);
            
            if(lstOfFileMetadata.size()>0) {
                
                // Here we get the language mapper from the lstOfFileMetadata and check with that language mapper
                // any template is related with our language and if yes then that template will become our
                // master template which has to be the parent of the other template or has to be cloned
                // We are under assumption that 
                lstOfFileMetadataToBeChecked1 = [SELECT Id, MSD_CORE_Job_Code__c, MSD_CORE_User_Id__c, MSD_CORE_HEQ_Template_Id__c,
                                                 Name, MSD_CORE_HEQ_Template_Language__c, MSD_CORE_Status__c,MSD_CORE_Template_State__c,
                                                 MSD_CORE_HEQ_Comments__c, MSD_CORE_Thumbnail_URL__c, MSD_CORE_HEQ_Customization_Id__c, 
                                                 MSD_CORE_HEQ_Template_Language_Mapper__c
                                                 FROM MSD_CORE_HEQ_Template_File_Metadata__c 
                                                 WHERE MSD_CORE_HEQ_Template_Language_Mapper__c =: lstOfFileMetadata[0].MSD_CORE_Parent_Template__r.MSD_CORE_HEQ_Template_Language_Mapper__c
                                                 AND MSD_CORE_HEQ_Template_Language__c =:language_selected];
                
                lstOfFileMetadataToBeChecked = [SELECT Id, MSD_CORE_Job_Code__c, MSD_CORE_User_Id__c, MSD_CORE_HEQ_Template_Id__c,MSD_CORE_Template_State__c,
                                                Name, MSD_CORE_HEQ_Template_Language__c, MSD_CORE_Status__c, MSD_CORE_Parent_Template__c, MSD_CORE_Parent_Template__r.MSD_CORE_HEQ_Template_Language_Mapper__c,
                                                MSD_CORE_HEQ_Comments__c, MSD_CORE_Thumbnail_URL__c, MSD_CORE_HEQ_Template_Language_Mapper__c
                                                FROM MSD_CORE_HEQ_Template_File_Metadata__c 
                                                WHERE MSD_CORE_Parent_Template__c = :lstOfFileMetadataToBeChecked1[0].Id 
                                                AND MSD_CORE_HEQ_Cloned_User__c =:user_id
                                                AND MSD_CORE_HEQ_Template_Language__c =:language_selected
                                                AND MSD_CORE_HEQ_Resource_Status__c = 'DRAFT'];
                
                System.debug('### lstOfFileMetadataToBeChecked '+lstOfFileMetadataToBeChecked);
                
                if(lstOfFileMetadataToBeChecked.size()>0) {
                    Object objRec = lstOfFileMetadataToBeChecked[0].Id;
                    Object objRec1 = '';
                    mapToBeSent.put('template_id', objRec);
                    mapToBeSent.put('user_id', objRec1);
                    res = getTemplateById(mapToBeSent);
                } else {
                    /*lstOfFileMetadataToBeChecked = [SELECT Id, MSD_CORE_Job_Code__c, MSD_CORE_User_Id__c, MSD_CORE_HEQ_Template_Id__c,
Name, MSD_CORE_HEQ_Template_Language__c, MSD_CORE_Status__c,
MSD_CORE_HEQ_Comments__c, MSD_CORE_Thumbnail_URL__c, MSD_CORE_HEQ_Template_Language_Mapper__c
FROM MSD_CORE_HEQ_Template_File_Metadata__c 
WHERE MSD_CORE_HEQ_Template_Language_Mapper__c =: lstOfFileMetadata[0].MSD_CORE_HEQ_Template_Language_Mapper__c
AND MSD_CORE_HEQ_Template_Language__c =:language_selected];*/
                    
                    System.debug('### lstOfFileMetadataToBeChecked1 '+lstOfFileMetadataToBeChecked1);
                    
                    if(lstOfFileMetadataToBeChecked1.size()>0) {
                        String tempIdCreated = cloneTemplate(lstOfFileMetadataToBeChecked1[0].Id, user_id);
                        List<String> lstOfVal = new List<String>();
                        lstOfVal = tempIdCreated.split(';');
                        Object objRec = lstOfVal.size()>0?lstOfVal[0]:NULL;
                        Object objRec1 = '';
                        mapToBeSent.put('template_id', objRec);
                        mapToBeSent.put('user_id', objRec1);
                        res = getTemplateById(mapToBeSent);
                    }
                }
            }
        } catch(Exception ex) {
            res = new MSD_CORE_HEQ_TemplateServiceDispatcher.ResponseWrapper(500, JSON.serialize(new Map<String, Object>{'error:' => ex.getMessage(),'\nerrorStackTrace:' => ex.getStackTraceString()}));
        }
        return res;        
    }
    
    global static MSD_CORE_HEQ_TemplateServiceDispatcher.ResponseWrapper createLanguageMapper(Map<string, object> requestParamsMap) {
        String templateIds = requestParamsMap.get('template_ids') != NULL? (String)requestParamsMap.get('template_ids'):'';
        String templateName = requestParamsMap.get('template_name') != NULL? (String)requestParamsMap.get('template_name'):'';
        MSD_CORE_HEQ_TemplateServiceDispatcher.ResponseWrapper res;
        System.debug('### templateIds '+templateIds);
        try {
            List<String> lstOfTemplateIds = String.ValueOf(templateIds).split(',');
            System.debug('### lstOfTemplateIds '+lstOfTemplateIds);
            List<MSD_CORE_HEQ_Template_File_Metadata__c> lstOfFileMetadata = new List<MSD_CORE_HEQ_Template_File_Metadata__c>();
            lstOfFileMetadata = [SELECT Id, MSD_CORE_HEQ_Template_Language__c, MSD_CORE_HEQ_Template_Language_Mapper__c
                                 FROM MSD_CORE_HEQ_Template_File_Metadata__c
                                 WHERE ID in:lstOfTemplateIds];
            Set<String> setOflanguages = new Set<String>();
            String mapperId = '';
            String languages = '';
            for(MSD_CORE_HEQ_Template_File_Metadata__c rec : lstOfFileMetadata) {
                //languages +=rec.MSD_CORE_HEQ_Template_Language__c+';';
                setOflanguages.add(rec.MSD_CORE_HEQ_Template_Language__c);
                if(rec.MSD_CORE_HEQ_Template_Language_Mapper__c != NULL) {
                    mapperId = rec.MSD_CORE_HEQ_Template_Language_Mapper__c;    
                }                
            }
            languages = String.join(setOflanguages, ';');
            System.debug('### languages '+languages);
            System.debug('### mapperId '+mapperId);
            if(mapperId != '') {                
                for(MSD_CORE_HEQ_Template_File_Metadata__c rec : lstOfFileMetadata) {
                    rec.MSD_CORE_HEQ_Template_Language_Mapper__c = mapperId;
                }
                System.debug('### lstOfFileMetadata '+lstOfFileMetadata);
                UPDATE lstOfFileMetadata;
            } else {
                MSD_CORE_HEQ_Template_Language_Mapper__c recToBeCreated = new MSD_CORE_HEQ_Template_Language_Mapper__c();
                recToBeCreated.MSD_CORE_HEQ_Languages_Supported__c = languages;
                recToBeCreated.Name = templateName;
                INSERT recToBeCreated;
                for(MSD_CORE_HEQ_Template_File_Metadata__c rec : lstOfFileMetadata) {
                    rec.MSD_CORE_HEQ_Template_Language_Mapper__c = recToBeCreated.Id;
                }
                System.debug('### lstOfFileMetadata 2 '+lstOfFileMetadata);
                UPDATE lstOfFileMetadata;
            }
            res = new MSD_CORE_HEQ_TemplateServiceDispatcher.ResponseWrapper(201, JSON.serialize('Success'));
        } catch(Exception ex) {
            res = new MSD_CORE_HEQ_TemplateServiceDispatcher.ResponseWrapper(500, JSON.serialize(new Map<String, Object>{'error:' => ex.getMessage(),'\nerrorStackTrace:' => ex.getStackTraceString()}));
        }
        return res;
    }
    
    global static MSD_CORE_HEQ_TemplateServiceDispatcher.ResponseWrapper getListOfLanguageMapper() {
        MSD_CORE_HEQ_TemplateServiceDispatcher.ResponseWrapper res;
        try {
            List<MSD_CORE_HEQ_Template_File_Metadata__c> lstOfFileMetadata = new List<MSD_CORE_HEQ_Template_File_Metadata__c>();
            lstOfFileMetadata = [SELECT Id, MSD_CORE_HEQ_Template_Language_Mapper__c, MSD_CORE_HEQ_Template_Language__c, MSD_CORE_HEQ_Template_Language_Mapper__r.Name
                                 FROM MSD_CORE_HEQ_Template_File_Metadata__c
                                 WHERE MSD_CORE_HEQ_Template_Language_Mapper__c != NULL];
            res = new MSD_CORE_HEQ_TemplateServiceDispatcher.ResponseWrapper(200, TemplateConfigWrapper.createListOfLanguageWrapper(lstOfFileMetadata));
        }catch(Exception ex) {
            res = new MSD_CORE_HEQ_TemplateServiceDispatcher.ResponseWrapper(500, JSON.serialize(new Map<String, Object>{'error:' => ex.getMessage(),'\nerrorStackTrace:' => ex.getStackTraceString()}));
        }
        return res;
    }

     /*This method is used for expiring all related records when the design file expires in VVPM*/
    // global static MSD_CORE_HEQ_TemplateServiceDispatcher.ResponseWrapper expireAllRelatedRecords(List<String> jobCodes){
    //     //List<String> jobCodes = strJobCodes.split(',');
    //     MSD_CORE_HEQ_TemplateServiceDispatcher.ResponseWrapper res;
    //     if(jobCodes != NULL && !jobCodes.isEmpty()){
    //         try {
    //             expireAllRelatedDesigns(jobCodes);
    //             expireRelatedTemplates(jobCodes);
    //             expireAllRelatedResources(jobCodes);
    //             res = new MSD_CORE_HEQ_TemplateServiceDispatcher.ResponseWrapper(201, JSON.serialize('Success'));
    //         }
    //         catch(Exception ex) {
    //             res = new MSD_CORE_HEQ_TemplateServiceDispatcher.ResponseWrapper(500, JSON.serialize(new Map<String, Object>{'error:' => ex.getMessage(),'\nerrorStackTrace:' => ex.getStackTraceString()}));
    //         }
            
    //     }
    //     else{
    //         res = new MSD_CORE_HEQ_TemplateServiceDispatcher.ResponseWrapper(400, JSON.serialize(new Map<String, Object>{'error:' => 'Missing required parameter: job_codes'}));
    //     }
    //     return res;
    // }
    
    /*This method is used for updating metadata all related design metadata when there are metadata changes in VVPM*/
    private static void updateAllRelatedDesigns(Map<String, Map<String, object>> syncDataMap){
        List<MSD_CORE_HEQ_Design_Metadata__c> listDesignMDT = [SELECT Name, Id, MSD_CORE_Status__c, 
                                                               MSD_CORE_Job_Code__c, MSD_CORE_Expiration_Date__c
                                                               FROM MSD_CORE_HEQ_Design_Metadata__c 
                                                               WHERE MSD_CORE_Job_Code__c in: syncDataMap.keyset()]; 
        List<MSD_CORE_HEQ_Design_Metadata__c> listDesignMDTUpdate = new List<MSD_CORE_HEQ_Design_Metadata__c>();
        for(MSD_CORE_HEQ_Design_Metadata__c rec: listDesignMDT){
            Map<String, object> syncDataInnerMap = syncDataMap.get(rec.MSD_CORE_Job_Code__c);
            rec.Name = (String)syncDataInnerMap.get('name');
            rec.MSD_CORE_Expiration_Date__c = Date.valueOf((String)syncDataInnerMap.get('expiryDate'));
            if(syncDataInnerMap.get('status') != NULL && ((String)syncDataInnerMap.get('status')).equalsIgnoreCase(System.Label.MSD_CORE_HEQ_Expired)){
                rec.MSD_CORE_Status__c = System.Label.MSD_CORE_HEQ_Expired;
            }
            listDesignMDTUpdate.add(rec);
        }

        if(listDesignMDTUpdate.size() > 0){
            update listDesignMDTUpdate;
        }    
    }

    /*This method is used for updating metadata in all related templates when there are metadata changes in VVPM*/
    private static void updateRelatedTemplates(Map<String, Map<String, object>> syncDataMap){
        Map<Id, String> mapOfLanguageMappersIdsAndLanguage = new Map<Id, String>();
        List<MSD_CORE_HEQ_Template_File_Metadata__c> lstTemplateFileMDT = [SELECT Id, Name, MSD_CORE_Status__c,
                                                                            MSD_CORE_HEQ_Template_Language_Mapper__c, MSD_CORE_HEQ_Template_Language__c,  
                                                                            MSD_CORE_Job_Code__c, MSD_CORE_Expiration_Date__c 
                                                                            FROM MSD_CORE_HEQ_Template_File_Metadata__c 
                                                                            WHERE MSD_CORE_Job_Code__c in: syncDataMap.keyset()];
        List<MSD_CORE_HEQ_Template_File_Metadata__c> lstTemplateFileMDTUpdate = new List<MSD_CORE_HEQ_Template_File_Metadata__c>();
        for(MSD_CORE_HEQ_Template_File_Metadata__c rec : lstTemplateFileMDT){
            Map<String, object> syncDataInnerMap = syncDataMap.get(rec.MSD_CORE_Job_Code__c);
            rec.Name = (String)syncDataInnerMap.get('name');
            //rec.MSD_CORE_Expiration_Date__c = (Date)syncDataInnerMap.get('expiryDate');
            if(syncDataInnerMap.get('status') != NULL && ((String)syncDataInnerMap.get('status')).equalsIgnoreCase(System.Label.MSD_CORE_HEQ_Expired)){
                rec.MSD_CORE_Status__c = System.Label.MSD_CORE_HEQ_Expired;
                if(rec.MSD_CORE_HEQ_Template_Language_Mapper__c != NULL) {
                    mapOfLanguageMappersIdsAndLanguage.put(rec.MSD_CORE_HEQ_Template_Language_Mapper__c, rec.MSD_CORE_HEQ_Template_Language__c != NULL ? rec.MSD_CORE_HEQ_Template_Language__c:'' );
                }                
            }
            lstTemplateFileMDTUpdate.add(rec);

        }
        if(lstTemplateFileMDTUpdate.size() > 0){
            update lstTemplateFileMDTUpdate;
        }
        List<MSD_CORE_HEQ_Template_Language_Mapper__c> lstOfLanguageMapperToBeUpdated = new List<MSD_CORE_HEQ_Template_Language_Mapper__c>();
        List<MSD_CORE_HEQ_Template_Language_Mapper__c> lstOfLanguageMapper = new List<MSD_CORE_HEQ_Template_Language_Mapper__c>();
        lstOfLanguageMapper = [select id, MSD_CORE_HEQ_Languages_Supported__c 
                               from MSD_CORE_HEQ_Template_Language_Mapper__c 
                               where Id in: mapOfLanguageMappersIdsAndLanguage.KeySet()];
        if(lstOfLanguageMapper.size()>0) {
            for(MSD_CORE_HEQ_Template_Language_Mapper__c rec : lstOfLanguageMapper) {
                String langSupported = '';
                Set<String> setOfLngSupported = new Set<String>();
                setOfLngSupported = new Set<String>(rec.MSD_CORE_HEQ_Languages_Supported__c.split(';'));
                if(setOfLngSupported.contains(mapOfLanguageMappersIdsAndLanguage.get(rec.Id))) {
                    setOfLngSupported.remove(mapOfLanguageMappersIdsAndLanguage.get(rec.Id));
                    for(String recStr : setOfLngSupported) {
                        langSupported += recStr+';';
                    }
                    rec.MSD_CORE_HEQ_Languages_Supported__c = langSupported.removeEnd(';');
                    lstOfLanguageMapperToBeUpdated.add(rec);
                }                
            }
        }
        Database.update(lstOfLanguageMapperToBeUpdated, false);                    
    } 

    /*This method is used for updating metadata of all related resources when there are metadata changes in VVPM*/
    private static void updateContentVersionRecords(Map<String, Map<String, object>> syncDataMap){
        List<ContentVersion> listCV = [SELECT Id, MSD_CORE_Resource_Code__c, Title, MSD_CORE_Expiration_Date__c, MSD_CORE_Status__c 
                                        FROM ContentVersion WHERE IsMajorVersion = TRUE AND IsLatest = TRUE AND MSD_CORE_Resource_Code__c in: syncDataMap.keyset()]; 
        List<ContentVersion> listCVUpdate = new List<ContentVersion>();
        for(ContentVersion cv: listCV){
            Map<String, object> syncDataInnerMap = syncDataMap.get(cv.MSD_CORE_Resource_Code__c);
            cv.Title = (String)syncDataInnerMap.get('name');
            cv.MSD_CORE_Expiration_Date__c = Date.valueOf((String)syncDataInnerMap.get('expiryDate'));
            if(syncDataInnerMap.get('status') != NULL && ((String)syncDataInnerMap.get('status')).equalsIgnoreCase(System.Label.MSD_CORE_HEQ_Expired)){
                cv.MSD_CORE_Status__c = System.Label.MSD_CORE_HEQ_Expired;
            }
            
            listCVUpdate.add(cv);
        }

        if(listCVUpdate.size() > 0){
            update listCVUpdate;
        }    
    }

    public static MSD_CORE_HEQ_TemplateServiceDispatcher.ResponseWrapper syncMetaDataForRelatedRecords(List<Object> objList){
        MSD_CORE_HEQ_TemplateServiceDispatcher.ResponseWrapper res;
        try{
            if(objList != NULL && objList.size() > 0){
                Map<String, Map<String, object>> syncDataMap = new Map<String, Map<String, object>>();           
                for(Object obj : objList){
                    Map<String, Object> requestMap = (Map<String, Object>) obj;
                    string jobCode = (String)requestMap.get('job_code');
                    String name = (String)requestMap.get('name');
                    String expiryDate = (String)requestMap.get('expiry_date');
                    String status = (String)requestMap.get('status');

                    Map<String, String> syncDataInnerMap = new Map<String, String>();
                    syncDataInnerMap.put('name', name);
                    syncDataInnerMap.put('expiryDate', expiryDate);
                    syncDataInnerMap.put('status', status);

                    syncDataMap.put(jobCode, syncDataInnerMap);
                }
                updateAllRelatedDesigns(syncDataMap);
                updateRelatedTemplates(syncDataMap);
                updateContentVersionRecords(syncDataMap);
                res = new MSD_CORE_HEQ_TemplateServiceDispatcher.ResponseWrapper(201, JSON.serialize('Success'));
            }        
        }
        Catch(Exception ex){
            res = new MSD_CORE_HEQ_TemplateServiceDispatcher.ResponseWrapper(500, JSON.serialize(new Map<String, Object>{'error:' => ex.getMessage(),'\nerrorStackTrace:' => ex.getStackTraceString()}));
        }
        return res;
    }
    
}