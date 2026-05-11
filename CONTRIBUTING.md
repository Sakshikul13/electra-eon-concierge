# Contributing to Electra Eon Concierge

Thank you for your interest in contributing to this project! This is a hackathon submission showcasing Salesforce Agentforce capabilities.

## Project Status

This is a **portfolio/hackathon project** demonstrating:
- Salesforce Agentforce agent orchestration
- Apex invocable actions
- Multi-channel notifications (WhatsApp, SMS, Slack)
- Geolocation-based dealer matching
- Real-time appointment availability

## How to Contribute

### Reporting Issues

If you find a bug or have a suggestion:

1. Check existing issues first
2. Provide clear description of the issue
3. Include steps to reproduce (if applicable)
4. Mention your Salesforce org version

### Submitting Improvements

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/amazing-feature`)
3. Make your changes
4. Test thoroughly in a scratch org
5. Commit with clear messages (`git commit -m 'Add amazing feature'`)
6. Push to your fork (`git push origin feature/amazing-feature`)
7. Open a Pull Request

## Development Setup

### Prerequisites

- Salesforce CLI (SFDX)
- Node.js 14+
- Git

### Local Development

```bash
# Clone the repo
git clone https://github.com/yourusername/electra-eon-concierge.git
cd electra-eon-concierge

# Create a scratch org
sf org create scratch --definition-file config/project-scratch-def.json --alias dev

# Deploy code
sf project deploy start --source-dir force-app

# Run tests
sf apex run --file scripts/testFullBooking.apex
```

## Code Standards

### Apex

- Follow Salesforce Apex naming conventions
- Add JSDoc comments for public methods
- Write test classes for all new functionality
- Aim for 80%+ code coverage

### Agent Script

- Use clear, descriptive variable names
- Document complex reasoning logic
- Test all subagent transitions
- Validate user inputs

### LWC

- Follow Lightning Design System (LDS) patterns
- Make components reusable
- Add proper error handling
- Test on mobile devices

## Testing

Before submitting a PR:

1. **Unit Tests** - Run Apex tests
   ```bash
   sf apex run --file scripts/testFullBooking.apex
   ```

2. **Integration Tests** - Test end-to-end booking flow

3. **Manual Testing** - Test in scratch org

## Documentation

- Update README.md for new features
- Add comments to complex code
- Document configuration steps
- Include examples where helpful

## Commit Messages

Use clear, descriptive commit messages:

```
✨ Add WhatsApp confirmation feature
🐛 Fix dealer distance calculation
📝 Update documentation
🔧 Configure Twilio integration
```

## Pull Request Process

1. Update documentation
2. Add/update tests
3. Ensure all tests pass
4. Provide clear PR description
5. Link related issues
6. Request review from maintainers

## Code of Conduct

- Be respectful and inclusive
- Provide constructive feedback
- Help others learn and grow
- Report issues professionally

## Questions?

Feel free to open an issue with the `question` label or reach out to the project maintainers.

---

**Happy coding! ⚡**
