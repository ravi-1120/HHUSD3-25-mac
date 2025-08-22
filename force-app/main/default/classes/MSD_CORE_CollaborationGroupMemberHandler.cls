/**
* @File Name : MSD_CORE_CollaborationGroupMemberHandler.cls
* @Description : This class handles create/delete the contentDocumentLinks for files in the group when members are added/removed from group.
* @Author : Gopi Chintamaneni (Focal CXM)
* @Last Modified By : Gopi Chintamaneni
* @Last Modified On : November 11, 2024
**/
public class MSD_CORE_CollaborationGroupMemberHandler {
 
    /*public static void handleUserAddedToGroup(List<CollaborationGroupMember> newMembers, Set<String> allowedGroupNames) {
        Set<Id> groupIds = new Set<Id>();
        Set<Id> userIds = new Set<Id>();

        for (CollaborationGroupMember gm : newMembers) {
            groupIds.add(gm.CollaborationGroupId);
            userIds.add(gm.MemberId);
        }

        Map<Id, CollaborationGroup> groupMap = new Map<Id, CollaborationGroup>(
            [SELECT Id, Name FROM CollaborationGroup WHERE Id IN :groupIds]
        );

        Map<Id, String> groupNameMap = new Map<Id, String>();
        for (Id groupId : groupMap.keySet()) {
            groupNameMap.put(groupId, groupMap.get(groupId).Name);
        }

        Map<Id, User> userMap = new Map<Id, User>(
            [SELECT Id, Profile.Name FROM User WHERE Id IN :userIds]
        );

        Map<Id, String> userProfileMap = new Map<Id, String>();
        for (Id userId : userMap.keySet()) {
            userProfileMap.put(userId, userMap.get(userId).Profile.Name);
        }

        Set<Id> validGroupIds = new Set<Id>();
        Set<Id> validUserIds = new Set<Id>();

        for (CollaborationGroupMember gm : newMembers) {
            if (allowedGroupNames.contains(groupNameMap.get(gm.CollaborationGroupId)) &&
                userProfileMap.get(gm.MemberId) == LABEL.MSD_CORE_HEQ_AEProfile) {
                validGroupIds.add(gm.CollaborationGroupId);
                validUserIds.add(gm.MemberId);
            }
        }

        if (validGroupIds.isEmpty() || validUserIds.isEmpty()) return;

        List<ContentDocumentLink> groupLinks = [SELECT Id, ContentDocumentId, LinkedEntityId FROM ContentDocumentLink 
                                                WHERE LinkedEntityId IN :validGroupIds];

        Map<Id, Set<Id>> groupToDocumentMap = new Map<Id, Set<Id>>();
        for (ContentDocumentLink link : groupLinks) {
            if (!groupToDocumentMap.containsKey(link.LinkedEntityId)) {
                groupToDocumentMap.put(link.LinkedEntityId, new Set<Id>());
            }
            groupToDocumentMap.get(link.LinkedEntityId).add(link.ContentDocumentId);
        }

        Set<String> existingLinksSet = new Set<String>();
        List<ContentDocumentLink> userLinks = [SELECT Id, ContentDocumentId, LinkedEntityId 
                                               FROM ContentDocumentLink 
                                               WHERE LinkedEntityId IN :validUserIds];

        for (ContentDocumentLink link : userLinks) {
            existingLinksSet.add(link.ContentDocumentId + '-' + link.LinkedEntityId);
        }

        List<ContentDocumentLink> linksToCreate = new List<ContentDocumentLink>();

        for (Id groupId : validGroupIds) {
            if (!groupToDocumentMap.containsKey(groupId)) continue;

            for (Id docId : groupToDocumentMap.get(groupId)) {
                for (Id userId : validUserIds) {
                    String uniqueKey = docId + '-' + userId;
                    if (!existingLinksSet.contains(uniqueKey)) {
                        linksToCreate.add(new ContentDocumentLink(
                            ContentDocumentId = docId,
                            LinkedEntityId = userId,
                            ShareType = 'V',
                            Visibility = 'AllUsers'
                        ));
                    }
                }
            }
        }

        if (!linksToCreate.isEmpty()) {
            insert linksToCreate;
        }
    }*/

    public static void handleUserRemovedFromGroup(List<CollaborationGroupMember> oldMembers, Set<String> allowedGroupNames) {
        Set<Id> userIds = new Set<Id>();
        Set<Id> groupIds = new Set<Id>();

        for (CollaborationGroupMember gm : oldMembers) {
            groupIds.add(gm.CollaborationGroupId);
            userIds.add(gm.MemberId);
        }

        // Query CollaborationGroup records to map group IDs to their names 
        Map<Id, CollaborationGroup> groupMap = new Map<Id, CollaborationGroup>(
            [SELECT Id, Name FROM CollaborationGroup WHERE Id IN :groupIds]
        );
        Map<Id, String> groupNameMap = new Map<Id, String>();
        for (Id groupId : groupMap.keySet()) {
            groupNameMap.put(groupId, groupMap.get(groupId).Name);
        }

        // Identify valid groups and users based on allowed group names 
        Set<Id> validGroupIds = new Set<Id>();
        Set<Id> validUserIds = new Set<Id>();
        for (CollaborationGroupMember gm : oldMembers) {
            if (allowedGroupNames.contains(groupNameMap.get(gm.CollaborationGroupId))) {
                validGroupIds.add(gm.CollaborationGroupId);
                validUserIds.add(gm.MemberId);
            }
        }

        // Exit early if no valid groups or users are found 
        if (validGroupIds.isEmpty() || validUserIds.isEmpty()) return;

        // Fetch the ContentDocumentIds for files linked to valid groups 
        List<ContentDocumentLink> groupLinks = [SELECT ContentDocumentId, LinkedEntityId 
                                                FROM ContentDocumentLink 
                                                WHERE LinkedEntityId IN :validGroupIds];

        Map<Id, Set<Id>> groupToDocumentMap = new Map<Id, Set<Id>>();
        for (ContentDocumentLink link : groupLinks) {
            if (!groupToDocumentMap.containsKey(link.LinkedEntityId)) {
                groupToDocumentMap.put(link.LinkedEntityId, new Set<Id>());
            }
            groupToDocumentMap.get(link.LinkedEntityId).add(link.ContentDocumentId);
        }

        // Collect all ContentDocumentIds shared by valid groups
        Set<Id> documentsToCheck = new Set<Id>();
        for (Id groupId : groupToDocumentMap.keySet()) {
            documentsToCheck.addAll(groupToDocumentMap.get(groupId));
        }

        // Query ContentDocumentLinks to identify links matching the user and group files 
        List<ContentDocumentLink> linksToDelete = [SELECT Id 
                                                   FROM ContentDocumentLink 
                                                   WHERE LinkedEntityId IN :validUserIds 
                                                   AND ContentDocumentId IN :documentsToCheck];

        // Delete only the identified ContentDocumentLinks 
        if (!linksToDelete.isEmpty()) {
            delete linksToDelete;
        }
    }
}