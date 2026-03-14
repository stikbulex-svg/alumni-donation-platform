## Overview

The Alumni Donation Platform creates an immutable record of donations and project expenditures, ensuring complete transparency between universities and their donor communities. Alumni can track their contributions from initial donation through final disbursement, viewing detailed spending reports for each project they support.

## Core Features

### Donation Management
- Alumni can contribute STX tokens to specific campus projects
- Each donation is recorded with donor information and project assignment
- Donation history is permanently stored on the blockchain
- Support for multiple donations per alumni across different projects

### Project Registration
- Universities can register verified campus projects
- Each project includes funding goals, descriptions, and current status
- Projects track total funds raised and total funds spent
- Project status updates (active, funded, completed, cancelled)

### Transparent Spending
- Universities record every expenditure against specific projects
- Expenditure records include amounts, descriptions, and timestamps
- Spending cannot exceed available project funds
- Alumni can query all expenditures for their supported projects

### Verification System
- Project verification by authorized university administrators
- Only verified projects can receive donations
- Verification status prevents unauthorized fund collection
- Administrator role management for campus officials

### Analytics and Reporting
- Track total donations per project
- Monitor spending efficiency and fund utilization
- View donation history by alumni
- Calculate remaining balances for active projects

## Technical Implementation

Built with Clarity smart contracts on the Stacks blockchain, ensuring:
- Immutable donation and spending records
- Transparent fund tracking
- Secure role-based access control
- Permanent audit trail for all transactions

## Usage

### For Alumni
1. Browse verified campus projects
2. Donate STX tokens to projects of interest
3. Track how donations are spent in real-time
4. View complete project financial history

### For Universities
1. Register new campus projects with funding goals
2. Verify projects for donation eligibility
3. Record expenditures as funds are used
4. Update project status throughout lifecycle
5. Maintain transparency with donor community

## Smart Contract Functions

### Administrative Functions
- `register-administrator`: Add authorized university officials
- `verify-project`: Mark projects as verified for donations
- `update-project-status`: Change project lifecycle status

### Project Management
- `create-project`: Register new campus projects
- `record-expenditure`: Log spending against projects

### Donation Functions
- `donate-to-project`: Contribute funds to verified projects
- `get-project-balance`: Check available project funds
- `get-total-donations`: View total contributions to a project

### Query Functions
- `get-project-details`: Retrieve complete project information
- `get-expenditure`: View specific spending records
- `get-alumni-donations`: List all donations by an alumni
- `get-donation-count`: Count donations for a project

## Data Structures

### Projects
- Project ID (unique identifier)
- Creator (university principal)
- Name and description
- Funding goal
- Verification status
- Current status (active/funded/completed/cancelled)
- Total raised and spent amounts
- Creation timestamp

### Donations
- Donation ID (unique identifier)
- Alumni donor (principal)
- Project ID
- Amount donated
- Timestamp

### Expenditures
- Expenditure ID (unique identifier)
- Project ID
- Amount spent
- Description of expense
- Timestamp

## Security Features

- Role-based access control for administrative functions
- Verification requirements before accepting donations
- Spending validation against available balances
- Immutable transaction records
- Protected administrative operations

## Benefits

### For Alumni
- Complete visibility into fund usage
- Confidence donations reach intended projects
- Permanent record of philanthropic contributions
- Direct connection to campus improvements

### For Universities
- Enhanced donor trust through transparency
- Simplified donation tracking and reporting
- Reduced administrative overhead
- Stronger alumni engagement and relationships

## License

This project is open source and available for educational institutions to deploy and customize for their alumni relations programs.
