# Dealer Bookings Integration Guide

Complete guide to integrating dealer booking management with the Electra Eon Concierge agent.

## Overview

This guide covers how dealer bookings are created, managed, and tracked in Salesforce.

## Booking Flow Architecture

```
Customer Interaction
    ↓
Agent Collects Information
    ↓
GetNearbyDealersAction (Search dealers)
    ↓
Customer Selects Dealer & Time Slot
    ↓
BookTestDriveAction (Create booking)
    ↓
ServiceAppointment Created
    ↓
Lead & Opportunity Created
    ↓
Notifications Sent (SMS, WhatsApp, Slack, Email)
```

## Core Objects

### ServiceAppointment

Main booking record that stores test drive appointment details.

**Key Fields:**
- `Subject`: "Test Drive - [Vehicle Model]"
- `SchedStartTime`: Appointment start time
- `SchedEndTime`: Appointment end time
- `ServiceTerritoryId`: Linked to dealer
- `Status`: "Scheduled", "Completed", "Cancelled"
- `Description`: Customer notes

**Related Records:**
- `ServiceResource`: Driver/Demo car assigned
- `WorkType`: "Test Drive"
- `Account`: Customer account

### Lead

Customer information captured during booking.

**Key Fields:**
- `FirstName`: Customer first name
- `LastName`: Customer last name
- `Email`: Customer email
- `Phone`: Customer phone
- `Company`: "Electra Customer"
- `Status`: "New"

### Opportunity

Sales opportunity created for each booking.

**Key Fields:**
- `Name`: "Test Drive - [Customer Name]"
- `StageName`: "Prospecting"
- `CloseDate`: Test drive date
- `Amount`: Estimated deal value
- `AccountId`: Linked to customer account

## Dealer Data Structure

### Account (Dealer)

Represents a dealer location.

**Required Fields:**
- `Name`: Dealer name (e.g., "Electra Noida")
- `BillingStreet`: Dealer address
- `BillingCity`: City
- `BillingPostalCode`: Zip code
- `Phone`: Dealer phone
- `DealerEmail__c`: Dealer email (custom field)

**Optional Fields:**
- `Latitude__c`: Dealer latitude
- `Longitude__c`: Dealer longitude
- `Operating_Hours__c`: Business hours

### ServiceTerritory

Geographic area served by a dealer.

**Required Fields:**
- `Name`: Territory name
- `AccountId`: Linked dealer account
- `Latitude`: Dealer latitude
- `Longitude`: Dealer longitude

**Optional Fields:**
- `Description`: Territory description
- `IsActive`: Active/inactive status

### ServiceResource

Driver or demo car available for test drives.

**Required Fields:**
- `Name`: Driver name or car ID
- `ServiceTerritoryId`: Linked territory
- `ResourceType`: "Person" or "Equipment"

**Optional Fields:**
- `Email`: Driver email
- `Phone`: Driver phone
- `IsActive`: Active/inactive status

### TimeSlot

Available appointment time slots.

**Required Fields:**
- `ServiceTerritoryId`: Linked territory
- `StartTime`: Slot start time
- `EndTime`: Slot end time
- `Capacity`: Number of available slots

**Optional Fields:**
- `DayOfWeek`: Day of week (Monday, Tuesday, etc.)
- `IsActive`: Active/inactive status

### WorkType

Type of work performed (e.g., "Test Drive").

**Required Fields:**
- `Name`: "Test Drive"
- `EstimatedDuration`: 60 minutes
- `ServiceTerritoryId`: Linked territory

## Setting Up Dealer Data

### 1. Create Dealer Accounts

```apex
Account dealer = new Account(
    Name = 'Electra Noida',
    BillingStreet = 'Sector 135, Noida',
    BillingCity = 'Noida',
    BillingPostalCode = '201305',
    Phone = '+91-120-XXXXXX',
    DealerEmail__c = 'noida@electra.com'
);
insert dealer;
```

### 2. Create Service Territories

```apex
ServiceTerritory territory = new ServiceTerritory(
    Name = 'Electra Noida',
    AccountId = dealer.Id,
    Latitude = 28.5921,
    Longitude = 77.3676
);
insert territory;
```

### 3. Create Service Resources

```apex
ServiceResource resource = new ServiceResource(
    Name = 'Driver - Raj Kumar',
    ServiceTerritoryId = territory.Id,
    ResourceType = 'Person',
    Email = 'raj@electra.com',
    Phone = '+91-98765-XXXXX'
);
insert resource;
```

### 4. Create Time Slots

```apex
TimeSlot slot = new TimeSlot(
    ServiceTerritoryId = territory.Id,
    StartTime = '09:00',
    EndTime = '10:00',
    Capacity = 5
);
insert slot;
```

### 5. Create Work Types

```apex
WorkType workType = new WorkType(
    Name = 'Test Drive',
    EstimatedDuration = 60,
    ServiceTerritoryId = territory.Id
);
insert workType;
```

## Booking Creation Process

### GetNearbyDealersAction

Searches for dealers near customer location.

**Input Parameters:**
- `selectedModel`: Vehicle model
- `selectedDate`: Test drive date (YYYY-MM-DD)
- `userCity`: Customer city
- `userZip`: Customer zip code
- `userLatitude`: Customer latitude
- `userLongitude`: Customer longitude

**Output:**
- List of nearby dealers with available time slots
- Distance from customer location
- Available appointment times

### BookTestDriveAction

Creates the actual booking.

**Input Parameters:**
- `selectedDealerId`: Dealer account ID
- `selectedDate`: Test drive date
- `selectedTimeSlot`: Time slot (e.g., "09:00 - 10:00")
- `customerFirstName`: Customer first name
- `customerLastName`: Customer last name
- `customerEmail`: Customer email
- `customerPhone`: Customer phone
- `vehicleModel`: Selected vehicle model

**Process:**
1. Validates date and time slot
2. Queries dealer account
3. Finds service territory
4. Queries available service resource
5. Creates Lead record
6. Creates Opportunity record
7. Creates ServiceAppointment
8. Assigns service resource
9. Assigns demo car asset
10. Triggers notification flow

**Output:**
- ServiceAppointment ID
- Confirmation number
- Booking details

## Managing Bookings

### View All Bookings

```apex
List<ServiceAppointment> bookings = [
    SELECT Id, Subject, SchedStartTime, SchedEndTime, Status
    FROM ServiceAppointment
    WHERE Subject LIKE '%Test Drive%'
    ORDER BY SchedStartTime DESC
];
```

### Update Booking Status

```apex
ServiceAppointment booking = [
    SELECT Id FROM ServiceAppointment WHERE Id = :appointmentId
];
booking.Status = 'Completed';
update booking;
```

### Cancel Booking

```apex
ServiceAppointment booking = [
    SELECT Id FROM ServiceAppointment WHERE Id = :appointmentId
];
booking.Status = 'Cancelled';
update booking;
```

## Notifications

### Slack Notification

Sent to dealer channel and driver:

```
🎉 New Test Drive Booking!

Customer: [Name]
Phone: [Phone]
Email: [Email]
Date: [Date]
Time: [Time]
Vehicle: [Model]
Confirmation: [Number]
```

### SMS Confirmation

Sent to customer:

```
Hi [Name]! Your test drive is confirmed.
Date: [Date] | Time: [Time]
Location: [Dealer]
Confirmation: [Number]
```

### Email Notification

Sent to dealer and customer with full booking details.

## Reporting & Analytics

### Booking Dashboard

Create a dashboard to track:
- Total bookings by dealer
- Bookings by vehicle model
- Booking completion rate
- Average booking time
- Customer satisfaction

### SOQL Queries

**Bookings by Dealer:**
```apex
SELECT ServiceTerritoryId, COUNT() cnt
FROM ServiceAppointment
WHERE Subject LIKE '%Test Drive%'
GROUP BY ServiceTerritoryId
```

**Bookings by Date:**
```apex
SELECT CALENDAR_MONTH(SchedStartTime) month, COUNT() cnt
FROM ServiceAppointment
WHERE Subject LIKE '%Test Drive%'
GROUP BY CALENDAR_MONTH(SchedStartTime)
```

**Conversion Rate:**
```apex
SELECT COUNT() total,
       COUNT(CASE WHEN Status = 'Completed' THEN 1 END) completed
FROM ServiceAppointment
WHERE Subject LIKE '%Test Drive%'
```

## Troubleshooting

### Booking Not Creating

1. Verify dealer account exists
2. Check service territory is linked
3. Ensure service resource is available
4. Verify time slot has capacity

### Notifications Not Sending

1. Check Slack credentials
2. Verify Twilio configuration
3. Review flow execution logs
4. Check email delivery status

### Dealer Not Found

1. Verify dealer account exists
2. Check latitude/longitude are set
3. Ensure service territory is active
4. Verify distance calculation

## Best Practices

1. **Keep dealer data updated** - Regularly sync dealer information
2. **Monitor time slot capacity** - Prevent overbooking
3. **Track booking metrics** - Monitor completion rates
4. **Handle cancellations** - Implement cancellation workflow
5. **Collect feedback** - Get customer satisfaction data
6. **Optimize routes** - Assign drivers efficiently

---

**Need help? Check [CONTACT.md](../CONTACT.md) or open an issue on GitHub! ⚡**
