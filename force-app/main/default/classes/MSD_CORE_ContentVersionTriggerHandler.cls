/**
* Component Name:      	MSD_CORE_ContentVersionTriggerHandler
* Created By:          	Ravi Modi (Focal CXM)
* @Description  		Hanlder class of MSD_CORE_ContentVersion Trigger
* Test Class:          
*/

public class MSD_CORE_ContentVersionTriggerHandler {
    
    List<ContentVersion> recordNewList = new List<ContentVersion>();
    List<ContentVersion> recordOldList = new List<ContentVersion>();
    Map<Id, ContentVersion> recordNewMap = new Map<Id, ContentVersion>();
    Map<Id, ContentVersion> recordOldMap = new Map<Id, ContentVersion>();
    Boolean isInsert,isUpdate  = false;
    public static boolean recursionController = true;
    public static boolean recursionControllerFulfillment = false;
    public static boolean isSyncJobRun = false;
        
    public MSD_CORE_ContentVersionTriggerHandler(List<ContentVersion> newList, boolean isInsert, List<ContentVersion> oldList, boolean isUpdate,  Map<Id, ContentVersion> newMap, Map<Id, ContentVersion> oldMap) {
        this.recordNewList = newList;
        this.recordOldList = oldList;
        this.recordNewMap = newMap;
        this.recordOldMap = oldMap;
        this.isInsert = isInsert;
        this.isUpdate = isUpdate;
    }
    
    /**
    * @description beforeInsertEvent Called when record is created
    * @return Void
    */
    public void beforeInsertEvent(List<ContentVersion> newList){
        System.debug('### We are Here Again ');
        Set<String> setOfParentTemplateIds = new Set<String>();
        Map<Id, ContentVersion> mapOfCV = new Map<Id, ContentVersion>();
        Map<String, String> mapOfCVAndCode = new Map<String, String>();
        try {
            for(ContentVersion rec : newList) {
                if(rec.MSD_CORE_HEQ_Content_Type__c == 'Personalized') {
                    setOfParentTemplateIds.add(rec.MSD_CORE_Resource_Code__c);
                }
                if(rec.MSD_CORE_HEQ_Content_Type__c == 'Customizable') {
                    rec.MSD_CORE_Is_Active__c = TRUE;
                    setOfParentTemplateIds.add(rec.MSD_CORE_Resource_Code__c);
                }
            }
            System.debug('### setOfParentTemplateIds '+setOfParentTemplateIds);
            System.debug('### mapOfCV '+mapOfCV);
            List<ContentVersion> lstOfContentVersion = new List<ContentVersion>();
            lstOfContentVersion = [SELECT Id, MSD_CORE_Resource_Code__c, MSD_CORE_HEQ_Associated_Template__c, MSD_CORE_Fulfillment_Method__c 
                                   FROM ContentVersion
                                   WHERE MSD_CORE_Resource_Code__c IN: setOfParentTemplateIds 
                                   AND IsLatest = TRUE AND IsMajorVersion = true 
                                   AND MSD_CORE_HEQ_Content_Type__c ='Customizable' AND MSD_CORE_Status__c != 'Draft' AND MSD_CORE_Fulfillment_Method__c != NULL ];
            for(ContentVersion rec : lstOfContentVersion) {
                System.debug('### rec '+rec);
                Set<String> setTemp = new Set<String>((rec.MSD_CORE_Fulfillment_Method__c).split(';'));
                mapOfCVAndCode.put(rec.MSD_CORE_Resource_Code__c,rec.MSD_CORE_Fulfillment_Method__c);
            }
            
            for(ContentVersion rec : newList) {
                if(rec.MSD_CORE_HEQ_Content_Type__c == 'Personalized') {
                    rec.MSD_CORE_Fulfillment_Method__c = mapOfCVAndCode.get(rec.MSD_CORE_Resource_Code__c);
                    rec.MSD_CORE_Is_Active__c = true;
                }
                if(rec.MSD_CORE_HEQ_Content_Type__c == 'Customizable' && rec.MSD_CORE_Status__c == 'Draft') {
                    rec.MSD_CORE_Fulfillment_Method__c = mapOfCVAndCode.get(rec.MSD_CORE_Resource_Code__c);
                }
                System.debug('### rec '+rec);
            }
            System.debug('### finish ');
            
        } catch(Exception ex) {
            System.debug('Message: ' + ex.getMessage());
            System.debug('Line number: ' + ex.getLineNumber());
        }
        
    }
    
    /**
    * @description afterInsertEvent Called when record is created
    * @return Void
    */
    public void afterInsertEvent(){
        List<User> lstOfUser = new List<User>();
        List<String> profileNames = new List<String>();
        for (String name : LABEL.MSD_CORE_HEQ_CVTriggerProfile.split(',')) {
            profileNames.add(name.trim());
        }

		lstOfUser = [SELECT id, ProfileId 
					 FROM USER 
					 WHERE profile.name IN: profileNames 
					 AND ID = :UserInfo.getuserId()];

        if(lstOfUser.size()>0) {
           List<ContentVersion> cvList = new List<ContentVersion> ();
            for(ContentVersion rec : recordNewList) {
                if(rec.MSD_CORE_HEQ_Content_Type__c != 'Personalized') {
                    cvList.add(rec);
                }
            }
            if (cvList != null && !cvList.isEmpty()) {
                Set<Id> cvIds = new Set<Id>();
                for (ContentVersion cv : cvList) {
                    if (cv != null && cv.Id != null) {
                        cvIds.add(cv.Id);
                    }
                }

                if (!cvIds.isEmpty()) {
                    if(!System.isFuture() && !System.isBatch() && !System.isQueueable()) {
                        createNewCategoryLinkAsync(cvIds);
                    } else {
                        createNewCategoryLinkAsyncBatch(cvIds);
                    }
                }
            }
        }
    }

    @future(callout=false)
    public static void createNewCategoryLinkAsync(Set<Id> contentVersionIds) {
        try {
            Schema.FieldSet fs = Schema.SObjectType.ContentVersion.FieldSets.HEQ_Content_Version_Fields;
            String query = 'SELECT Id, ContentDocumentId';

            for (Schema.FieldSetMember f : fs.getFields()) {
                if (!f.getFieldPath().contains('.')) {
                    query += ', ' + f.getFieldPath();
                }
            }

            query += ' FROM ContentVersion WHERE Id IN :contentVersionIds';
            List<SObject> sObjects = Database.query(query);

            List<ContentVersion> newCVList = new List<ContentVersion>();
            for (SObject sobj : sObjects) {
                newCVList.add((ContentVersion)sobj);
            }

            createNewCategoryLink(newCVList);

        } catch (Exception e) {
            System.debug('Error in future method createNewCategoryLinkAsync: ' + e.getMessage());
        }
    }

    public static void createNewCategoryLinkAsyncBatch(Set<Id> contentVersionIds) {
        try {
            Schema.FieldSet fs = Schema.SObjectType.ContentVersion.FieldSets.HEQ_Content_Version_Fields;
            String query = 'SELECT Id, ContentDocumentId';

            for (Schema.FieldSetMember f : fs.getFields()) {
                if (!f.getFieldPath().contains('.')) {
                    query += ', ' + f.getFieldPath();
                }
            }

            query += ' FROM ContentVersion WHERE Id IN :contentVersionIds';
            List<SObject> sObjects = Database.query(query);

            List<ContentVersion> newCVList = new List<ContentVersion>();
            for (SObject sobj : sObjects) {
                newCVList.add((ContentVersion)sobj);
            }

            createNewCategoryLink(newCVList);

        } catch (Exception e) {
            System.debug('Error in future method createNewCategoryLinkAsyncBatch: ' + e.getMessage());
        }
    }

    /**
    * @description beforeInsertEvent Called when record is created
    * @return Void
    */
    public void afterUpdateEvent(Map<Id, ContentVersion> newMap, Map<Id, ContentVersion> oldMap){

        List<User> lstOfUser = new List<User>();
        List<String> profileNames = new List<String>();
        for (String name : LABEL.MSD_CORE_HEQ_CVTriggerProfile.split(',')) {
            profileNames.add(name.trim());
        }
		lstOfUser = [SELECT id, ProfileId 
					 FROM USER 
					 WHERE profile.name IN: profileNames
					 AND ID = :UserInfo.getuserId()];

        if(lstOfUser.size()>0) {
            handleLinkDeletionForUpdatedRecords();
            List<ContentVersion> cvList = new List<ContentVersion> ();
            for(ContentVersion rec : newMap.values()) {
                if(rec.MSD_CORE_HEQ_Content_Type__c != 'Personalized') {
                    cvList.add(rec);
                }
            }
            if (cvList != null && !cvList.isEmpty()) {
                Set<Id> cvIds = new Set<Id>();
                for (ContentVersion cv : cvList) {
                    if (cv != null && cv.Id != null) {
                        cvIds.add(cv.Id);
                    }
                }

                if (!cvIds.isEmpty()) {
                    if(!System.isFuture() && !System.isBatch() && !System.isQueueable()) {
                        createNewCategoryLinkAsync(cvIds);
                    } else {
                        createNewCategoryLinkAsyncBatch(cvIds);
                    }
                }
            }                                                  
            updateFulfillmentMethod(newMap,oldMap);
            updateLangaugeMapperForCustomizableResources(newMap, oldMap);
        }
    }
    
    /**
    * @description Create New DocumentLink Record for Category Object
    * @return Void
    */
    public static void createNewCategoryLink(List<ContentVersion> newCVList){
        try {
            List<MSD_CORE_HEQ_Search_Category__c> allcategoryList = [
                SELECT Id, Name, MSD_CORE_Field_Api_Name__c, MSD_CORE_HEQ_IsActive__c
                FROM MSD_CORE_HEQ_Search_Category__c
                WHERE MSD_CORE_HEQ_IsActive__c = true AND MSD_CORE_Field_Api_Name__c != null
            ];
            System.debug('allcategoryList>>'+allcategoryList);
            System.debug('allcategoryList>>'+allcategoryList.size());
            
            Set<String> allFieldsUniqueApiName = new Set<String>();
            for (MSD_CORE_HEQ_Search_Category__c category : allcategoryList) {
                allFieldsUniqueApiName.add(category.MSD_CORE_Field_Api_Name__c);
            }
            
            List<ContentDocumentLink> cdLinkToInsert = new List<ContentDocumentLink>();
            
            Map<String, MSD_CORE_HEQ_Search_Category__c> categoryMap = new Map<String, MSD_CORE_HEQ_Search_Category__c>();
            Set<String> categoryKeys = new Set<String>();
            Set<String> categoryNames = new Set<String>();
            Set<String> fieldApiNames = new Set<String>();
            Set<String> processedLinks = new Set<String>();
            
            for (ContentVersion cv : newCVList) {
                if (allFieldsUniqueApiName.size() > 0) {
                    for (String str : allFieldsUniqueApiName) {
                        Object fieldValueObj = cv.get(str);
                        String fieldValue = fieldValueObj != null ? String.valueOf(fieldValueObj) : null;
                        if (fieldValue != null) {
                            List<String> fieldValueList = fieldValue.contains(';') ? fieldValue.split(';') : new List<String>{fieldValue};
                                for (String srvalue : fieldValueList) {
                                    categoryKeys.add(srvalue + ':' + str);
                                }
                        }
                    }
                }
            }
            
            for (String key : categoryKeys) {
                List<String> parts = key.split(':');
                if (parts.size() == 2) {
                    categoryNames.add(parts[0]);
                    fieldApiNames.add(parts[1]);
                }
            }
            
            List<MSD_CORE_HEQ_Search_Category__c> categories = [SELECT Id, Name, MSD_CORE_Field_Api_Name__c 
                                                                FROM MSD_CORE_HEQ_Search_Category__c 
                                                                WHERE Name IN :categoryNames 
                                                                AND MSD_CORE_Field_Api_Name__c IN :fieldApiNames];
            
            for (MSD_CORE_HEQ_Search_Category__c category : categories) {
                categoryMap.put(category.Name.toLowerCase() + ':' + category.MSD_CORE_Field_Api_Name__c.toLowerCase(), category);
            }
            
            for (ContentVersion cv : newCVList) {
                if (allFieldsUniqueApiName.size() > 0) {
                    for (String str : allFieldsUniqueApiName) {
                        Object fieldValueObj = cv.get(str);
                        String fieldValue = fieldValueObj != null ? String.valueOf(fieldValueObj) : null;
                        if (fieldValue != null) {
                            List<String> fieldValueList = fieldValue.contains(';') ? fieldValue.split(';') : new List<String>{fieldValue};
                                for (String srvalue : fieldValueList) {
                                    String key = srvalue.toLowerCase() + ':' + str.toLowerCase();
                                    System.debug('key>>>>'+key);
                                    MSD_CORE_HEQ_Search_Category__c category = categoryMap.get(key);
                                    System.debug('category>>>'+category);
                                    if (category != null) {
                                        String linkKey = cv.ContentDocumentId + ':' + category.Id;
                                        System.debug('linkKey>>>>>'+linkKey);
                                        if (!processedLinks.contains(linkKey)) {
                                            ContentDocumentLink cdl = new ContentDocumentLink();
                                            cdl.LinkedEntityId = category.Id;
                                            cdl.ContentDocumentId = cv.ContentDocumentId;
                                            cdl.Visibility = 'AllUsers';
                                            cdLinkToInsert.add(cdl);
                                            processedLinks.add(linkKey);
                                        }
                                    }
                                }
                        }
                    }
                }
            }
            
            System.debug('cdLinkToInsert>>'+cdLinkToInsert);
            System.debug('cdLinkToInsert>>'+cdLinkToInsert.size());
            if (cdLinkToInsert.size()>0) {
                // insert cdLinkToInsert;
                Database.insert(cdLinkToInsert, false);
            }
        } catch (Exception e) {
            System.debug('Error>>'+e.getMessage()+'--'+e.getLineNumber());
        }
    }
    
    /**
    * @description Delete outdated ContentDocumentLink records when values are updated
    * @return Void
    */
    public void handleLinkDeletionForUpdatedRecords() {
        try {
            List<MSD_CORE_HEQ_Search_Category__c> allcategoryList = [
                SELECT Id, Name, MSD_CORE_Field_Api_Name__c, MSD_CORE_HEQ_IsActive__c
                FROM MSD_CORE_HEQ_Search_Category__c
                WHERE MSD_CORE_HEQ_IsActive__c = true AND MSD_CORE_Field_Api_Name__c != null
            ];
            System.debug('allcategoryList>>'+allcategoryList);
            System.debug('allcategoryList>>'+allcategoryList.size());
            
            Set<String> allFieldsUniqueApiName = new Set<String>();
            for (MSD_CORE_HEQ_Search_Category__c category : allcategoryList) {
                allFieldsUniqueApiName.add(category.MSD_CORE_Field_Api_Name__c);
            }
            
            List<ContentDocumentLink> cdLinkToDelete = new List<ContentDocumentLink>();
            
            for (Integer i = 0; i < recordNewList.size(); i++) {
                ContentVersion oldCV = recordOldList[i];
                ContentVersion newCV = recordNewList[i];
                
                if (allFieldsUniqueApiName.size()>0) {
                    for (String str : allFieldsUniqueApiName) {
                        String oldValue = String.valueOf(oldCV.get(str));
                        String newValue = String.valueOf(newCV.get(str));
                        if (oldValue != newValue) {
                            if(oldValue != null) {
                                List<String> oldValues = oldValue.contains(';') ? oldValue.split(';') : new List<String>{oldValue}; 
                                    
                                    System.debug('oldValues>>'+oldValues);
                                System.debug('oldValues>>'+oldValues.size());
                                if (oldValues.size()>0) {
                                    for(String srvalue : oldValues){
                                        List<MSD_CORE_HEQ_Search_Category__c> category = [SELECT Id, Name, MSD_CORE_Field_Api_Name__c FROM MSD_CORE_HEQ_Search_Category__c WHERE Name =: srvalue AND MSD_CORE_Field_Api_Name__c =: str];
                                        System.debug('category>>'+category);
                                        System.debug('category>>'+category.size());
                                        if (category.size()>0) {
                                            List<ContentDocumentLink> existingLinks = [SELECT Id FROM ContentDocumentLink WHERE ContentDocumentId = :oldCV.ContentDocumentId AND LinkedEntityId = :category[0].Id];
                                            System.debug('existingLinks>>'+existingLinks);
                                            System.debug('existingLinks>>'+existingLinks.size());
                                            cdLinkToDelete.addAll(existingLinks);
                                        }
                                    }
                                }      
                            }
                        }
                    }
                }
            }
            System.debug('cdLinkToDelete>>'+cdLinkToDelete);
            System.debug('cdLinkToDelete>>'+cdLinkToDelete.size());
            if (cdLinkToDelete.size()>0) {
                delete cdLinkToDelete;
            }
        } catch (Exception e) {
            System.debug('Error in handleLinkDeletionForUpdatedRecords>>' + e.getMessage() + '--' + e.getLineNumber());
        }
    }
    
    
    public void updateFulfillmentMethod(Map<Id, ContentVersion> newMap, Map<Id, ContentVersion> oldMap) {
        Set<Id> setOfTempIdsPrinted = new Set<Id>();
        Set<Id> setOfTempIdsRemovedPrinted = new Set<Id>();
        Set<Id> setOfAllTempIds = new Set<Id>();
        Set<Id> setOfLanguageMapper = new Set<Id>();
        Map<Id, Id> mapOfMapperIdAndTempId = new Map<Id, Id>();
        Map<Id, String> mapOfCVIdAndFulMethod = new Map<Id, String>();
        Map<Id, String> mapOfTempIdAndFulMethod = new Map<Id, String>();
        Map<Id, String> mapOfCVIdAndFulMethodFinal = new Map<Id, String>();
        Set<Id> setOfCVId = new Set<Id>();
        
        for(Id recId : newMap.keySet()) {
            if( newMap.get(recId) != NULL &&
               (newMap.get(recId).MSD_CORE_HEQ_Content_Type__c == 'Customizable' && newMap.get(recId).MSD_CORE_Status__c != 'Draft')
               && 
               (
                   (newMap.get(recId).MSD_CORE_Fulfillment_Method__c == NULL) ||
                   (newMap.get(recId).MSD_CORE_Fulfillment_Method__c != NULL 
                    && newMap.get(recId).MSD_CORE_Fulfillment_Method__c != oldMap.get(recId).MSD_CORE_Fulfillment_Method__c)) 
              ) {
                  mapOfCVIdAndFulMethod.put(recId, newMap.get(recId).MSD_CORE_Fulfillment_Method__c);
                  mapOfTempIdAndFulMethod.put(newMap.get(recId).MSD_CORE_HEQ_Parent_Template_Id__c, newMap.get(recId).MSD_CORE_Fulfillment_Method__c);
                  /*if(newMap.get(recId).MSD_CORE_Fulfillment_Method__c != NULL) {
                      mapOfCVIdAndFulMethod.put(recId, newMap.get(recId).MSD_CORE_Fulfillment_Method__c);
                      
                      setOfTempIdsPrinted.add(newMap.get(recId).MSD_CORE_HEQ_Parent_Template_Id__c);    
                  } else {
                      setOfTempIdsRemovedPrinted.add(newMap.get(recId).MSD_CORE_HEQ_Parent_Template_Id__c);
                  }*/
                  setOfCVId.add(recId);
                  setOfAllTempIds.add(newMap.get(recId).MSD_CORE_HEQ_Parent_Template_Id__c);
              }
        }
        
        
        System.debug('### setOfTempIdsPrinted '+setOfTempIdsPrinted);
        System.debug('### setOfTempIdsRemovedPrinted '+setOfTempIdsRemovedPrinted);
        System.debug('### setOfAllTempIds '+setOfAllTempIds);
        
        
        List<MSD_CORE_HEQ_Template_File_Metadata__c> lstOfTemplates = new List<MSD_CORE_HEQ_Template_File_Metadata__c>();
        
        lstOfTemplates = [SELECT Id, MSD_CORE_HEQ_Template_Language_Mapper__c 
                          FROM MSD_CORE_HEQ_Template_File_Metadata__c
                          WHERE ID in: setOfAllTempIds];
        
        System.debug('### lstOfTemplates '+lstOfTemplates);
        
        for(MSD_CORE_HEQ_Template_File_Metadata__c recTemp : lstOfTemplates) {
            setOfLanguageMapper.add(recTemp.MSD_CORE_HEQ_Template_Language_Mapper__c);
            mapOfMapperIdAndTempId.put(recTemp.MSD_CORE_HEQ_Template_Language_Mapper__c, recTemp.Id);            
        }
        
        System.debug('### setOfLanguageMapper '+setOfLanguageMapper);
        System.debug('### mapOfMapperIdAndTempId '+mapOfMapperIdAndTempId);
        
        List<MSD_CORE_HEQ_Template_File_Metadata__c> lstOfMapperTemplates = new List<MSD_CORE_HEQ_Template_File_Metadata__c>();
        lstOfMapperTemplates = [SELECT Id, MSD_CORE_HEQ_Template_Language_Mapper__c
                                FROM MSD_CORE_HEQ_Template_File_Metadata__c
                                WHERE MSD_CORE_HEQ_Template_Language_Mapper__c != NULL AND MSD_CORE_HEQ_Template_Language_Mapper__c in: setOfLanguageMapper];
        
        System.debug('### lstOfMapperTemplates '+lstOfMapperTemplates);
        
        for(MSD_CORE_HEQ_Template_File_Metadata__c recTemp : lstOfMapperTemplates) {
            if(mapOfTempIdAndFulMethod.containsKey(mapOfMapperIdAndTempId.get(recTemp.MSD_CORE_HEQ_Template_Language_Mapper__c))) {
                mapOfTempIdAndFulMethod.put(recTemp.Id, mapOfTempIdAndFulMethod.get(mapOfMapperIdAndTempId.get(recTemp.MSD_CORE_HEQ_Template_Language_Mapper__c)));
            }
            /*if(setOfTempIdsPrinted.contains(mapOfMapperIdAndTempId.get(recTemp.MSD_CORE_HEQ_Template_Language_Mapper__c))) {
                setOfTempIdsPrinted.add(recTemp.Id);
            } else if(setOfTempIdsRemovedPrinted.contains(mapOfMapperIdAndTempId.get(recTemp.MSD_CORE_HEQ_Template_Language_Mapper__c))) {
                setOfTempIdsRemovedPrinted.add(recTemp.Id);
            }*/
            setOfAllTempIds.add(recTemp.Id);
        }
        
        System.debug('### setOfTempIdsPrinted '+setOfTempIdsPrinted);
        System.debug('### setOfTempIdsRemovedPrinted '+setOfTempIdsRemovedPrinted);
        System.debug('### setOfAllTempIds '+setOfAllTempIds);
        List<Id> lstOfAllCVIdsToBeQueried = new List<Id>();
        List<Id> lstOfPrintCVs = new List<Id>();
        List<Id> lstOfNonPrintCVs = new List<Id>();
        List<ContentVersion> lstOfCVToBeUpdated = new List<ContentVersion>();
        lstOfCVToBeUpdated = [SELECT Id, MSD_CORE_HEQ_Parent_Template_Id__c, MSD_CORE_Fulfillment_Method__c
                              FROM ContentVersion
                              WHERE ((MSD_CORE_HEQ_Parent_Template_Id__c IN:setOfAllTempIds AND MSD_CORE_HEQ_Content_Type__c = 'Personalized')
                             OR (MSD_CORE_HEQ_Associated_Template__c IN:setOfAllTempIds AND MSD_CORE_HEQ_Content_Type__c = 'Customizable' AND ID Not IN: setOfCVId)) AND IsLatest=true AND IsMajorVersion=true];
        for(ContentVersion cv : lstOfCVToBeUpdated) {
            if(mapOfTempIdAndFulMethod.containsKey(cv.MSD_CORE_HEQ_Parent_Template_Id__c)) {
                cv.MSD_CORE_Fulfillment_Method__c = mapOfTempIdAndFulMethod.get(cv.MSD_CORE_HEQ_Parent_Template_Id__c);
                mapOfCVIdAndFulMethodFinal.put(cv.Id, mapOfTempIdAndFulMethod.get(cv.MSD_CORE_HEQ_Parent_Template_Id__c));
                lstOfPrintCVs.add(cv.Id);
            } else if(mapOfTempIdAndFulMethod.containsKey(cv.MSD_CORE_HEQ_Associated_Template__c)) {
                cv.MSD_CORE_Fulfillment_Method__c = mapOfTempIdAndFulMethod.get(cv.MSD_CORE_HEQ_Associated_Template__c);
                mapOfCVIdAndFulMethodFinal.put(cv.Id, mapOfTempIdAndFulMethod.get(cv.MSD_CORE_HEQ_Associated_Template__c));
                lstOfPrintCVs.add(cv.Id);
            }
            lstOfAllCVIdsToBeQueried.add(cv.Id);
        }
        
        System.debug('### lstOfCVToBeUpdated '+lstOfCVToBeUpdated);
        
        Integer batchSize = 10;
        MSD_CORE_HEQ_Portal_Setting__mdt setting = MSD_CORE_HEQ_Portal_Setting__mdt.getInstance('MSD_CORE_Health_EQ_Portal');
        if (setting != null && setting.MSD_CORE_Update_Fulfilment_Batch_Size__c != null && setting.MSD_CORE_Update_Fulfilment_Batch_Size__c > 0) {
            batchSize = setting.MSD_CORE_Update_Fulfilment_Batch_Size__c.intValue();
        }

        //Database.update(lstOfCVToBeUpdated, false);
        if(lstOfAllCVIdsToBeQueried.size()>0 && !System.isFuture() && !System.isBatch() && !System.isQueueable()) {
            Database.executeBatch(new MSD_CORE_HEQ_UpdateFulfilmentMethodBatch(mapOfCVIdAndFulMethodFinal), batchSize);
            //updateCVs(JSON.serialize(mapOfCVIdAndFulMethodFinal));//lstOfPrintCVs, lstOfNonPrintCVs, lstOfAllCVIdsToBeQueried);
        }
        
    }
    
    public void updateLangaugeMapperForCustomizableResources(Map<Id, ContentVersion> newMap, Map<Id, ContentVersion> oldMap) {
        
        Set<Id> setOfAllTemplateIds = new Set<Id>();
        Set<Id> setOfAllTemplateIdsExpired = new Set<Id>();
        Set<Id> setOfAllTemplateIdsApproved = new Set<Id>();        
        
        for(ContentVersion rec : newMap.values()) {
            if(rec.MSD_CORE_HEQ_Content_Type__c == 'Customizable' && rec.MSD_CORE_Status__c != oldMap.get(rec.Id).MSD_CORE_Status__c) {
                if(rec.MSD_CORE_Status__c != 'Approved for Distribution') {
                    setOfAllTemplateIdsExpired.add(rec.MSD_CORE_HEQ_Associated_Template__c);
                } else {
                    setOfAllTemplateIdsApproved.add(rec.MSD_CORE_HEQ_Associated_Template__c);
                }
                setOfAllTemplateIds.add(rec.MSD_CORE_HEQ_Associated_Template__c);
            }    
        }
        System.debug('### setOfAllTemplateIdsExpired '+setOfAllTemplateIdsExpired);
        System.debug('### setOfAllTemplateIdsApproved '+setOfAllTemplateIdsApproved);
        System.debug('### setOfAllTemplateIds '+setOfAllTemplateIds);
        
        
        Map<Id, String> mapOfLanguageMappersIdsAndLanguage = new Map<Id, String>();
        Map<Id, String> mapOfLanguageMappersIdsAndLanguageAFD = new Map<Id, String>();
        Set<Id> setOfLanguageMapperIds = new Set<Id>();
        
        List<MSD_CORE_HEQ_Template_File_Metadata__c> lstTemplateFileMDT = [SELECT Id, Name, MSD_CORE_Status__c,
                                                                           MSD_CORE_HEQ_Template_Language_Mapper__c, MSD_CORE_HEQ_Template_Language__c,  
                                                                           MSD_CORE_Job_Code__c, MSD_CORE_Expiration_Date__c 
                                                                           FROM MSD_CORE_HEQ_Template_File_Metadata__c 
                                                                           WHERE Id in: setOfAllTemplateIds];
        
        for(MSD_CORE_HEQ_Template_File_Metadata__c rec : lstTemplateFileMDT) {
            if(rec.MSD_CORE_HEQ_Template_Language_Mapper__c != NULL) {
                if(setOfAllTemplateIdsExpired.contains(rec.Id)) {
                    mapOfLanguageMappersIdsAndLanguage.put(rec.MSD_CORE_HEQ_Template_Language_Mapper__c, rec.MSD_CORE_HEQ_Template_Language__c != NULL ? rec.MSD_CORE_HEQ_Template_Language__c:'' );
                } else if(setOfAllTemplateIdsApproved.contains(rec.Id)) {
                    mapOfLanguageMappersIdsAndLanguageAFD.put(rec.MSD_CORE_HEQ_Template_Language_Mapper__c, rec.MSD_CORE_HEQ_Template_Language__c != NULL ? rec.MSD_CORE_HEQ_Template_Language__c:'' );
                }
                setOfLanguageMapperIds.add(rec.MSD_CORE_HEQ_Template_Language_Mapper__c);
            }
        }
        
        System.debug('### mapOfLanguageMappersIdsAndLanguage '+mapOfLanguageMappersIdsAndLanguage);
        System.debug('### mapOfLanguageMappersIdsAndLanguageAFD '+mapOfLanguageMappersIdsAndLanguageAFD);
        System.debug('### setOfLanguageMapperIds '+setOfLanguageMapperIds);
        
        
        List<MSD_CORE_HEQ_Template_Language_Mapper__c> lstOfLanguageMapperToBeUpdated = new List<MSD_CORE_HEQ_Template_Language_Mapper__c>();
        List<MSD_CORE_HEQ_Template_Language_Mapper__c> lstOfLanguageMapper = new List<MSD_CORE_HEQ_Template_Language_Mapper__c>();
        
        lstOfLanguageMapper = [select id, MSD_CORE_HEQ_Languages_Supported__c 
                               from MSD_CORE_HEQ_Template_Language_Mapper__c 
                               where Id in: setOfLanguageMapperIds];
        
        System.debug('### lstOfLanguageMapper '+lstOfLanguageMapper);
        
        if(lstOfLanguageMapper.size()>0) {
            for(MSD_CORE_HEQ_Template_Language_Mapper__c rec : lstOfLanguageMapper) {
                if(mapOfLanguageMappersIdsAndLanguage.containsKey(rec.Id)) {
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
                } else if(mapOfLanguageMappersIdsAndLanguageAFD.containsKey(rec.Id)) {
                    System.debug('### rec.MSD_CORE_HEQ_Languages_Supported__c '+rec.MSD_CORE_HEQ_Languages_Supported__c);
                    rec.MSD_CORE_HEQ_Languages_Supported__c = String.valueOf(rec.MSD_CORE_HEQ_Languages_Supported__c).removeEnd(';') +';' +mapOfLanguageMappersIdsAndLanguageAFD.get(rec.Id);
                    System.debug('### rec.MSD_CORE_HEQ_Languages_Supported__c '+rec.MSD_CORE_HEQ_Languages_Supported__c);
                    lstOfLanguageMapperToBeUpdated.add(rec);
                }                
            }
        }      
        System.debug('### lstOfLanguageMapperToBeUpdated '+lstOfLanguageMapperToBeUpdated);
        Database.update(lstOfLanguageMapperToBeUpdated, false);
    }

    @future
    public static void updateCVs(String mapOfCVIdAndFulMethodFinalString) {
        List<ContentVersion> lstOfCVToBeUpdated = new List<ContentVersion>();
        recursionControllerFulfillment = true;
        Map<Id, String> mapTemp = (Map<Id, String>)JSON.deserialize(mapOfCVIdAndFulMethodFinalString, Map<Id, String>.class);
        
        lstOfCVToBeUpdated = [SELECT Id, MSD_CORE_HEQ_Parent_Template_Id__c, MSD_CORE_Fulfillment_Method__c
                              FROM ContentVersion
                              WHERE ID in: mapTemp.keySet()];
        for(ContentVersion cv : lstOfCVToBeUpdated) {
            cv.MSD_CORE_Fulfillment_Method__c = mapTemp.get(cv.Id);
        }
        Database.update(lstOfCVToBeUpdated, false);
        
    }
    
}