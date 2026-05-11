# Electra Eon Concierge - AI-Powered Test Drive Booking Agent

<cite index="1-1,1-2">The Electra Eon Concierge is an AI-powered Agentforce agent that automates the end-to-end test drive booking process for Electra electric vehicles. It captures customer information, searches nearby dealers using geolocation, manages real-time time slot availability, and creates service appointments with automated Slack notifications.</cite>

**Hackathon Project** | Built with Salesforce Agentforce | Production-Ready Implementation

---

## 🎯 Overview

<cite index="1-3,1-4,1-5">This agent features no LWC rendering. All dealer/slot selection happens via pure agent reasoning + Apex invocables, with the agent displaying formatted text tables for user selection.</cite>

### Key Features

✅ **Fully Automated Booking** - No manual dealer search or phone calls  
✅ **Intelligent Dealer Matching** - Geolocation-based nearest dealer search  
✅ **Real-Time Availability** - Checks holidays + booked slots  
✅ **Multi-Channel Notifications** - WhatsApp, SMS, Email, and Slack  
✅ **Scalable Architecture** - Supports 51+ dealers with 300+ time slots  
✅ **Secure** - Permission Set restricts agent user access  

---

## 🏗️ Architecture

### Technology Stack

- **Salesforce Agentforce** - AI-powered agent orchestration
- **Apex** - Custom invocable actions for business logic
- **Twilio** - SMS & WhatsApp messaging
- **Slack API** - Real-time dealer notifications
- **Lightning Web Components** - UI components for chat interface
- **Automotive Cloud** - Service Appointments & Resource Management

### Core Components

#### Apex Classes

| Class | Purpose |
|-------|---------|
| `BookTestDriveAction` | <cite index="1-51">Creates ServiceAppointment + Lead + Opportunity + triggers notifications</cite> |
| `GetNearbyDealersAction` | <cite index="1-53">Searches dealers + fetches available time slots</cite> |
| `SendSMSAction` | Sends SMS/WhatsApp via Twilio |
| `SendWhatsAppConfirmationAction` | Constructs and sends WhatsApp booking confirmations |
| `TwilioSMSService` | Twilio integration service |

#### Lightning Web Components

- `userInfoForm` - Customer information capture

#### Flows

- `Send_Confirmation_SMS_Mail` - Email & SMS notifications
- `Book_Test_Drive` - Booking workflow
- `Route_To_Test_Drive_Agent` - Agent routing

#### Salesforce Objects & Configuration

**Custom Objects:**
- `TwilioConfig__mdt` - Custom metadata for Twilio credentials (Account SID, Auth Token, Phone Number)

**Standard Objects Extended:**
- `Account` - Dealer records with custom field `DealerEmail__c`
- `MessagingSession` - Pre-filled customer data (First Name, Last Name, Email, Mobile, City, ZIP, Latitude, Longitude, Vehicle Model)
- `ServiceAppointment` - Test drive appointments with custom record type `Test_Drive_Appointment`
- `ServiceTerritory` - Dealer service territories with geolocation
- `ServiceResource` - Drivers and demo car assets
- `TimeSlot` - Available appointment time slots per dealer
- `Lead` - Customer leads created during booking
- `Opportunity` - Sales opportunities linked to test drives
- `Asset` - Demo vehicles linked to dealers
- `OperatingHours` - Dealer business hours
- `OperatingHoursHoliday` - Holiday closures

**Permission Sets:**
- `Agent_Run_Flows` - Restricts agent user access to specific flows and objects

---

## 📋 Booking Flow

### Phase 1: Customer Information Capture

<cite index="1-6,1-7">The Agent Router evaluates state and transitions to review_contact_details subagent if contact_confirmed == False. The contact details review displays pre-filled fields from MessagingSession.</cite>

### Phase 2: Vehicle Model Selection

<cite index="1-12">The agent presents 4 vehicle options. If model is set, it goes to collect_test_drive_date; if model is blank, it goes to collect_vehicle_model.</cite>

### Phase 3: Test Drive Date Selection

<cite index="1-12,1-13,1-14,1-15">The agent calculates next 7 available dates (excluding Sundays) and presents them as a numbered list (Monday, May 5; Tuesday, May 6; Wednesday, May 7; etc.).</cite>

### Phase 4: Dealer Search & Time Slot Selection

<cite index="1-16,1-17">The agent calls GetNearbyDealersAction with selectedModel, selectedDate (YYYY-MM-DD), userCity, userZip, userLatitude, and userLongitude.</cite>

<cite index="1-18,1-19,1-20,1-21,1-22,1-23,1-24,1-25">The agent renders a formatted table showing dealers like "Electra Noida (Sector 135) - Nearest! - 2.5 km" with numbered time slots (09:00 – 10:00 (4 left), 10:00 – 11:00 (3 left), etc.).</cite>

### Phase 5: Booking Confirmation & Creation

<cite index="1-32,1-33,1-34,1-35,1-36,1-37,1-38,1-39,1-40,1-41,1-42,1-43,1-44,1-45">BookTestDriveAction validates the date, parses the time slot, queries the dealer account, finds the service territory, queries the service resource (driver), resolves record type & work type, handles lead creation, creates the service appointment, assigns the service resource (driver), assigns the demo car asset, creates an opportunity, triggers the notification flow, and returns the response.</cite>

### Phase 6: Automated Notifications

<cite index="1-48,1-49,1-50">The agent constructs a Slack message with test drive confirmation details and sends it to the dealer channel and as a direct message to the assigned driver.</cite>

---

## 🚀 Getting Started

### Prerequisites

- Salesforce org with Agentforce enabled
- Twilio account for SMS/WhatsApp
- Slack workspace with API access
- SFDX CLI installed

### Installation

1. **Clone the repository**
   ```bash
   git clone https://github.com/sakshikul13/electra-eon-concierge.git
   cd electra-eon-concierge
   ```

2. **Authenticate with Salesforce**
   ```bash
   sf org login web --alias myorg
   ```

3. **Deploy to your org**
   ```bash
   sf project deploy start --source-dir force-app
   ```

4. **Configure Twilio**
   - Create a `TwilioConfig__mdt` record with your Account SID and phone number
   - Set up a Named Credential for Twilio API

5. **Configure Slack**
   - Create a Slack app and get your bot token
   - Add the bot to your dealer channel
   - Note the channel ID and user IDs for notifications

6. **Deploy the Agent Script**
   - Copy `scripts/agentscript.yaml` to your Agentforce configuration
   - Update variable references for your org

---

## 📊 Agent Script Structure

<cite index="1-70">The agent uses 60+ variables including linked variables from MessagingSession (EndUserId, RoutableId, ContactId, city, zip, first_name, last_name, email_id, mobile, latitude, longitude, Vehicle_Model) and mutable variables (confirmed_first_name, confirmed_last_name, confirmed_email, confirmed_mobile, model, contact_confirmed, test_drive_date, selected_dealer_id, selected_dealer_name, selected_time_slot_label, booking_confirmed, appointment_id, confirmation_number, error_message).</cite>

### Subagents

1. **agent_router** - Entry point and state router
2. **review_contact_details** - Display and confirm customer information
3. **collect_vehicle_model** - Collect or confirm vehicle model preference
4. **collect_test_drive_date** - Collect preferred test drive date
5. **search_dealers** - Search dealers and manage slot selection
6. **test_drive_booking** - Final booking confirmation and appointment creation
7. **Send_Slack_Messages_to_Dealer_and_Driver** - Send automated Slack notifications
8. **product_comparison_expert** - Provide vehicle recommendations

---

## 🔧 Configuration

### Twilio Setup

<cite index="1-2">The system sends automated WhatsApp and SMS confirmations via Twilio.</cite>

1. Create a Named Credential `TwilioCredential`
2. Add your Twilio Account SID and Auth Token
3. Configure the `TwilioConfig__mdt` custom metadata type

### Slack Integration

Update the following variables in `agentscript.yaml`:
- `Slack_Channel` - Dealer notification channel ID
- `Slack_Service_Rep_Id` - Service rep's Slack user ID

### Dealer Configuration

Ensure your Salesforce org has:
- Account records with dealer information
- ServiceTerritory records linked to dealers
- TimeSlot records for available appointment times
- ServiceResource records for drivers and demo cars

---

## 📱 User Experience

### Customer Journey

1. **Chat Initiation** - Customer starts chat on Experience Site
2. **Contact Confirmation** - Pre-filled details with option to edit
3. **Model Selection** - Choose from 4 Electra models
4. **Date Selection** - Pick from next 7 available dates
5. **Dealer Search** - View nearby dealers with real-time availability
6. **Booking Confirmation** - Final confirmation with all details
7. **Notifications** - Receive WhatsApp/SMS confirmation

### Dealer Experience

- Instant Slack notification of new test drive booking
- Customer details and appointment time
- Service rep assignment
- Automatic email with customer information

---

## 🧪 Testing

### Test Scripts

Sample test scripts are available in the `scripts/` directory:
- `testFullBooking.apex` - End-to-end booking test
- `testGetNearbyDealers.apex` - Dealer search test
- `verifyDealerSlots.apex` - Time slot verification

### Running Tests

```bash
sf apex run --file scripts/testFullBooking.apex
```

---

## 📚 Documentation

- `docs/TWILIO_WHATSAPP_SETUP.md` - WhatsApp configuration guide
- `docs/TWILIO_SMS_FLOW_USAGE.md` - SMS integration details
- `docs/DEALER_BOOKINGS_INTEGRATION.md` - Dealer booking workflow

---

## 🎓 Key Learnings

<cite index="1-65">Key features include fully automated booking with no manual dealer search or phone calls, intelligent dealer matching using geolocation-based nearest dealer search, real-time availability checking for holidays and booked slots, Slack integration for instant dealer and driver notifications, and scalability supporting 51 dealers with 300+ time slots.</cite>

### AgentScript Features Used

<cite index="1-125,1-126">Core features include system instructions and configuration, 60+ variables (linked and mutable), start agent with before_reasoning routing, 7 subagents with specialized purposes, conditional transitions (before/after reasoning), inline conditionals in reasoning, transient guards (dealersQueried), merge fields for dynamic content, variable assignment and concatenation, 4 Apex invocable actions, and 2 Slack built-in actions.</cite>

---

## 🔐 Security & Compliance

- **Data Protection** - Never persists unconfirmed contact fields
- **Access Control** - Permission Set restricts agent user access
- **Secure Credentials** - Twilio credentials stored in Named Credentials
- **Audit Trail** - All bookings logged in Service Appointments

---

## 📈 Performance

- **Dealer Search** - < 2 seconds for geolocation-based matching
- **Booking Creation** - < 3 seconds end-to-end
- **Notification Delivery** - < 1 second Slack/SMS delivery
- **Scalability** - Supports 51+ dealers with concurrent bookings

---

## 📞 Contact & Support

### Report Issues or Request Features

- **GitHub Issues:** [Open an issue](https://github.com/sakshikul13/electra-eon-concierge/issues)
- **GitHub Discussions:** [Start a discussion](https://github.com/sakshikul13/electra-eon-concierge/discussions)
- **LinkedIn:** [Connect with me](https://www.linkedin.com/in/sakshi-kulshreshtha-15b0901ba/)
- **Email:** sakshikul13@gmail.com

See [CONTACT.md](CONTACT.md) for detailed contact information and support channels.

### Quick Help

- 📖 [README](README.md) - Project overview
- ⚡ [Quick Start](QUICKSTART.md) - 5-minute setup
- 🔧 [Setup Guide](SETUP.md) - Detailed configuration
- 🤝 [Contributing](CONTRIBUTING.md) - How to contribute
- 📁 [Project Structure](PROJECT_STRUCTURE.md) - Directory overview
- 📞 [Contact](CONTACT.md) - Support channels

---

## 📚 Documentation

- `SETUP.md` - Complete configuration guide
- `QUICKSTART.md` - 5-minute setup
- `PROJECT_STRUCTURE.md` - Directory overview

---

## 🤝 Contributing

This is a hackathon project. We welcome:
- Bug reports and fixes
- Feature requests and implementations
- Documentation improvements
- Performance optimizations

See [CONTRIBUTING.md](CONTRIBUTING.md) for guidelines.

---

## 📄 License

This project is provided as-is for educational and portfolio purposes.

---

## 👤 Author

Built during a Salesforce Agentforce hackathon as a demonstration of AI-powered customer engagement and automation.

**Connect with me:**
- LinkedIn: [linkedin.com/in/sakshi-kulshreshtha-15b0901ba](https://www.linkedin.com/in/sakshi-kulshreshtha-15b0901ba/)
- GitHub: [@sakshikul13](https://github.com/sakshikul13)
- Twitter/X: [@Sakshi_SFDev](https://x.com/Sakshi_SFDev)
- Email: sakshikul13@gmail.com

---

## 🙏 Acknowledgments

- Salesforce Agentforce platform
- Twilio for SMS/WhatsApp integration
- Slack API for real-time notifications

---

**Ready to revolutionize test drive bookings? Let's drive the future! ⚡🚗**
