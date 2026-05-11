# Twilio SMS Flow Usage Guide

Guide to using SMS messaging in the Electra Eon Concierge booking flow.

## Overview

SMS messages are sent at key points in the booking flow:
- Booking confirmation
- Appointment reminders
- Cancellation notices

## SMS Flow Integration

### Booking Confirmation SMS

Sent immediately after booking is created:

```
Hi [Name]! Your test drive is confirmed.
Date: [Date] | Time: [Time]
Location: [Dealer]
Confirmation: [Number]
```

### Reminder SMS

Sent 24 hours before appointment:

```
Reminder: Test drive tomorrow at [Time] at [Dealer Name]
Confirmation: [Number]
```

## Configuration

### 1. Set Up Twilio Credentials

In Salesforce, create a Custom Metadata Type record:

- **Label**: TwilioConfig
- **Account_SID__c**: Your Twilio Account SID
- **Auth_Token__c**: Your Twilio Auth Token
- **Phone_Number__c**: Your Twilio phone number

### 2. Create Named Credential

1. Go to Setup → Named Credentials
2. Create "TwilioCredential" with:
   - **URL**: https://api.twilio.com
   - **Client ID**: Account SID
   - **Client Secret**: Auth Token

### 3. Configure Flow

The `Send_Confirmation_SMS_Mail` flow handles SMS sending:

1. Go to Flows → Send_Confirmation_SMS_Mail
2. Update the SMS action with:
   - **To**: Customer phone number
   - **From**: Your Twilio phone number
   - **Body**: Message template

## Sending SMS Programmatically

### Using SendSMSAction

```apex
SendSMSAction action = new SendSMSAction();
action.phoneNumber = '+91XXXXXXXXXX';
action.message = 'Your test drive is confirmed!';
action.messageType = 'SMS';

// Execute action
```

### Using TwilioSMSService

```apex
TwilioSMSService service = new TwilioSMSService();
service.sendSMS(
    phoneNumber,
    message,
    fromNumber
);
```

## Message Templates

### Confirmation Template

```
Hi [Name]! Your test drive is confirmed.
📅 [Date] | ⏰ [Time]
📍 [Dealer Name]
Confirmation: [Number]
```

### Reminder Template

```
Reminder: Test drive tomorrow at [Time]
Location: [Dealer Name]
Confirmation: [Number]
```

### Cancellation Template

```
Your test drive on [Date] at [Dealer Name] has been cancelled.
Please contact us to reschedule.
```

## Best Practices

1. **Always include confirmation number** - Helps customer track booking
2. **Keep messages under 160 characters** - Avoids SMS splitting
3. **Use clear formatting** - Emojis and line breaks improve readability
4. **Include dealer contact** - Helps customer reach dealer if needed
5. **Send at appropriate times** - Avoid late night messages
6. **Handle opt-outs** - Respect customer preferences

## Troubleshooting

### SMS Not Sending

1. Verify phone number format (must include country code)
2. Check Twilio account has credits
3. Verify credentials in Custom Metadata Type
4. Check flow execution logs

### Message Delivery Issues

1. Verify recipient phone number is valid
2. Check that Twilio number is not blocked
3. Review Twilio logs for delivery status
4. Test with a known working number

### Cost Optimization

- Batch SMS sends to reduce API calls
- Use message templates to reduce character count
- Monitor delivery rates to identify issues
- Consider SMS vs WhatsApp based on customer preference

## Monitoring

### Check SMS Delivery Status

1. Go to Twilio Console → Logs → Messages
2. Filter by phone number or date range
3. Review delivery status and error codes

### Salesforce Logs

1. Go to Setup → Logs → Debug Logs
2. Filter by class: `SendSMSAction` or `TwilioSMSService`
3. Review execution logs for errors

---

**Need help? Check [CONTACT.md](../CONTACT.md) or open an issue on GitHub! ⚡**
