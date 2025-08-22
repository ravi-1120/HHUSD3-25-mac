@isTest
public class MSD_CORE_MHEEProductList_Test {
    @TestSetup
    static void setupTestData() {
        // Create sample products
        List<MSD_CORE_Product__c> products = new List<MSD_CORE_Product__c>{
            new MSD_CORE_Product__c(
                Product_Code__c = 'MIS',
                Product_Name__c = 'Product 1',
                Generic_Name__c = 'Generic 1',
                ApplicationUsage__c = 'MIR;MI Search',
                Portal_Country__c = 'US',
                Emergency_Use_Authorization__c = false
            ),
            new MSD_CORE_Product__c(
                Product_Code__c = 'EUA',
                Product_Name__c = 'Product 2',
                Generic_Name__c = 'Generic 2',
                ApplicationUsage__c = 'MIR;MI Search',
                Portal_Country__c = 'US',
                Emergency_Use_Authorization__c = true
            )
        };
        insert products;

        // Create sample product forms with all possible URL fields populated
        List<MSD_CORE_Product_Form__c> productForms = new List<MSD_CORE_Product_Form__c>{
            new MSD_CORE_Product_Form__c(
                MSD_CORE_Product__c = products[0].Id,
                Active__c = true,
                ProductForms__c = 'Capsules',
                Product_Form_Usage__c = 'MI Search;ALL',
                Prescribing_Information_URL__c = 'https://example.com/pi.pdf',
                Patient_Pharmacist_information_URL__c = 'https://example.com/ppi.pdf',
                Patient_Product_Information_URL__c = 'https://example.com/product.pdf',
                Babies_and_Toddlers_Instructions_URL__c = 'https://example.com/babies.pdf',
                Medication_guide_URL__c = 'https://example.com/guide.pdf',
                Instructions_for_Use_URL__c = 'https://example.com/instructions.pdf',
                Pharmacist_Information_URL__c = 'https://example.com/pharmacist.pdf',
                FDA_EUA_URL__c = 'https://example.com/fda.pdf',
                Fact_Sheet_URL__c = 'https://example.com/fact.pdf',
                PC_Fact_Sheet_URL__c = 'https://example.com/pcfact.pdf',
                Toddlers_and_Children_Caregivers_HCP_URL__c = 'https://example.com/children.pdf'
            ),
            new MSD_CORE_Product_Form__c(
                MSD_CORE_Product__c = products[1].Id,
                Active__c = true,
                ProductForms__c = 'NA',
                Product_Form_Usage__c = 'MI Search;ALL',
                Prescribing_Information_URL__c = 'https://example.com/pi2.pdf'
            )
        };
        insert productForms;
    }

    @IsTest
    static void testGetProductList() {
        Test.startTest();
        List<MSD_CORE_Product__c> productList = MSD_CORE_MHEEProductList.getProductList();
        Test.stopTest();

        System.assertEquals(2, productList.size(), 'Should return both test products');
        System.assertEquals('Product 1', productList[0].Product_Name__c);
    }

    @IsTest
    static void testGetProductFormDetailsStandardProduct() {
        MSD_CORE_Product__c standardProduct = [SELECT Id FROM MSD_CORE_Product__c WHERE Product_Code__c = 'MIS' LIMIT 1];
        
        Test.startTest();
        List<MSD_CORE_MHEEProductList.productFormContainer> pfContainerList = 
            MSD_CORE_MHEEProductList.getProductFormDetails(standardProduct.Id);
        Test.stopTest();

        // Verify all URL fields are processed
        System.assertEquals(1, pfContainerList.size(), 'Should return one container');
        System.assertEquals(11, pfContainerList[0].proForm.size(), 'Should have all 11 URL fields populated');
        System.assertEquals('Capsules', pfContainerList[0].productFormName);
        System.assertEquals(false, pfContainerList[0].isEmergencyProduct);
    }

    @IsTest
    static void testGetProductFormDetailsEUAProduct() {
        MSD_CORE_Product__c euaProduct = [SELECT Id FROM MSD_CORE_Product__c WHERE Product_Code__c = 'EUA' LIMIT 1];
        
        Test.startTest();
        List<MSD_CORE_MHEEProductList.productFormContainer> pfContainerList = 
            MSD_CORE_MHEEProductList.getProductFormDetails(euaProduct.Id);
        Test.stopTest();

        System.assertEquals(1, pfContainerList.size(), 'Should return one container');
        System.assertEquals(true, pfContainerList[0].isEmergencyProduct);
        System.assertEquals('Product 2 Generic 2', pfContainerList[0].productDisplayName);
    }

    @IsTest
    static void testGetProductFormDetailsInvalidId() {
        Test.startTest();
        List<MSD_CORE_MHEEProductList.productFormContainer> pfContainerList = 
            MSD_CORE_MHEEProductList.getProductFormDetails('InvalidId');
        Test.stopTest();

        System.assertEquals(0, pfContainerList.size(), 'Should return empty list for invalid ID');
    }
}