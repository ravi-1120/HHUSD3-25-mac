/**
* @File Name : MSD_CORE_CFS_Template_Controller.cls
* @Description :
* @Author :
* @Last Modified By :
* @Last Modified On : April 10, 2025
* @Modification Log :
*==============================================================================
* Ver | Date | Author | Modification
*==============================================================================
* 1.0 | April 10, 2025 |   | Initial Version
**/

public class MSD_CORE_CFS_Template_Controller {
	/**
        * @description getCFSFilterRecords
        * @return filter
    */  
    @AuraEnabled(cacheable=true)
    public static List<MSD_CORE_CFS_Template__c> getCFSFilterRecords(){
        
        try {
            List<MSD_CORE_CFS_Template__c> templateFilters = [
                SELECT Id, Name, MSD_CORE_Topic__c, MSD_CORE_Topic_Sequence__c, 
                    MSD_CORE_Topic_Type__c, MSD_CORE_Topic_Type_Sequence__c
                FROM MSD_CORE_CFS_Template__c
                ORDER BY MSD_CORE_Topic_Type_Sequence__c ASC
            ];

            return templateFilters;
        } catch (Exception e) {
            System.debug(LoggingLevel.WARN,e.getLineNumber());
            System.debug(LoggingLevel.WARN,e.getMessage());
            return null;
        }
    }
}