/**
* @File Name : MSD_CORE_HEQ_TemplateFileMDTHandler.cls
* @Description :
* @Author :
* @Last Modified By :
* @Last Modified On : October 6, 2024
* @Modification Log :
*==============================================================================
* Ver | Date | Author | Modification
*==============================================================================
* 1.0 | October 6, 2024 |   | Initial Version 
**/

public class MSD_CORE_HEQ_TemplateFileMDTHandler implements MSD_CORE_ITrigger {
	public MSD_CORE_HEQ_TemplateFileMDTHandler(){}
	public void bulkBefore() {}
	public void bulkAfter() {}
	public void afterInsert(SObject so) {}
	public void beforeInsert(SObject so) {}
	public void beforeUpdate(SObject oldSo, SObject so) {}
	public void beforeDelete(SObject so) {}
	public void afterDelete(SObject so) {}
	public void andFinally() {}
	public void afterUpdate(SObject oldSo, SObject so) {
		return;
	}

	/*Implement afterUpdate for sending notification to approver and to author if status is approved*/
	// public void afterUpdate(SObject oldSo, SObject so) {
	// 	MSD_CORE_HEQ_Template_File_Metadata__c templateFileMDTOldObj = (MSD_CORE_HEQ_Template_File_Metadata__c)oldSo;
	// 	MSD_CORE_HEQ_Template_File_Metadata__c templateFileMDTNewObj = (MSD_CORE_HEQ_Template_File_Metadata__c)so;
	// 	system.debug('Inside afterUpdate' + so);
	// 	String query = 'SELECT Id, MSD_CORE_User_Email__c, MSD_CORE_User_Name__c, MSD_CORE_User_Role__c FROM MSD_CORE_HEQ_TBT_App_User_Detail__c = \'' + templateFileMDTNewObj.MSD_CORE_User_Id__c+'\'';
	// 	List<MSD_CORE_HEQ_TBT_App_User_Detail__c> userDetail = Database.query(query);
	// 	String authorEmail = '';
	// 	String approverEmail = '';
	// 	if(userDetail != Null && userDetail.size() > 0){
	// 		if(userDetail[0].MSD_CORE_User_Role__c == 'Author'){
	// 			authorEmail = userDetail[0].MSD_CORE_User_Email__c;
	// 		}
	// 		if(userDetail[0].MSD_CORE_User_Role__c == 'Approver'){
	// 			approverEmail = userDetail[0].MSD_CORE_User_Email__c;
	// 		}

	// 	} 
		
	// 	if(templateFileMDTOldObj.MSD_CORE_Status__c != templateFileMDTNewObj.MSD_CORE_Status__c){
	// 		if(templateFileMDTNewObj.MSD_CORE_Status__c == 'SUBMITTED'){
	// 			sendEmail(templateFileMDTNewObj.Id, templateFileMDTNewObj.MSD_CORE_Job_Code__c, 'HEQ_Template_Approval_Request_To_Approver', approverEmail, templateFileMDTNewObj.MSD_CORE_Status__c);
	// 		}
	// 		else if(templateFileMDTNewObj.MSD_CORE_Status__c == 'APPROVED'){
	// 			sendEmail(templateFileMDTNewObj.Id, templateFileMDTNewObj.MSD_CORE_Job_Code__c, 'HEQ_Template_Approved_Notification_to_Author', authorEmail, templateFileMDTNewObj.MSD_CORE_Status__c);
	// 		}
	// 		else if(templateFileMDTNewObj.MSD_CORE_Status__c == 'REJECTED'){
	// 			sendEmail(templateFileMDTNewObj.Id, templateFileMDTNewObj.MSD_CORE_Job_Code__c, 'HEQ_Template_Rejected_Notification_to_Author', authorEmail, templateFileMDTNewObj.MSD_CORE_Status__c);
	// 		}
	// 	}

	// }

	/*Send email method*/
	public void sendEmail(string template_id, string job_code, string emailTemplateName, string userEmail, string status)
	{
		/* Fetch Health EQ Application Settings */
		MSD_CORE_HEQ_Portal_Setting__mdt[] heqSettings = [select id, MSD_CORE_HEQ_ORG_Wide_Address__c, DeveloperName from MSD_CORE_HEQ_Portal_Setting__mdt where DeveloperName='MSD_CORE_Health_EQ_Portal'];
		String orgwideadd = heqSettings[0].MSD_CORE_HEQ_ORG_Wide_Address__c;

		system.debug('Entered: ' + template_id + job_code + emailTemplateName + userEmail + status);
		String templateBuilderURL = 'https://tbt-dev.healtheq.com/personalized-resource/' + template_id + '/'+ job_code;
		EmailTemplate emailTemplateRec = [SELECT Id, Subject, Body, HtmlValue FROM EmailTemplate WHERE DeveloperName =: emailTemplateName];
		Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();

		mail.setToAddresses(new List<String>{userEmail});
		String subject = emailTemplateRec.subject.replace('{Approved}', status);
		mail.setSubject(subject);

		OrgWideEmailAddress[] owea = [SELECT Id FROM OrgWideEmailAddress WHERE Address = :orgwideadd LIMIT 1];
		if (!owea.isEmpty()) {
			mail.setOrgWideEmailAddressId(owea[0].Id);
		}

		String htmlValue = emailTemplateRec.HtmlValue;
		htmlValue = htmlValue.replace('{linkToTBT}', templateBuilderURL);		
		mail.setHtmlBody(htmlValue);		
		Messaging.sendEmail(new Messaging.SingleEmailMessage[] { mail });

		system.debug('Exited');
	}
}