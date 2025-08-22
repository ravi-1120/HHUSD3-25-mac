public class MSD_CORE_PQC_ScriptSelector {
    /**
     * Returns all matching Script Key records for a given Product Type and dynamic question responses.
     *
     * @param productType The product type to match
     * @param responses   Map of question keys ("Q1", "Q2", etc.) to their answers ("Yes", "No", "Any")
     * @return List of MSD_CORE_PQC_Script_Keys__c records that match
     */
  /*   public static List<MSD_CORE_PQC_Script_Keys__c> getMatchingScripts(String productType, Map<String, String> responses) {

       System.debug('Recieved Product Type 11  ' + productType);
        System.debug('Recieved Responses 12  ' + responses);
          
        // Fetch rules for Product Type or global fallback
        List<MSD_CORE_PQC_Script_Keys__c> rules =  [SELECT Id, MSD_CORE_PQC_Product_Type__c, MSD_CORE_PQC_Response_Key__c, 
                                                    MSD_CORE_PQC_Script_Template__c, MSD_CORE_PQC_Priority__c
                                                    FROM MSD_CORE_PQC_Script_Keys__c
                                                    WHERE (MSD_CORE_PQC_Product_Type__c = :productType 
                                                    OR MSD_CORE_PQC_Product_Type__c = 'Any')
                                                    AND MSD_CORE_PQC_Is_Active__c = true
                                                    ORDER BY MSD_CORE_PQC_Priority__c ASC];

        System.debug('Recieved Rules 25  ' + rules);
        
        List<MSD_CORE_PQC_Script_Keys__c> matchedScripts = new List<MSD_CORE_PQC_Script_Keys__c>();
        List<MSD_CORE_PQC_Script_Keys__c> universalRules = new List<MSD_CORE_PQC_Script_Keys__c>();
        List<MSD_CORE_PQC_Script_Keys__c> conditionalRules = new List<MSD_CORE_PQC_Script_Keys__c>();

        System.debug('Recieved matchedScripts 25  ' + matchedScripts);
        System.debug('Recieved universalRules 25  ' + universalRules);
        System.debug('Recieved conditionalRules 25  ' + conditionalRules);

        
        // Separate Universal (all Yes/No) vs Conditional (with Any)
        for (MSD_CORE_PQC_Script_Keys__c rule : rules) {
            if (isFullYesNoRule(rule.MSD_CORE_PQC_Response_Key__c)) {
                universalRules.add(rule);
            } else {
                conditionalRules.add(rule);
            }
        }
        
        // Step 1: Universal rules (must match ALL questions exactly)
        for (MSD_CORE_PQC_Script_Keys__c rule : universalRules) {
            if (matchesExactAll(rule.MSD_CORE_PQC_Response_Key__c, responses)) {
                matchedScripts.add(rule);
            }
        }
        
        // Step 2: Conditional rules (only match Yes/No, skip Any)

        for (MSD_CORE_PQC_Script_Keys__c rule : conditionalRules) {
            if (matchesConditional(rule.MSD_CORE_PQC_Response_Key__c, responses)) {
                matchedScripts.add(rule);
            }
        }
        
        return matchedScripts;
    }
    
    // Check if the rule only contains Yes/No (no Any)
    private static Boolean isFullYesNoRule(String responseKey) {
        for (String part : responseKey.split(';')) {
            String val = part.split(':')[1].trim();
            if (val.equalsIgnoreCase('Any')) {
                return false;
            }
        }
        return true;
    }
    
    // Universal rule: must match all questions exactly
    private static Boolean matchesExactAll(String responseKey, Map<String, String> responses) {
        Map<String, String> keyMap = parseKey(responseKey);
        for (String qKey : keyMap.keySet()) {
            if (responses.containsKey(qKey) && keyMap.get(qKey) != responses.get(qKey)) {
                return false;
            }
        }
        return true;
    }
    
    // Conditional rule: match only Yes/No, skip Any
    private static Boolean matchesConditional(String responseKey, Map<String, String> responses) {
        Map<String, String> keyMap = parseKey(responseKey);
        for (String qKey : keyMap.keySet()) {
            String expected = keyMap.get(qKey);
            String actual = responses.get(qKey);
            if (!expected.equalsIgnoreCase('Any') && expected != actual) {
                return false;
            }
        }
        return true;
    }
    
    // Parse the "Q1:Yes;Q2:Any;..." string into a Map
    private static Map<String, String> parseKey(String responseKey) {
        Map<String, String> keyMap = new Map<String, String>();
        for (String part : responseKey.split(';')) {
            List<String> kv = part.split(':');
            if (kv.size() == 2) keyMap.put(kv[0].trim(), kv[1].trim());
        }
        return keyMap;
    } */



    // commented the old code and updating the code 

    public static List<MSD_CORE_PQC_Script_Keys__c> getMatchingScripts(String productType, Map<String, String> responses) {

       System.debug('Recieved Product Type 11  ' + productType);
        System.debug('Recieved Responses 12  ' + responses);
         
        // Fetch rules for Product Type or global fallback
        List<MSD_CORE_PQC_Script_Keys__c> rules =  [SELECT Id, MSD_CORE_PQC_Product_Type__c, MSD_CORE_PQC_Response_Key__c, 
                                                    MSD_CORE_PQC_Script_Template__c, MSD_CORE_PQC_Priority__c
                                                    FROM MSD_CORE_PQC_Script_Keys__c
                                                    WHERE (MSD_CORE_PQC_Product_Type__c = :productType 
                                                    OR MSD_CORE_PQC_Product_Type__c = 'Any')
                                                    AND MSD_CORE_PQC_Is_Active__c = true 
                                                    ORDER BY MSD_CORE_PQC_Priority__c ASC];

        System.debug('Recieved Rules 25  ' + rules);
        
        List<MSD_CORE_PQC_Script_Keys__c> matchedScripts = new List<MSD_CORE_PQC_Script_Keys__c>();
        List<MSD_CORE_PQC_Script_Keys__c> universalRules = new List<MSD_CORE_PQC_Script_Keys__c>();
        List<MSD_CORE_PQC_Script_Keys__c> conditionalRules = new List<MSD_CORE_PQC_Script_Keys__c>();

        System.debug('Recieved matchedScripts 25  ' + matchedScripts);
        System.debug('Recieved universalRules 25  ' + universalRules);
        System.debug('Recieved conditionalRules 25  ' + conditionalRules);

        
        // Separate Universal (all Yes/No) vs Conditional (with Any)
        for (MSD_CORE_PQC_Script_Keys__c rule : rules) {
            if (isFullYesNoRule(rule.MSD_CORE_PQC_Response_Key__c)) {
                universalRules.add(rule);
            } else {
                conditionalRules.add(rule);
            }
        }
        
        // Step 1: Universal rules (must match ALL questions exactly)
        for (MSD_CORE_PQC_Script_Keys__c rule : universalRules) {
            if (matchesExactAll(rule.MSD_CORE_PQC_Response_Key__c, responses)) {
                matchedScripts.add(rule);
            }
        }
        
        // Check if responses are all the same (all Yes or all No)
        Boolean allResponsesSame = areAllResponsesSame(responses);

        // Step 2: Conditional rules (only match Yes/No, skip Any)
        // BUT: If we found universal matches AND all responses are the same, skip conditional rules
        if (!(matchedScripts.size() > 0 && allResponsesSame)) {
            for (MSD_CORE_PQC_Script_Keys__c rule : conditionalRules) {
                if (matchesConditional(rule.MSD_CORE_PQC_Response_Key__c, responses)) {
                    matchedScripts.add(rule);
                }
            }
        }    
        return matchedScripts;
    }

    // Check if all responses in the map have the same value (all Yes or all No)
    private static Boolean areAllResponsesSame(Map<String, String> responses) {
        if (responses.isEmpty()) return false;
        
        String firstValue = null;
        for (String value : responses.values()) {
            if (firstValue == null) {
                firstValue = value;
            } else if (!firstValue.equals(value)) {
                return false;
            }
        }
        return true;
    }
    
    // Check if the rule only contains Yes/No (no Any)
    private static Boolean isFullYesNoRule(String responseKey) {
        for (String part : responseKey.split(';')) {
            String val = part.split(':')[1].trim();
            if (val.equalsIgnoreCase('Any')) {
                return false;
            }
        }
        return true;
    }
    
    // Universal rule: must match all questions exactly
    private static Boolean matchesExactAll(String responseKey, Map<String, String> responses) {
        Map<String, String> keyMap = parseKey(responseKey);
        for (String qKey : keyMap.keySet()) {
            if (responses.containsKey(qKey) && !keyMap.get(qKey).equals(responses.get(qKey))) {
                return false;
            }
        }
        return true;
    }
    
    // Conditional rule: match only Yes/No, skip Any
    private static Boolean matchesConditional(String responseKey, Map<String, String> responses) {
        Map<String, String> keyMap = parseKey(responseKey);
        for (String qKey : keyMap.keySet()) {
            String expected = keyMap.get(qKey);
            String actual = responses.get(qKey);
            if (!expected.equalsIgnoreCase('Any') && !expected.equals(actual)) {
                return false;
            }
        }
        return true;
    }
    
    // Parse the "Q1:Yes;Q2:Any;..." string into a Map
    private static Map<String, String> parseKey(String responseKey) {
        Map<String, String> keyMap = new Map<String, String>();
        for (String part : responseKey.split(';')) {
            List<String> kv = part.split(':');
            if (kv.size() == 2) keyMap.put(kv[0].trim(), kv[1].trim());
        }
        return keyMap;
    }
}