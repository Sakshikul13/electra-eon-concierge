# Twilio WhatsApp Setup Guide

Complete guide to configure WhatsApp messaging for the Electra Eon Concierge agent.

## Overview

This guide covers setting up Twilio's WhatsApp API to send booking confirmations and notifications to customers.

## Prerequisites

- Twilio account with WhatsApp enabled
- Twilio phone number
- Salesforce org with Twilio integration configured

## Step-by-Step Setup

### 1. Enable WhatsApp in Twilio

1. Log in to [Twilio Console](https://console.twilio.com)
2. Go to Messaging → Try it out → Send a WhatsApp message
3. Click "Get Started with WhatsApp"
4. Accept the terms and enable WhatsApp sandbox

### 2. Get Your WhatsApp Number

1. In Twilio Console, go to Messaging → WhatsApp
2. Copy your WhatsApp sandbox number (format: `+1234567890`)
3. This is your `TWILIO_WHATSAPP_NUMBER`

### 3. Configure in Salesforce

1. Go to Setup → Custom Metadata Types → TwilioConfig
2. Update the record with:
   - **WhatsApp_Number__c**: Your Twilio WhatsApp number
   - **Account_SID__c**: Your Account SID
   - **Auth_Token__c**: Your Auth Token

### 4. Test WhatsApp Message

Use the `SendWhatsAppConfirmationAction` Apex class:

```apex
SendWhatsAppConfirmationAction action = new SendWhatsAppConfirmationAction();
action.customerPhone = '+91XXXXXXXXXX';
action.dealerName = 'Electra Noida';
action.appointmentTime = '10:00 AM';
action.appointmentDate = '2024-05-15';
action.confirmationNumber = 'CONF-12345';

// Execute the action
```

## Message Templates

### Booking Confirmation

```
Hi [Customer Name]! 🎉

Your test drive is confirmed!

📅 Date: [Date]
⏰ Time: [Time]
📍 Location: [Dealer Name]
🚗 Vehicle: [Model]

Confirmation #: [Confirmation Number]

See you soon! ⚡
```

### Reminder Message

```
Reminder: Your test drive is tomorrow at [Time] at [Dealer Name]!

See you soon! 🚗⚡
```

## Troubleshooting

### Message Not Sending

1. Verify phone number format (must include country code)
2. Check Twilio account has credits
3. Ensure WhatsApp sandbox is enabled
4. Verify Twilio credentials in Salesforce

### Sandbox Limitations

- WhatsApp sandbox has 24-hour message window
- Only pre-approved templates can be sent
- Recipient must send message first to receive replies

### Production Setup

To move from sandbox to production:

1. Request WhatsApp Business Account approval from Twilio
2. Create message templates
3. Update phone numbers in Salesforce
4. Test thoroughly before going live

## Best Practices

- Always include confirmation number in messages
- Keep messages concise and clear
- Include dealer contact information
- Add reminder messages 24 hours before appointment
- Handle opt-out requests properly

---

**Need help? Check [CONTACT.md](../CONTACT.md) or open an issue on GitHub! ⚡**
