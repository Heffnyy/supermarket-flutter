# SuperMarket Flutter Application

A comprehensive Flutter application for supermarket management with support for customers, advertisers, and administrators.

## 🚀 Features

### 🔐 Authentication & User Management
- **User Registration & Login**: Support for different user types (Customer, Advertiser, Admin)
- **Role-based Access Control**: Different interfaces and permissions for each user type
- **Profile Management**: Edit profile information, change settings
- **Single Admin Account**: Only one admin account allowed per system

### 📢 Admin Features
- **Announcement Management**: Create, edit, and delete announcements with support for images and files
- **Survey Creation**: Create user surveys with multiple choice options
- **Message Management**: View and respond to private messages from users
- **Contact Management**: Add and manage official phone numbers and contact information
- **Advertisement Approval**: Review and approve advertiser submissions

### 👥 User Features
- **Announcement Viewing**: Browse and comment on announcements
- **Survey Participation**: Vote in surveys (anonymous voting, one vote per user)
- **Messaging**: Send private messages to admin
- **Problem Reporting**: Report issues with location mapping and image uploads
- **Contact Information**: Access official contact numbers and information

### 🏪 Advertiser Features
- **Advertisement Creation**: Post ads with images and product information
- **Performance Tracking**: View views, clicks, and engagement metrics
- **Ad Management**: Edit, pause, and delete advertisements

### 🔔 Notifications & Communication
- **Push Notifications**: Firebase Cloud Messaging integration
- **Local Notifications**: In-app notification system
- **Real-time Updates**: Live updates for announcements and surveys

### 📱 Technical Features
- **Firebase Integration**: Authentication, Firestore database, Storage, and Cloud Messaging
- **State Management**: Provider pattern for efficient state management
- **Responsive Design**: Material Design 3 with custom theming
- **Error Handling**: Comprehensive error handling for network and user input issues
- **Image Handling**: Camera integration and gallery image selection
- **Location Services**: GPS integration for problem reporting

### 🎨 UI/UX Features
- **Modern Design**: Clean, intuitive interface with Material Design 3
- **Custom Themes**: Light and dark theme support
- **Smooth Animations**: Engaging user experience with animations
- **Responsive Layout**: Optimized for different screen sizes
- **Accessibility**: Support for different user preferences

## 🛠️ Technology Stack

- **Frontend**: Flutter 3.0+
- **Backend**: Firebase (Authentication, Firestore, Storage, Cloud Messaging)
- **State Management**: Provider
- **UI Components**: Material Design 3, Google Fonts
- **Image Handling**: Image Picker, Camera
- **Location**: Google Maps Flutter, Geolocator
- **Notifications**: Firebase Messaging, Flutter Local Notifications

## 📋 Requirements

- Flutter SDK 3.0.0 or higher
- Dart SDK 2.17.0 or higher
- Android Studio / VS Code
- Firebase project setup
- Google Maps API key (for location features)

## 🚀 Installation & Setup

### 1. Clone the Repository
```bash
git clone <repository-url>
cd supermarket-flutter
```

### 2. Install Dependencies
```bash
flutter pub get
```

### 3. Firebase Setup
1. Create a new Firebase project at [Firebase Console](https://console.firebase.google.com/)
2. Enable Authentication, Firestore, Storage, and Cloud Messaging
3. Download `google-services.json` (Android) and `GoogleService-Info.plist` (iOS)
4. Place them in the appropriate platform directories

### 4. Google Maps Setup
1. Get a Google Maps API key from [Google Cloud Console](https://console.cloud.google.com/)
2. Enable Maps SDK for Android and iOS
3. Add the API key to your platform configuration

### 5. Run the Application
```bash
flutter run
```

## 📱 Screenshots

### Main Screens
- **Splash Screen**: App introduction with animations
- **Login/Register**: User authentication screens
- **Home Screen**: Main dashboard for customers
- **Admin Dashboard**: Management interface for administrators
- **Advertiser Dashboard**: Business management interface
- **Profile Screen**: User profile and settings

### Feature Screens
- **Announcements**: View and manage announcements
- **Surveys**: Create and participate in surveys
- **Messages**: Communication interface
- **Problem Reporting**: Issue reporting with location and images
- **Contacts**: Contact information management

## 🏗️ Project Structure

```
lib/
├── main.dart                 # Main application entry point
├── models/                   # Data models
│   ├── user_model.dart
│   ├── announcement_model.dart
│   ├── survey_model.dart
│   ├── advertisement_model.dart
│   ├── message_model.dart
│   └── contact_model.dart
├── providers/                # State management
│   ├── auth_provider.dart
│   └── notification_provider.dart
├── screens/                  # UI screens
│   ├── splash_screen.dart
│   ├── auth/
│   ├── home/
│   ├── admin/
│   ├── advertiser/
│   ├── profile/
│   ├── announcements/
│   ├── surveys/
│   ├── messages/
│   ├── problems/
│   └── contacts/
├── utils/                    # Utilities and helpers
│   └── theme.dart
└── widgets/                  # Reusable UI components
```

## 🔧 Configuration

### Firebase Configuration
Update the Firebase configuration in your platform-specific files:

**Android**: `android/app/google-services.json`
**iOS**: `ios/Runner/GoogleService-Info.plist`

### Environment Variables
Create a `.env` file for sensitive configuration:
```env
GOOGLE_MAPS_API_KEY=your_api_key_here
FIREBASE_PROJECT_ID=your_project_id
```

## 🚀 Deployment

### Android
```bash
flutter build apk --release
flutter build appbundle --release
```

### iOS
```bash
flutter build ios --release
```

## 📊 Database Schema

### Collections
- **users**: User accounts and profiles
- **announcements**: Admin announcements and posts
- **surveys**: User surveys and voting data
- **advertisements**: Business advertisements
- **messages**: Private communication
- **problem_reports**: User issue reports
- **contacts**: Official contact information
- **notifications**: Push notification data

## 🔒 Security Features

- **Authentication**: Firebase Authentication with email/password
- **Authorization**: Role-based access control
- **Data Validation**: Input validation and sanitization
- **Secure Storage**: Firebase Security Rules for data access
- **API Security**: Secure API key management

## 🧪 Testing

```bash
# Run unit tests
flutter test

# Run integration tests
flutter test integration_test/

# Run with coverage
flutter test --coverage
```

## 📈 Performance Optimization

- **Image Caching**: Efficient image loading and caching
- **Lazy Loading**: On-demand data loading
- **State Management**: Optimized state updates
- **Memory Management**: Proper resource cleanup
- **Network Optimization**: Efficient API calls

## 🌟 Bonus Features

### AI Integration
- **Chatbot**: AI-powered customer support
- **Content Moderation**: Automatic offensive content detection
- **Smart Recommendations**: Personalized content suggestions

### Camera Features
- **Direct Camera Access**: Take photos directly from the app
- **Image Processing**: Basic image editing and filters
- **QR Code Scanning**: Product and location scanning

### Advanced Features
- **Offline Support**: Basic offline functionality
- **Multi-language Support**: Internationalization ready
- **Accessibility**: Screen reader and voice control support

## 🤝 Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Add tests if applicable
5. Submit a pull request

## 📄 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## 🆘 Support

For support and questions:
- Create an issue in the repository
- Contact the development team
- Check the documentation

## 🔄 Version History

- **v1.0.0**: Initial release with core features
- **v1.1.0**: Added AI features and camera integration
- **v1.2.0**: Enhanced UI/UX and performance improvements

## 📞 Contact

- **Project Maintainer**: [Your Name]
- **Email**: [your.email@example.com]
- **Project Link**: [https://github.com/username/supermarket-flutter]

---

**Note**: This application is designed for educational purposes and demonstrates modern Flutter development practices with Firebase integration. For production use, additional security measures and testing should be implemented.
