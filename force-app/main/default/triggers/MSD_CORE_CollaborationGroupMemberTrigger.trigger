/**
* @File Name : MSD_CORE_CollaborationGroupTrigger.apxt
* @Author : Gopi Chintamaneni (Focal CXM)
* @Last Modified By : Gopi Chintamaneni
* @Last Modified On : November 11, 2024
**/
trigger MSD_CORE_CollaborationGroupMemberTrigger on CollaborationGroupMember (after insert, after delete) {

    /*String allowedGroupsLabel = LABEL.MSD_CORE_HEQ_CollabGroupNames;
    Set<String> allowedGroupNames = new Set<String>();
     
    if (allowedGroupsLabel.contains(';')) {
        allowedGroupNames.addAll(allowedGroupsLabel.split(';'));
    } else {
        allowedGroupNames.add(allowedGroupsLabel);
    }

    if (Trigger.isInsert) {
        //MSD_CORE_CollaborationGroupMemberHandler.handleUserAddedToGroup(Trigger.new, allowedGroupNames);
    }

    if (Trigger.isDelete) {
        MSD_CORE_CollaborationGroupMemberHandler.handleUserRemovedFromGroup(Trigger.old, allowedGroupNames);
    }*/
}