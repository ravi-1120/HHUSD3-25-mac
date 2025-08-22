/**
* @File Name : 			MSD_CORE_ContentVersionTriggerTest.cls
* @Description :		Test class for the MSD_CORE_ContentVersionTriggerHandler
* @Author :				Ravi Modi (Focal CXM)
* @Last Modified By :	
* @Last Modified On : 	December 3, 2024
* @Modification Log :	
*==============================================================================
* Ver | Date | Author | Modification
*==============================================================================
* 1.0 | December 3, 2024 |   | Initial Version 
**/

@isTest
public class MSD_CORE_ContentVersionTriggerTest {
	
	/**
     * @description testcreateNewCategoryLink is Test nmethod for createNewCategoryLink method
     * @return Void
    */
    @isTest 
	static void testcreateNewCategoryLink() {

        MSD_CORE_HEQ_Search_Category__c sc = new MSD_CORE_HEQ_Search_Category__c(
            Name = 'Static',
            MSD_CORE_Field_Api_Name__c = 'MSD_CORE_HEQ_Content_Type__c',
			MSD_CORE_HEQ_IsActive__c = true
        );
        insert sc;

        PW_Robot_User__c rob = new PW_Robot_User__c();
        rob.Name = 'RobotUserSetting';
        rob.External_ID__c = 'MSD-000001';
        rob.Robot_User__c = 'testuser@merck.com.invalid';
        insert rob;

        ContentVersion cv = new ContentVersion();
        cv.Title = 'Test Document';
        cv.PathOnClient = 'TestDocument.pdf';
        cv.VersionData = Blob.valueOf('Test Content');
        cv.IsMajorVersion = true;
        cv.MSD_CORE_HEQ_Content_Type__c = 'Static';
        cv.origin = 'H';        
        Insert cv;

		cv.MSD_CORE_HEQ_Content_Type__c = 'Customizable';
		update cv;
    }
}