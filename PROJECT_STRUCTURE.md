# Project Structure

Overview of the Electra Eon Concierge codebase organization.

## Directory Layout

```
electra-eon-concierge/
├── force-app/                          # Salesforce source code
│   └── main/default/
│       ├── classes/                    # Apex classes
│       │   ├── BookTestDriveAction.cls
│       │   ├── GetNearbyDealersAction.cls
│       │   ├── SendSMSAction.cls
│       │   ├── SendWhatsAppConfirmationAction.cls
│       │   └── TwilioSMSService.cls
│       ├── flows/                      # Salesforce Flows
│       │   ├── Book_Test_Drive.flow-meta.xml
│       │   ├── Route_To_Test_Drive_Agent.flow-meta.xml
│       │   └── Send_Confirmation_SMS_Mail.flow-meta.xml
│       ├── lwc/                        # Lightning Web Components
│       │   └── userInfoForm/           # Customer info capture
│       ├── lightningTypes/             # Custom Lightning types
│       │   ├── PreFilledInputFromMessagingSession/
│       │   └── UserInfoForm/
│       └── objects/                    # Salesforce objects
│           └── Account/                # Account object customizations
├── config/
│   └── project-scratch-def.json        # Scratch org definition
├── scripts/                            # Test & utility scripts
│   ├── testFullBooking.apex
│   ├── testGetNearbyDealers.apex
│   ├── verifyDealerSlots.apex
│   └── agentscript.yaml                # Agent script configuration
├── docs/                               # Documentation
│   ├── TWILIO_WHATSAPP_SETUP.md
│   ├── TWILIO_SMS_FLOW_USAGE.md
│   └── DEALER_BOOKINGS_INTEGRATION.md
├── .husky/                             # Git hooks
│   └── pre-commit
├── .vscode/                            # VS Code settings
├── .prettierrc                         # Prettier config
├── .prettierignore                     # Prettier ignore rules
├── .forceignore                        # Salesforce CLI ignore rules
├── .gitignore                          # Git ignore rules
├── package.json                        # Node dependencies & scripts
├── README.md                           # Project overview
├── QUICKSTART.md                       # 5-minute setup guide
├── SETUP.md                            # Detailed configuration
├── CONTRIBUTING.md                     # Contribution guidelines
├── CONTACT.md                          # Support & contact info
├── PROJECT_STRUCTURE.md                # This file
├── LICENSE                             # MIT License
└── .env.example                        # Environment variables template
```

## Key Directories Explained

### `force-app/main/default/`

Main Salesforce source code directory. Contains all metadata that gets deployed to Salesforce.

#### `classes/`

**Apex Classes** - Backend business logic

| Class | Purpose |
|-------|---------|
| `BookTestDriveAction` | Creates ServiceAppointment, Lead, Opportunity; triggers notifications |
| `GetNearbyDealersAction` | Searches dealers by geolocation; fetches available time slots |
| `SendSMSAction` | Sends SMS messages via Twilio |
| `SendWhatsAppConfirmationAction` | Constructs and sends WhatsApp confirmations |
| `TwilioSMSService` | Twilio API integration service |

#### `flows/`

**Salesforce Flows** - Automated workflows

| Flow | Purpose |
|------|---------|
| `Book_Test_Drive` | Main booking workflow |
| `Route_To_Test_Drive_Agent` | Routes customer to agent |
| `Send_Confirmation_SMS_Mail` | Sends SMS & email notifications |

#### `lwc/`

**Lightning Web Components** - Frontend UI components

| Component | Purpose |
|-----------|---------|
| `userInfoForm` | Customer information form |

#### `lightningTypes/`

**Custom Lightning Types** - Data structures for agent

| Type | Purpose |
|------|---------|
| `PreFilledInputFromMessagingSession` | Pre-fills customer data from chat |
| `UserInfoForm` | User information data structure |

#### `objects/`

**Salesforce Objects** - Custom fields and configurations

- `Account/` - Dealer account customizations (DealerEmail__c, etc.)

### `config/`

**Salesforce Configuration**

- `project-scratch-def.json` - Scratch org definition (features, settings)

### `scripts/`

**Test & Utility Scripts**

- `testFullBooking.apex` - End-to-end booking test
- `testGetNearbyDealers.apex` - Dealer search test
- `verifyDealerSlots.apex` - Time slot verification
- `agentscript.yaml` - Agent script configuration (60+ variables, 7 subagents)

### `docs/`

**Documentation**

- `TWILIO_WHATSAPP_SETUP.md` - WhatsApp configuration guide
- `TWILIO_SMS_FLOW_USAGE.md` - SMS integration details
- `DEALER_BOOKINGS_INTEGRATION.md` - Dealer booking workflow

### `.husky/`

**Git Hooks** - Automated checks before commit

- `pre-commit` - Runs linting and formatting

## File Naming Conventions

### Apex Classes

- `PascalCase` for class names
- Suffix with action type: `Action`, `Service`, `Controller`
- Example: `BookTestDriveAction.cls`

### Lightning Web Components

- `kebab-case` for folder names
- `camelCase` for file names
- Example: `agentChatLauncher/agentChatLauncher.js`

### Flows

- `PascalCase_With_Underscores` for flow names
- Example: `Book_Test_Drive.flow-meta.xml`

### Custom Metadata Types

- `PascalCase` for type names
- `snake_case` for field names
- Example: `TwilioConfig__mdt`

## Configuration Files

### `package.json`

Node.js dependencies and npm scripts:

```json
{
  "scripts": {
    "lint": "eslint **/{aura,lwc}/**/*.js",
    "test": "npm run test:unit",
    "prettier": "prettier --write ...",
    "precommit": "lint-staged"
  }
}
```

### `.prettierrc`

Code formatting rules for Apex, HTML, CSS, JSON, etc.

### `.forceignore`

Files to ignore during Salesforce CLI deployment.

### `.gitignore`

Files to ignore in Git (node_modules, .env, credentials, etc.)

## Deployment Flow

```
Local Development
    ↓
Git Commit (pre-commit hook runs linting)
    ↓
Push to GitHub
    ↓
Create Scratch Org
    ↓
Deploy with: sf project deploy start --source-dir force-app
    ↓
Run Tests
    ↓
Manual Testing in Scratch Org
    ↓
Deploy to Production
```

## Development Workflow

1. **Create Feature Branch**
   ```bash
   git checkout -b feature/amazing-feature
   ```

2. **Make Changes**
   - Edit Apex classes in `force-app/main/default/classes/`
   - Update LWC in `force-app/main/default/lwc/`
   - Modify flows in `force-app/main/default/flows/`

3. **Format Code**
   ```bash
   npm run prettier
   ```

4. **Lint Code**
   ```bash
   npm run lint
   ```

5. **Run Tests**
   ```bash
   npm run test
   ```

6. **Commit & Push**
   ```bash
   git add .
   git commit -m "✨ Add amazing feature"
   git push origin feature/amazing-feature
   ```

7. **Create Pull Request**
   - Push to GitHub
   - Open PR with clear description
   - Request review

## Adding New Features

### Adding an Apex Class

1. Create file: `force-app/main/default/classes/MyNewClass.cls`
2. Create metadata: `force-app/main/default/classes/MyNewClass.cls-meta.xml`
3. Add tests in same directory
4. Run: `npm run lint`

### Adding an LWC Component

1. Create folder: `force-app/main/default/lwc/myComponent/`
2. Add files:
   - `myComponent.js`
   - `myComponent.html`
   - `myComponent.css`
   - `myComponent.js-meta.xml`
3. Run: `npm run lint`

### Adding a Flow

1. Create file: `force-app/main/default/flows/My_New_Flow.flow-meta.xml`
2. Edit in Salesforce Flow Builder
3. Deploy with CLI

## Testing Structure

Tests are located alongside source code:

```
force-app/main/default/classes/
├── BookTestDriveAction.cls
├── BookTestDriveAction.cls-meta.xml
├── BookTestDriveActionTest.cls          ← Test class
└── BookTestDriveActionTest.cls-meta.xml
```

Run tests with:
```bash
npm run test
sf apex run --file scripts/testFullBooking.apex
```

## Dependencies

### Node.js Packages

- `eslint` - Code linting
- `prettier` - Code formatting
- `@salesforce/sfdx-lwc-jest` - LWC testing
- `husky` - Git hooks
- `lint-staged` - Pre-commit linting

### Salesforce CLI

- `sf` - Salesforce CLI for deployment and testing

### External Services

- **Twilio** - SMS/WhatsApp messaging
- **Slack** - Notifications
- **Salesforce Agentforce** - AI agent orchestration

## Quick Reference

| Task | Command |
|------|---------|
| Install dependencies | `npm install` |
| Format code | `npm run prettier` |
| Lint code | `npm run lint` |
| Run tests | `npm run test` |
| Deploy to org | `sf project deploy start --source-dir force-app` |
| Create scratch org | `sf org create scratch --definition-file config/project-scratch-def.json --alias dev` |
| Authenticate | `sf org login web --alias myorg` |

---

**Need help navigating the codebase? Check [README.md](README.md) or [CONTACT.md](CONTACT.md)! ⚡**
