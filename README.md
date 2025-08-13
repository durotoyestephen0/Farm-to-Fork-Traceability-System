# Farm-to-Fork Traceability System

A comprehensive blockchain-based system for tracking food products from farm production to consumer purchase, built on the Stacks blockchain using Clarity smart contracts.

## Overview

This system enables complete traceability of food products throughout the supply chain, providing transparency, safety, and accountability from farm to consumer. It supports rapid identification of contamination sources, provides consumers with detailed origin information, and helps reduce food waste through better inventory management.

## Key Features

### 🌱 Farm Management
- Farm registration and verification
- Producer profile management
- Production method tracking (organic, conventional, etc.)
- Location and contact information storage

### 📦 Product Tracking
- Unique batch identification for all products
- Production date and harvest information
- Quality metrics and testing results
- Expiration date management

### 🚚 Supply Chain Transparency
- Real-time location tracking
- Handler and processor identification
- Transportation condition monitoring
- Timestamp recording for all transfers

### 🏆 Certification Support
- Organic certification tracking
- Fair trade verification
- Quality assurance badges
- Third-party audit results

### 👥 Consumer Interface
- Product origin lookup by QR code/batch ID
- Production method verification
- Nutritional and safety information
- Sustainability metrics

## Smart Contract Architecture

### 1. Farm Registry Contract (\`farm-registry.clar\`)
Manages farm registration, verification, and profile information.

**Key Functions:**
- \`register-farm\`: Register a new farm
- \`update-farm-info\`: Update farm details
- \`verify-farm\`: Admin verification of farms
- \`get-farm-info\`: Retrieve farm information

### 2. Product Tracking Contract (\`product-tracking.clar\`)
Handles product batch creation, updates, and lifecycle management.

**Key Functions:**
- \`create-batch\`: Create new product batch
- \`update-batch-status\`: Update batch information
- \`record-quality-test\`: Add quality test results
- \`get-batch-info\`: Retrieve batch details

### 3. Supply Chain Contract (\`supply-chain.clar\`)
Tracks product movement through the supply chain.

**Key Functions:**
- \`transfer-batch\`: Transfer batch to new handler
- \`update-location\`: Update current location
- \`record-condition\`: Log transportation conditions
- \`get-chain-history\`: Retrieve full supply chain history

### 4. Certification Contract (\`certification.clar\`)
Manages certifications and quality assurance.

**Key Functions:**
- \`issue-certification\`: Issue new certification
- \`verify-certification\`: Verify certification validity
- \`update-certification\`: Update certification status
- \`get-certifications\`: Retrieve all certifications for a batch

### 5. Consumer Interface Contract (\`consumer-interface.clar\`)
Provides consumer-facing functions for product information lookup.

**Key Functions:**
- \`lookup-product\`: Get complete product information
- \`verify-origin\`: Verify product origin claims
- \`get-sustainability-score\`: Calculate sustainability metrics
- \`report-issue\`: Report product quality issues

## Data Models

### Farm Profile
- Farm ID (unique identifier)
- Owner principal
- Farm name and description
- Location coordinates
- Production methods
- Certification status
- Contact information

### Product Batch
- Batch ID (unique identifier)
- Farm ID (origin)
- Product type and variety
- Production date
- Harvest date
- Quantity
- Quality metrics
- Expiration date

### Supply Chain Entry
- Entry ID
- Batch ID
- Handler principal
- Location
- Timestamp
- Conditions (temperature, humidity)
- Status

### Certification
- Certification ID
- Batch ID or Farm ID
- Certification type
- Issuing authority
- Issue date
- Expiration date
- Status

## Benefits

### For Farmers
- **Transparency**: Showcase production methods and quality
- **Premium Pricing**: Justify higher prices with verified quality
- **Market Access**: Connect directly with conscious consumers
- **Compliance**: Easily demonstrate regulatory compliance

### For Supply Chain Partners
- **Efficiency**: Streamlined tracking and inventory management
- **Risk Management**: Rapid identification of quality issues
- **Compliance**: Automated record-keeping for regulations
- **Trust**: Build consumer confidence through transparency

### For Consumers
- **Safety**: Quick identification of contamination sources
- **Information**: Complete product origin and production details
- **Values Alignment**: Support for organic and fair trade products
- **Waste Reduction**: Better expiration date management

### For Regulators
- **Oversight**: Real-time monitoring of food safety
- **Rapid Response**: Quick containment of food safety issues
- **Compliance**: Automated verification of regulations
- **Data Analytics**: Insights into food system performance

## Getting Started

### Prerequisites
- Clarinet CLI installed
- Node.js and npm
- Stacks wallet for testing

### Installation

1. Clone the repository:
   \`\`\`bash
   git clone <repository-url>
   cd farm-to-fork-traceability
   \`\`\`

2. Install dependencies:
   \`\`\`bash
   npm install
   \`\`\`

3. Run tests:
   \`\`\`bash
   npm test
   \`\`\`

4. Deploy contracts:
   \`\`\`bash
   clarinet deploy
   \`\`\`

## Usage Examples

### Register a Farm
\`\`\`clarity
(contract-call? .farm-registry register-farm
"Organic Valley Farm"
"Premium organic vegetables"
{ lat: 40.7128, lng: -74.0060 }
"organic")
\`\`\`

### Create Product Batch
\`\`\`clarity
(contract-call? .product-tracking create-batch
u1
"tomatoes"
"heirloom-variety"
u1000
u1640995200)
\`\`\`

### Track Supply Chain Movement
\`\`\`clarity
(contract-call? .supply-chain transfer-batch
u1
'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7
"Distribution Center A"
{ temp: u4, humidity: u65 })
\`\`\`

### Consumer Product Lookup
\`\`\`clarity
(contract-call? .consumer-interface lookup-product u1)
\`\`\`

## Testing

The system includes comprehensive tests covering:
- Farm registration and management
- Product batch lifecycle
- Supply chain tracking
- Certification management
- Consumer interface functions
- Error handling and edge cases

Run tests with:
\`\`\`bash
npm test
\`\`\`

## Security Considerations

- **Access Control**: Role-based permissions for different user types
- **Data Integrity**: Immutable blockchain records prevent tampering
- **Privacy**: Sensitive information stored off-chain when appropriate
- **Validation**: Input validation and error handling throughout

## Future Enhancements

- Integration with IoT sensors for automated condition monitoring
- Mobile app for easy QR code scanning
- AI-powered quality prediction
- Carbon footprint tracking
- Integration with payment systems for direct farmer payments

## Contributing

Please read our contributing guidelines and submit pull requests for any improvements.

## License

This project is licensed under the MIT License - see the LICENSE file for details.

