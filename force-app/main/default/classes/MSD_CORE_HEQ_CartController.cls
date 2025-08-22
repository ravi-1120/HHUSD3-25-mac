/**
* @File Name : MSD_CORE_HEQ_CartController.cls
* @Description : This class handles cart functionality, including adding resources to the cart and displaying cart data in the UI.
* @Author : Gopi Chintamaneni
* @Last Modified By :
* @Last Modified On : February 3, 2025
**/

public class MSD_CORE_HEQ_CartController {
    
    public static Map<String, String> mapOfDocIdAndCDLink = new Map<String, String>();
    
    @AuraEnabled
    public static String addOrUpdateCartRecords(List<Id> customerIds, List<Id> resourceIds, Boolean selfPrint, Boolean addmore, Integer quantity, String addressId) {
        try {
            if (resourceIds.isEmpty()) {
                throw new AuraHandledException('Resource IDs must be provided.');
            }
            Integer maxQtyResource = Integer.valueOf(System.label.MSD_CORE_HEQ_MAX_RESOURCE_ADD_TO_CART_QUANTITY);
            List<Id> accountIds = MSD_CORE_FBEAccountMappingHelper.getFBEAccountMapping(UserInfo.getUserId());
            MSD_CORE_HEQ_CustomerController.syncAddresses(accountIds);
            
            Id ownerId = UserInfo.getUserId();
            
            System.debug('customerIds>>>>>>>'+customerIds);

            // Fetch the AccountIds for the provided customerIds
            Map<Id, Id> customerAccountMap = new Map<Id, Id>();
            if (customerIds != null && !customerIds.isEmpty()) {
                List<User> customerRecords = [
                    SELECT Id, AccountId 
                    FROM User 
                    WHERE Id IN :customerIds
                ];
                for (User customer : customerRecords) {
                    customerAccountMap.put(customer.Id, customer.AccountId);
                }
            }
            
            // Fetch existing cart records
            List<MSD_CORE_HEQ_Cart__c> existingCartRecords = [
                SELECT Id, MSD_CORE_Cart_Owner__c, MSD_CORE_Customer__c, MSD_CORE_Account__c, MSD_CORE_Resource_Id__c, MSD_CORE_Quantity__c 
                FROM MSD_CORE_HEQ_Cart__c 
                WHERE MSD_CORE_Cart_Owner__c = :ownerId
                AND (MSD_CORE_Customer__c IN :customerIds OR MSD_CORE_Customer__c = null)
                AND MSD_CORE_Resource_Id__c IN :resourceIds
            ];
            
            Map<String, MSD_CORE_HEQ_Cart__c> existingCartMap = new Map<String, MSD_CORE_HEQ_Cart__c>();
            for (MSD_CORE_HEQ_Cart__c cart : existingCartRecords) {
                String key = cart.MSD_CORE_Cart_Owner__c + '-' + (cart.MSD_CORE_Customer__c == null ? cart.MSD_CORE_Account__c : cart.MSD_CORE_Customer__c) + '-' + cart.MSD_CORE_Resource_Id__c;
                existingCartMap.put(key, cart);
            }
            
            List<MSD_CORE_HEQ_Cart__c> cartRecordsToUpsert = new List<MSD_CORE_HEQ_Cart__c>();

            /* Unregistered flow*/
            List<Id> unRegIds = new List<Id>();
            List<Id> regIds = new List<Id>();
            for (Id id1 : customerIds) {
                if (accountIds.contains(id1)) {
                    unRegIds.add(id1);
                } else {
                    regIds.add(id1);
                }
            }
            
            // Helper method to get selected address
            Id selectedAddressId;
            
            // Handle selfPrint scenario
            if (selfPrint) {
                
                if(!addmore){
                    // Process customerIds
                    // if (customerIds != null && !customerIds.isEmpty()) {
                    //     for (Id customerId : customerIds) {
                    //         Id accountId = customerAccountMap.get(customerId);
                            
                    //         // Fetch primary or first available address for each customer based on AccountId
                    //         selectedAddressId = getSelectedAddressId(accountId);
                            
                    //         for (Id resourceId : resourceIds) {
                    //             String key = ownerId + '-' + customerId + '-' + resourceId;
                    //             MSD_CORE_HEQ_Cart__c existingCart = existingCartMap.get(key);
                                
                    //             Integer qtyToAdd = (quantity != null) ? quantity : 1;
                                
                    //             if (existingCart != null) {
                    //                 // Update the quantity if the cart item already exists
                    //                 existingCart.MSD_CORE_Quantity__c += qtyToAdd;
                    //                 cartRecordsToUpsert.add(existingCart);
                    //             } else {

                    //                 System.debug('HEQ Cart 93>>>>'+customerId);
                    //                 // Create a new cart record
                    //                 MSD_CORE_HEQ_Cart__c newCartRecord = new MSD_CORE_HEQ_Cart__c(
                    //                     MSD_CORE_Cart_Owner__c = ownerId,
                    //                     MSD_CORE_Customer__c = customerId,
                    //                     MSD_CORE_Resource_Id__c = resourceId,
                    //                     MSD_CORE_Quantity__c = qtyToAdd,
                    //                     MSD_CORE_Address__c = selectedAddressId
                    //                 );
                    //                 cartRecordsToUpsert.add(newCartRecord);
                    //             }
                    //         }
                    //     }
                    // }

                    // New Customer
                    if (regIds != null && !regIds.isEmpty()) {
                        System.debug('Register');
                        System.debug('Register'+regIds);
                        System.debug('Register'+regIds.size());
                        for (Id customerId : regIds) {
                            // Id accountId = customerAccountMap.get(customerId);
                            
                            // // Fetch primary or first available address for each customer based on AccountId
                            // selectedAddressId = getSelectedAddressId(accountId);
                            
                            if(addressId != null && addressId != '') {
                                selectedAddressId = addressId;
                            } else {
                                Id accountId = customerAccountMap.get(customerId);
                                selectedAddressId = getSelectedAddressId(accountId);
                            }

                            for (Id resourceId : resourceIds) {
                                String key = ownerId + '-' + customerId + '-' + resourceId;
                                MSD_CORE_HEQ_Cart__c existingCart = existingCartMap.get(key);
                                
                                Integer qtyToAdd = (quantity != null) ? quantity : 1;
                                
                                if (existingCart != null) {
                                    // Update the quantity if the cart item already exists
                                    if((existingCart.MSD_CORE_Quantity__c + qtyToAdd)<= maxQtyResource) {
                                        existingCart.MSD_CORE_Quantity__c += qtyToAdd;
                                        cartRecordsToUpsert.add(existingCart);
                                    }
                                } else {
                                    // Create a new cart record
                                    
                                    System.debug('HEQ Cart 175>>>>'+customerId);

                                    MSD_CORE_HEQ_Cart__c newCartRecord = new MSD_CORE_HEQ_Cart__c(
                                        MSD_CORE_Cart_Owner__c = ownerId,
                                        MSD_CORE_Customer__c = customerId,
                                        MSD_CORE_Resource_Id__c = resourceId,
                                        MSD_CORE_Quantity__c = qtyToAdd,
                                        MSD_CORE_Address__c = selectedAddressId
                                    );
                                    cartRecordsToUpsert.add(newCartRecord);
                                }
                            }
                        }
                    }

                    if(unRegIds != Null && unRegIds.size() > 0){
                        System.debug('UnRegister');
                        System.debug('UnRegister'+unRegIds);
                        System.debug('UnRegister'+unRegIds.size());
                        /*Accounts which are not customers (unregistered)*/
                        // Fetch primary or first available address for each customer based on AccountId
                        for(Id accId : unRegIds){
                            // selectedAddressId = getSelectedAddressId(accId);             

                            if(addressId != null && addressId != '') {
                                selectedAddressId = addressId;
                            } else {
                                selectedAddressId = getSelectedAddressId(accId);
                            }       
                            for (Id resourceId : resourceIds) {
                                String key = ownerId + '-' + accId + '-' + resourceId;
                                MSD_CORE_HEQ_Cart__c existingCart = existingCartMap.get(key);
                                
                                Integer qtyToAdd = (quantity != null) ? quantity : 1;
                                
                                if (existingCart != null) {
                                    
                                    System.debug('IFF OLD');
                                    // Update the quantity if the cart item already exists
                                    if((existingCart.MSD_CORE_Quantity__c + qtyToAdd)<= maxQtyResource) {
                                        existingCart.MSD_CORE_Quantity__c += qtyToAdd;
                                        cartRecordsToUpsert.add(existingCart);
                                    }
                                } else {
                                    System.debug('ELSE NEW');
                                    // Create a new cart record
                                    MSD_CORE_HEQ_Cart__c newCartRecord = new MSD_CORE_HEQ_Cart__c(
                                        MSD_CORE_Cart_Owner__c = ownerId,
                                        MSD_CORE_Account__c = accId,
                                        MSD_CORE_Resource_Id__c = resourceId,
                                        MSD_CORE_Quantity__c = qtyToAdd,
                                        MSD_CORE_Address__c = selectedAddressId
                                    );
                                    cartRecordsToUpsert.add(newCartRecord);
                                }
                            }                    
                        }
                    }
                }
                
                // Self Print
                for (Id resourceId : resourceIds) {
                    String key = ownerId + '-' + 'null' + '-' + resourceId;
                    MSD_CORE_HEQ_Cart__c existingSelfPrintCart = existingCartMap.get(key);
                    
                    List<MSD_CORE_HEQ_Address__c> aeAddresses = [
                        SELECT Id 
                        FROM MSD_CORE_HEQ_Address__c 
                        WHERE MSD_CORE_HEQ_User__c = :UserInfo.getUserId()
                        AND MSD_CORE_IsActive__c = true AND MSD_CORE_HEQ_Is_Default__c = true   
                        ORDER BY CreatedDate ASC 
                        LIMIT 1
                    ];
                    
                    Id selectedAEAddressId = (aeAddresses.isEmpty()) ? null : aeAddresses[0].Id;
                    
                    Integer qtyToAdd = (quantity != null) ? quantity : 1;
                    
                    if (existingSelfPrintCart != null) {
                        // Update the quantity for existing self-print cart item
                        if((existingSelfPrintCart.MSD_CORE_Quantity__c + qtyToAdd)<= maxQtyResource) {
                            existingSelfPrintCart.MSD_CORE_Quantity__c += qtyToAdd;
                            cartRecordsToUpsert.add(existingSelfPrintCart);	
                        }
                    } else {
                        // Create a new self-print cart record

                        
                        System.debug('HEQ Cart 136>>>>');

                        MSD_CORE_HEQ_Cart__c selfPrintCartRecord = new MSD_CORE_HEQ_Cart__c(
                            MSD_CORE_Cart_Owner__c = ownerId,
                            MSD_CORE_Customer__c = null,
                            MSD_CORE_Resource_Id__c = resourceId,
                            MSD_CORE_Quantity__c = qtyToAdd,
                            MSD_CORE_Address__c = selectedAEAddressId
                        );
                        cartRecordsToUpsert.add(selfPrintCartRecord);
                    }
                }
            } else{
                // Process customerIds
                if (regIds != null && !regIds.isEmpty()) {
                    System.debug('Register');
                    System.debug('Register'+regIds);
                    System.debug('Register'+regIds.size());
                    for (Id customerId : regIds) {

                        // if(customerId == UserInfo.getUserId()) {
                        //     selectedAddressId = addressId;
                        // } else {
                        //     Id accountId = customerAccountMap.get(customerId);
                        //     selectedAddressId = getSelectedAddressId(accountId);
                        // }

                        if(addressId != null && addressId != '') {
                            selectedAddressId = addressId;
                        } else {
                            Id accountId = customerAccountMap.get(customerId);
                            selectedAddressId = getSelectedAddressId(accountId);
                        }

                        
                        for (Id resourceId : resourceIds) {
                            String key = ownerId + '-' + customerId + '-' + resourceId;
                            MSD_CORE_HEQ_Cart__c existingCart = existingCartMap.get(key);
                            
                            Integer qtyToAdd = (quantity != null) ? quantity : 1;
                            
                            if (existingCart != null) {
                                // Update the quantity if the cart item already exists
                                if((existingCart.MSD_CORE_Quantity__c + qtyToAdd)<= maxQtyResource) {
                                    existingCart.MSD_CORE_Quantity__c += qtyToAdd;
                                    cartRecordsToUpsert.add(existingCart);
                                }
                            } else {
                                // Create a new cart record
                                
                                System.debug('HEQ Cart 175>>>>'+customerId);

                                MSD_CORE_HEQ_Cart__c newCartRecord = new MSD_CORE_HEQ_Cart__c(
                                    MSD_CORE_Cart_Owner__c = ownerId,
                                    MSD_CORE_Customer__c = customerId,
                                    MSD_CORE_Resource_Id__c = resourceId,
                                    MSD_CORE_Quantity__c = qtyToAdd,
                                    MSD_CORE_Address__c = selectedAddressId
                                );
                                cartRecordsToUpsert.add(newCartRecord);
                            }
                        }
                    }
                }

                if(unRegIds != Null && unRegIds.size() > 0){
                    System.debug('UnRegister');
                    System.debug('UnRegister'+unRegIds);
                    System.debug('UnRegister'+unRegIds.size());
                    /*Accounts which are not customers (unregistered)*/
                    // Fetch primary or first available address for each customer based on AccountId
                    for(Id accId : unRegIds){
                        // selectedAddressId = getSelectedAddressId(accId);     

                        if(addressId != null && addressId != '') {
                            selectedAddressId = addressId;
                        } else {
                            selectedAddressId = getSelectedAddressId(accId);     
                        }

                        for (Id resourceId : resourceIds) {
                            String key = ownerId + '-' + accId + '-' + resourceId;
                            MSD_CORE_HEQ_Cart__c existingCart = existingCartMap.get(key);
                            
                            Integer qtyToAdd = (quantity != null) ? quantity : 1;
                            
                            if (existingCart != null) {
                                
                                System.debug('IFF OLD');
                                // Update the quantity if the cart item already exists
                                if((existingCart.MSD_CORE_Quantity__c + qtyToAdd)<= maxQtyResource) {
                                    existingCart.MSD_CORE_Quantity__c += qtyToAdd;
                                    cartRecordsToUpsert.add(existingCart);
                                }
                            } else {
                                System.debug('ELSE NEW');
                                // Create a new cart record
                                MSD_CORE_HEQ_Cart__c newCartRecord = new MSD_CORE_HEQ_Cart__c(
                                    MSD_CORE_Cart_Owner__c = ownerId,
                                    MSD_CORE_Account__c = accId,
                                    MSD_CORE_Resource_Id__c = resourceId,
                                    MSD_CORE_Quantity__c = qtyToAdd,
                                    MSD_CORE_Address__c = selectedAddressId
                                );
                                cartRecordsToUpsert.add(newCartRecord);
                            }
                        }                    
                    }
                }
            }
            
            System.debug('cartRecordsToUpsert>>>>>>>>>>>'+cartRecordsToUpsert);
            // Perform upsert operation
            if (!cartRecordsToUpsert.isEmpty()) {
                upsert cartRecordsToUpsert;
            }
            
        } catch (Exception e) {
            throw new AuraHandledException('Error updating cart records: ' + e.getMessage()+'---'+e.getLineNumber());
        }
        
        return 'Success';
    }
    
    // Helper method to get the selected address ID based on AccountId
    private static Id getSelectedAddressId(Id accountId) {
        List<MSD_CORE_HEQ_Address__c> allAddresses = [
            SELECT Id, MSD_CORE_HEQ_Is_Default__c
            FROM MSD_CORE_HEQ_Address__c 
            WHERE MSD_CORE_HEQ_Account__c = :accountId
            AND MSD_CORE_IsActive__c = true
            ORDER BY MSD_CORE_HEQ_Is_Default__c DESC, CreatedDate ASC
        ];
        
        // First, find the primary address
        for (MSD_CORE_HEQ_Address__c address : allAddresses) {
            if (address.MSD_CORE_HEQ_Is_Default__c) {
                return address.Id; // Return the first primary address found
            }
        }
        
        // If no primary address found, return the first available address
        return allAddresses.isEmpty() ? null : allAddresses[0].Id;
    }
    
    @AuraEnabled
    public static List<CartWrapper> getCartRecords() {
        List<CartWrapper> cartData = new List<CartWrapper>();
        
        try {
            // Fetch cart records for the current user
            List<MSD_CORE_HEQ_Cart__c> cartRecords = [
                SELECT Id, MSD_CORE_Customer__c, MSD_CORE_Resource_Id__c, MSD_CORE_Quantity__c,
                MSD_CORE_Cart_Owner__c, MSD_CORE_Address__c, MSD_CORE_Account__c,
                MSD_CORE_Cart_Owner__r.Name, MSD_CORE_Cart_Owner__r.Email
                FROM MSD_CORE_HEQ_Cart__c
                WHERE MSD_CORE_Cart_Owner__c = :UserInfo.getUserId()
            ];
            
            if (cartRecords.isEmpty()) {
                System.debug('No cart records found.');
                return cartData;
            }
            
            // Set to collect necessary IDs for further querying
            Set<Id> resourceIds = new Set<Id>();
            Set<Id> customerIds = new Set<Id>();
            Set<Id> accountIds = new Set<Id>();
            Set<Id> addressIds = new Set<Id>();
            
            // Collect IDs from cart records
            for (MSD_CORE_HEQ_Cart__c cart : cartRecords) {
                if (cart.MSD_CORE_Resource_Id__c != null) resourceIds.add(cart.MSD_CORE_Resource_Id__c);
                if (cart.MSD_CORE_Customer__c != null) customerIds.add(cart.MSD_CORE_Customer__c);
                if (cart.MSD_CORE_Account__c != null) accountIds.add(cart.MSD_CORE_Account__c);
                if (cart.MSD_CORE_Address__c != null) addressIds.add(cart.MSD_CORE_Address__c);
            }
            
            // Fetch ContentVersion details to get ContentDocumentId for each resource
            Map<Id, Id> resourceToDocumentMap = new Map<Id, Id>();
            List<ContentVersion> contentVersions = [
                SELECT Id, ContentDocumentId, MSD_CORE_Status__c, MSD_CORE_Is_Active__c, Title, MSD_CORE_Resource_Code__c
                FROM ContentVersion
                WHERE Id IN :resourceIds 
                AND IsDeleted = FALSE 
                AND MSD_CORE_Is_Active__c = TRUE AND IsMajorVersion = TRUE AND IsLatest  = TRUE 
                AND (MSD_CORE_Status__c = 'Approved for Distribution' OR MSD_CORE_Status__c = 'Completed')
            ];
            
            // Map ContentVersion Id to ContentDocumentId
            for (ContentVersion cv : contentVersions) {
                resourceToDocumentMap.put(cv.Id, cv.ContentDocumentId);
            }
            
            // Fetch customer details
            Map<Id, User> customerMap = new Map<Id, User>([
                SELECT Id, FirstName, LastName, AccountId, Email 
                FROM User
                WHERE Id IN :customerIds
            ]);

            // Fetch account details
            Map<Id, Account> accountMap = new Map<Id, Account>([
                SELECT Id, Name, MSD_CORE_HEQ_Email__c  
                FROM Account
                WHERE Id IN :accountIds
            ]);
            
            // Fetch customer addresses
            Map<Id, MSD_CORE_HEQ_Address__c> addressMap = new Map<Id, MSD_CORE_HEQ_Address__c>([
                SELECT Id, MSD_CORE_HEQ_Address_1__c, MSD_CORE_HEQ_Address_2__c, MSD_CORE_HEQ_City__c,
                MSD_CORE_HEQ_State__c, MSD_CORE_HEQ_Zip_Code__c
                FROM MSD_CORE_HEQ_Address__c
                WHERE Id IN :addressIds
                ORDER BY CreatedDate ASC
            ]);
            
            // Fetch current user's address for self-print (if needed)
            Id ownerId = UserInfo.getUserId();
            User owner = [SELECT Id, Name, FirstName, LastName, Email FROM User WHERE Id = :ownerId LIMIT 1];
            
            // Check for accessible resources using ContentDocumentLink
            Set<Id> accessibleResourceIds = new Set<Id>();
            List<ContentDocumentLink> cdlList = [
                SELECT ContentDocumentId 
                FROM ContentDocumentLink
                // WHERE LinkedEntityId = :UserInfo.getUserId() AND ContentDocumentId IN :resourceToDocumentMap.values()
                WHERE ContentDocumentId IN :resourceToDocumentMap.values()
            ];
            
            // Populate accessible resource IDs
            for (ContentDocumentLink cdl : cdlList) {
                accessibleResourceIds.add(cdl.ContentDocumentId);
            }
            
            // Filter valid cart records based on resource access
            List<MSD_CORE_HEQ_Cart__c> validCartRecords = new List<MSD_CORE_HEQ_Cart__c>();
            for (MSD_CORE_HEQ_Cart__c cart : cartRecords) {
                Id contentDocId = resourceToDocumentMap.get(cart.MSD_CORE_Resource_Id__c);
                Boolean isResourceAccessible = (contentDocId != null && accessibleResourceIds.contains(contentDocId));
                if (cart.MSD_CORE_Resource_Id__c != null && isResourceAccessible) {
                    validCartRecords.add(cart);
                }
            }
            
            /*** **BEGIN FOR DELETING INVALID CART RECORDS** ***/
            // Identify invalid cart records
            List<MSD_CORE_HEQ_Cart__c> invalidCartRecords = new List<MSD_CORE_HEQ_Cart__c>();
            for (MSD_CORE_HEQ_Cart__c cart : cartRecords) {
                if (!validCartRecords.contains(cart)) {
                    invalidCartRecords.add(cart);
                }
            }
            
            if (!invalidCartRecords.isEmpty()) {
                try {
                    delete invalidCartRecords;
                    System.debug('Deleted ' + invalidCartRecords.size() + ' invalid cart records.');
                } catch (DmlException dmle) {
                    // Handle deletion errors
                    System.debug('Error deleting invalid cart records: ' + dmle.getMessage());
                    throw new AuraHandledException('Failed to delete some invalid cart records.');
                }
            }
            /*** **END DELETING INVALID CART RECORDS** ***/
            
            // Map to hold CartWrapper objects
            Map<Id, CartWrapper> cartMap = new Map<Id, CartWrapper>();
            
            // Iterate over valid cart records to build CartWrapper objects
            for (MSD_CORE_HEQ_Cart__c cart : validCartRecords) {
                User customer = (cart.MSD_CORE_Customer__c != null) ? customerMap.get(cart.MSD_CORE_Customer__c) : null;
                Account account = (cart.MSD_CORE_Account__c != null) ? accountMap.get(cart.MSD_CORE_Account__c) : null;
                
                // Find the ContentVersion resource manually by looping through contentVersions
                ContentVersion resource = null;
                if (cart.MSD_CORE_Resource_Id__c != null) {
                    for (ContentVersion cv : contentVersions) {
                        if (cv.Id == cart.MSD_CORE_Resource_Id__c) {
                            resource = cv;
                            break;
                        }
                    }
                }
                
                MSD_CORE_HEQ_Address__c address = (cart.MSD_CORE_Address__c != null) ? addressMap.get(cart.MSD_CORE_Address__c) : null;
                
                String resourceTitle = (resource != null) ? resource.Title : '';
                String resourceCode = (resource != null) ? resource.MSD_CORE_Resource_Code__c : '';
                
                Boolean isSelfPrint = (cart.MSD_CORE_Customer__c == null && cart.MSD_CORE_Account__c == null);
                
                // Construct customer address string
                String customerAddress = '';
                if (address != null) {
                    List<String> addressParts = new List<String>();
                    if (address.MSD_CORE_HEQ_Address_1__c != null) addressParts.add(address.MSD_CORE_HEQ_Address_1__c);
                    if (address.MSD_CORE_HEQ_Address_2__c != null) addressParts.add(address.MSD_CORE_HEQ_Address_2__c);
                    if (address.MSD_CORE_HEQ_City__c != null) addressParts.add(address.MSD_CORE_HEQ_City__c);
                    if (address.MSD_CORE_HEQ_State__c != null) addressParts.add(address.MSD_CORE_HEQ_State__c);
                    if (address.MSD_CORE_HEQ_Zip_Code__c != null) addressParts.add(address.MSD_CORE_HEQ_Zip_Code__c);
                    customerAddress = String.join(addressParts, ', ');
                }
                
                // Determine display name and email
                String displayName = '';
                String displayEmail = '';
                if(account != null) {
                    displayName = account.Name;
                    displayEmail = account.MSD_CORE_HEQ_Email__c;
                } else if(customer != null) {
                    displayName = customer.FirstName + ' ' + customer.LastName;
                    displayEmail = customer.Email;
                } else {
                    displayName = owner.FirstName + ' ' + owner.LastName;
                    displayEmail = owner.Email;
                }
                // String displayName = (customer != null) ? customer.FirstName + ' ' + customer.LastName : owner.FirstName + ' ' + owner.LastName;
                // String displayEmail = (customer != null) ? customer.Email : owner.Email;
                
                // Handle self-print and customer scenarios
                // Id key = (cart.MSD_CORE_Customer__c == null && cart.MSD_CORE_Account__c == null) ? ownerId : null;
                // key = (cart.MSD_CORE_Customer__c != null && cart.MSD_CORE_Account__c == null) ? cart.MSD_CORE_Customer__c : null;
                // key = (cart.MSD_CORE_Customer__c == null && cart.MSD_CORE_Account__c != null) ? cart.MSD_CORE_Account__c : null;
                
                Id key = (cart.MSD_CORE_Customer__c != null) ? cart.MSD_CORE_Customer__c : 
                            (cart.MSD_CORE_Account__c != null) ? cart.MSD_CORE_Account__c : ownerId;


                // Create or update CartWrapper
                CartWrapper cartWrapper;
                if (!cartMap.containsKey(key)) {
                    // cartWrapper = new CartWrapper(displayName, displayEmail, key, isSelfPrint, customerAddress, (customer != null) ? customer.AccountId : (account != null ? account.Id : null));
                    cartWrapper = new CartWrapper(displayName, displayEmail, key, isSelfPrint, customerAddress, customer != null && account == null ? customer.AccountId : customer == null && account != null ? account.Id : customer == null && account == null ? ownerId : null);
                    cartMap.put(key, cartWrapper);
                } else {
                    cartWrapper = cartMap.get(key);
                }
                
                // Add resource details to the wrapper
                if (resource != null) {
                    ResourceDetail resourceDetail = new ResourceDetail(resourceTitle, resourceCode, resource.Id, cart.Id, cart.MSD_CORE_Quantity__c);
                    cartWrapper.resources.add(resourceDetail);
                }
            }
            
            // Return the cart data
            cartData.addAll(cartMap.values());
            
        } catch (Exception e) {
            throw new AuraHandledException('An error occurred while updating the resource quantity: ' + e.getMessage() +'---'+e.getLineNumber());
        }
        
        return cartData;
    }
    
    @AuraEnabled
    public static void updateCartQuantity(Id recordId, Integer newQuantity) {
        try {
            if (recordId == null || newQuantity < 0) {
                throw new AuraHandledException('Invalid parameters provided.');
            }
            
            List<MSD_CORE_HEQ_Cart__c> cartRecords = [
                SELECT Id, MSD_CORE_Quantity__c
                FROM MSD_CORE_HEQ_Cart__c
                WHERE Id = :recordId
                AND MSD_CORE_Cart_Owner__c = :UserInfo.getUserId()
                LIMIT 1
            ];
            
            if (cartRecords.isEmpty()) {
                throw new AuraHandledException('No cart record found for the given resource ID.');
            }
            
            MSD_CORE_HEQ_Cart__c cartRecord = cartRecords[0];
            cartRecord.MSD_CORE_Quantity__c = newQuantity;
            
            update cartRecord;
            
        } catch (Exception e) {
            throw new AuraHandledException('An error occurred while updating the resource quantity: ' + e.getMessage());
        }
    }
    
    @AuraEnabled
    public static String deleteCartItem(Id cartItemId) {
        
        if (cartItemId == null) {
            throw new AuraHandledException('cartItemId not found.');
        }
        
        try {
            MSD_CORE_HEQ_Cart__c cartItem = [
                SELECT Id FROM MSD_CORE_HEQ_Cart__c 
                WHERE Id = :cartItemId 
                AND MSD_CORE_Cart_Owner__c = :UserInfo.getUserId() 
                LIMIT 1
            ];
            
            if (cartItem != null) {
                delete cartItem;
            }
            
        } catch (DmlException e) {
            throw new AuraHandledException('Error deleting cart item: ' + e.getMessage());
        } catch (QueryException e) {
            throw new AuraHandledException('Cart item not found or does not belong to the user.');
        } catch (Exception e) {
            throw new AuraHandledException('Unexpected error: ' + e.getMessage());
        }
        
        return 'Success';
    }

    @AuraEnabled
    public static String submitPrintOrder() {
        
        System.debug('<<<<submitPrintOrder>>>.');
        List<Id> orderIdsCust = new List<Id>();
        List<Id> orderIds = new List<Id>();
        List<MSD_CORE_HEQ_Order__c> ordersToInsert = new List<MSD_CORE_HEQ_Order__c>();
        List<MSD_CORE_HEQ_Order__c> selfOrdersToInsert = new List<MSD_CORE_HEQ_Order__c>();
        List<MSD_CORE_HEQ_Order_Items__c> orderItemsToInsert = new List<MSD_CORE_HEQ_Order_Items__c>();
        
        String parentOrderId = MSD_CORE_HEQ_Utility.generateRandomNumber(10);
        Boolean isIfError = false;
        String errorMessage = '';
        try {			
            // Fetch cart records for the current user
            List<MSD_CORE_HEQ_Cart__c> cartRecords = [
                SELECT Id, MSD_CORE_Customer__c, MSD_CORE_Account__c, MSD_CORE_Resource_Id__c, MSD_CORE_Quantity__c,
                MSD_CORE_Cart_Owner__c, MSD_CORE_Address__c
                FROM MSD_CORE_HEQ_Cart__c
                WHERE MSD_CORE_Cart_Owner__c = :UserInfo.getUserId()
            ];

            System.debug('cartRecords>>>>>'+cartRecords);
            System.debug('cartRecords>>>>>'+cartRecords.size());

            Set<Id> validateResourceIds = new Set<Id>();
            Map<Id, List<MSD_CORE_HEQ_Cart__c>> cartByCustomer = new Map<Id, List<MSD_CORE_HEQ_Cart__c>>();
            
            // Group cart records by customer
            for (MSD_CORE_HEQ_Cart__c cart : cartRecords) {
                if (cart.MSD_CORE_Customer__c != null) {
                    if (!cartByCustomer.containsKey(cart.MSD_CORE_Customer__c)) {
                        cartByCustomer.put(cart.MSD_CORE_Customer__c, new List<MSD_CORE_HEQ_Cart__c>());
                    }
                    cartByCustomer.get(cart.MSD_CORE_Customer__c).add(cart);
                }
                else if(cart.MSD_CORE_Account__c != NULL){
                    if (!cartByCustomer.containsKey(cart.MSD_CORE_Account__c)) {
                        cartByCustomer.put(cart.MSD_CORE_Account__c, new List<MSD_CORE_HEQ_Cart__c>());
                    }
                    cartByCustomer.get(cart.MSD_CORE_Account__c).add(cart);
                }


                // Storing Print Ready File Id 
                validateResourceIds.add(cart.MSD_CORE_Resource_Id__c);
            }

            // ---------START---------Adding Validation for the Print Ready File Id---------
            List<String> itemsWithNullResourceId = new List<String>();

            Map<Id, String> resourceToAdditionalFieldMap = new Map<Id, String>();
            List<Id> contentDocumentIds = new List<Id>();
            Map<Id, Id> contentDocToLatestVersionMap = new Map<Id, Id>();

            List<ContentVersion> contentVersionsList = [
                SELECT Id, Title, MSD_CORE_Resource_Code__c, MSD_CORE_HEQ_Customization_Id__c, MSD_CORE_Print_Ready_File_Id__c, MSD_CORE_HEQ_Content_Type__c
                FROM ContentVersion
                WHERE Id IN :validateResourceIds AND MSD_CORE_Is_Active__c = true
            ];

            for (ContentVersion resource : contentVersionsList) {
                if (resource.MSD_CORE_Print_Ready_File_Id__c != null && 
                    resource.MSD_CORE_Print_Ready_File_Id__c.startsWith('069')) {
                    contentDocumentIds.add((Id)resource.MSD_CORE_Print_Ready_File_Id__c);
                }
            }

            if (!contentDocumentIds.isEmpty()) {
                for (ContentDocument doc : [
                    SELECT Id, LatestPublishedVersionId 
                    FROM ContentDocument 
                    WHERE Id IN :contentDocumentIds
                ]) {
                    contentDocToLatestVersionMap.put(doc.Id, doc.LatestPublishedVersionId);
                }
            }
            for (ContentVersion resource : contentVersionsList) {
                
                String fileId = resource.MSD_CORE_Print_Ready_File_Id__c;
             
                if(resource.MSD_CORE_HEQ_Content_Type__c == 'Personalized') {
                        resourceToAdditionalFieldMap.put(resource.Id, resource.Id);
                } else {
                    if (fileId != null) {
                        if (fileId.startsWith('068')) {
                            resourceToAdditionalFieldMap.put(resource.Id, fileId);
                        } else if (fileId.startsWith('069')) {
                            Id latestVersionId = contentDocToLatestVersionMap.get((Id)fileId);
                            if (latestVersionId != null) {
                                resourceToAdditionalFieldMap.put(resource.Id, latestVersionId);
                            } else {
                                itemsWithNullResourceId.add(resource.MSD_CORE_Resource_Code__c);
                            }
                        } else {
                            System.debug('is wrong Print Ready File Id');
                            itemsWithNullResourceId.add(resource.MSD_CORE_Resource_Code__c);
                        }
                    } else {
                        System.debug('is blank Print Ready File');
                        itemsWithNullResourceId.add(resource.MSD_CORE_Resource_Code__c);
                    }
                }                
            }

            if (!itemsWithNullResourceId.isEmpty()) {
                String errorItemNames = String.join(itemsWithNullResourceId, ', ');
                System.debug('>>>>>errorItemNames>>>>>' + errorItemNames);
                
                isIfError = !itemsWithNullResourceId.isEmpty();
                errorMessage = isIfError
                ? System.Label.MSD_CORE_HEQ_PrintFileMissing + '  ' + 
                errorItemNames + '. ' + System.Label.MSD_CORE_HEQ_PrintReachOutAdmin
                : '';
                System.debug('errorMessage>>>>'+errorMessage);

                // createMissingResourceTask(errorItemNames, cartRecords[0].Id); 
                
                MSD_CORE_HEQ_SystemLoggerService.logEvent(
                    'Print',
                    'Print',
                    'Failed',
                    errorMessage,
                    'Hibbert Print'
                );
                return errorMessage;
            }


            for(MSD_CORE_HEQ_Cart__c cart : cartRecords){
                if(cart.MSD_CORE_Resource_Id__c != null){
                    Id resourceId = cart.MSD_CORE_Resource_Id__c;
                    // if(resourceToAdditionalFieldMap.containsKey(resourceId)){
                    //     System.debug('resourceToAdditionalFieldMap.get(resourceId)>>>'+resourceToAdditionalFieldMap.get(resourceId));
                    //     cart.MSD_CORE_Resource_Id__c = resourceToAdditionalFieldMap.get(resourceId);
                    // }
                }
            }

            // Update the cart records with the new Print Ready File Id
            if(!cartRecords.isEmpty()){
                update cartRecords;
            }
            
            System.debug('cartRecords>>>'+cartRecords);

            // ---------END---------Adding Validation for the Print Ready File Id---------
        

            
            // Collect resource IDs to fetch ContentVersion titles
            List<Id> resourceIds = new List<Id>();			
            Schema.DescribeSobjectResult r = User.getSobjectType().getDescribe();
    		String keyPrefix = r.getKeyPrefix();

            for (Id custOrAccId : cartByCustomer.keySet()) {
                List<MSD_CORE_HEQ_Cart__c> customerCarts = cartByCustomer.get(custOrAccId);
                for (MSD_CORE_HEQ_Cart__c cart : customerCarts) {
                    if (cart.MSD_CORE_Resource_Id__c != null) {
                        resourceIds.add(cart.MSD_CORE_Resource_Id__c);
                    }
                }
                
                // Create orders for each customer
                MSD_CORE_HEQ_Order__c order = new MSD_CORE_HEQ_Order__c(
                    MSD_CORE_HEQ_Address__c = customerCarts[0].MSD_CORE_Address__c,
                    MSD_CORE_Integration_Status__c = 'Submitted',
                    MSD_CORE_Parent_Order_Id__c = parentOrderId,
                    MSD_CORE_Requestor__c = UserInfo.getUserId()
                );
                
                if(((String)custOrAccId).startsWith(keyPrefix)){
                    order.MSD_CORE_Customer__c = custOrAccId;
                }
                else{
                    order.MSD_CORE_Account__c = custOrAccId;
                }
                ordersToInsert.add(order);
            }
            
            // Insert customer orders
            insert ordersToInsert;
            
            // Querying ContentVersion using the ContentVersion Ids
            List<ContentVersion> contentVersions = [
                SELECT Title, Id, MSD_CORE_Resource_Code__c, MSD_CORE_HEQ_Customization_Id__c
                FROM ContentVersion
                WHERE Id IN :resourceIds AND IsMajorVersion = TRUE AND IsLatest  = TRUE 
            ];
            
            Map<Id, ContentVersion> contentVersionMap = new Map<Id, ContentVersion>(contentVersions);
            
            for (Integer i = 0; i < ordersToInsert.size(); i++) {
                MSD_CORE_HEQ_Order__c order = ordersToInsert[i];
                List<MSD_CORE_HEQ_Cart__c> customerCarts;
                if(order.MSD_CORE_Customer__c != null){
                    customerCarts = cartByCustomer.get(order.MSD_CORE_Customer__c);
                } else if(order.MSD_CORE_Account__c != null) {
                    customerCarts = cartByCustomer.get(order.MSD_CORE_Account__c);
                }
                for (MSD_CORE_HEQ_Cart__c cart : customerCarts) {
                    MSD_CORE_HEQ_Order_Items__c orderItem = new MSD_CORE_HEQ_Order_Items__c(
                        MSD_CORE_Resource_Id__c = cart.MSD_CORE_Resource_Id__c,
                        MSD_CORE_Item_Quantity__c = cart.MSD_CORE_Quantity__c,
                        MSD_CORE_HEQ_Order__c = order.Id,
                        MSD_CORE_Print_File_Name__c  = contentVersionMap.containsKey(cart.MSD_CORE_Resource_Id__c) 
                        ? contentVersionMap.get(cart.MSD_CORE_Resource_Id__c).Title : null,
                        MSD_CORE_HEQ_ItemCode__c  = contentVersionMap.containsKey(cart.MSD_CORE_Resource_Id__c) 
                        ? contentVersionMap.get(cart.MSD_CORE_Resource_Id__c).MSD_CORE_Resource_Code__c : null,
                        MSD_CORE_Customization_Id__c = contentVersionMap.containsKey(cart.MSD_CORE_Resource_Id__c) 
                        ? contentVersionMap.get(cart.MSD_CORE_Resource_Id__c).MSD_CORE_HEQ_Customization_Id__c : null
                    );
                    orderItemsToInsert.add(orderItem);
                }
            }
            //Add public urls to order items for using in API call to print vendor

            List<MSD_CORE_HEQ_Order_Items__c> orderItemsWithCDL = createAllCDL(orderItemsToInsert);

            // Insert order items for customer orders
            if(orderItemsWithCDL != NULL && orderItemsWithCDL.size() > 0){
                Database.Insert(orderItemsWithCDL, false);
            }
            
            // Handle self-print orders
            List<MSD_CORE_HEQ_Cart__c> selfPrintCarts = [
                SELECT Id, MSD_CORE_Resource_Id__c, MSD_CORE_Quantity__c, MSD_CORE_Address__c
                FROM MSD_CORE_HEQ_Cart__c
                WHERE MSD_CORE_Cart_Owner__c = :UserInfo.getUserId() AND MSD_CORE_Customer__c = null AND MSD_CORE_Account__c = null
            ];

            System.debug('selfPrintCarts>>>'+selfPrintCarts);
            System.debug('selfPrintCarts>>>'+selfPrintCarts.size());
            
            if (!selfPrintCarts.isEmpty()) {
                // Collect resource IDs for self-print
                List<Id> selfResourceIds = new List<Id>();
                for (MSD_CORE_HEQ_Cart__c cart : selfPrintCarts) {
                    if (cart.MSD_CORE_Resource_Id__c != null) {
                        selfResourceIds.add(cart.MSD_CORE_Resource_Id__c);
                    }
                }
                
                // Query ContentVersion for self-print
                List<ContentVersion> selfContentVersions = [
                    SELECT Title, Id, MSD_CORE_Resource_Code__c, MSD_CORE_HEQ_Customization_Id__c
                    FROM ContentVersion
                    WHERE Id IN :selfResourceIds AND IsMajorVersion = TRUE AND IsLatest  = TRUE 
                ];
                
                Map<Id, ContentVersion> selfContentVersionMap = new Map<Id, ContentVersion>(selfContentVersions);
                
                MSD_CORE_HEQ_Order__c selfPrintOrder = new MSD_CORE_HEQ_Order__c(
                    MSD_CORE_Requestor__c = UserInfo.getUserId(),
                    MSD_CORE_Customer__c = UserInfo.getUserId(),
                    MSD_CORE_HEQ_Address__c = selfPrintCarts[0].MSD_CORE_Address__c,
                    MSD_CORE_Parent_Order_Id__c = parentOrderId,
                    MSD_CORE_Integration_Status__c = 'Submitted'
                );
                
                // Add the self-print order to the list
                selfOrdersToInsert.add(selfPrintOrder);
                insert selfOrdersToInsert;
                
                // Create order items for self-print order
                List<MSD_CORE_HEQ_Order_Items__c> selfOrderItemsToInsert = new List<MSD_CORE_HEQ_Order_Items__c>();
                for (MSD_CORE_HEQ_Cart__c cart : selfPrintCarts) {
                    MSD_CORE_HEQ_Order_Items__c orderItem = new MSD_CORE_HEQ_Order_Items__c(
                        MSD_CORE_Resource_Id__c = cart.MSD_CORE_Resource_Id__c,
                        MSD_CORE_Item_Quantity__c = cart.MSD_CORE_Quantity__c,
                        MSD_CORE_HEQ_Order__c = selfPrintOrder.Id,
                        MSD_CORE_Print_File_Name__c = selfContentVersionMap.containsKey(cart.MSD_CORE_Resource_Id__c) 
                        ? selfContentVersionMap.get(cart.MSD_CORE_Resource_Id__c).Title : null,
                        MSD_CORE_HEQ_ItemCode__c = selfContentVersionMap.containsKey(cart.MSD_CORE_Resource_Id__c) 
                        ? selfContentVersionMap.get(cart.MSD_CORE_Resource_Id__c).MSD_CORE_Resource_Code__c : null,
                        MSD_CORE_Customization_Id__c = selfContentVersionMap.containsKey(cart.MSD_CORE_Resource_Id__c) 
                        ? selfContentVersionMap.get(cart.MSD_CORE_Resource_Id__c).MSD_CORE_HEQ_Customization_Id__c : null
                    );
                    selfOrderItemsToInsert.add(orderItem);
                }
                
                // Insert order items for self-print order
                //Add public urls to order items for using in API call to print vendor

                List<MSD_CORE_HEQ_Order_Items__c> selfOrderItemsWithCDL = createAllCDL(selfOrderItemsToInsert);
                
                // Insert order items for customer orders
                if(selfOrderItemsWithCDL != NULL && selfOrderItemsWithCDL.size() > 0){
                    Database.Insert(selfOrderItemsWithCDL, false);
                }
            }


            System.debug('selfOrdersToInsert>>>'+selfOrdersToInsert);
            for (MSD_CORE_HEQ_Order__c order : selfOrdersToInsert) {
                orderIds.add(order.Id);
            }

            Map<Id, Boolean> orderTNCMap = new Map<Id, Boolean>();
            orderTNCMap = getCustomerTnCMap(ordersToInsert);
            System.debug('orderTNCMap>>>>>'+orderTNCMap);
            Map<Id, Boolean> unRegUserTNCMap = new Map<Id, Boolean>();
            unRegUserTNCMap = getUnregisteredUserTnCMap(ordersToInsert);
            System.debug('unRegUserTNCMap>>>>>'+unRegUserTNCMap);
            List<MSD_CORE_HEQ_Order__c> orderidsupdate = new List<MSD_CORE_HEQ_Order__c>();
            for(MSD_CORE_HEQ_Order__c ord : ordersToInsert){
                if(!orderTNCMap.isEmpty()){
                    if(ord.MSD_CORE_Customer__c != null){
                        if(orderTNCMap.containsKey(ord.MSD_CORE_Customer__c)){
                            if(orderTNCMap.get(ord.MSD_CORE_Customer__c) == false){
                                ord.MSD_CORE_Integration_Status__c = 'T&C acceptance pending';
                                ord.MSD_CORE_Order_Failure_Reason__c = 'Customer has not accepted Terms and Conditions';
                                orderidsupdate.add(ord);
                            } else {
                                orderIds.add(ord.Id);
                            }
                        }
                    } else if(ord.MSD_CORE_Account__c != NULL && ord.MSD_CORE_Customer__c== NULL) {
                        ord.MSD_CORE_Integration_Status__c = 'T&C acceptance pending';
                        ord.MSD_CORE_Order_Failure_Reason__c = 'Unregistered Customer';
                        ord.MSD_CORE_HEQ_Unregistered_Status__c = 'Unregistered';
                        orderidsupdate.add(ord);
                    }
                }
                else if(!unRegUserTNCMap.isEmpty()){
                    if(ord.MSD_CORE_Account__c != null){
                        if(unRegUserTNCMap.containsKey(ord.MSD_CORE_Account__c)){
                            if(unRegUserTNCMap.get(ord.MSD_CORE_Account__c) == false){
                                ord.MSD_CORE_Integration_Status__c = 'T&C acceptance pending';
                                ord.MSD_CORE_Order_Failure_Reason__c = 'User has not accepted Terms and Conditions';
                                orderidsupdate.add(ord);
                            } else {
                                orderIds.add(ord.Id);
                            }
                        }
                    } else {
                        ord.MSD_CORE_Integration_Status__c = 'T&C acceptance pending';
                        ord.MSD_CORE_Order_Failure_Reason__c = 'Unregistered Customer';
                        ord.MSD_CORE_HEQ_Unregistered_Status__c = 'Unregistered';
                        orderidsupdate.add(ord);
                    }
                } 
            }
            System.debug('orderidsupdate>>>>>'+orderidsupdate);
            update orderidsupdate;
            
            for (MSD_CORE_HEQ_Order__c order : orderidsupdate) {
                orderIdsCust.add(order.Id);
            }
            
            System.debug('orderIds>>>>>>>>>>>'+orderIds);
            
            if(orderIds.size()>0){
                MSD_CORE_HEQ_Print_IntegrationHandler.submitOrder(orderIds);
            }

        } catch (Exception e) {
            
            MSD_CORE_HEQ_SystemLoggerService.logEvent(
                    'Print',
                    'Error',
                    'Failed',
                    'Error in SubmitPrintOrder::>'+ e.getMessage() + '---' + e.getLineNumber(),
                    'MSD_CORE_HEQ_CartController.submitPrintOrder'
                );
            throw new AuraHandledException('Error in submitPrintOrder: ' + e.getMessage() + e.getStackTraceString());
        }
        
        return parentOrderId;
    }

    private static Map<Id, boolean> getCustomerTnCMap(List<MSD_CORE_HEQ_Order__c> newOrdersList){
        map<Id, Boolean> customerTNCMap = new map<Id, Boolean>();
        Set<Id> customerIdSet = new Set<Id>();
        for(MSD_CORE_HEQ_Order__c ord : newOrdersList){
            customerIdSet.add(ord.MSD_CORE_Customer__c);
        }
        for(MSD_CORE_HEQ_UserPreference__c userPref: [SELECT Id, MSD_CORE_User__c, MSD_CORE_Accepted_T_C__c FROM MSD_CORE_HEQ_UserPreference__c
                                                      WHERE MSD_CORE_User__c in: customerIdSet AND MSD_CORE_Is_Active__c = true]){
                                                        if(userPref.MSD_CORE_User__c != null){                                                        
                                                          customerTNCMap.put(userPref.MSD_CORE_User__c, userPref.MSD_CORE_Accepted_T_C__c);
                                                        }
                                                      }
        
        return customerTNCMap;
    }

    private static Map<Id, boolean> getUnregisteredUserTnCMap(List<MSD_CORE_HEQ_Order__c> newOrdersList){
        map<Id, Boolean> unregisteredUserTNCMap = new map<Id, Boolean>();
        Set<Id> accountIdSet = new Set<Id>();
        for(MSD_CORE_HEQ_Order__c ord : newOrdersList){
            accountIdSet.add(ord.MSD_CORE_Account__c);
        }
        List<MSD_CORE_HEQ_UserPreference__c> userprefelist = [SELECT Id, MSD_CORE_Account__c, MSD_CORE_Accepted_T_C__c FROM MSD_CORE_HEQ_UserPreference__c
                                                      WHERE MSD_CORE_Account__c in: accountIdSet AND MSD_CORE_Is_Active__c = true];
        if(userprefelist.size()>0) {
            for(MSD_CORE_HEQ_UserPreference__c userPref: userprefelist){
                unregisteredUserTNCMap.put(userPref.MSD_CORE_Account__c, userPref.MSD_CORE_Accepted_T_C__c);
            }
        } else {
            List<MSD_CORE_HEQ_UserPreference__c> userPreferenceList = new List<MSD_CORE_HEQ_UserPreference__c>();
            for(Id ids : accountIdSet){
                MSD_CORE_HEQ_UserPreference__c userPreference = new MSD_CORE_HEQ_UserPreference__c();
                userPreference.MSD_CORE_Account__c = ids;
                userPreference.MSD_CORE_Invited_By__c = UserInfo.getUserId();
                userPreference.MSD_CORE_Invited_Date__c = System.now();
                userPreference.MSD_CORE_Is_Active__c = true;
                userPreferenceList.add(userPreference);
                unregisteredUserTNCMap.put(ids, false);
            }
            if (userPreferenceList.size()>0) {
                insert userPreferenceList;
            }
        }
        
        return unregisteredUserTNCMap;
    }
    
    @AuraEnabled
    public static void clearCartItems() {
        try {
            Id currentUserId = UserInfo.getUserId();
            
            List<MSD_CORE_HEQ_Cart__c> cartItemsToDelete = [
                SELECT Id
                FROM MSD_CORE_HEQ_Cart__c
                WHERE MSD_CORE_Cart_Owner__c = :currentUserId
            ];
            
            if (!cartItemsToDelete.isEmpty()) {
                delete cartItemsToDelete;
            } else {
                throw new AuraHandledException('No cart items found for the current user.');
            }
        } catch (DmlException dmlEx) {
            throw new AuraHandledException('Error deleting cart items: ' + dmlEx.getMessage());
        } catch (Exception ex) {
            throw new AuraHandledException('Unexpected error: ' + ex.getMessage());
        }
    }
    
    public class CartWrapper {
        @AuraEnabled public String customerName { get; set; }
        @AuraEnabled public String customerEmail { get; set; }
        @AuraEnabled public Id cartId { get; set; }
        @AuraEnabled public Boolean isSelfPrint { get; set; }
        @AuraEnabled public String customerAddress { get; set; }
        @AuraEnabled public Id accountId { get; set; }
        @AuraEnabled public List<ResourceDetail> resources { get; set; }
        
        public CartWrapper(String customerName, String customerEmail, Id cartId, Boolean isSelfPrint, String customerAddress, Id accountId) {
            this.customerName = customerName;
            this.customerEmail = customerEmail;
            this.cartId = cartId;
            this.isSelfPrint = isSelfPrint;
            this.customerAddress = customerAddress;
            this.accountId = accountId;
            this.resources = new List<ResourceDetail>();
        }
    }
    
    public class ResourceDetail {
        @AuraEnabled public String resourceName { get; set; }
        @AuraEnabled public String resourceCode { get; set; }
        @AuraEnabled public Id resourceId { get; set; }
        @AuraEnabled public Id cartId { get; set; }
        @AuraEnabled public Decimal quantity { get; set; }
        
        public ResourceDetail(String resourceName, String resourceCode, Id resourceId, Id cartId, Decimal quantity) {
            this.resourceName = resourceName;
            this.resourceCode = resourceCode;
            this.resourceId = resourceId;
            this.cartId = cartId;
            this.quantity = quantity;
        }
    }
    
    private static List<MSD_CORE_HEQ_Order_Items__c> createAllCDL(List<MSD_CORE_HEQ_Order_Items__c> orderItemList){
        List<MSD_CORE_HEQ_Order_Items__c> orderItemsWithCDL = new List<MSD_CORE_HEQ_Order_Items__c>();
        
        try {
            Set<Id> resourceIds = new Set<Id>();
            for(MSD_CORE_HEQ_Order_Items__c item : orderItemList){
                if(item.MSD_CORE_Resource_Id__c != null) {
                    resourceIds.add(item.MSD_CORE_Resource_Id__c);
                    System.debug('Added Resource Id: ' + item.MSD_CORE_Resource_Id__c);
                } else {
                    System.debug('MSD_CORE_Resource_Id__c is null for Item: ' + item);
                }
            }
            
            Map<Id, String> resourceToAdditionalFieldMap = new Map<Id, String>();
            for(ContentVersion resource : [SELECT Id, MSD_CORE_Print_Ready_File_Id__c, MSD_CORE_Fulfillment_Method__c 
                                                FROM ContentVersion 
                                                WHERE Id IN :resourceIds 
                                                AND MSD_CORE_Is_Active__c = true]){
                resourceToAdditionalFieldMap.put(resource.Id, resource.MSD_CORE_Print_Ready_File_Id__c);
            }     

            Set<String> contentDocIds = new Set<String>();
            for (String value : resourceToAdditionalFieldMap.values()) {
                if (value != null && value.startsWith('069')) {
                    contentDocIds.add(value);
                }
            }

            Map<String, Id> docIdToVersionIdMap = new Map<String, Id>();
            if (!contentDocIds.isEmpty()) {
                for (ContentVersion cv : [
                    SELECT Id, ContentDocumentId
                    FROM ContentVersion
                    WHERE ContentDocumentId IN :contentDocIds
                ]) {
                    docIdToVersionIdMap.put(cv.ContentDocumentId, cv.Id);
                }
            }
           
            for(MSD_CORE_HEQ_Order_Items__c item : orderItemList){
                String publicURL = mapOfDocIdAndCDLink.get(item.MSD_CORE_Resource_Id__c);
                if(publicURL == null) {
                    publicURL = MSD_CORE_HEQ_Utility.createContentDistributionLink(item.MSD_CORE_Resource_Id__c, 40);
                    mapOfDocIdAndCDLink.put(item.MSD_CORE_Resource_Id__c, publicURL);
                }
                if(item.MSD_CORE_Customization_Id__c != null){
                    item.MSD_CORE_Print_Ready_File__c = publicURL;
                }
                System.debug('publicURL>>>'+publicURL);
                item.MSD_CORE_Content_Distribution_Link__c = publicURL;
                String additionalFieldValue = resourceToAdditionalFieldMap.get(item.MSD_CORE_Resource_Id__c);
                System.debug('additionalFieldValue>>>'+additionalFieldValue);

                if (additionalFieldValue != null && additionalFieldValue.startsWith('069')) {
                    additionalFieldValue = docIdToVersionIdMap.get(additionalFieldValue);
                }

                if(additionalFieldValue != null) {
                    item.MSD_CORE_Print_Ready_File__c = MSD_CORE_HEQ_Utility.createContentDistributionLink(additionalFieldValue, 40);
                }
                System.debug('item.MSD_CORE_Print_Ready_File__c>>>>>>>>'+item.MSD_CORE_Print_Ready_File__c);
                
                orderItemsWithCDL.add(item);
            }
        } catch (Exception e) {
            System.debug('Error in createAllCDL: ' + e.getMessage() + '---' + e.getLineNumber());
            MSD_CORE_HEQ_SystemLoggerService.logEvent(
                'Print',
                'Error',
                'Failed',
                'Error in createAllCDL: ' + e.getMessage() + '---' + e.getLineNumber(),
                'MSD_CORE_HEQ_CartController.createAllCDL'
            );
        }    
        return orderItemsWithCDL;
    }

    @AuraEnabled
    public static String checkPrintStatus(String orderIdValue) {
        
        String returnValue = '';
        try {
            
            Map<String, String> customSettingMap = MSD_CORE_HEQ_Utility.getCustomSettings('Hibbert_Integration');

            String accessToken = MSD_CORE_HEQ_AuthenticationHelper.generateAccessToken(customSettingMap);
            String serviceEndpointUrl = customSettingMap.get('EndpointURL');
            serviceEndpointUrl += customSettingMap.get('orderInquiryServiceSuffix');
            
            Map<Id, Object> mapOrderDetails = new Map<Id, Object>();


            List<MSD_CORE_HEQ_Order__c> orderIdList = [SELECT Id FROM MSD_CORE_HEQ_Order__c WHERE Id =: orderIdValue];

            if(orderIdList.size() > 0){
                MSD_CORE_HEQ_PrintOrderDataHandler.CalloutParameters params = new MSD_CORE_HEQ_PrintOrderDataHandler.CalloutParameters();
                params.accessToken = accessToken;
                params.isRetrieve = true;
                params.orderId = orderIdList[0].Id;
                params.serviceEndpointUrl = serviceEndpointUrl;
                mapOrderDetails = (Map<Id, Object>) MSD_CORE_HEQ_Print_IntegrationHandler.submitOrderCallout(params);
            }

            list<MSD_CORE_HEQ_Order__c> orderList = new list<MSD_CORE_HEQ_Order__c>();
            for(Id orderId : mapOrderDetails.keySet()){
                MSD_CORE_HEQ_Order__c order = new MSD_CORE_HEQ_Order__c (Id = orderId);
                order.MSD_CORE_Order_Failure_Reason__c = '';
                MSD_CORE_HEQ_PrintOrderDataHandler.RetrieveOrderDetails orderResponse = (MSD_CORE_HEQ_PrintOrderDataHandler.RetrieveOrderDetails)mapOrderDetails.get(orderId);
                If(!orderResponse.status.equalsIgnoreCase('Success')){
                    order.MSD_CORE_Integration_Status__c = 'Failed';
                    order.MSD_CORE_Order_Failure_Reason__c = orderResponse.errorMessage;
                }
                else{
                    order.MSD_CORE_Integration_Status__c = 'Completed';
                    order.MSD_CORE_Order_Status__c = orderResponse.responseBody.currentOrderStatus;
                    order.Order_Placement_ID__c = String.valueOf(orderResponse.responseBody.orderEntryId);
                    order.MSD_CORE_Cust_Order_Number__c = orderResponse.responseBody.customerOrderNumber;
                    order.MSD_CORE_Order_Number__c = orderResponse.responseBody.orderNumber;
                    order.MSD_CORE_Order_Shipped_Date__c = orderResponse.responseBody.shippedDate;
                    if(orderResponse.responseBody.shipmentList != NULL && orderResponse.responseBody.shipmentList.size() > 0){
                        order.MSD_CORE_HEQ_Carrier__c = orderResponse.responseBody.shipmentList[0].carrierCode;
                        order.MSD_CORE_HEQ_Tracking_Number__c = orderResponse.responseBody.shipmentList[0].trackNo;
                    }                
                    order.MSD_CORE_CreatedDate__c = orderResponse.responseBody.createdOn;
                    order.MSD_CORE_CreatedBy__c = String.valueOf(orderResponse.responseBody.createdBy);                
                    order.MSD_CORE_OrderType__c = orderResponse.responseBody.orderType;
                    order.MSD_CORE_OrderedDate__c = orderResponse.responseBody.orderedDate;
                    order.MSD_CORE_OrderEntryId__c = String.valueOf(orderResponse.responseBody.orderEntryId);                
                    order.MSD_CORE_UpdatedBy__c = String.valueOf(orderResponse.responseBody.updatedBy);
                    order.MSD_CORE_UpdatedOn__c = orderResponse.responseBody.updatedOn;
                    MSD_CORE_HEQ_Order_Additional_Info__c additionalInfo = MSD_CORE_HEQ_PrintOrderDataHandler.createAdditionalOrderInfo(orderResponse.responseBody.additionalInfo);
                    additionalInfo.MSD_Core_HEQ_Order__c = order.Id;       
                }
                orderList.add(order);
            }
            if(!orderList.isEmpty()){
                Database.update(orderList, false);
                returnValue = 'Success';
            } else {
                returnValue = 'Error';
            }

        } catch (Exception e) {
            System.debug('Error in checkPrintStatus: ' + e.getMessage());
            returnValue = 'Error in checkPrintStatus: ' + e.getMessage() + '--' + e.getLineNumber();

            throw new AuraHandledException('Error in checkPrintStatus: ' + e.getMessage());
        }
        return returnValue;

    }
    
    // private static OrderItemWrapper createAllCDL(List<MSD_CORE_HEQ_Order_Items__c> orderItemList, String orderId) {

    //     try {
    //         List<MSD_CORE_HEQ_Order_Items__c> orderItemsWithCDL = new List<MSD_CORE_HEQ_Order_Items__c>();
    //         List<String> itemsWithNullResourceId = new List<String>();
    //         Set<Id> resourceIds = new Set<Id>();
        
    //         for (MSD_CORE_HEQ_Order_Items__c item : orderItemList) {
    //             System.debug('item.MSD_CORE_Resource_Id__c>>>'+item.MSD_CORE_Resource_Id__c);
    //             if (item.MSD_CORE_Resource_Id__c != null) {
    //                 resourceIds.add(item.MSD_CORE_Resource_Id__c);
    //             } 
    //         }

    //         Map<Id, String> resourceToAdditionalFieldMap = new Map<Id, String>();
    //         List<Id> contentDocumentIds = new List<Id>();
    //         Map<Id, Id> contentDocToLatestVersionMap = new Map<Id, Id>();

    //         List<ContentVersion> contentVersions = [
    //             SELECT Id, Title, MSD_CORE_Print_Ready_File_Id__c, MSD_CORE_Fulfillment_Method__c, MSD_CORE_Resource_Code__c 
    //             FROM ContentVersion 
    //             WHERE Id IN :resourceIds AND MSD_CORE_Is_Active__c = true
    //         ];

    //         for (ContentVersion resource : contentVersions) {
    //             if (resource.MSD_CORE_Print_Ready_File_Id__c != null && 
    //                 resource.MSD_CORE_Print_Ready_File_Id__c.startsWith('069')) {
    //                 contentDocumentIds.add((Id)resource.MSD_CORE_Print_Ready_File_Id__c);
    //             }
    //         }

    //         if (!contentDocumentIds.isEmpty()) {
    //             for (ContentDocument doc : [
    //                 SELECT Id, LatestPublishedVersionId 
    //                 FROM ContentDocument 
    //                 WHERE Id IN :contentDocumentIds
    //             ]) {
    //                 contentDocToLatestVersionMap.put(doc.Id, doc.LatestPublishedVersionId);
    //             }
    //         }

    //         for (ContentVersion resource : contentVersions) {
    //             String fileId = resource.MSD_CORE_Print_Ready_File_Id__c;
                
    //             if (fileId != null) {
    //                 if (fileId.startsWith('068')) {
    //                     resourceToAdditionalFieldMap.put(resource.Id, fileId);
    //                 } else if (fileId.startsWith('069')) {
    //                     Id latestVersionId = contentDocToLatestVersionMap.get((Id)fileId);
    //                     if (latestVersionId != null) {
    //                         resourceToAdditionalFieldMap.put(resource.Id, latestVersionId);
    //                     } else {
    //                         itemsWithNullResourceId.add(resource.MSD_CORE_Resource_Code__c);
    //                     }
    //                 } else {
    //                     System.debug('is wrong Print Ready File Id');
    //                     itemsWithNullResourceId.add(resource.MSD_CORE_Resource_Code__c);
    //                 }
    //             } else {
    //                 System.debug('is blank Print Ready File');
    //                 itemsWithNullResourceId.add(resource.MSD_CORE_Resource_Code__c);
    //             }
    //         }


    //         for (MSD_CORE_HEQ_Order_Items__c item : orderItemList) {
    //             if (item.MSD_CORE_Resource_Id__c == null) continue;
        
    //             String publicURL = mapOfDocIdAndCDLink.get(item.MSD_CORE_Resource_Id__c);
    //             if (publicURL == null) {
    //                 publicURL = MSD_CORE_HEQ_Utility.createContentDistributionLink(item.MSD_CORE_Resource_Id__c, 40);
    //                 mapOfDocIdAndCDLink.put(item.MSD_CORE_Resource_Id__c, publicURL);
    //             }
        
    //             if (item.MSD_CORE_Customization_Id__c != null) {
    //                 item.MSD_CORE_Print_Ready_File__c = publicURL;
    //             }
        
    //             item.MSD_CORE_Content_Distribution_Link__c = publicURL;

    //             String additionalFieldValue = resourceToAdditionalFieldMap.get(item.MSD_CORE_Resource_Id__c);
    //             if (additionalFieldValue != null) {
    //                 item.MSD_CORE_Print_Ready_File__c = MSD_CORE_HEQ_Utility.createContentDistributionLink(additionalFieldValue, 40);
    //             }
        
    //             orderItemsWithCDL.add(item);
    //         }
        
    //         if (!itemsWithNullResourceId.isEmpty()) {
    //             String errorItemNames = String.join(itemsWithNullResourceId, ', ');
    //             System.debug('>>>>>errorItemNames>>>>>' + errorItemNames);
    //             createMissingResourceTask(errorItemNames, orderId);
    //         }
        
    //         Boolean isError = !itemsWithNullResourceId.isEmpty();
    //         String errorItemNames = String.join(itemsWithNullResourceId, ', ');
    //         String errorString = isError
    //             ? System.Label.MSD_CORE_HEQ_PrintFileMissing + '  ' + 
    //             errorItemNames + '. ' + System.Label.MSD_CORE_HEQ_PrintReachOutAdmin
    //             : '';
    //         System.debug('errorString>>>>'+errorString);

    //         return new OrderItemWrapper(isError, errorString, orderItemsWithCDL);

    //     } catch (Exception e) {
    //         System.debug('Error in createAllCDL: ' + e.getMessage() + '-----' +e.getLineNumber());
    //         return new OrderItemWrapper(true, e.getMessage(), new List<MSD_CORE_HEQ_Order_Items__c>());
    //     }
    // }
    

    public class OrderItemWrapper {
        @AuraEnabled public Boolean isError { get; set; }
        @AuraEnabled public String errorString { get; set; }
        @AuraEnabled public List<MSD_CORE_HEQ_Order_Items__c> orderItemList { get; set; }
        
        public OrderItemWrapper(Boolean isError, String errorString, List<MSD_CORE_HEQ_Order_Items__c> orderItemList) {
            this.isError = isError;
            this.errorString = errorString;
            this.orderItemList = orderItemList;
        }
    }

    // @future
    // public static void createMissingResourceTask(String orderItemNames, String orderId) {
    //     try {
    //         String adminIds = System.Label.MSD_CORE_HEQ_AdminID;
    //         List<String> adminIdList = new List<String>();

    //         if (String.isNotBlank(adminIds)) {
    //             if (adminIds.contains(',')) {
    //                 for (String idStr : adminIds.split(',')) {
    //                     idStr = idStr.trim();
    //                     if (String.isNotBlank(idStr)) {
    //                         adminIdList.add(idStr);
    //                     }
    //                 }
    //             } else {
    //                 String trimmedId = adminIds.trim();
    //                 if (String.isNotBlank(trimmedId)) {
    //                     adminIdList.add(trimmedId);
    //                 }
    //             }
    //         }

    //         List<User> adminUsers = [
    //             SELECT Id
    //             FROM User
    //             WHERE Id IN :adminIdList
    //         ];

    //         List<Task> tasksToInsert = new List<Task>();
    //         for(User adminUser : adminUsers) {
    //             Task t = new Task(
    //                 Subject = System.Label.MSD_CORE_HEQ_TaskSubject,
    //                 Description = System.Label.MSD_CORE_HEQ_TaskDescription + ' \n' + orderItemNames,
    //                 OwnerId = adminUser.Id,
    //                 Status = 'New',
    //                 Priority = 'High',
    //                 WhatId = orderId
    //             );

    //             tasksToInsert.add(t);

    //         }
    //         if (!tasksToInsert.isEmpty()) {
    //             insert tasksToInsert;
    //         }
    //     } catch (Exception e) {
    //         System.debug('Error creating task in future method: ' + e.getMessage() +'----'+e.getLineNumber());
    //     }
    // }
    
}