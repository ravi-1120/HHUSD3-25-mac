public without sharing class MSD_CORE_MHEEProductList {   
    @AuraEnabled(cacheable=true)
    public static List<MSD_CORE_Product__c> getProductList() {        
        List<MSD_CORE_Product__c> productList = [SELECT Id, Product_Code__c, Product_Name__c, Generic_Name__c FROM MSD_CORE_Product__c];
        return productList;
    }
    @AuraEnabled
    public static List<productFormContainer> getProductFormDetails(String productId){
        List < productFormContainer > pfContainerList = new List < productFormContainer > ();
        try{
            String productUse = 'MI Search;ALL';
            String query = 'SELECT Id, Active__c, Name, ProductForms__c, MSD_CORE_Dosage__c, Fact_Sheet_URL__c, PC_Fact_Sheet_URL__c, Babies_and_Toddlers_Instructions_URL__c,'+
            'Calculator_Not_Supported_Ranges__c, FDA_EUA_URL__c, Instructions_for_Use_URL__c, Medication_guide_URL__c, MSD_CORE_Fields_to_Display__c,'+
            'Patient_Pharmacist_information_URL__c, Patient_Product_Information_URL__c, Pharmacist_Information_URL__c, Prescribing_Information_URL__c,'+
            'Product_Form_Usage__c, Region__c, Toddlers_and_Children_Caregivers_HCP_URL__c, MSD_CORE_Product__c, MSD_CORE_Product__r.Product_Code__c,'+
            'MSD_CORE_Product__r.Product_Name__c, MSD_CORE_Product__r.Emergency_Use_Authorization__c, MSD_CORE_Product__r.Generic_Name__c FROM MSD_CORE_Product_Form__c '+
            'WHERE MSD_CORE_Product__c =: productId AND Active__c = true';

            if(productUse != ''){
                if(productUse.contains(';')){
                    query += ' AND Product_Form_Usage__c INCLUDES ( ';
                    for(String proUse: productUse.split(';')){
                        query += '\''+proUse+'\' , ';
                    }
                    query = query.removeEnd(' , ');
                    query += ' ) ';
                }else{
                    query += ' AND Product_Form_Usage__c INCLUDES (\''+productUse+'\')';
                }
            }
            System.debug('query-->'+query);
            List<MSD_CORE_Product_Form__c> queryResult = Database.query(query);
            System.debug('queryResult-->'+queryResult);
            for (MSD_CORE_Product_Form__c proForm: queryResult) {
                productFormContainer pfcontainer = new productFormContainer();
                List < productForm > porductForms = new List < productForm > ();

                if (proForm.Prescribing_Information_URL__c != null) {
                    productForm pf = new productForm();
                    pf.displayName = Label.MSD_CORE_DisplayNameOfPI;
                    pf.productFormURL = proForm.Prescribing_Information_URL__c;
                    porductForms.add(pf);
                }
                if (proForm.Patient_Pharmacist_information_URL__c != null) {
                    productForm pf = new productForm();
                    pf.displayName = Label.MSD_CORE_DisplayNameOfPatientPharmacist;
                    pf.productFormURL = proForm.Patient_Pharmacist_information_URL__c;
                    porductForms.add(pf);
                }
                if (proForm.Patient_Product_Information_URL__c != null) {
                    productForm pf = new productForm();
                    pf.displayName = Label.MSD_CORE_DisplayNameOfPatientProductInfo;
                    pf.productFormURL = proForm.Patient_Product_Information_URL__c;
                    porductForms.add(pf);
                }
                if (proForm.Babies_and_Toddlers_Instructions_URL__c != null) {
                    productForm pf = new productForm();
                    pf.displayName = Label.MSD_CORE_DisplayNameOfBabiesAndToddlers;
                    pf.productFormURL = proForm.Babies_and_Toddlers_Instructions_URL__c;
                    porductForms.add(pf);
                }
                if (proForm.Medication_guide_URL__c != null) {
                    productForm pf = new productForm();
                    pf.displayName = Label.MSD_CORE_DisplayNameOfMedicationGuide;
                    pf.productFormURL = proForm.Medication_guide_URL__c;
                    porductForms.add(pf);
                }
                if (proForm.Instructions_for_Use_URL__c != null) {
                    productForm pf = new productForm();
                    pf.displayName = Label.MSD_CORE_DisplayNameOfInstructions;
                    pf.productFormURL = proForm.Instructions_for_Use_URL__c;
                    porductForms.add(pf);
                }
                if (proForm.Pharmacist_Information_URL__c != null) {
                    productForm pf = new productForm();
                    pf.displayName = Label.MSD_CORE_DisplayNameOfPharmacistInfo;
                    pf.productFormURL = proForm.Pharmacist_Information_URL__c;
                    porductForms.add(pf);
                }
                if (proForm.FDA_EUA_URL__c != null){
                    productForm pf = new productForm();
                    pf.displayName = Label.MSD_CORE_DisplayNameOfFDA;
                    pf.productFormURL = proForm.FDA_EUA_URL__c;
                    porductForms.add(pf);
                }
                if (proForm.Fact_Sheet_URL__c != null) {
                    productForm pf = new productForm();
                    pf.displayName = Label.MSD_CORE_DisplayNameOfFact;
                    pf.productFormURL = proForm.Fact_Sheet_URL__c;
                    porductForms.add(pf);
                }
                if (proForm.PC_Fact_Sheet_URL__c != null){
                    productForm pf = new productForm();
                    pf.displayName = Label.MSD_CORE_DisplayNameOfPCFact;
                    pf.productFormURL = proForm.PC_Fact_Sheet_URL__c;
                    porductForms.add(pf);
                }
                if(proForm.Toddlers_and_Children_Caregivers_HCP_URL__c != null){
                    productForm pf = new productForm();
                    pf.displayName = Label.MSD_CORE_DisplayNameOfToddlersAndChildren;
                    pf.productFormURL = proForm.Toddlers_and_Children_Caregivers_HCP_URL__c;
                    porductForms.add(pf);
                }
                pfcontainer.productFormName = proForm.ProductForms__c;

                if (proForm.MSD_CORE_Product__r.Emergency_Use_Authorization__c) {
                    pfcontainer.productDisplayName = proForm.MSD_CORE_Product__r.Product_Name__c + ' ' +(proForm.MSD_CORE_Product__r.Generic_Name__c!=null?proForm.MSD_CORE_Product__r.Generic_Name__c:'');
                    pfContainer.productName = '';
                } else {
                    if (proForm.ProductForms__c == 'NA' || queryResult.size()==1) {
                        pfcontainer.productDisplayName = proForm.MSD_CORE_Product__r.Product_Name__c + ' ' +(proForm.MSD_CORE_Product__r.Generic_Name__c!=null?proForm.MSD_CORE_Product__r.Generic_Name__c:'');
                    } else {
                        pfcontainer.productDisplayName = proForm.MSD_CORE_Product__r.Product_Name__c + ' ' + (proForm.MSD_CORE_Product__r.Generic_Name__c!=null?proForm.MSD_CORE_Product__r.Generic_Name__c:'') + ' ' + proForm.ProductForms__c;
                    }
                    pfContainer.productName = proForm.MSD_CORE_Product__r.Product_Name__c;
                }
                System.debug('displayName:-' + pfContainer.productDisplayName);
                pfcontainer.proForm = porductForms;
                pfcontainer.productFormId = proForm.Id;
                pfcontainer.isEmergencyProduct = proForm.MSD_CORE_Product__r.Emergency_Use_Authorization__c;
                pfContainer.ProductCode = proForm.MSD_CORE_Product__r.Product_Code__c;
                pfContainer.productGenericName = proForm.MSD_CORE_Product__r.Generic_Name__c;
                // pfContainer.mappingProductCodes = proForm.MSD_CORE_Product__r.Mapping_Product_Codes__c;
                pfContainerList.add(pfContainer);
            }
            System.debug('pfContainerList-->' + pfContainerList);
        }catch(Exception ex){
            System.debug(ex.getStackTraceString());
        }
        return pfContainerList;
    }

    public class productForm {
        @AuraEnabled
        public String displayName;
        // String productDisplayName;
        @AuraEnabled
        public String productFormURL;
    }
    public class productFormContainer {
        @AuraEnabled
        public List < productForm > proForm;
        @AuraEnabled
        public String ProductCode;
        @AuraEnabled
        public String productFormName;
        @AuraEnabled
        public String productName;
        @AuraEnabled
        public String productGenericName;
        @AuraEnabled
        public String productDisplayName;
        @AuraEnabled
        public String productFormId;
        @AuraEnabled
        public String mappingProductCodes;
        @AuraEnabled
        public boolean isEmergencyProduct;
    }
}