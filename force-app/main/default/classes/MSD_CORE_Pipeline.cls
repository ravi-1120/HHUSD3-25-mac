public without sharing class MSD_CORE_Pipeline {

    /**
     * @description getPhaseDetail
     * @return List<MSD_CORE_Study_detail__c>
     * @param PhaseType
     * @param pageSize
     * @param offset
     * @param searchKey
     * @param therapeuticArea
     * @param sortby
     */
    @AuraEnabled(cacheable=true)
    public static List<MSD_CORE_Study_detail__c> getPhaseDetail(String PhaseType,Integer pageSize, Integer offset, String searchKey, String therapeuticArea, String sortby){// Used this method for Bug_Web_019 and we are not using method getPhaseDetail1
        List<MSD_CORE_Study_detail__c> studyList= new List<MSD_CORE_Study_detail__c>();
        string key = '';
        PhaseType = '\'' + PhaseType +'\'';
        if(!String.isBlank(therapeuticArea)){
            therapeuticArea = 'AND MSD_CORE_Therapeutic__c =' +  '\'' + therapeuticArea +'\'';
        }
        if(!String.isBlank(searchKey)){
               key =' \''+'%' + searchKey +'%' +'\'';
                searchKey =' AND ( Name like' +  key + ' OR MSD_CORE_Therapeutic__c  like ' + key + ' ) ';
        }
        String soql = 'SELECT ID,Name,MSD_CORE_Therapeutic__c,MSD_CORE_Phase__c,MSD_CORE_Medical_Therapeutic_Area__r.MSD_CORE_Text_color__c,MSD_CORE_Medical_Therapeutic_Area__r.MSD_CORE_BG_color__c, MSD_CORE_Tumor__r.Name FROM MSD_CORE_Study_detail__c WHERE MSD_CORE_Phase__c=' + PhaseType + ' '+ searchKey +' ' + therapeuticArea + '   ORDER BY '+ sortBy + ' ASC LIMIT ' + pageSize +' OFFSET ' + offset;
        studyList = Database.query(soql);
        return studyList;
    }

    /**
     * @description getPhaseCount
     * @return List<MSD_CORE_Study_detail__c>
     */
   @AuraEnabled(cacheable=true)
   public static list<MSD_CORE_Study_detail__c> getPhaseCount() {
       String strSqlQuery = 'Select count(id) , MSD_CORE_Phase__c  from MSD_CORE_Study_detail__c  GROUP BY MSD_CORE_Phase__c';
       return Database.query(strSqlQuery);
   }

    @AuraEnabled()
    public static List<MSD_CORE_Product__c> getProducts(
        String searchKey
    ) {
        String soql = 'SELECT ID, Name, Product_Name__c, Generic_Name__c '
                    + 'FROM MSD_CORE_Product__c '
                    + 'WHERE Active__c = TRUE ';

        if (!String.isBlank(searchKey)) {
            searchKey = '%' + searchKey + '%';
            soql += 'AND (Product_Name__c LIKE :searchKey) ';
        }

        soql += 'ORDER BY Product_Name__c ASC';
       
        return Database.query(soql);
    }

    @AuraEnabled(cacheable=true)
    public static List<MSD_CORE_Study_detail__c> getStudyDetails(
        String searchKey, 
        String therapeuticArea, 
        String sortBy, 
        String phaseBy,
        String areaBy,
        Integer pageSize, 
        Integer offset, 
        String resourceType
    ) {
        String soql = 'SELECT ID, Name, MSD_CORE_Descrption__c, MSD_CORE_Therapeutic__c, MSD_CORE_Resource_Title__c, '
                    + 'MSD_CORE_Resource_Type__c, MSD_CORE_Medical_Therapeutic_Area__r.Name, MSD_CORE_Dosaries_Image_URL__c, '
                    + 'MSD_CORE_Phase__c, MSD_CORE_Medical_Therapeutic_Area__r.MSD_CORE_Text_color__c, '
                    + 'MSD_CORE_Medical_Therapeutic_Area__r.MSD_CORE_BG_color__c, MSD_CORE_Tumor__r.Name, MSD_CORE_View_Resource_URL__c '
                    + 'FROM MSD_CORE_Study_detail__c '
                    + 'WHERE MSD_CORE_Resource_Type__c = :resourceType ';

        if (!String.isBlank(searchKey)) {
            searchKey = '%' + searchKey + '%';
            soql += 'AND (MSD_CORE_Product__c LIKE :searchKey) ';
        }
        if (!String.isBlank(phaseBy)) {
            soql += 'AND (MSD_CORE_Phase__c  =: phaseBy) ';
        }
        if (!String.isBlank(areaBy)) {
            soql += 'AND (MSD_CORE_Medical_Therapeutic_Area__r.Name  =: areaBy) ';
        }
        if (String.isBlank(sortBy) || sortBy == 'Alphabetically') {
            sortBy = 'MSD_CORE_Resource_Title__c';
        } else if (sortBy == 'Most Recently') {
            sortBy = 'LastModifiedDate'; 
        } else {
            sortBy = 'MSD_CORE_Resource_Title__c';
        }

        String sortOrder = (sortBy == 'LastModifiedDate') ? 'DESC' : 'ASC';
        soql += 'ORDER BY ' + sortBy + ' ' + sortOrder;// + ' LIMIT :pageSize OFFSET :offset';
       
        return Database.query(soql);
    }

    @AuraEnabled(cacheable=true)
    public static List<MSD_CORE_Publications__c> getPublications_old(
        String searchKey, 
        String therapeuticArea, 
        String sortBy, 
        String areaBy,
        Integer pageSize, 
        Integer offset 
    ) {
        String soql = 'SELECT ID, Name, MSD_CORE_Publication_Title__c, MSD_CORE_Source__c, MSD_CORE_Publication_Date__c, '
                    + 'MSD_CORE_Publication_DOI_URL__c, MSD_CORE_Medical_Therapeutic_Area__r.Name, MSD_CORE_Publish_To_Portal__c, '
                    + 'MSD_CORE_Medical_Therapeutic_Area__r.MSD_CORE_Text_color__c, MSD_CORE_Therapeutic_Area__c, MSD_CORE_Authors__c, '
                    + 'MSD_CORE_Medical_Therapeutic_Area__r.MSD_CORE_BG_color__c '
                    + 'FROM MSD_CORE_Publications__c '
                    + 'WHERE MSD_CORE_Publication_Date__c >= LAST_N_MONTHS:12 AND MSD_CORE_Publish_To_Portal__c = true ';
                    
        if (!String.isBlank(searchKey)) {
            searchKey = '%' + searchKey + '%';
            soql += 'AND (MSD_CORE_Publication_Title__c LIKE :searchKey) ';
        }
        
        if (!String.isBlank(areaBy)) {
            soql += 'AND (MSD_CORE_Therapeutic_Area__c = :areaBy) ';
        }

        // Handle sorting
        if (String.isBlank(sortBy) || sortBy == 'Alphabetically A to Z') {
            soql += 'ORDER BY MSD_CORE_Publication_Title__c ASC';
        } else if (sortBy == 'Alphabetically Z to A') {
            soql += 'ORDER BY MSD_CORE_Publication_Title__c DESC';
        } else if (sortBy == 'Newest to oldest') {
            soql += 'ORDER BY MSD_CORE_Publication_Date__c DESC';
        } else if (sortBy == 'Oldest to newest') {
            soql += 'ORDER BY MSD_CORE_Publication_Date__c ASC';
        }

        return Database.query(soql);
    }

    @AuraEnabled(cacheable=true)
    public static ResourceWrapper getResourceUrl(String recordId) {
        MSD_CORE_Study_detail__c study = [SELECT Id, MSD_CORE_Resource_Title__c, MSD_CORE_View_Resource_URL__c FROM MSD_CORE_Study_detail__c WHERE Id = :recordId LIMIT 1];
        return new ResourceWrapper(study.MSD_CORE_Resource_Title__c, study.MSD_CORE_View_Resource_URL__c);
    }

    public class ResourceWrapper {
        @AuraEnabled public String resourceTitle { get; set; }
        @AuraEnabled public String viewResourceUrl { get; set; }

        public ResourceWrapper(String resourceTitle, String viewResourceUrl) {
            this.resourceTitle = resourceTitle;
            this.viewResourceUrl = viewResourceUrl;
        }
    }
   
    @AuraEnabled
    public static List<MSD_CORE_All_Resources> getAllResources(
        String searchKey, 
        String sortBy, 
        String filterType
    ) {
        List<MSD_CORE_All_Resources> resourcesList = new List<MSD_CORE_All_Resources>();
        String userid = UserInfo.getUserId();

        String studySoql = 'SELECT ID, Name, MSD_CORE_Therapeutic__c, MSD_CORE_Resource_Title__c, LastModifiedDate, '
                        + 'MSD_CORE_Resource_Type__c, MSD_CORE_Medical_Therapeutic_Area__r.Name, MSD_CORE_Dosaries_Image_URL__c, '
                        + 'MSD_CORE_Phase__c, MSD_CORE_Medical_Therapeutic_Area__r.MSD_CORE_Text_color__c, '
                        + 'MSD_CORE_Medical_Therapeutic_Area__r.MSD_CORE_BG_color__c, MSD_CORE_Tumor__r.Name, MSD_CORE_View_Resource_URL__c, '
                        + '(SELECT Id, Name, MSD_CORE_Payor__c FROM Pipeline_Info_Librarys__r WHERE MSD_CORE_Payor__c = \'' + userid + '\') '
                        + 'FROM MSD_CORE_Study_detail__c ';

        String whereClause = '';
        if (filterType == 'Pipeline information') {
            whereClause = 'WHERE MSD_CORE_Resource_Type__c = \'Pipeline\' ';
        } else if (filterType == 'AMCP dossiers') {
            whereClause = 'WHERE MSD_CORE_Resource_Type__c = \'AMCP\' ';
        } else if (filterType == 'All') {
            whereClause = 'WHERE MSD_CORE_Resource_Type__c IN (\'Pipeline\', \'AMCP\') ';
        }

        if (!String.isBlank(searchKey)) {
            String key = '%' + searchKey + '%';
            whereClause += (String.isBlank(whereClause) ? 'WHERE ' : 'AND ') 
                        + '(MSD_CORE_Resource_Title__c LIKE :key) ';
        }

        if (String.isBlank(sortBy) || sortBy == 'Alphabetically') {
            sortBy = 'MSD_CORE_Resource_Title__c';
        } else if (sortBy == 'Most Recently') {
            sortBy = 'LastModifiedDate'; 
        }

        String sortOrder = (sortBy == 'LastModifiedDate') ? 'DESC' : 'ASC';
        studySoql += whereClause + 'ORDER BY ' + sortBy + ' ' + sortOrder;

        List<MSD_CORE_Study_detail__c> studyResults = Database.query(studySoql);
        
        for (MSD_CORE_Study_detail__c study : studyResults) {
            Boolean isPipeline = (study.MSD_CORE_Resource_Type__c == 'Pipeline');
            List<MSD_CORE_Pipeline_Info_Library__c> relatedPipelineLibraries = study.Pipeline_Info_Librarys__r;
            Boolean hasRelatedPipelineLibraries = (relatedPipelineLibraries != null && !relatedPipelineLibraries.isEmpty());

            resourcesList.add(new MSD_CORE_All_Resources(
                study.Id,
                study.Name,
                study.MSD_CORE_Resource_Title__c,
                study.MSD_CORE_Resource_Type__c,
                isPipeline ? '/scheduleappointment?recordId=' + study.Id + '&type=NonOncology&disease=' + study.Name + '&ptype=' + study.MSD_CORE_Phase__c + '&prevPage=allresources' : study.MSD_CORE_View_Resource_URL__c + '&disease=' + study.MSD_CORE_Tumor__r.Name + '&ptype=' + study.MSD_CORE_Phase__c,
                study.MSD_CORE_Medical_Therapeutic_Area__r.MSD_CORE_BG_color__c,
                study.MSD_CORE_Medical_Therapeutic_Area__r.MSD_CORE_Text_color__c,
                study.MSD_CORE_Medical_Therapeutic_Area__r.Name,
                study.LastModifiedDate,
                isPipeline,
                false,
                false,
                hasRelatedPipelineLibraries
            ));
        }

        String diseaseSoql = 'SELECT Id, Name, MSD_CORE_Disease_Information_Title__c, MSD_CORE_Resource_Type__c, MSD_CORE_Resource_URL__c, LastModifiedDate, '
                        + '(SELECT Id, Name, MSD_CORE_Payor__c FROM Disease_Info_Librarys__r WHERE MSD_CORE_Payor__c = \'' + userid + '\') '
                        + 'FROM MSD_CORE_Disease_Information__c ';
        if (!String.isBlank(searchKey)) {
            String key = '%' + searchKey + '%';
            diseaseSoql += 'WHERE MSD_CORE_Disease_Information_Title__c LIKE :key ';
        }

        List<MSD_CORE_Disease_Information__c> diseaseResults = Database.query(diseaseSoql);

        for (MSD_CORE_Disease_Information__c disease : diseaseResults) {
            List<MSD_CORE_Disease_Info_Library__c> relatedLibraries = disease.Disease_Info_Librarys__r;
            Boolean hasRelatedLibraries = (relatedLibraries != null && !relatedLibraries.isEmpty());
            resourcesList.add(new MSD_CORE_All_Resources(
                disease.Id,
                disease.Name,
                disease.MSD_CORE_Disease_Information_Title__c,
                disease.MSD_CORE_Resource_Type__c,
                disease.MSD_CORE_Resource_URL__c,
                null,
                null,
                null,
                disease.LastModifiedDate,
                false,
                true,
                hasRelatedLibraries,
                false
            ));
        }

        return resourcesList;
    }

    public class MSD_CORE_All_Resources {
        @AuraEnabled public Id recID { get; set; } 
        @AuraEnabled public String resourceName { get; set; }
        @AuraEnabled public String resourceTitle { get; set; }
        @AuraEnabled public String resourceType { get; set; }
        @AuraEnabled public String viewResourceUrl { get; set; }
        @AuraEnabled public String bgColor { get; set; }
        @AuraEnabled public String textColor { get; set; }
        @AuraEnabled public String therapeuticArea { get; set; }
        @AuraEnabled public DateTime lastModifiedDate { get; set; }
        @AuraEnabled public Boolean isPipeline { get; set; }
        @AuraEnabled public Boolean isDisease { get; set; }
        @AuraEnabled public Boolean hasRelatedLibraries { get; set; }
        @AuraEnabled public Boolean hasRelatedPipelineLibraries { get; set; }

        public MSD_CORE_All_Resources(Id recID, String resourceName, String resourceTitle, String resourceType, String viewResourceUrl, String bgColor, String textColor, String therapeuticArea, Datetime lastModifiedDate, Boolean isPipeline, Boolean isDisease, Boolean hasRelatedLibraries, Boolean hasRelatedPipelineLibraries) {
            this.recID = recID;
            this.resourceName = resourceName;
            this.resourceTitle = resourceTitle;
            this.resourceType = resourceType;
            this.viewResourceUrl = viewResourceUrl;
            this.bgColor = bgColor;
            this.textColor = textColor;
            this.therapeuticArea = therapeuticArea;
            this.lastModifiedDate = lastModifiedDate;
            this.isPipeline = isPipeline;
            this.isDisease = isDisease;
            this.hasRelatedLibraries = hasRelatedLibraries;
            this.hasRelatedPipelineLibraries = hasRelatedPipelineLibraries;
        }
    }

    /**
     * Method Name  :   createPipelineLibrary
     * @description :   Use to Create Pipeline library Record
     * @return      :   String
     * Created By   :   Ramana (Focal CXM)
     * Created Date :   07th Sep 2024
     */
    @AuraEnabled
    public static String createPipelineLibrary(String pipelineid){
        String returnvalue;
        try {
            MSD_CORE_Pipeline_Info_Library__c pipelineLib = new MSD_CORE_Pipeline_Info_Library__c();
            pipelineLib.MSD_CORE_Payor__c = UserInfo.getUserId();
            pipelineLib.MSD_CORE_Study_Detail__c = pipelineid;
            insert pipelineLib;
            returnvalue = 'Success';
        } catch (Exception e) {
            returnvalue = e.getMessage() +'--' +e.getLineNumber();
        }
        return returnvalue;
    }

    /**
     * Method Name  :   deletePipelineLibrary
     * @description :   Use to Delete Pipeline library Record
     * @return      :   String
     * Created By   :   Ramana (Focal CXM)
     * Created Date :   07th Sep 2024
     */
    @AuraEnabled
    public static String deletePipelineLibrary(String pipelineid){
        String returnvalue;
        try {
            delete [SELECT Id, MSD_CORE_Study_Detail__c, MSD_CORE_Payor__c FROM MSD_CORE_Pipeline_Info_Library__c WHERE MSD_CORE_Study_Detail__c =: pipelineid AND MSD_CORE_Payor__c =: UserInfo.getUserId()];
            returnvalue = 'Success';
        } catch (Exception e) {
            returnvalue = e.getMessage() +'--' +e.getLineNumber();
        }
        return returnvalue;
    }
   
}