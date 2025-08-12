# Smart Contract Public Bicycle and Small Vehicle Repair System

## Overview

This system provides a comprehensive blockchain-based solution for managing public bicycle and small vehicle repair services. It consists of five interconnected smart contracts that handle different aspects of the repair ecosystem.

## Contracts

### 1. Bicycle Repair Shop Licensing Contract (`bicycle-licensing.clar`)
- Issues and manages permits for bike repair and maintenance services
- Tracks license status, expiration dates, and renewal requirements
- Manages licensing fees and compliance monitoring

### 2. Safety Inspection Certification Contract (`safety-inspection.clar`)
- Ensures repaired bicycles meet safety standards for brakes and steering
- Issues safety certificates after successful inspections
- Maintains inspection history and compliance records

### 3. Parts Quality Verification Contract (`parts-quality.clar`)
- Monitors use of quality replacement parts and components
- Verifies part authenticity and quality standards
- Tracks part suppliers and maintains quality ratings

### 4. Mobile Repair Service Oversight Contract (`mobile-repair.clar`)
- Regulates traveling bicycle repair services and mobile mechanics
- Manages service area permissions and scheduling
- Tracks mobile service performance and customer feedback

### 5. Theft Prevention Coordination Contract (`theft-prevention.clar`)
- Helps track stolen bicycles and prevents sale of stolen bikes
- Maintains a registry of reported stolen bicycles
- Coordinates with repair shops to prevent stolen bike repairs

## Key Features

- **Decentralized Licensing**: Transparent and immutable licensing system
- **Safety Compliance**: Automated safety standard verification
- **Quality Assurance**: Parts quality tracking and verification
- **Mobile Service Management**: Comprehensive mobile repair oversight
- **Theft Prevention**: Blockchain-based stolen bike registry

## Data Types

### License Status
- `active`: License is valid and current
- `expired`: License has expired and needs renewal
- `suspended`: License is temporarily suspended
- `revoked`: License has been permanently revoked

### Inspection Results
- `passed`: Bicycle meets all safety requirements
- `failed`: Bicycle failed safety inspection
- `pending`: Inspection is scheduled but not completed

### Part Quality Ratings
- `premium`: Highest quality parts (rating 5)
- `standard`: Standard quality parts (rating 3-4)
- `basic`: Basic quality parts (rating 1-2)

## Error Codes

- `ERR-NOT-AUTHORIZED` (u100): Caller not authorized for this action
- `ERR-INVALID-INPUT` (u101): Invalid input parameters
- `ERR-NOT-FOUND` (u102): Requested item not found
- `ERR-ALREADY-EXISTS` (u103): Item already exists
- `ERR-EXPIRED` (u104): License or certificate has expired
- `ERR-INSUFFICIENT-FUNDS` (u105): Insufficient payment
- `ERR-INVALID-STATUS` (u106): Invalid status for operation

## Usage

### For Repair Shop Owners
1. Apply for licensing through the licensing contract
2. Pay required fees and meet compliance requirements
3. Obtain safety inspection certifications
4. Register with parts quality verification system

### For Mobile Repair Services
1. Register with mobile repair oversight contract
2. Define service areas and schedules
3. Maintain quality ratings through customer feedback
4. Comply with mobile service regulations

### For Customers
1. Verify repair shop licenses before service
2. Check safety inspection certificates
3. Report stolen bicycles to theft prevention system
4. Provide feedback on mobile repair services

## Installation

1. Install Clarinet CLI
2. Clone this repository
3. Run `clarinet check` to verify contracts
4. Run `npm test` to execute test suite
5. Deploy contracts using `clarinet deploy`

## Testing

The system includes comprehensive tests using Vitest:
- Unit tests for each contract function
- Integration tests for cross-contract interactions
- Edge case testing for error conditions
- Performance testing for large datasets

## Security Considerations

- All contracts implement proper authorization checks
- Input validation prevents malicious data entry
- Rate limiting prevents spam and abuse
- Immutable records ensure data integrity

## Future Enhancements

- Integration with IoT devices for automated inspections
- Mobile app for customer interactions
- Integration with insurance systems
- Expansion to other vehicle types
  
