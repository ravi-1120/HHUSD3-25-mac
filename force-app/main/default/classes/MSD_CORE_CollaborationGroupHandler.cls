/**
* @File Name : MSD_CORE_CollaborationGroupHandler.cls
* @Description : This class handles removal of contentDocumentLinks for members of the group when group is deleted.
* @Author : Gopi Chintamaneni (Focal CXM)
* @Last Modified By : Gopi Chintamaneni
* @Last Modified On : November 11, 2024
**/
public class MSD_CORE_CollaborationGroupHandler {
    
    public static void handleGroupDeletion(List<CollaborationGroup> deletedGroups) {
        if (deletedGroups == null || deletedGroups.isEmpty()) {
            return;
        }
        
        Set<String> allowedGroupNames = new Set<String>();
        String allowedGroupsLabel = LABEL.MSD_CORE_HEQ_CollabGroupNames;
        
        if (allowedGroupsLabel.contains(';')) {
            allowedGroupNames.addAll(allowedGroupsLabel.split(';'));
        } else {
            allowedGroupNames.add(allowedGroupsLabel);
        }
        
        CollaborationGroup deletedGroup = deletedGroups[0];
        
        if (!allowedGroupNames.contains(deletedGroup.Name)) {
            return;
        }
        
        List<ContentDocumentLink> groupFiles = [
            SELECT Id, ContentDocumentId, LinkedEntityId
            FROM ContentDocumentLink
            WHERE LinkedEntityId = :deletedGroup.Id
        ];
        
        if (groupFiles.isEmpty()) {
            return;
        }
        
        Set<Id> groupFileIds = new Set<Id>();
        for (ContentDocumentLink file : groupFiles) {
            groupFileIds.add(file.ContentDocumentId);
        }
        
        List<CollaborationGroupMember> groupMembers = [
            SELECT MemberId
            FROM CollaborationGroupMember
            WHERE CollaborationGroupId = :deletedGroup.Id
        ];
        
        if (groupMembers.isEmpty()) {
            return;
        }
        
        Set<Id> memberIds = new Set<Id>();
        for (CollaborationGroupMember member : groupMembers) {
            memberIds.add(member.MemberId);
        }
        
        List<User> heExeUsers = [
            SELECT Id
            FROM User
            WHERE Id IN :memberIds AND Profile.Name =: LABEL.MSD_CORE_HEQ_AEProfile
        ];
        
        if (heExeUsers.isEmpty()) {
            return;
        }
        
        Set<Id> heExeUserIds = new Set<Id>();
        for (User user : heExeUsers) {
            heExeUserIds.add(user.Id);
        }
        
        List<ContentDocumentLink> memberFilesToDelete = [
            SELECT Id, ContentDocumentId, LinkedEntityId
            FROM ContentDocumentLink
            WHERE LinkedEntityId IN :heExeUserIds
            AND ContentDocumentId IN :groupFileIds
        ];
        
        List<ContentDocumentLink> allLinksToDelete = new List<ContentDocumentLink>();
        allLinksToDelete.addAll(groupFiles);
        allLinksToDelete.addAll(memberFilesToDelete);
        
        if (!allLinksToDelete.isEmpty()) {
            delete allLinksToDelete;
        }
    }
    
    public static void handleGroupCreation(Map <Id, CollaborationGroup> newMap) {
        
        MSD_CORE_HEQ_Portal_Setting__mdt[] heqSettings = [select id, MSD_CORE_HEQ_ORG_Wide_Address__c, Enable_CG_Creation_Emails__c, DeveloperName from MSD_CORE_HEQ_Portal_Setting__mdt where DeveloperName='MSD_CORE_Health_EQ_Portal'];
        String orgwideadd = heqSettings[0].MSD_CORE_HEQ_ORG_Wide_Address__c;
        Boolean sendEmail = heqSettings[0].Enable_CG_Creation_Emails__c;
        
        List<OrgWideEmailAddress> lstOfOWEA = new List<OrgWideEmailAddress>();
        lstOfOWEA = [SELECT Id FROM OrgWideEmailAddress WHERE Address = :orgwideadd];
        
        List<Messaging.SingleEmailMessage> lstOfEmails = new List<Messaging.SingleEmailMessage>();
        List<String> lstOfEmailAdd = new List<String>();
        lstOfEmailAdd = String.valueOf(System.Label.HEQ_CollaborationGroupCreationEmail).split(';');
        if(sendEmail) {
            for(CollaborationGroup recCG: newMap.values()) {
                Messaging.SingleEmailMessage email = new Messaging.SingleEmailMessage();
                String emailBody = 'Hi Team </br>New Collaboration group <a href="'+URL.getOrgDomainUrl()+'/'+recCG.Id+'">'+recCG.Name+'</a> has been created by <a href="'+URL.getOrgDomainUrl()+'/'+UserInfo.getUserId()+'">'+UserInfo.getName()+'</a>. Kindly proceed ahead with all the config level metadata changes.</br> Thanks';
                email.setToAddresses(lstOfEmailAdd);
                email.setSubject('New collaboration group created.');
                email.setHtmlBody(emailBody);
                email.setSaveAsActivity(false);
                System.debug('### Email '+email);
                if (lstOfOWEA!= NULL && !lstOfOWEA.isEmpty()) {
                    email.setOrgWideEmailAddressId(lstOfOWEA[0].Id);
                }            
                lstOfEmails.add(email);
            }        
            Messaging.sendEmail(lstOfEmails);
        }
        
    }
    
}