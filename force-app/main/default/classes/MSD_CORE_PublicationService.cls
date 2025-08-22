/**
* @File Name      : MSD_CORE_PublicationService.cls
* @Description    : Publication search + dropdown helpers
* @Author         : Ramanareddy T
* @Last Modified  : 13-August-2025
*/
public without sharing class MSD_CORE_PublicationService {

    /*──────────────────────────────────────────────
     * 1)  getPublications method   (server-side paging)
     *──────────────────────────────────────────────*/
    @AuraEnabled(cacheable=true)
	public static List<MSD_CORE_Publications__c> getPublications(
			String  therapeuticArea,
			String  sortBy,
			String  focusCsv,
			Integer pageSize,
			Integer offset) {
            System.debug('sortBy: ' + sortBy);

		String soql =
			'SELECT Id, Name, MSD_CORE_Publication_Title__c, MSD_CORE_Source__c,'+
			'       MSD_CORE_Publication_Date__c, MSD_CORE_Publication_DOI_URL__c, MSD_CORE_Full_Publication_DOI_URL__c, '+
			'       MSD_CORE_Medical_Therapeutic_Area__r.Name,'+
			'       MSD_CORE_Medical_Therapeutic_Area__r.MSD_CORE_Text_color__c,'+
			'       MSD_CORE_Medical_Therapeutic_Area__r.MSD_CORE_BG_color__c,'+
			'       MSD_CORE_Therapeutic_Area__c,'+
			'       MSD_CORE_Area_Of_Foucs__c,'+
			'       MSD_CORE_Authors__c '+
			'FROM   MSD_CORE_Publications__c '+
			'WHERE  MSD_CORE_Publication_Date__c >= LAST_N_MONTHS:24 '+
			'AND    MSD_CORE_Publish_To_Portal__c = TRUE ';

		if (!String.isBlank(therapeuticArea)) {
			soql += 'AND MSD_CORE_Therapeutic_Area__c = :therapeuticArea ';
		}
		
        if (!String.isBlank(focusCsv)) {
            List<String> focuses = new List<String>();
            for (String f : focusCsv.split(',')) {
                if (!String.isBlank(f)) {
                    focuses.add(f.trim());
                }
            }
            if (!focuses.isEmpty()) {
                soql += 'AND MSD_CORE_Area_Of_Foucs__c IN :focuses ';
            }
        }

        // Sorting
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

    /*──────────────────────────────────────────────
     * 2)  Dropdown helpers (unchanged)
     *──────────────────────────────────────────────*/

    public class OptionWrapper {
		@AuraEnabled public String value;
		@AuraEnabled public String label;
		@AuraEnabled public Integer count;

		public OptionWrapper(String v, Integer c, String fallback) {
			value = String.isBlank(v) ? fallback : v;
			label = value + ' (' + c + ')';
			count = c;
		}
	}

    @AuraEnabled(cacheable=true)
    public static List<OptionWrapper> getTherapeuticAreas() {
        // Step 1: Get all picklist values from MSD_CORE_Therapeutic_Area__c
        List<String> allValues = new List<String>();
        Schema.DescribeFieldResult fieldResult = MSD_CORE_Publications__c.MSD_CORE_Therapeutic_Area__c.getDescribe();
        for (Schema.PicklistEntry entry : fieldResult.getPicklistValues()) {
            allValues.add(entry.getValue());
        }

        // Step 2: Count publications by picklist value
        Map<String, Integer> areaToCount = new Map<String, Integer>();
        for (AggregateResult ar : [
            SELECT MSD_CORE_Therapeutic_Area__c area, COUNT(Id) cnt
            FROM MSD_CORE_Publications__c
            WHERE  MSD_CORE_Publication_Date__c >= LAST_N_MONTHS:24 AND MSD_CORE_Publish_To_Portal__c = TRUE
            GROUP BY MSD_CORE_Therapeutic_Area__c
        ]) {
            String area = (String)ar.get('area');
            Integer cnt = (Integer)ar.get('cnt');
            areaToCount.put(area, cnt);
        }

        // Step 3: Merge both lists
        List<OptionWrapper> results = new List<OptionWrapper>();
        for (String value : allValues) {
            Integer count = areaToCount.containsKey(value) ? areaToCount.get(value) : 0;
            results.add(new OptionWrapper(value, count, value));
        }

        return results;
    }


    @AuraEnabled(cacheable=true)
    public static List<OptionWrapper> getAreasOfFocus(String therapeuticArea) {
        List<OptionWrapper> opts = new List<OptionWrapper>();
        if (String.isBlank(therapeuticArea)) return opts;

        for (AggregateResult ar : [
            SELECT MSD_CORE_Area_Of_Foucs__c focus, COUNT(Id) cnt
            FROM   MSD_CORE_Publications__c
            WHERE  MSD_CORE_Publication_Date__c >= LAST_N_MONTHS:24 AND MSD_CORE_Publish_To_Portal__c = TRUE
            AND    MSD_CORE_Therapeutic_Area__c  = :therapeuticArea
            AND    MSD_CORE_Area_Of_Foucs__c     != null 
            GROUP  BY MSD_CORE_Area_Of_Foucs__c
            ORDER  BY MSD_CORE_Area_Of_Foucs__c
        ]) {
            String focus = (String)ar.get('focus');
            Integer count = (Integer)ar.get('cnt');

            opts.add(new OptionWrapper(focus, count, focus));
        }

        return opts;
    }

    /*──────────────────────────────────────────────
     * 3)  DTO returned to LWC
     *──────────────────────────────────────────────*/
    public class PublicationPage {
        @AuraEnabled public List<MSD_CORE_Publications__c> publications;
        @AuraEnabled public Integer totalCount;
    }
}