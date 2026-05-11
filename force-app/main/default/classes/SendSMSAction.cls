/**
 * SendSMSAction
 * ─────────────────────────────────────────────────────────────────────────────
 * Flow-callable Apex action that sends SMS/WhatsApp via Twilio.
 * Uses TwilioSMSService for consistent handling.
 */
public without sharing class SendSMSAction {

    @InvocableMethod(
        label='Send SMS or WhatsApp via Twilio'
        description='Sends an SMS or WhatsApp message via Twilio. Use in flows after test drive booking.'
    )
    public static void sendSMS(List<SMSRequest> requests) {
        for (SMSRequest req : requests) {
            if (String.isBlank(req.toPhone) || String.isBlank(req.message)) continue;
            
            // Determine channel - default to SMS if not specified
            String channel = String.isNotBlank(req.channel) ? req.channel : 'SMS';
            
            // Use TwilioSMSService for consistent handling
            TwilioSMSService.sendMessage(req.toPhone, req.message, channel);
        }
    }

    public class SMSRequest {
        @InvocableVariable(label='To Phone' required=true
            description='Recipient phone number e.g. +919513215412 or 9513215412')
        public String toPhone;

        @InvocableVariable(label='Message' required=true
            description='SMS or WhatsApp message body')
        public String message;

        @InvocableVariable(label='Channel' 
            description='SMS or WhatsApp (default: SMS)')
        public String channel;
    }
}
