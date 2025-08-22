/**
 * Component Name : MSD_CORE_RequestController
 * Created By : Focal CXM
 * Description: Server side controller for c-msd_core_requestandappointment LWC component
 * Test class : MSD_CORE_RequestControllerTest
 * @description MSD_CORE_RequestController
 */

public without sharing class MSD_CORE_RequestController {
    /**
     * @description getRequest
     * @param requestType 
     * @param pageSize
     * @param pageNumber
     * @param product
     * @param userid
     * @return getRequest
     */
   @AuraEnabled(cacheable=true)
    public static List<Meeting_Request_vod__c> getRequest(String requestType,String pageSize,String pageNumber, String product, String userid) {
        Integer ps = Integer.valueOf(pageSize);
        Integer pn = Integer.valueOf(pageNumber) - 1;
        Integer offsetValue = ps * pn;
        if(requestType=='Rejected'){
            return [Select Id,Name, MSD_CORE_Resource_Type__c, MSD_CORE_Resource__r.Name, MSD_CORE_Resource__r.MSD_CORE_Resource_Title__c, MSD_CORE_Resource__r.MSD_CORE_Delivery_Framework__c, Start_DateTime_vod__c, CreatedDate, MSD_CORE_Request_Resolution__c, MSD_CORE_attendee__c, Assignee_vod__r.name, MSD_CORE_Product_Payor__r.Name,MSD_CORE_Product_Payor__r.MSD_CORE_Remove_Title_Description__c, MSD_CORE_Invitee__c,MSD_CORE_Status__c, (SELECT ID, Name, MSD_CORE_Meeting_Date__c, MSD_CORE_Time_Slot__c FROM Meeting_Times__r)  from Meeting_Request_vod__c WHERE MSD_CORE_Status__c IN ('Rejected','Closed') AND MSD_CORE_Payor__c =: userid AND MSD_CORE_Product_Payor__c =: product AND MSD_CORE_Resource__c != null ORDER BY CreatedDate ASC LIMIT :ps OFFSET :offsetValue];
        }
        else{
            if(requestType=='Pending')
            {
                return [Select Id,Name, MSD_CORE_Resource_Type__c, MSD_CORE_Resource__r.Name, MSD_CORE_Resource__r.MSD_CORE_Resource_Title__c, MSD_CORE_Resource__r.MSD_CORE_Delivery_Framework__c, Start_DateTime_vod__c, CreatedDate, MSD_CORE_Request_Resolution__c, MSD_CORE_attendee__c, Assignee_vod__r.name, MSD_CORE_Product_Payor__r.Name,MSD_CORE_Product_Payor__r.MSD_CORE_Remove_Title_Description__c, MSD_CORE_Invitee__c,MSD_CORE_Status__c, (SELECT ID, Name, MSD_CORE_Meeting_Date__c, MSD_CORE_Time_Slot__c FROM Meeting_Times__r)  from Meeting_Request_vod__c WHERE MSD_CORE_Status__c =: requestType AND MSD_CORE_Payor__c =: userid AND MSD_CORE_Product_Payor__c =: product AND MSD_CORE_Resource__c != null ORDER BY CreatedDate ASC LIMIT :ps OFFSET :offsetValue];
            }else{
                return [Select Id,Name, MSD_CORE_Resource_Type__c, MSD_CORE_Resource__r.Name, MSD_CORE_Resource__r.MSD_CORE_Resource_Title__c, MSD_CORE_Resource__r.MSD_CORE_Delivery_Framework__c, Start_DateTime_vod__c, CreatedDate, MSD_CORE_Request_Resolution__c, MSD_CORE_attendee__c, Assignee_vod__r.name, MSD_CORE_Product_Payor__r.Name,MSD_CORE_Product_Payor__r.MSD_CORE_Remove_Title_Description__c, MSD_CORE_Invitee__c,MSD_CORE_Status__c, (SELECT ID, Name, MSD_CORE_Meeting_Date__c, MSD_CORE_Time_Slot__c FROM Meeting_Times__r)  from Meeting_Request_vod__c WHERE MSD_CORE_Status__c =: requestType AND MSD_CORE_Payor__c =: userid AND MSD_CORE_Product_Payor__c =: product AND MSD_CORE_Resource__c != null ORDER BY Start_DateTime_vod__c ASC LIMIT :ps OFFSET :offsetValue];
            }
        }
    }
   
    /**
     * @description getActiveRequestsTest
     * @return null
     * @return activitylist
     */
    @AuraEnabled(cacheable=true) 
    public static List<Meeting_Request_vod__c> getActiveRequestsTest(){
        List<Meeting_Request_vod__c> activitylist = new List<Meeting_Request_vod__c>();
        //string payorid = UserInfo.getUserID();
        try {
            activitylist = [ SELECT Id, Name, MHEE_Name__c, Account_vod__r.MSD_CORE_Medical_AE__pr.Name, Account_vod__r.MSD_CORE_Oncology_AE__pr.Name, MSD_CORE_Resource__c, MSD_CORE_Resource__r.Name, MSD_CORE_Resource__r.MSD_CORE_Resource_Title__c, MSD_CORE_attendee__c, MSD_CORE_Resource_Type__c, CreatedDate, MSD_CORE_Source__c, ScheduleFilter__c FROM Meeting_Request_vod__c WHERE MSD_CORE_Source__c = 'MHEE' AND MSD_CORE_Status__c = 'pending' AND MSD_CORE_Payor__c =: UserInfo.getUserID()  ORDER BY CreatedDate DESC LIMIT 5];
            return activitylist;
        }catch (Exception e){
            System.debug(LoggingLevel.WARN,e.getLineNumber());
            System.debug(LoggingLevel.WARN,e.getMessage());
            return null;
        }
    }  
    
    @AuraEnabled(cacheable=true) 
	public static List<AppointmentWrapper> getMeetingRequestsWrapper() {
        Map<String, List<AppointmentDetailWrapper>> groupedAppointments = new Map<String, List<AppointmentDetailWrapper>>();
        Date today = Date.today();
        String detailscls;
    
        Integer currentMonth = today.month();
        Integer currentYear = today.year();
    
        try {
            List<MSD_CORE_Meeting_Time__c> allmeetrequests = [
                SELECT Id, 
                        Name, 
                        MSD_CORE_Meeting_Request__r.Name, 
                        MSD_CORE_Meeting_Request__r.Assignee_vod__r.Name, 
                        MSD_CORE_Meeting_Request__r.MSD_CORE_Payor__r.Name,   
                        MSD_CORE_Meeting_Request__r.Assignee_vod__r.FirstName,
                        MSD_CORE_Meeting_Request__r.Assignee_vod__r.LastName,
                        MSD_CORE_Meeting_Request__r.ScheduleFilter__c, 
                        MSD_CORE_Time_Slot__c, 
                        MSD_CORE_Meeting_Date__c, 
                        MSD_CORE_Meeting_Request__r.MSD_CORE_Source__c
                FROM MSD_CORE_Meeting_Time__c 
                WHERE MSD_CORE_Meeting_Request__r.MSD_CORE_Source__c = 'MHEE' 
                    AND MSD_CORE_Meeting_Request__r.MSD_CORE_Status__c = 'pending' 
                    AND MSD_CORE_Meeting_Request__r.MSD_CORE_Payor__r.Id = :UserInfo.getUserId()
                    AND CALENDAR_YEAR(MSD_CORE_Meeting_Date__c) = :currentYear
                    AND MSD_CORE_Meeting_Date__c >= :today
                ORDER BY MSD_CORE_Meeting_Date__c ASC
                LIMIT 5
            ];
                        
            for (MSD_CORE_Meeting_Time__c meeting : allmeetrequests) {
                String heading;
                String dateday;
                String datemonth;
                if (meeting.MSD_CORE_Meeting_Date__c == today) {
                    heading = 'Today';
                    detailscls = 'backseccls';
                    Date meetingDate = meeting.MSD_CORE_Meeting_Date__c;
                    DateTime meetingDateTime = DateTime.newInstance(meetingDate.year(), meetingDate.month(), meetingDate.day());
                    dateday = meetingDateTime.format('dd');
                    datemonth = meetingDateTime.format('MMM');
                } else {
                    Date meetingDate = meeting.MSD_CORE_Meeting_Date__c;
                    DateTime meetingDateTime = DateTime.newInstance(meetingDate.year(), meetingDate.month(), meetingDate.day());
                    heading = meetingDateTime.format('MMMM');
                    dateday = meetingDateTime.format('dd');
                    datemonth = meetingDateTime.format('MMM');
                    detailscls = 'backseccls1';
                }

                AppointmentDetailWrapper detail = new AppointmentDetailWrapper();
                
                detail.title = meeting.MSD_CORE_Meeting_Request__r.ScheduleFilter__c;
                detail.type = meeting.MSD_CORE_Meeting_Request__r.MSD_CORE_Source__c;
                detail.description = 'with ' + meeting.MSD_CORE_Meeting_Request__r.Assignee_vod__r.FirstName + ' ' + meeting.MSD_CORE_Meeting_Request__r.Assignee_vod__r.LastName;
                detail.appdate = String.valueOf(meeting.MSD_CORE_Meeting_Date__c);
                detail.appday = dateday;
                detail.appmonth = datemonth;
                detail.apptime = meeting.MSD_CORE_Time_Slot__c;
                detail.recordid = meeting.MSD_CORE_Meeting_Request__r.Id;
                
                if (!groupedAppointments.containsKey(heading)) {
                    groupedAppointments.put(heading, new List<AppointmentDetailWrapper>());
                }
                groupedAppointments.get(heading).add(detail);
            }
                  
            List<AppointmentWrapper> appointments = new List<AppointmentWrapper>();

            for (String heading : groupedAppointments.keySet()) {
                AppointmentWrapper wrapper = new AppointmentWrapper();
                wrapper.appointmentHeading = heading;
                wrapper.detailsbackclass = detailscls;
                wrapper.appointmentDetails = groupedAppointments.get(heading);
                appointments.add(wrapper);
            }
            return appointments;
            
        } catch (Exception e) {
            System.debug(LoggingLevel.WARN, e.getLineNumber());
            System.debug(LoggingLevel.WARN, e.getMessage());
            return new List<AppointmentWrapper>(); // Return an empty wrapper in case of an exception
        }
    } 

    public class AppointmentWrapper {
        @AuraEnabled
        public String appointmentHeading { get; set; }
        @AuraEnabled
        public String detailsbackclass { get; set; }
        @AuraEnabled
        public List<AppointmentDetailWrapper> appointmentDetails { get; set; }
    }
    
    public class AppointmentDetailWrapper {
        @AuraEnabled
        public String title { get; set; }
        @AuraEnabled
        public String type { get; set; }
        @AuraEnabled
        public String description { get; set; }
        @AuraEnabled
        public String appdate { get; set; }
        @AuraEnabled
        public String appday { get; set; }
        @AuraEnabled
        public String appmonth { get; set; }
        @AuraEnabled
        public String apptime { get; set; }
        @AuraEnabled
        public String recordid { get; set; }
    }
    

    @AuraEnabled(cacheable=true)
    public static List<RecentlyaddedWrapper> getdieseaseforRecent() {

        String mheedomainurl = System.Label.MSD_CORE_MHEE_Domain_URL;
        String diseaselabel = System.Label.MSD_CORE_Mhee_Disease_State_Label;
        String amcplabel = System.Label.MSD_CORE_Mhee_AMCP_Label;
        String ipplabel = System.Label.MSD_CORE_Mhee_IPP_Label;
        String theraputicval;
        List<RecentlyaddedWrapper> wraplist = new List<RecentlyaddedWrapper>();

        try{
            
            MSD_Core_MHEE_Configurations__mdt mheeconfig = [select id,  MSD_CORE_Recently_Added_Banner__c from MSD_Core_MHEE_Configurations__mdt WHERE MSD_CORE_Type__c = 'General' LIMIT 1];
            String bannernames = mheeconfig.MSD_CORE_Recently_Added_Banner__c;
            List<String> bannerlist = bannernames.split(',');
            System.debug('bannerlist>>>' + bannerlist);

            if (bannerlist.contains(diseaselabel) && bannerlist.contains(amcplabel) && bannerlist.contains(ipplabel)) {
                System.debug('entered loop of three objects');
                MSD_CORE_Disease_Information__c diseaseinfo =  [SELECT Id, Name, MSD_CORE_Disease_Information_Title__c, MSD_CORE_Resource_Type__c, MSD_CORE_Resource_URL__c FROM MSD_CORE_Disease_Information__c ORDER BY CreatedDate DESC LIMIT 1 ];
                MSD_CORE_Study_detail__c ippdata = [select id, Name, MSD_CORE_Resource_Title__c, MSD_CORE_Therapeutic__c, MSD_CORE_Medical_Therapeutic_Area__r.Name, MSD_CORE_Medical_Therapeutic_Area__r.MSD_CORE_Text_color__c, MSD_CORE_Medical_Therapeutic_Area__r.MSD_CORE_BG_color__c from MSD_CORE_Study_detail__c WHERE MSD_CORE_Resource_Type__c = 'Pipeline' ORDER BY CreatedDate DESC LIMIT 1]; 
                MSD_CORE_Study_detail__c amcpdata = [select id, Name, MSD_CORE_Resource_Title__c, MSD_CORE_View_Resource_URL__c, MSD_CORE_Medical_Therapeutic_Area__r.Name from MSD_CORE_Study_detail__c WHERE MSD_CORE_Resource_Type__c = 'AMCP' ORDER BY CreatedDate DESC LIMIT 1];   

                RecentlyaddedWrapper dswrap = new RecentlyaddedWrapper();
                    dswrap.title = diseaseinfo.MSD_CORE_Disease_Information_Title__c;
                    dswrap.theraputicarea = null;
                    dswrap.buttonlabel = 'Open';
                    dswrap.navigationlink = diseaseinfo.MSD_CORE_Resource_URL__c;
                    dswrap.textColor = '';
                    dswrap.backgroundColor = '';
                    wraplist.add(dswrap);

                RecentlyaddedWrapper amcwrap = new RecentlyaddedWrapper();
                    amcwrap.title = amcpdata.MSD_CORE_Resource_Title__c;
                    amcwrap.theraputicarea = null;
                    amcwrap.buttonlabel = 'Open';
                    amcwrap.navigationlink = amcpdata.MSD_CORE_View_Resource_URL__c;
                    amcwrap.textColor = '';
                    amcwrap.backgroundColor = '';
                    wraplist.add(amcwrap);

                RecentlyaddedWrapper sdtwrap = new RecentlyaddedWrapper();
                    sdtwrap.title = ippdata.MSD_CORE_Resource_Title__c;
                    sdtwrap.theraputicarea = ippdata.MSD_CORE_Medical_Therapeutic_Area__r.Name;
                    sdtwrap.buttonlabel = 'Request Appointment';
                    sdtwrap.textColor = ippdata.MSD_CORE_Medical_Therapeutic_Area__r.MSD_CORE_Text_color__c;
                    sdtwrap.backgroundColor = ippdata.MSD_CORE_Medical_Therapeutic_Area__r.MSD_CORE_BG_color__c;
                    if(ippdata.MSD_CORE_Therapeutic__c == 'Oncology'){
                        theraputicval = 'Oncology';
                    }else{
                        theraputicval = 'NonOncology';
                    }
                    sdtwrap.navigationlink = mheedomainurl+'/scheduleappointment?recordId='+ippdata.ID+'&type='+theraputicval + '&disease=' + ippdata.Name + '&ptype=' + ippdata.MSD_CORE_Phase__c;
                    System.debug('ippurl is >>' + sdtwrap.navigationlink);
                    wraplist.add(sdtwrap);
            }
            
            if (bannerlist.size() == 1 && bannerlist.contains(diseaselabel)) {
                System.debug('entered disease state object');
                List<MSD_CORE_Disease_Information__c> diseaseinfolist =  [SELECT Id, Name, MSD_CORE_Disease_Information_Title__c, MSD_CORE_Resource_Type__c, MSD_CORE_Resource_URL__c FROM MSD_CORE_Disease_Information__c ORDER BY CreatedDate DESC LIMIT 3];
                for (MSD_CORE_Disease_Information__c diseaseInfo : diseaseinfolist) {
                    RecentlyaddedWrapper wrapper = new RecentlyaddedWrapper();
                    wrapper.title = diseaseInfo.MSD_CORE_Disease_Information_Title__c;
                    wrapper.theraputicarea = '';
                    wrapper.buttonlabel = 'Open'; 
                    wrapper.navigationlink = diseaseInfo.MSD_CORE_Resource_URL__c;
                    wrapper.textColor = '';
                    wrapper.backgroundColor = '';
                    wraplist.add(wrapper);
                }
            }
            if (bannerlist.size() == 1 && bannerlist.contains(amcplabel)) {
                System.debug('entered AMCP state object');
                List<MSD_CORE_Study_detail__c> amcpdatalist = [select id, Name, MSD_CORE_Resource_Title__c, MSD_CORE_View_Resource_URL__c,  MSD_CORE_Medical_Therapeutic_Area__r.Name from MSD_CORE_Study_detail__c WHERE MSD_CORE_Resource_Type__c = 'AMCP' ORDER BY CreatedDate DESC LIMIT 3];
                for (MSD_CORE_Study_detail__c amcpdata : amcpdatalist) {
                    RecentlyaddedWrapper wrapper = new RecentlyaddedWrapper();
                    wrapper.title = amcpdata.MSD_CORE_Resource_Title__c;
                    wrapper.theraputicarea = '';
                    wrapper.buttonlabel = 'Open'; 
                    wrapper.navigationlink = amcpdata.MSD_CORE_View_Resource_URL__c;
                    wrapper.textColor = '';
                    wrapper.backgroundColor = '';
                    wraplist.add(wrapper);
                }
            }
            if (bannerlist.size() == 1 && bannerlist.contains(ipplabel)) {
                System.debug('entered IPP state object');
                List<MSD_CORE_Study_detail__c> ippdatalist = [select id, Name, MSD_CORE_Resource_Title__c, MSD_CORE_Phase__c, MSD_CORE_Therapeutic__c, MSD_CORE_Medical_Therapeutic_Area__r.Name, MSD_CORE_Medical_Therapeutic_Area__r.MSD_CORE_Text_color__c,MSD_CORE_Medical_Therapeutic_Area__r.MSD_CORE_BG_color__c from MSD_CORE_Study_detail__c WHERE MSD_CORE_Resource_Type__c = 'Pipeline' ORDER BY CreatedDate DESC LIMIT 3];
                for (MSD_CORE_Study_detail__c ippdata : ippdatalist) {
                    RecentlyaddedWrapper wrapper = new RecentlyaddedWrapper();
                    wrapper.title = ippdata.MSD_CORE_Resource_Title__c;
                    wrapper.theraputicarea = ippdata.MSD_CORE_Medical_Therapeutic_Area__r.Name;
                    wrapper.buttonlabel = 'Request appointment'; 

                    if(ippdata.MSD_CORE_Therapeutic__c == 'Oncology'){
                        theraputicval = 'Oncology';
                    }else{
                        theraputicval = 'NonOncology';
                    }
                    wrapper.navigationlink = mheedomainurl+'/scheduleappointment?recordId='+ippdata.ID+'&type='+theraputicval + '&disease=' + ippdata.Name + '&ptype=' + ippdata.MSD_CORE_Phase__c;
                    System.debug('ippurl is >>' + wrapper.navigationlink);
                    wrapper.textColor = ippdata.MSD_CORE_Medical_Therapeutic_Area__r.MSD_CORE_Text_color__c;
                    wrapper.backgroundColor = ippdata.MSD_CORE_Medical_Therapeutic_Area__r.MSD_CORE_BG_color__c;
                    wraplist.add(wrapper);
                }
            }
            System.debug('wrapperlisrfinal>>>' + wraplist);
        }
        catch (Exception e) {
            System.debug('An error occurred: ' + e.getMessage());
        }
       return wrapList;
    }

    public class RecentlyaddedWrapper {
        @AuraEnabled
        public String title { get; set; }
        @AuraEnabled
        public String theraputicarea { get; set; }
        @AuraEnabled
        public String buttonlabel { get; set; }
        @AuraEnabled
        public String navigationlink { get; set; }
        @AuraEnabled
        public String textColor { get; set; }
        @AuraEnabled
        public String backgroundColor { get; set; }
    }

    /**
     * @description getupcomingappointments
     * @return productlst
     * @return null
     */
    @AuraEnabled(cacheable=true)
    public static List<Meeting_Request_vod__c> getupcomingappointments(){   
         
        try {
            
           //system.debug('userId'+userId);  
            datetime dt = System.now();
            List<Meeting_Request_vod__c> productlst = [select Name,id,MHEE_Name__c,ScheduleFilter__c,Start_DateTime_vod__c,Invitee_Display_Name_vod__c,Assignee_vod__r.name, Assignee_vod__r.FirstName, Assignee_vod__r.LastName, MSD_CORE_Product_Payor__r.name, MSD_CORE_Product_Payor__r.MSD_CORE_Generic_Name__c, MSD_CORE_Product_Payor__c,createddate  from Meeting_Request_vod__c  where MSD_CORE_Status__c='Approved' and MSD_CORE_Source__c ='MHEE' and MSD_CORE_Payor__c =: UserInfo.getUserID() and Start_DateTime_vod__c>:dt order by Start_DateTime_vod__c asc limit 5];
           // where MSD_CORE_Status__c='Approved' and MSD_CORE_Source__c ='MHEE' and MSD_CORE_Payor__c =: UserInfo.getUserID() and Start_DateTime_vod__c>:dt
            System.debug(LoggingLevel.WARN,'test'+productlst);
            return productlst;
        } catch (Exception e) {
            System.debug(LoggingLevel.WARN,e.getLineNumber());
            System.debug(LoggingLevel.WARN,e.getMessage());
            return null;
        }
    } 
    /**
     * @description getRequestsCount
     * @param product
     * @param userid
     * @return strSqlQuery
     */   
    @AuraEnabled(cacheable=true)
    public static list<Meeting_Request_vod__c> getRequestsCount(String product, String userid) {
        String strSqlQuery ='Select count(id) , MSD_CORE_Status__c  from Meeting_Request_vod__c where MSD_CORE_Status__c!=null AND MSD_CORE_Payor__c =: userid AND MSD_CORE_Product_Payor__c =: product AND MSD_CORE_Resource__c != null GROUP BY MSD_CORE_Status__c';
        return Database.query(strSqlQuery);
    }
    
    //Display Status wise request count in Requests & appointments
    /**
     * @description getMHEERequestsCount
     * @param userid
     * @return strSqlQuery
     */
    @AuraEnabled(cacheable=true)
    public static list<Meeting_Request_vod__c> getMHEERequestsCount(String userid) {
        String strSqlQuery ='Select count(id) , MSD_CORE_Status__c  from Meeting_Request_vod__c where MSD_CORE_Status__c!=null AND MSD_CORE_Source__c=\'MHEE\'  AND MSD_CORE_Payor__c =: userid  GROUP BY MSD_CORE_Status__c';
        return Database.query(strSqlQuery);
    }

    //Get Request Detail for MHEE as per Source
    /**
     * @description getMHHERequest
     * @param requestType
     * @param pageSize
     * @param pageNumber
     * @param userid
     * @param sortBy
     * @param searchFilter
     * @return requestWrapperobj
     */
    @AuraEnabled(cacheable=true)
    public static RequestWrapper getMHHERequest(String requestType,String pageSize,String pageNumber, String userid,String sortBy,String searchFilter) {
        Integer ps = Integer.valueOf(pageSize);
        Integer pn = Integer.valueOf(pageNumber) - 1;
        Integer offsetValue = ps * pn;
        String sql = '';
        String uID = '\'' + userid +'\'';
        RequestWrapper requestWrapperobj= new RequestWrapper();
        list<Meeting_Request_vod__c> meetingRequestList= new list<Meeting_Request_vod__c>();
        if(!String.isBlank(searchFilter)){
          //  offsetValue = 0;
            string key1 ='\''+'%' + searchFilter+'%' +'\'';
           // searchFilter =' AND ( MHEE_Name__c like' +  key1 + ') ';
           searchFilter ='*'+ searchFilter+'*';
          // // searchFilter='*' + searchFilter+'*';
          //  string soslQuery='FIND {*: searchFilter*} RETURNING Meeting_Request_vod__c (Id where MSD_CORE_Status__c='+ requestType + ' and MSD_CORE_Payor__c='+ userid  +')';
          List<List<SObject>> searchList = [FIND :searchFilter RETURNING Meeting_Request_vod__c (Id where MSD_CORE_Status__c=: requestType  and MSD_CORE_Payor__c=: userid AND MSD_CORE_Source__c='MHEE') ];
           // System.debug('searchList'+ searchList[0]);
                List<Id> meetingIds =new List<Id>();
                String strIDs = '';
                Meeting_Request_vod__c [] meetingobj = (Meeting_Request_vod__c[])searchList[0];

                for (Meeting_Request_vod__c meeting : meetingobj) {
                    meetingIds.add(meeting.Id);
                    strIDs += '\''+meeting.Id+'\',';
                }
                strIDs = strIDs.removeEnd(',');
                
            requestWrapperobj.meetingCount = meetingIds.size();
           system.debug(LoggingLevel.WARN,'IDS' +   strIDs);
         //  system.debug('sql ' + sql);
        //    meetingRequestList = [Select Id,Name,MHEE_Name__c,ScheduleFilter__c, MSD_CORE_Meeting_preference__c, MSD_CORE_Resource__r.Name, Start_DateTime_vod__c, CreatedDate, 
        //                         MSD_CORE_Request_Resolution__c, MSD_CORE_attendee__c, Assignee_vod__r.name, MSD_CORE_Product_Payor__r.Name, MSD_CORE_Invitee__c,MSD_CORE_Status__c, 
        //                         (SELECT ID, Name, MSD_CORE_Meeting_Date__c, MSD_CORE_Time_Slot__c FROM Meeting_Times__r) 
        //                         from Meeting_Request_vod__c WHERE Id IN : meetingIds LIMIT :ps OFFSET :offsetValue];
            
            if(strIDs != '') {
                sql = 'Select Id,Name,MHEE_Name__c,ScheduleFilter__c, MSD_CORE_Resource_Type__c, MSD_CORE_Meeting_preference__c, MSD_CORE_Resource__r.Name, MSD_CORE_Resource__r.MSD_CORE_Resource_Title__c, Start_DateTime_vod__c, CreatedDate, MSD_CORE_Request_Resolution__c, MSD_CORE_attendee__c, Assignee_vod__r.name, MSD_CORE_Product_Payor__r.Name, MSD_CORE_Invitee__c,MSD_CORE_Status__c, (SELECT ID, Name, MSD_CORE_Meeting_Date__c, MSD_CORE_Time_Slot__c FROM Meeting_Times__r)  from Meeting_Request_vod__c WHERE Id IN ('+ strIDs +') ORDER BY ' + sortBy + ' ASC LIMIT '+ ps  +' OFFSET ' + offsetValue;
                system.debug(LoggingLevel.WARN,'sql ' + sql);
                meetingRequestList = Database.query(sql);
            } else {
                meetingRequestList = new List<Meeting_Request_vod__c>();
            }

         // system.debug('meetingRequestList ' + meetingRequestList);
          requestWrapperobj.MeetingRequestList = meetingRequestList;
         //  sql ='Select Id,Name,MHEE_Name__c,ScheduleFilter__c, MSD_CORE_Meeting_preference__c, MSD_CORE_Resource__r.Name, Start_DateTime_vod__c, CreatedDate, MSD_CORE_Request_Resolution__c, MSD_CORE_attendee__c, Assignee_vod__r.name, MSD_CORE_Product_Payor__r.Name, MSD_CORE_Invitee__c,MSD_CORE_Status__c, (SELECT ID, Name, MSD_CORE_Meeting_Date__c, MSD_CORE_Time_Slot__c FROM Meeting_Times__r)  from Meeting_Request_vod__c WHERE Id IN ('+ meetingIds +') ORDER BY ' + sortBy + ' DESC LIMIT '+ ps  +' OFFSET ' + offsetValue;
        }else{
            if(requestType=='Closed'){
                if(String.isBlank(sortBy)){
                    sortBy = 'LastModifiedDate';
                }
                sql ='Select Id,Name,MHEE_Name__c,ScheduleFilter__c,  MSD_CORE_Resource_Type__c, MSD_CORE_Meeting_preference__c, MSD_CORE_Resource__r.Name, MSD_CORE_Resource__r.MSD_CORE_Resource_Title__c, Start_DateTime_vod__c, CreatedDate, MSD_CORE_Request_Resolution__c, MSD_CORE_attendee__c, Assignee_vod__r.name, MSD_CORE_Product_Payor__r.Name, MSD_CORE_Invitee__c,MSD_CORE_Status__c, (SELECT ID, Name, MSD_CORE_Meeting_Date__c, MSD_CORE_Time_Slot__c FROM Meeting_Times__r)  from Meeting_Request_vod__c WHERE MSD_CORE_Status__c IN (\'Rejected\',\'Closed\') AND MSD_CORE_Payor__c ='+  uID + '    AND MSD_CORE_Source__c=\'MHEE\' ORDER BY ' + sortBy + ' ASC LIMIT '+ ps  +' OFFSET ' + offsetValue;
                system.debug(LoggingLevel.WARN,'sqlclosed ' + 'Select Id,Name,MHEE_Name__c,ScheduleFilter__c from Meeting_Request_vod__c WHERE MSD_CORE_Status__c IN (\'Rejected\',\'Closed\') AND MSD_CORE_Payor__c ='+  uID + '    AND MSD_CORE_Source__c=\'MHEE\' ORDER BY ' + sortBy + ' DESC LIMIT '+ ps  +' OFFSET ' + offsetValue);
               // sql ='Select Id,Name from Meeting_Request_vod__c WHERE MSD_CORE_Status__c IN (\'Rejected\',\'Closed\') AND MSD_CORE_Payor__c ='+  uID +  searchFilter + '  AND MSD_CORE_Source__c=\'MHEE\' ORDER BY ' + sortBy + ' DESC LIMIT '+ ps  +' OFFSET ' + offsetValue;
            }
            else{
                if(requestType=='Pending')
                {
                    if(String.isBlank(sortBy)){
                        sortBy = 'CreatedDate';
                    }
                sql = 'Select Id,Name,MHEE_Name__c, ScheduleFilter__c,  MSD_CORE_Resource_Type__c, MSD_CORE_Meeting_preference__c, MSD_CORE_Resource__r.Name, MSD_CORE_Resource__r.MSD_CORE_Resource_Title__c, Start_DateTime_vod__c, CreatedDate, MSD_CORE_Request_Resolution__c, MSD_CORE_attendee__c, Assignee_vod__r.name, MSD_CORE_Product_Payor__r.Name, MSD_CORE_Invitee__c,MSD_CORE_Status__c, (SELECT ID, Name, MSD_CORE_Meeting_Date__c, MSD_CORE_Time_Slot__c FROM Meeting_Times__r)  from Meeting_Request_vod__c WHERE MSD_CORE_Status__c =\'Pending\'  AND MSD_CORE_Payor__c = ' + uID +  ' AND MSD_CORE_Source__c=\'MHEE\' ORDER BY ' + sortBy + ' ASC LIMIT '+ ps  +' OFFSET ' + offsetValue;
                }else{
                    if(String.isBlank(sortBy)){
                        sortBy = 'Start_DateTime_vod__c';
                    }
                    sql = 'Select Id,Name,MHEE_Name__c,ScheduleFilter__c,  MSD_CORE_Resource_Type__c, MSD_CORE_Meeting_preference__c, MSD_CORE_Resource__r.Name, MSD_CORE_Resource__r.MSD_CORE_Resource_Title__c, Start_DateTime_vod__c, CreatedDate, MSD_CORE_Request_Resolution__c, MSD_CORE_attendee__c, Assignee_vod__r.name, MSD_CORE_Product_Payor__r.Name, MSD_CORE_Invitee__c,MSD_CORE_Status__c, (SELECT ID, Name, MSD_CORE_Meeting_Date__c, MSD_CORE_Time_Slot__c FROM Meeting_Times__r)  from Meeting_Request_vod__c WHERE MSD_CORE_Status__c =\'Approved\' AND MSD_CORE_Payor__c =' + uID +  ' AND MSD_CORE_Source__c=\'MHEE\' ORDER BY ' + sortBy + ' ASC LIMIT '+ ps  +' OFFSET ' + offsetValue;
                }
            }
            requestWrapperobj.meetingCount = -1;
            meetingRequestList = Database.query(sql);
            requestWrapperobj.MeetingRequestList = meetingRequestList;
        }
      
        return requestWrapperobj;
    }

    // Get Meeting Request Name
    /**
     * @description getmeetingname
     * @param reqId
     * @return meetreq
     * @return null
     */
    @AuraEnabled
    public static Meeting_Request_vod__c getmeetingname(String reqId){
        try {
            Meeting_Request_vod__c meetreq = [SELECT Id, Name, MSD_CORE_Status__c,MSD_CORE_Resource__r.MSD_CORE_Content_Type__c, MSD_CORE_Resource__r.Name, MSD_CORE_Resource__r.MSD_CORE_Resource_Title__c, MSD_CORE_Product_Payor__r.Name,MSD_CORE_Product_Payor__r.MSD_CORE_Remove_Title_Description__c FROM Meeting_Request_vod__c WHERE Id =: reqId LIMIT 1];
            // if (meetreq != null) {
            //     return meetreq.Name;
            // }else {
            //     return null;
            // }
            return meetreq;

        } catch (Exception e) {
            System.debug(LoggingLevel.WARN,e.getLineNumber());
            System.debug(LoggingLevel.WARN,e.getMessage());
            return null;
        }
    }

    // For Update Meeting Request Status to Closed
     /**
     * @description updatestatus
     * @param reqId
     * @return String
     * @return null
     * @return null
     */
    // @AuraEnabled
    // public static string updatestatus(String reqId){
    //     try {
    //         Meeting_Request_vod__c meetreq = [SELECT Id, Name, MSD_CORE_Status__c FROM Meeting_Request_vod__c WHERE Id =: reqId LIMIT 1];

    //         if (meetreq != null) {
    //             meetreq.MSD_CORE_Status__c = 'Closed';
    //             meetreq.MSD_CORE_Request_Resolution__c = 'Request cancelled';
    //             meetreq.RecordTypeId = Schema.SObjectType.Meeting_Request_vod__c.getRecordTypeInfosByName().get('Cancelled').getRecordTypeId();
    //             update meetreq;
    //             return 'Success';
    //         }else {
    //             return null;
    //         }

    //     } catch (Exception e) {
    //         System.debug(LoggingLevel.WARN,e.getLineNumber());
    //         System.debug(LoggingLevel.WARN,e.getMessage());
    //         return null;
    //     }
    // }
    
    // @AuraEnabled
    // public static String updatestatus(String reqId) {
    //     try {
    //         // Query parent and related child meeting times (sorted ascending)
    //         Meeting_Request_vod__c meetreq = [
    //             SELECT Id, Name, MSD_CORE_Status__c, MSD_CORE_Request_Resolution__c, Start_DateTime_vod__c, RecordTypeId,
    //                 (SELECT MSD_CORE_Meeting_Date__c, MSD_CORE_Time_Slot__c
    //                 FROM Meeting_Times__r
    //                 WHERE MSD_CORE_Meeting_Date__c != null AND MSD_CORE_Time_Slot__c != null
    //                 ORDER BY MSD_CORE_Meeting_Date__c ASC
    //                 LIMIT 1)
    //             FROM Meeting_Request_vod__c
    //             WHERE Id = :reqId
    //             LIMIT 1
    //         ];

    //         if (meetreq != null) {
    //             // Get first child date+time
    //             if (!meetreq.Meeting_Times__r.isEmpty()) {
    //                 MSD_CORE_Meeting_Time__c mt = meetreq.Meeting_Times__r[0];
    //                 try {
    //                     Time t = parseTime(mt.MSD_CORE_Time_Slot__c);
    //                     DateTime dt = DateTime.newInstance(mt.MSD_CORE_Meeting_Date__c, t);
    //                     meetreq.Start_DateTime_vod__c = dt;
    //                 } catch (Exception e) {
    //                     System.debug('Time parsing failed: ' + e.getMessage());
    //                 }
    //             }

    //             // Update parent status & resolution
    //             meetreq.MSD_CORE_Status__c = 'Closed';
    //             meetreq.MSD_CORE_Request_Resolution__c = 'Request cancelled';
    //             meetreq.RecordTypeId = Schema.SObjectType.Meeting_Request_vod__c
    //                 .getRecordTypeInfosByName().get('Cancelled').getRecordTypeId();

    //             update meetreq;
    //             return 'Success';
    //         } else {
    //             return null;
    //         }

    //     } catch (Exception e) {
    //         System.debug(LoggingLevel.WARN, e.getLineNumber());
    //         System.debug(LoggingLevel.WARN, e.getMessage());
    //         return null;
    //     }
    // }

    @AuraEnabled
    public static String updatestatus(String reqId) {
        try {
            // Query parent and related child meeting times
            Meeting_Request_vod__c meetreq = [
                SELECT Id, Name, MSD_CORE_Status__c, MSD_CORE_Request_Resolution__c, Start_DateTime_vod__c, RecordTypeId,
                    (SELECT MSD_CORE_Meeting_Date__c, MSD_CORE_Time_Slot__c
                    FROM Meeting_Times__r
                    WHERE MSD_CORE_Meeting_Date__c != null AND MSD_CORE_Time_Slot__c != null
                    ORDER BY MSD_CORE_Meeting_Date__c ASC
                    LIMIT 1)
                FROM Meeting_Request_vod__c
                WHERE Id = :reqId
                LIMIT 1
            ];

            if (meetreq != null) {
                // Only set Start_DateTime_vod__c if it's currently blank
                if (meetreq.Start_DateTime_vod__c == null && !meetreq.Meeting_Times__r.isEmpty()) {
                    MSD_CORE_Meeting_Time__c mt = meetreq.Meeting_Times__r[0];
                    try {
                        Time t = parseTime(mt.MSD_CORE_Time_Slot__c);
                        DateTime dt = DateTime.newInstance(mt.MSD_CORE_Meeting_Date__c, t);
                        meetreq.Start_DateTime_vod__c = dt;
                    } catch (Exception e) {
                        System.debug('Time parsing failed: ' + e.getMessage());
                    }
                }

                // Update status fields
                meetreq.MSD_CORE_Status__c = 'Closed';
                meetreq.MSD_CORE_Request_Resolution__c = 'Request cancelled';
                meetreq.RecordTypeId = Schema.SObjectType.Meeting_Request_vod__c
                    .getRecordTypeInfosByName().get('Cancelled').getRecordTypeId();

                update meetreq;
                return 'Success';
            } else {
                return null;
            }

        } catch (Exception e) {
            System.debug(LoggingLevel.WARN, e.getLineNumber());
            System.debug(LoggingLevel.WARN, e.getMessage());
            return null;
        }
    }


    @InvocableMethod(label='Get Earliest Start DateTime from MSD_CORE_Meeting_Time__c')
    public static List<OutputWrapper> getStartDateTime(List<InputWrapper> inputs) {
        List<OutputWrapper> results = new List<OutputWrapper>();

        for (InputWrapper input : inputs) {
            DateTime resultDateTime = null;

            // Query the parent and child records using correct child relationship: Meeting_Times__r
            List<Meeting_Request_vod__c> parentWithChildren = [
                SELECT Id,
                    (SELECT MSD_CORE_Meeting_Date__c, MSD_CORE_Time_Slot__c
                     FROM Meeting_Times__r
                     WHERE MSD_CORE_Meeting_Date__c != null AND MSD_CORE_Time_Slot__c != null
                     ORDER BY MSD_CORE_Meeting_Date__c ASC
                     LIMIT 1)
                FROM Meeting_Request_vod__c
                WHERE Id = :input.meetingRequestId
                LIMIT 1
            ];

            if (!parentWithChildren.isEmpty()) {
                List<MSD_CORE_Meeting_Time__c> children = parentWithChildren[0].Meeting_Times__r;
                if (!children.isEmpty()) {
                    MSD_CORE_Meeting_Time__c mt = children[0];
                    try {
                        Time t = parseTime(mt.MSD_CORE_Time_Slot__c);
                        resultDateTime = DateTime.newInstance(mt.MSD_CORE_Meeting_Date__c, t);
                    } catch (Exception e) {
                        // Log or handle parsing error
                        System.debug('Error parsing time: ' + e.getMessage());
                    }
                }
            }

            OutputWrapper out = new OutputWrapper();
            out.startDateTime = resultDateTime;
            results.add(out);
        }

        return results;
    }

    // Helper method to parse time strings like "9:30 AM"
    // private static Time parseTime(String timeStr) {
    //     if (String.isBlank(timeStr)) return null;

    //     timeStr = timeStr.trim().toUpperCase(); // Normalize to "9:30 AM"

    //     Boolean isPM = timeStr.contains('PM');
    //     timeStr = timeStr.replace('AM', '').replace('PM', '').trim();

    //     List<String> parts = timeStr.split(':');
    //     Integer hour = Integer.valueOf(parts[0]);
    //     Integer minute = Integer.valueOf(parts[1]);

    //     if (isPM && hour < 12) hour += 12;
    //     if (!isPM && hour == 12) hour = 0;

    //     return Time.newInstance(hour, minute, 0, 0);
    // }

    private static Time parseTime(String timeStr) {
        if (String.isBlank(timeStr)) return null;
        timeStr = timeStr.trim().toUpperCase();
        Boolean isPM = timeStr.contains('PM');
        timeStr = timeStr.replace('AM', '').replace('PM', '').trim();

        List<String> parts = timeStr.split(':');
        Integer hour = Integer.valueOf(parts[0]);
        Integer minute = Integer.valueOf(parts[1]);

        if (isPM && hour < 12) hour += 12;
        if (!isPM && hour == 12) hour = 0;

        return Time.newInstance(hour, minute, 0, 0);
    }


    /**
     * @description RequestWrapper
     */
    public class RequestWrapper {
        @AuraEnabled public List<Meeting_Request_vod__c> MeetingRequestList;
        @AuraEnabled public Integer meetingCount;
    }
    
    public class InputWrapper {
        @InvocableVariable(required=true)
        public Id meetingRequestId;
    }

    public class OutputWrapper {
        @InvocableVariable
        public DateTime startDateTime;
    }
}