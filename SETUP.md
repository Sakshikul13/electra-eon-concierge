# Detailed Setup Guide

Complete configuration guide for the Electra Eon Concierge agent.

## Table of Contents

1. [Salesforce Org Setup](#salesforce-org-setup)
2. [Twilio Configuration](#twilio-configuration)
3. [Slack Integration](#slack-integration)
4. [Dealer Data Setup](#dealer-data-setup)
5. [Agent Script Deployment](#agent-script-deployment)
6. [Testing & Verification](#testing--verification)

---

## Salesforce Org Setup

### Prerequisites

- Salesforce org with Agentforce enabled
- System Administrator access
- Salesforce CLI installed

### Step 1: Create a Scratch Org

```bash
sf org login web --alias myorg
sf org create scratch --definition-file config/project-scratch-def.json --alias dev
```

### Step 2: Deploy Source Code

```bash
sf project deploy start --source-dir force-app --target-org dev
```

This deploys:
- Apex classes (BookTestDriveAction, GetNearbyDealersAction, etc.)
- Lightning Web Components (agentChatLauncher, dealerSlotPicker, userInfoForm)
- Flows (Send_Confirmation_SMS_Mail, Book_Test_Drive, Route_To_Test_Drive_Agent)
- Custom metadata types

### Step 3: Create Permission Set

1. Go to Setup → Permission Sets
2. Create a new Permission Set named "AgentUser"
3. Add permissions:
   - Read/Write on ServiceAppointment
   - Read/Write on Lead
   - Read/Write on Opportunity
   - Read on Account
   - Execute Flows
4. Assign to your test user

### Step 4: Enable Agentforce

1. Go to Setup → Feature Settings → Service → Agentforce
2. Enable Agentforce
3. Create an Agentforce user (if not already created)

---

## Twilio Configuration

### Step 1: Create Twilio Account

1. Sign up at [twilio.com](https://www.twilio.com)
2. Get your Account SID and Auth Token from the dashboard
3. Purchase a phone number for SMS/WhatsApp

### Step 2: Create Named Credential

In Salesforce:

1. Go to Setup → Named Credentials
2. Click "New"
3. Configure:
   - **Label**: TwilioCredential
   - **Name**: TwilioCredential
   - **URL**: https://api.twilio.com
   - **Identity Type**: Named Principal
   - **Authentication Protocol**: OAuth 2.0
   - **Client ID**: Your Twilio Account SID
   - **Client Secret**: Your Twilio Auth Token

### Step 3: Create Custom Metadata Type

1. Go to Setup → Custom Metadata Types
2. Create new type: "TwilioConfig"
3. Add custom fields:
   - **Account_SID__c** (Text)
   - **Auth_Token__c** (Text, Encrypted)
   - **Phone_Number__c** (Phone)

4. Create a record:
   - **Label**: Default
   - **Account SID**: Your Twilio Account SID
   - **Auth Token**: Your Twilio Auth Token
   - **Phone Number**: Your Twilio phone number

### Step 4: Enable WhatsApp (Optional)

1. In Twilio Console, go to Messaging → Try it out → Send an SMS
2. Enable WhatsApp sandbox
3. Send test message to activate

---

## Slack Integration

### Step 1: Create Slack App

1. Go to [api.slack.com/apps](https://api.slack.com/apps)
2. Click "Create New App"
3. Choose "From scratch"
4. Name: "Electra Concierge"
5. Select your workspace

### Step 2: Configure Bot Token

1. Go to OAuth & Permissions
2. Under Scopes, add:
   - `chat:write`
   - `users:read`
   - `channels:read`
3. Copy your Bot Token (starts with `xoxb-`)

### Step 3: Create Named Credential for Slack

In Salesforce:

1. Go to Setup → Named Credentials
2. Click "New"
3. Configure:
   - **Label**: SlackCredential
   - **Name**: SlackCredential
   - **URL**: https://slack.com/api
   - **Identity Type**: Named Principal
   - **Authentication Protocol**: OAuth 2.0
   - **Client Secret**: Your Slack Bot Token

### Step 4: Get Channel & User IDs

1. In Slack, right-click on your dealer channel → "View channel details"
2. Copy the Channel ID (starts with `C`)
3. For user IDs, use Slack API or right-click user profile

### Step 5: Update Agent Script Variables

In your agent script, update:
- `Slack_Channel`: Your dealer channel ID
- `Slack_Service_Rep_Id`: Service rep's Slack user ID

---

## Dealer Data Setup

### Step 1: Create Dealer Accounts

1. Go to Accounts
2. Create Account records for each dealer:
   - **Name**: Dealer name (e.g., "Electra Noida")
   - **BillingStreet**: Dealer address
   - **BillingCity**: City
   - **BillingPostalCode**: Zip code
   - **Phone**: Dealer phone
   - **DealerEmail__c**: Dealer email

### Step 2: Create Service Territories

1. Go to Service Territories
2. Create territory for each dealer:
   - **Name**: Dealer name
   - **Account**: Link to dealer account
   - **Latitude/Longitude**: Dealer location coordinates

### Step 3: Create Service Resources

1. Go to Service Resources
2. Create resource for each driver/demo car:
   - **Name**: Driver name or car ID
   - **Service Territory**: Link to dealer territory
   - **Resource Type**: Person or Equipment

### Step 4: Create Time Slots

1. Go to Time Slots
2. Create slots for each dealer:
   - **Service Territory**: Link to dealer
   - **Start Time**: 09:00 AM
   - **End Time**: 10:00 AM
   - **Capacity**: Number of available slots

### Step 5: Create Work Types

1. Go to Work Types
2. Create "Test Drive" work type:
   - **Name**: Test Drive
   - **Estimated Duration**: 1 hour
   - **Service Territory**: Link to dealers

---

## Agent Script Deployment

### Step 1: Access Agentforce

1. Go to Setup → Feature Settings → Service → Agentforce
2. Click "Agentforce"
3. Click "Create Agent"

### Step 2: Configure Agent

1. **Name**: Electra Eon Concierge
2. **Description**: AI-powered test drive booking agent
3. **Routing**: Route to test drive agent flow

### Step 3: Import Agent Script

1. In agent configuration, go to "Agent Script"
2. Copy content from `scripts/agentscript.yaml`
3. Update variables:
   - Dealer channel ID
   - Service rep user IDs
   - Twilio credentials
   - Slack credentials

### Step 4: Configure Subagents

Create 7 subagents:
1. **agent_router** - Entry point
2. **review_contact_details** - Contact confirmation
3. **collect_vehicle_model** - Model selection
4. **collect_test_drive_date** - Date selection
5. **search_dealers** - Dealer search
6. **test_drive_booking** - Booking confirmation
7. **Send_Slack_Messages_to_Dealer_and_Driver** - Notifications

---

## Testing & Verification

### Step 1: Run Unit Tests

```bash
sf apex run --file scripts/testFullBooking.apex
```

### Step 2: Test Dealer Search

```bash
sf apex run --file scripts/testGetNearbyDealers.apex
```

### Step 3: Verify Time Slots

```bash
sf apex run --file scripts/verifyDealerSlots.apex
```

### Step 4: Manual Testing

1. Open the agent chat interface
2. Start a conversation
3. Follow the booking flow:
   - Confirm contact details
   - Select vehicle model
   - Choose test drive date
   - Select dealer and time slot
   - Confirm booking

### Step 5: Verify Notifications

- Check Slack for dealer notification
- Verify SMS/WhatsApp confirmation sent
- Check email notification received

---

## Troubleshooting

### Deployment Issues

**Error: "Agentforce not enabled"**
- Contact Salesforce support to enable Agentforce in your org

**Error: "Permission denied"**
- Ensure you have System Administrator access
- Check that the Permission Set is assigned to your user

### Twilio Issues

**SMS not sending**
- Verify Twilio credentials in Custom Metadata Type
- Check that phone number is valid
- Ensure Twilio account has credits

**WhatsApp not working**
- Verify WhatsApp sandbox is enabled
- Check that recipient number is registered

### Slack Issues

**Notifications not appearing**
- Verify Slack bot token is correct
- Check that channel ID is valid
- Ensure bot has permission to post in channel

**User mentions not working**
- Verify user ID format (should start with `U`)
- Check that user is in the workspace

### Agent Issues

**Agent not responding**
- Check agent script syntax
- Verify all variables are defined
- Check Apex invocable actions for errors

**Booking not creating**
- Verify dealer data exists
- Check that service territories are linked
- Ensure work types are configured

---

## Next Steps

- Read [README.md](README.md) for full documentation
- Check [CONTRIBUTING.md](CONTRIBUTING.md) to contribute
- See [CONTACT.md](CONTACT.md) for support

---

**Need help? Open an issue on GitHub or contact us! ⚡**
