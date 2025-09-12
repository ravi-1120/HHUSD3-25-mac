/*
   KRB 25R1.0 1/2025 - To support the Veeva GAS Location Search. Users need to have the 
						ability to search on full State Name in the Location Field and as a 
						Custom Filter. This Trigger populates this State Full Name field for 
 						new inserts and State field updates. 
*/
trigger MSD_CORE_PopulateStateName on Address_vod__c (before insert, before update) {
 
   //Create Map of State Abbreviations to State Full Names
   Map<String, String> stateToValueMap = new Map<String, String>{ 
        
			'AL' =>	'Alabama',
			'AK' =>	'Alaska',
			'AS' =>	'American Samoa',
			'AZ' =>	'Arizona',
			'AR' =>	'Arkansas',
			'CA' =>	'California',
			'CO' =>	'Colorado',
			'CT' =>	'Connecticut',
			'DE' =>	'Delaware',
			'DC' =>	'District of Columbia',
			'FL' =>	'Florida',
			'GA' =>	'Georgia',
			'GU' =>	'Guam',
			'HI' =>	'Hawaii',
			'ID' =>	'Idaho',
			'IL' =>	'Illinois',
			'IN' =>	'Indiana',
			'IA' =>	'Iowa',
			'KS' =>	'Kansas',
			'KY' =>	'Kentucky',
			'LA' =>	'Louisiana',
			'ME' =>	'Maine',
			'MD' =>	'Maryland',
			'MA' =>	'Massachusetts',
			'MI' =>	'Michigan',
			'MN' =>	'Minnesota',
			'MS' =>	'Mississippi',
			'MO' =>	'Missouri',
			'MT' =>	'Montana',
			'NE' =>	'Nebraska',
			'NV' =>	'Nevada',
			'NH' =>	'New Hampshire',
			'NJ' =>	'New Jersey',
			'NM' =>	'New Mexico',
			'NY' =>	'New York',
			'NC' =>	'North Carolina',
			'ND' =>	'North Dakota',
			'MP' =>	'Northern Mariana Islands',
			'OH' =>	'Ohio',
			'OK' =>	'Oklahoma',
            'OR' =>	'Oregon',
			'PA' =>	'Pennsylvania',
			'PR' =>	'Puerto Rico',
			'RI' =>	'Rhode Island',
			'SC' =>	'South Carolina',
			'SD' =>	'South Dakota',
			'TN' =>	'Tennessee',
			'TX' =>	'Texas',
			'VI' =>	'U.S. Virgin Islands',
			'UT' =>	'Utah',
			'VT' =>	'Vermont',
			'VA' =>	'Virginia',
			'WA' =>	'Washington',
			'WV' =>	'West Virginia',
			'WI' =>	'Wisconsin',
			'WY' =>	'Wyoming'
         };
    
    // Check if the trigger is running for an insert operation
    if (Trigger.isInsert) {

        for (Address_vod__c addr : Trigger.new) {

            if(!String.isBlank(addr.State_vod__c)){
                if(stateToValueMap.containsKey(addr.State_vod__c)){
                   addr.MSD_CORE_State_Nm__c = stateToValueMap.get(addr.State_vod__c); 
                   addr.MSD_CORE_StateNmPl__c = stateToValueMap.get(addr.State_vod__c);
                }else{
                   addr.MSD_CORE_State_Nm__c = '';
                   addr.MSD_CORE_StateNmPl__c = '';
                }
                
            }
        }
    }

    // Check if the trigger is running for an update operation
    if (Trigger.isUpdate) {
        for (Address_vod__c addr : Trigger.new) {
            // Get the old version of the record from Trigger.oldMap
            Address_vod__c oldAddr = Trigger.oldMap.get(addr.Id);

            // Check if the State_vod__c field has changed
            if (addr.State_vod__c != oldAddr.State_vod__c) {
                if(!String.isBlank(addr.State_vod__c)){
                   if(stateToValueMap.containsKey(addr.State_vod__c)){
                      addr.MSD_CORE_State_Nm__c = stateToValueMap.get(addr.State_vod__c); 
                      addr.MSD_CORE_StateNmPl__c = stateToValueMap.get(addr.State_vod__c); 
                   }else{
                      addr.MSD_CORE_State_Nm__c = '';
                      addr.MSD_CORE_StateNmPl__c = '';
                   }
                   
                }else{
                   addr.MSD_CORE_State_Nm__c = '';
                   addr.MSD_CORE_StateNmPl__c = '';
                }
            }
        }
    }
}