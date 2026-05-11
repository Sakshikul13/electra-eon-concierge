import { LightningElement, wire } from 'lwc';
import { getRecord, getFieldValue } from 'lightning/uiRecordApi';
import Id from '@salesforce/user/Id';
import CONTACT_ID from '@salesforce/schema/User.ContactId';
import FIRST_NAME from '@salesforce/schema/Contact.FirstName';
import LAST_NAME from '@salesforce/schema/Contact.LastName';
import EMAIL from '@salesforce/schema/Contact.Email';
import PHONE from '@salesforce/schema/Contact.Phone';
import ACCOUNT_ID from '@salesforce/schema/Contact.AccountId';
import PREFERRED_MODEL from '@salesforce/schema/Account.Preferred_Vehicle__c';

const USER_FIELDS = [CONTACT_ID];
const CONTACT_FIELDS = [FIRST_NAME, LAST_NAME, EMAIL, PHONE, ACCOUNT_ID];
const ACCOUNT_FIELDS = [PREFERRED_MODEL];

export default class UserAndLocationCapture extends LightningElement {
    userId = Id;
    contactId;
    accountId;
    fname;
    lname;
    email;
    phone;
    preferredModel;
    latitude;
    longitude;
    city;
    zip;

    connectedCallback() {
        console.log('[LWC] Component loaded. Starting location capture...');
        this.getLocation();
    }

    @wire(getRecord, { recordId: '$userId', fields: USER_FIELDS })
    wiredUser({ error, data }) {
        console.log('[LWC] wiredUser called - userId:', this.userId);
        if (data) {
            this.contactId = getFieldValue(data, CONTACT_ID);
            console.log('[LWC] ✅ Found User ContactId:', this.contactId);
            console.log('[LWC] User record data:', data);
        } else if (error) {
            console.error("[LWC] ❌ Error loading user record: ", error);
        }
    }

    @wire(getRecord, { recordId: '$contactId', fields: CONTACT_FIELDS })
    wiredContact({ error, data }) {
        console.log('[LWC] wiredContact called - contactId:', this.contactId);
        if (data) {
            this.fname = getFieldValue(data, FIRST_NAME);
            this.lname = getFieldValue(data, LAST_NAME);
            this.email = getFieldValue(data, EMAIL);
            this.phone = getFieldValue(data, PHONE);
            this.accountId = getFieldValue(data, ACCOUNT_ID);
            console.log('[LWC] ✅ Contact Data successfully fetched:', {
                First_Name: this.fname,
                Last_Name: this.lname,
                Email: this.email,
                Phone: this.phone,
                AccountId: this.accountId
            });
            console.log('[LWC] Contact record data:', data);
            this.dispatchCombinedEvent();
        } else if (error) {
            console.error("[LWC] ❌ Error loading contact details:", error);
        }
    }

    @wire(getRecord, { recordId: '$accountId', fields: ACCOUNT_FIELDS })
    wiredAccount({ error, data }) {
        console.log('[LWC] wiredAccount called - accountId:', this.accountId);
        if (data) {
            this.preferredModel = getFieldValue(data, PREFERRED_MODEL);
            console.log('[LWC] ✅ Preferred Model from Account:', this.preferredModel);
            console.log('[LWC] Account record data:', data);
            this.dispatchCombinedEvent();
        } else if (error) {
            console.error("[LWC] ❌ Error loading account details:", error);
        }
    }

    getLocation() {
        console.log('[LWC] getLocation() called');
        if (navigator.geolocation) {
            console.log('[LWC] Geolocation is supported');
            navigator.geolocation.getCurrentPosition(
                (position) => {
                    this.latitude = position.coords.latitude;
                    this.longitude = position.coords.longitude;
                    console.log('[LWC] ✅ GPS Coordinates captured:', {
                        Lat: this.latitude,
                        Lon: this.longitude
                    });
                    this.reverseGeocode(this.latitude, this.longitude);
                },
                (error) => {
                    console.error('[LWC] ❌ Location error:', error);
                    this.dispatchCombinedEvent();
                }
            );
        } else {
            console.error('[LWC] ❌ Geolocation not supported by this browser');
            this.dispatchCombinedEvent();
        }
    }

    reverseGeocode(lat, lon) {
        console.log('[LWC] Calling Nominatim API for City/Zip...');
        const url = `https://nominatim.openstreetmap.org/reverse?lat=${lat}&lon=${lon}&format=json`;
        fetch(url, { headers: { 'Accept': 'application/json' } })
            .then(response => response.json())
            .then(data => {
                const address = data.address || {};
                this.city = address.city || address.town || address.village || null;
                this.zip = address.postcode || null;
                console.log('[LWC] Geocoding API Response:', {
                    City: this.city,
                    Zip: this.zip
                });
                this.dispatchCombinedEvent();
            })
            .catch(error => {
                console.error('[LWC] Reverse geocoding error:', error);
                this.dispatchCombinedEvent();
            });
    }

    dispatchCombinedEvent() {
        const payload = {
            fname: this.fname,
            lname: this.lname,
            email: this.email,
            phone: this.phone,
            preferredModel: this.preferredModel,
            latitude: this.latitude,
            longitude: this.longitude,
            city: this.city,
            zip: this.zip
        };
        console.log('[LWC] Dispatching combined userInfo event to Head Markup', payload);
        const event = new CustomEvent('userInfo', {
            detail: payload,
            bubbles: true,
            composed: true
        });
        window.dispatchEvent(event);
    }
}
