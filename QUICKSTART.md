# Quick Start Guide - 5 Minutes

Get the Electra Eon Concierge up and running in your Salesforce org in 5 minutes.

## Prerequisites

- Salesforce org with Agentforce enabled
- Salesforce CLI (SFDX) installed
- Git installed
- Twilio account (for SMS/WhatsApp)
- Slack workspace (for notifications)

## Installation Steps

### 1. Clone the Repository (1 min)

```bash
git clone https://github.com/sakshikul13/electra-eon-concierge.git
cd electra-eon-concierge
npm install
```

### 2. Create a Scratch Org (1 min)

```bash
sf org login web --alias myorg
sf org create scratch --definition-file config/project-scratch-def.json --alias dev
```

### 3. Deploy Code (1 min)

```bash
sf project deploy start --source-dir force-app --target-org dev
```

### 4. Configure Twilio (1 min)

1. Go to Setup → Custom Metadata Types → TwilioConfig
2. Create a new record with:
   - **Account SID**: Your Twilio Account SID
   - **Auth Token**: Your Twilio Auth Token
   - **Phone Number**: Your Twilio phone number

### 5. Configure Slack (1 min)

1. Create a Slack app at api.slack.com
2. Get your Bot Token
3. In Salesforce, create a Named Credential for Slack with your bot token
4. Note your channel ID and user IDs for notifications

## Verify Installation

```bash
# Run tests
sf apex run --file scripts/testFullBooking.apex

# Check deployment
sf project retrieve start --source-dir force-app
```

## Next Steps

- Read [SETUP.md](SETUP.md) for detailed configuration
- Check [README.md](README.md) for full documentation
- See [CONTRIBUTING.md](CONTRIBUTING.md) to contribute

## Troubleshooting

**Deployment fails?**
- Ensure Agentforce is enabled in your org
- Check that all dependencies are installed: `npm install`

**Tests fail?**
- Verify Twilio credentials are configured
- Check that dealer data exists in your org

**Need help?**
- Open an issue on GitHub
- Check [CONTACT.md](CONTACT.md) for support channels

---

**Ready to book test drives? You're all set! ⚡**
