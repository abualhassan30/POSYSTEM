# Purchase Order Management System

A comprehensive Flutter application for managing purchase orders with multi-approval workflow, role-based access control, and real-time price monitoring.

## Features

### Core Functionality
- **Multi-step Approval Workflow**: Sequential approval process based on user roles
- **Role-based Access Control**: Different permissions for Admin, Chief, Warehouse, Control, Staff, Supervisor, and Purchase roles
- **Real-time Price Monitoring**: Price variance indicators with red/green flags
- **Offline Capability**: Basic functionality when internet is unavailable
- **Push Notifications**: Customized notifications for PO requests and approvals

### Purchase Order Management
- **Item Selection**: Searchable dropdown with auto-population
- **Auto-populated Fields**: Class, standard price, last PO quantities, and last price
- **Manual Entry Fields**: Consumed quantities (Cost Control), available quantities (Warehouse), PO quantities (Chief), current price (Chef)
- **Price Comparison**: Automatic calculation of price variance with visual indicators
- **Status Tracking**: Draft, Pending Approval, Approved, Rejected, Delivered, Cancelled

### User Management
- **User Roles**: Admin, Chief, Warehouse, Control, Staff, Supervisor, Purchase
- **Permissions**: Create, Edit, Delete, View, Approve, Reject based on role
- **Branch Management**: Multi-branch support
- **User Management**: Create, edit, delete users with role assignment

### Analytics & Reporting
- **Dashboard**: Overview of POs, status distribution, category analysis
- **Cost Analysis**: Actual vs standard pricing comparison
- **Consumption Trends**: Usage pattern analysis
- **Vendor Performance**: Price stability analysis

### Data Management
- **Bulk Import/Export**: Excel/CSV file support
- **Search & Filter**: Advanced filtering by date, status, user, item class, price variance
- **Audit Trail**: Complete history of all PO activities
- **Data Synchronization**: Real-time sync when connection is restored

## Technical Architecture

### State Management
- **Provider Pattern**: For state management across the app
- **Database**: SQLite with sqflite for local storage
- **Offline Support**: Local database with sync capabilities

### Key Components
- **Models**: User, Item, PurchaseOrder, Branch, Notification
- **Providers**: AuthProvider, POProvider, ItemProvider, NotificationProvider
- **Screens**: Login, Registration, Main Navigation, PO Forms, Dashboard, Settings
- **Utils**: DatabaseHelper, NotificationService, DataSeeder

### Database Schema
- **Users**: User management with roles and permissions
- **Items**: Item catalog with categories and pricing
- **Purchase Orders**: PO data with approval workflow
- **Branches**: Multi-branch support
- **Notifications**: Push notification management

## Getting Started

### Prerequisites
- Flutter SDK (>=3.0.0)
- Dart SDK
- Android Studio / VS Code
- iOS Simulator / Android Emulator

### Installation

1. **Clone the repository**
   ```bash
   git clone <repository-url>
   cd purchase_order_management
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Run the application**
   ```bash
   flutter run
   ```

### Sample Data
The application comes with pre-seeded sample data including:
- Sample users with different roles
- Sample items (Fish and Raw Materials)
- Sample purchase orders
- Sample branches

## User Roles & Permissions

### Admin
- Full PO permissions
- User management (create, delete, edit users)
- All system access

### Chief
- Create, Edit, Delete, View, Cancel orders
- Enter PO quantities and current prices
- Cancel orders before next approval step

### Warehouse
- View permissions
- Enter available quantities
- Monitor inventory levels

### Control
- View permissions
- Enter consumed quantities
- Cost control oversight

### Staff
- Create, view and submit PO permissions
- Basic PO management

### Supervisor
- View-only access to all PO data
- Monitoring and oversight

### Purchase
- View permissions
- Receive approved POs
- Purchase management

## Workflow Process

### PO Creation Workflow
1. User selects item from searchable dropdown
2. System auto-populates class, previous quantities, and last price
3. Authorized users enter consumed/available quantities
4. Chief/Chef enters required quantities and current prices
5. System calculates totals and price variance indicators
6. PO submitted for approval workflow
7. Multi-step approval process based on user roles
8. Status notifications sent to relevant users

### Approval Workflow
- Sequential approval based on role hierarchy
- Rejection capability with comment requirements
- Status tracking throughout approval process
- Automatic notifications at each step

## Configuration

### Notification Settings
- Push notifications for new PO requests
- Approval request notifications
- Status change notifications
- Rejection notifications with reasons

### Price Variance Settings
- Item-specific price variance thresholds
- Red flag for high prices
- Green flag for savings
- Neutral for standard pricing

## Dependencies

- **provider**: State management
- **sqflite**: Local database
- **http**: API communication
- **shared_preferences**: Local storage
- **flutter_local_notifications**: Push notifications
- **file_picker**: File handling
- **excel**: Excel file support
- **fl_chart**: Charts and analytics
- **permission_handler**: Permissions
- **connectivity_plus**: Network connectivity
- **uuid**: Unique identifiers

## Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Test thoroughly
5. Submit a pull request

## License

This project is licensed under the MIT License - see the LICENSE file for details.

## Support

For support and questions, please contact the development team or create an issue in the repository.

## Roadmap

- [ ] Advanced reporting features
- [ ] API integration for cloud sync
- [ ] Enhanced offline capabilities
- [ ] Mobile app store deployment
- [ ] Advanced analytics dashboard
- [ ] Integration with external systems
