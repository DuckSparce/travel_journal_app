# Travel Journal

A modern, feature-rich Flutter application for documenting and organizing your travel experiences. Create detailed trip journals with checkpoints, photos, and interactive maps to preserve your memories and share your adventures.

## About the Project

Travel Journal is a cross-platform mobile application that allows travelers to create comprehensive digital diaries of their journeys. Users can organize trips, add checkpoints with photos and notes, track locations on interactive maps, and maintain a complete archive of their travel history.

The application provides an intuitive interface for creating and managing travel entries, with real-time synchronization across devices and secure cloud storage for photos and data.

## Key Features

### Authentication & User Management
- **Email/Password Authentication** - Secure account creation and login
- **Google Sign-In** - Quick authentication via Google account
- **User Profile** - Personalized profile with travel statistics
- **Authentication Gate** - Automatic routing based on authentication state

### Trip Management
- **Create & Edit Trips** - Document trips with title, description, dates, and tags
- **Trip Organization** - Organize travels with custom tags and categories
- **Search & Filter** - Quickly find specific trips using search functionality
- **Trip Statistics** - View total trips, checkpoints, and photos count
- **Date Range Selection** - Define precise start and end dates for each journey

### Checkpoints & Locations
- **Checkpoint System** - Add multiple waypoints to each trip
- **Photo Gallery** - Attach multiple photos to each checkpoint
- **Location Tracking** - Store GPS coordinates for each checkpoint
- **Interactive Map Picker** - Select locations using an intuitive map interface
- **Notes & Descriptions** - Add detailed notes to each checkpoint

### Interactive Mapping
- **Flutter Map Integration** - View all trips and checkpoints on an interactive map
- **Custom Markers** - Visual markers for each checkpoint location
- **Route Visualization** - Display travel routes with polylines connecting checkpoints
- **Trip Filtering** - Filter map view by specific trips
- **Map Navigation** - Pan, zoom, and explore your travel history geographically

### Image Management
- **Multi-Image Upload** - Select and upload multiple photos per checkpoint
- **Supabase Storage** - Secure cloud storage for all images
- **Image Preview** - View full-size images in checkpoint details
- **Automatic Optimization** - Efficient image loading and caching
- **Image Deletion** - Remove unwanted photos from cloud storage

### Real-time Data Synchronization
- **Firestore Integration** - Real-time database synchronization
- **Stream-based Updates** - Automatic UI updates when data changes
- **Offline Support** - Core functionality works without internet
- **Provider State Management** - Efficient state management across the app

### User Interface
- **Modern Material Design** - Clean, intuitive user interface
- **Custom Theme** - Consistent purple and yellow color scheme
- **Responsive Layout** - Optimized for various screen sizes
- **Smooth Animations** - Polished transitions and interactions
- **Bottom Navigation** - Easy access to Home, Map, and Profile screens

### Statistics & Analytics
- **Trip Counter** - Total number of trips created
- **Checkpoint Counter** - Total places visited across all trips
- **Photo Counter** - Total photos uploaded
- **Firebase Analytics** - Track user engagement and app usage
- **Firebase Crashlytics** - Monitor app stability and crashes

## Technologies Used

### Frontend Framework
- **Flutter 3.9.2** - Cross-platform UI framework
- **Dart** - Programming language

### Firebase Services
- **Firebase Core 4.2.1** - Firebase SDK initialization
- **Firebase Auth 6.1.2** - User authentication
- **Cloud Firestore 6.1.0** - NoSQL cloud database for trip data
- **Firebase Storage 13.0.4** - Cloud storage for images (via Supabase alternative)
- **Firebase Analytics 12.0.4** - User behavior analytics
- **Firebase Crashlytics 5.0.5** - Crash reporting and monitoring

### Backend & Storage
- **Supabase Flutter 2.10.3** - Open-source Firebase alternative for storage
- **Cloud Firestore** - Primary database for trip and checkpoint data

### State Management
- **Provider 6.1.1** - State management solution

### Maps & Location
- **Flutter Map 8.2.2** - Interactive map widget
- **LatLong2 0.9.1** - Geographic coordinate handling

### UI Components & Utilities
- **Google Sign-In 7.2.0** - Google authentication
- **Google Nav Bar 5.0.6** - Stylish bottom navigation bar
- **Image Picker 1.2.1** - Select images from gallery or camera
- **Intl 0.20.2** - Internationalization and date formatting
- **Cupertino Icons 1.0.8** - iOS-style icons

### Development Tools
- **Envied 0.5.4** - Environment variable management
- **Envied Generator 0.5.4** - Code generation for env variables
- **Build Runner 2.4.8** - Code generation tool
- **Flutter Lints 6.0.0** - Lint rules for code quality
- **Flutter Test** - Widget and unit testing

### Architecture
- **Feature-based Structure** - Organized by features (auth, home, map, profile, navigation)
- **Repository Pattern** - Separation of data layer from business logic
- **Provider Pattern** - Reactive state management
- **Clean Architecture Principles** - Maintainable and scalable codebase

## Project Structure

```
lib/
├── app/                      # App initialization and routing
│   ├── app.dart             # Main app widget with routes
│   └── auth_gate.dart       # Authentication state handler
├── core/                    # Shared resources
│   ├── constants/           # App-wide constants
│   ├── env/                 # Environment configuration
│   ├── theme/               # App theme and colors
│   ├── utils/               # Utility functions
│   └── widgets/             # Reusable widgets
├── features/                # Feature modules
│   ├── auth/               # Authentication
│   │   ├── repositories/   # Auth data layer
│   │   └── screens/        # Login & Register screens
│   ├── home/               # Trip management
│   │   ├── models/         # Trip & Checkpoint models
│   │   ├── providers/      # State management
│   │   ├── repositories/   # Data operations
│   │   ├── screens/        # Home, Trip details, Add/Edit
│   │   └── widgets/        # Trip cards, checkpoint tiles
│   ├── map/                # Map visualization
│   │   └── screens/        # Map screen with markers
│   ├── navigation/         # Bottom navigation
│   │   └── screens/        # Main navigation wrapper
│   └── profile/            # User profile
│       ├── screens/        # Profile screen
│       └── widgets/        # Settings tiles
├── firebase_options.dart   # Firebase configuration
├── main.dart              # App entry point (production)
├── main_dev.dart          # Development entry point
└── main_prod.dart         # Production entry point
```

**Built with ❤️ using Flutter**

