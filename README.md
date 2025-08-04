# Public Health Emergency Response and Resource Coordination System

A comprehensive blockchain-based system for coordinating public health emergency responses using Stacks smart contracts written in Clarity.

## System Overview

This system consists of five interconnected smart contracts designed to manage different aspects of public health emergency response:

### 1. Disease Outbreak Tracking Contract (`disease-outbreak-tracker.clar`)
- Monitors infectious disease spread and identifies hotspots
- Tracks case counts, infection rates, and geographic distribution
- Provides real-time outbreak status updates
- Manages quarantine zone declarations

### 2. Medical Supply Inventory Management Contract (`medical-supply-inventory.clar`)
- Tracks availability of essential medical supplies and equipment
- Manages supply distribution and allocation
- Monitors inventory levels and triggers restock alerts
- Handles supply requests and approvals

### 3. Healthcare Worker Deployment Contract (`healthcare-worker-deployment.clar`)
- Coordinates deployment of medical personnel to areas in need
- Manages healthcare worker availability and specializations
- Tracks deployment history and current assignments
- Handles emergency staffing requests

### 4. Emergency Shelter Management Contract (`emergency-shelter-management.clar`)
- Manages allocation of shelter space and resources during disasters
- Tracks shelter capacity, occupancy, and available resources
- Coordinates shelter assignments and evacuations
- Monitors shelter conditions and supply needs

### 5. Public Communication Contract (`public-communication.clar`)
- Provides accurate and timely information to the public during emergencies
- Manages official announcements and health advisories
- Tracks information dissemination and public response
- Ensures message authenticity and prevents misinformation

## Key Features

- **Decentralized Coordination**: No single point of failure in emergency response
- **Real-time Tracking**: Live updates on disease spread, resources, and personnel
- **Transparent Operations**: All actions recorded on blockchain for accountability
- **Access Control**: Role-based permissions for different types of users
- **Emergency Protocols**: Automated responses for critical situations

## Contract Interactions

While contracts operate independently, they share common data structures and can be used together for comprehensive emergency management:

- Health authorities can track disease outbreaks while coordinating supply distribution
- Shelter managers can request medical supplies and healthcare workers
- Public communication ensures all stakeholders receive timely updates

## Getting Started

### Prerequisites
- Clarinet CLI installed
- Node.js and npm for testing
- Stacks wallet for contract deployment

### Installation

\`\`\`bash
git clone <repository-url>
cd health-emergency-system
npm install
\`\`\`

### Testing

\`\`\`bash
npm test
\`\`\`

### Deployment

\`\`\`bash
clarinet deploy --testnet
\`\`\`

## Contract Functions

### Disease Outbreak Tracker
- `report-case`: Report new disease cases
- `update-outbreak-status`: Update outbreak severity level
- `declare-quarantine-zone`: Establish quarantine areas
- `get-outbreak-data`: Retrieve current outbreak information

### Medical Supply Inventory
- `add-supply-item`: Add new medical supplies to inventory
- `request-supplies`: Request supplies for a facility
- `approve-supply-request`: Approve supply distribution
- `update-inventory`: Update current inventory levels

### Healthcare Worker Deployment
- `register-worker`: Register healthcare worker availability
- `request-deployment`: Request medical personnel for an area
- `assign-worker`: Assign worker to deployment request
- `update-worker-status`: Update worker availability status

### Emergency Shelter Management
- `register-shelter`: Add new emergency shelter
- `request-shelter-space`: Request shelter accommodation
- `assign-shelter-space`: Allocate shelter space to individuals/families
- `update-shelter-capacity`: Update shelter capacity and resources

### Public Communication
- `publish-announcement`: Publish official health announcements
- `update-advisory-level`: Update public health advisory levels
- `verify-information`: Mark information as verified/official
- `get-latest-updates`: Retrieve recent public health updates

## Security Considerations

- All contracts implement proper access controls
- Critical functions require authorized personnel only
- Data integrity maintained through blockchain immutability
- Emergency override functions for critical situations

## Testing Strategy

Comprehensive test suite covers:
- Contract deployment and initialization
- Function execution and state changes
- Access control and permission validation
- Error handling and edge cases
- Integration scenarios between contracts

## Contributing

Please read the PR-DETAILS.md file for contribution guidelines and development workflow.

## License

This project is licensed under the MIT License - see the LICENSE file for details.
