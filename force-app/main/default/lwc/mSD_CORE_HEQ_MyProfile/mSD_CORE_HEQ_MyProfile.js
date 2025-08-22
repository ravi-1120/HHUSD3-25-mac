import { LightningElement, track, api } from 'lwc';
import { NavigationMixin } from 'lightning/navigation';

//Apex References
import getuser from '@salesforce/apex/MSD_CORE_HEQ_HeaderController.getuser';

//User ID
import USER_ID from '@salesforce/user/Id';

//Custom Labels
import customerProfileName from '@salesforce/label/c.MSD_CORE_HEQ_CustomerProfile';
import aeProfileName from '@salesforce/label/c.MSD_CORE_HEQ_AEProfile';
import home from '@salesforce/label/c.MSD_CORE_HEQ_Home';
import DefaultCountry from '@salesforce/label/c.MSD_CORE_Default_Country';
import EmailId from '@salesforce/label/c.MSD_CORE_Email';
import FirstName from '@salesforce/label/c.MSD_CORE_First_Name';
import ID from '@salesforce/label/c.MSD_CORE_ID';
import Language from '@salesforce/label/c.MSD_CORE_Language';
import LastName from '@salesforce/label/c.MSD_CORE_Last_Name';
import MyProfile from '@salesforce/label/c.MSD_CORE_My_Profile';
import Phone from '@salesforce/label/c.MSD_CORE_Phone';
import Roles from '@salesforce/label/c.MSD_CORE_HEQ_User_role';
import Timezone from '@salesforce/label/c.MSD_CORE_Time_Zone';
import Designation from '@salesforce/label/c.MSD_CORE_HEQ_Designation';
import Specialty from '@salesforce/label/c.MSD_CORE_HEQ_Specialty';
import LicenseType from '@salesforce/label/c.MSD_CORE_HEQ_License_type';
import LicenseNumber from '@salesforce/label/c.MSD_CORE_HEQ_License_Number';
import Address from '@salesforce/label/c.MSD_CORE_HEQ_Address';

export default class MSD_CORE_HEQ_MyProfile extends NavigationMixin(LightningElement) {
    userId = USER_ID;
    user;
    @track timezoneOptions = [];
    @track selectedTimezone;
    @track languageOptions = [];
    @track selectedLanguage;
    @track userVar;
    @track userChar;
    @track isHEQProfile = false;
    @track userprofilephoto = false;
    @track isCustomer = false;
    showSpinner = false;

    @api profileData;

    labels = {
        home,
        MyProfile,
        ID,
        Roles,
        FirstName,
        LastName,
        Phone,
        EmailId,
        DefaultCountry,
        Language,
        Timezone,
        Designation,
        Specialty,
        LicenseType,
        LicenseNumber,
        Address

    }

    // Calls the loadUserData method to fetch and process user data.

    connectedCallback() {
        this.loadUserData();
        this.dispatchEvent(new CustomEvent("componentInit", {
            bubbles: true,
            composed: true,
            detail: "profile"
        }))
        if (this.profileData) {
            console.log('Profile data received: ', this.profileData);
        }
    }

    // Public method to set the profileData property of the component from an external source.

    @api
    setdata(profileData) {
        this.profileData = profileData;
        console.log('Profile data set via setdata: ', JSON.stringify(this.profileData));
    }

    // Fetches user data from the Apex method getuser using the current userId.

    loadUserData() {
        getuser({ userId: this.userId })
            .then(result => {
                this.userVar = result;
                this.userChar = (this.userVar.FirstName?.charAt(0) ?? '') + (this.userVar.LastName?.charAt(0) ?? '');
                console.log('Original User Data:', result);
                this.user = this.replaceEmptyFields(result);
                this.isHEQProfile = this.userVar.Profile?.Name != customerProfileName;
                this.isCustomer = this.userVar.Profile?.Name == customerProfileName;

                if (this.userVar.FullPhotoUrl.endsWith('005/F')) {
                    this.userprofilephoto = false;
                } else {
                    this.userprofilephoto = true;
                }
                console.log('this.isHEQProfile', this.isHEQProfile);
                console.log('Processed User Data:', this.user);
            })
            .catch(error => {
                console.error('Error fetching user:', error);
            });
    }


    replaceEmptyFields(data) {
        if (data && typeof data === 'object') {
            const updatedData = {};
            for (const field in data) {
                if (data.hasOwnProperty(field)) {
                    updatedData[field] = this.replaceEmptyFields(data[field]);
                }
            }
            console.log('updatedData', JSON.stringify(updatedData));
            return updatedData;
        } else {
            return data !== null && data !== undefined && data !== '' ? data : '';
        }
    }

    // Computed property that returns the user's role name.
    // If no role name is available, it returns an empty string.

    get userRoleName() {
        return this.user && this.user.UserRole && this.user.UserRole.Name ? this.user.UserRole.Name : '';
    }

    // Computed property that returns the user's phone number from the fetched user data.
    // Returns "NA" if the phone number is unavailable.

    get userPhone() {
        return this.user ? this.user.Phone : 'NA';
    }

    // Computed property that retrieves the phone number from the profileData address object.
    // Returns "N/A" if the phone number is unavailable.

    get phone() {
        return this.profileData.address.phone || 'N/A';
    }

    // Computed property that retrieves the license type from the profileData license object.
    // Returns "N/A" if the license type is unavailable.

    get licenseType() {
        return this.profileData.license.licenseType || 'N/A';
    }

    // Computed property that retrieves the license number from the profileData license object.
    // Returns "N/A" if the license number is unavailable.

    get licenseNumber() {
        return this.profileData.license.licenseNumber || 'N/A';
    }

    // Computed property that retrieves the designation from the profileData object.
    // Returns "N/A" if the designation is unavailable.

    get designation() {
        return this.profileData.designation || 'N/A';
    }

    // Navigates the user to the home page using the NavigationMixin.
    redirectToHome() {
        this[NavigationMixin.Navigate]({
            type: 'standard__webPage',
            attributes: {
                url: '/home'
            }
        });
    }

    handleEditProfile() {
        this.showSpinner = true;
        this[NavigationMixin.Navigate]({
            type: 'standard__webPage',
            attributes: {
                url: '/myprofile/edit'
            }
        });
    }

}