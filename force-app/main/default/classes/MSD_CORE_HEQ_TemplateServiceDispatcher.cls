@RestResource(urlMapping='/tbttemplateservice') 
global class MSD_CORE_HEQ_TemplateServiceDispatcher { 
    @HttpPost
    global static void templateServiceHandler() {
        RestRequest req = RestContext.request;
        RestResponse res = RestContext.response;
         
        Map<string, object> requestParamsMap = new Map<string, string>();
        ResponseWrapper resWrapperRec;
        
        requestParamsMap = (Map<string, object>)JSON.deserializeUnTyped(req.requestBody.toString()); 
        String methodCode = requestParamsMap.get('method_code') != NULL? (String)requestParamsMap.get('method_code'):'';
        
		System.debug('### methodCode '+methodCode);

        MSD_CORE_HEQ_TBT_Payload_Tracker__c recToBeCreated = new MSD_CORE_HEQ_TBT_Payload_Tracker__c();
        recToBeCreated.MSD_CORE_HEQ_Payload__c = req.requestBody.toString();
        recToBeCreated.MSD_CORE_HEQ_Object_Name__c = 'Template Metadata';
        recToBeCreated.MSD_CORE_HEQ_Method_Code__c = methodCode;
        // Commented as we were getting the error of max size of payload exceeded
        //insert recToBeCreated;
        
        
        switch on methodCode {
            when '1' {
                resWrapperRec = MSD_CORE_HEQ_TBTTemplateServiceHandler.createTemplate(requestParamsMap);
            }
            when '2' {
                resWrapperRec = MSD_CORE_HEQ_TBTTemplateServiceHandler.updateTemplate(req.requestBody.toString());
            }
            when '3' {
                resWrapperRec = MSD_CORE_HEQ_TBTTemplateServiceHandler.getTemplateById(requestParamsMap);
            }
            when '4' {
                resWrapperRec = MSD_CORE_HEQ_TBTTemplateServiceHandler.getListOfTemplates(requestParamsMap);
            }
            when '5' {
                resWrapperRec = MSD_CORE_HEQ_TBTTemplateServiceHandler.updateTemplateResource(req.requestBody.toString());
            }
            when '6' {
                resWrapperRec = MSD_CORE_HEQ_TBTTemplateServiceHandler.updateLangageByCustomer(requestParamsMap);
            }
            when '7' {
                resWrapperRec = MSD_CORE_HEQ_TBTTemplateServiceHandler.createLanguageMapper(requestParamsMap);
            }
            when '8' {
                resWrapperRec = MSD_CORE_HEQ_TBTTemplateServiceHandler.getListOfLanguageMapper();
            }
            when '9' {
                if(System.Label.MSD_CORE_Stop_CV_Trigger_Flow.equalsIgnoreCase('YES')){
                    MSD_CORE_ContentVersionTriggerHandler.isSyncJobRun = true;
                }
                resWrapperRec = MSD_CORE_HEQ_TBTTemplateServiceHandler.syncMetaDataForRelatedRecords((List<Object>)requestParamsMap.get('resources'));
            }           
            when '' {
                resWrapperRec = new ResponseWrapper(400, JSON.serialize(new Map<String, Object>{'error' => 'Missing required parameter: method_code'}));
            }            
            
        }
        if(resWrapperRec != NULL) {
            res.statusCode = resWrapperRec.statusCode;
            res.responseBody = Blob.valueOf(resWrapperRec.responseBody);
        } else {
            res.statusCode = 500;
            res.responseBody = Blob.valueOf('Something went wrong. Please try again!');
        }
        
        
    }
    
    global class ResponseWrapper {
        public Integer statusCode;
        public String responseBody;
        
        public ResponseWrapper(Integer statusCode, String responseBody) {
            this.statusCode = statusCode;
            this.responseBody = responseBody;
        }
    }
}