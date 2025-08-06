# 
App Architecture

## Overview
Flutter mobile app for Cameroonian exam papers with Supabase backend, supporting authentication, exam paper browsing, PDF viewing, and payment integration with CinetPay and Stripe.

## Core Features & Technical Stack

### 1. Authentication System
- Email/password, Google, Facebook authentication via Supabase Auth
- User profile management with education level and specialty selection
- Session management and auto-login

### 2. Exam Paper Management
- **Francophone**: BEPC, Probatoire, BAC
- **Anglophone**: GCE O Level, GCE A Level
- Advanced filtering: year (2010-2023), subject, series
- PDF viewer integration
- Offline download capability
- Favorites and history tracking

### 3. Payment System
- CinetPay integration for local payments
- Stripe for international payments
- Micro-payment per answer (50-100 FCFA)
- Package deals (10 papers: 400 FCFA, 50 papers: 1500 FCFA)
- Monthly subscription (2500 FCFA unlimited access)

### 4. Data Architecture
- **Supabase Tables**: users, exam_papers, subjects, user_favorites, user_history, payments, subscriptions
- **Local Storage**: Downloaded PDFs, user preferences
- **File Storage**: PDF files in Supabase Storage

## Implementation Plan

### Phase 1: Core Infrastructure
1. Configure Supabase integration with authentication
2. Set up database schema and security policies
3. Create user authentication flow
4. Implement basic navigation structure

### Phase 2: User Management
1. User profile creation and management
2. Education level and specialty selection
3. User preferences and settings

### Phase 3: Exam Paper System
1. Exam paper data models and services
2. Browse and filter functionality
3. PDF viewer implementation
4. Favorites and history tracking

### Phase 4: Payment Integration
1. Payment service abstraction
2. CinetPay integration
3. Stripe integration
4. Subscription management

### Phase 5: Offline Features
1. PDF download functionality
2. Local storage management
3. Sync with online data

### Phase 6: Testing & Polish
1. Comprehensive testing
2. Performance optimization
3. UI/UX refinements

## File Structure
```
lib/
├── main.dart
├── theme.dart
├── supabase/
│   ├── supabase_config.dart
│   ├── supabase_tables.sql
│   ├── supabase_policies.sql
│   └── sample_data.sql
├── models/
│   ├── user_model.dart
│   ├── exam_paper_model.dart
│   └── payment_model.dart
├── services/
│   ├── auth_service.dart
│   ├── exam_service.dart
│   └── payment_service.dart
├── screens/
│   ├── auth/
│   │   ├── login_screen.dart
│   │   └── register_screen.dart
│   ├── home_screen.dart
│   ├── profile_screen.dart
│   ├── exam_browser_screen.dart
│   └── pdf_viewer_screen.dart
└── widgets/
    ├── exam_card.dart
    └── payment_dialog.dart
```

## Technical Constraints
- Maximum 12 files total for MVP
- Focus on core functionality first
- Material Design 3 compliance
- French/English bilingual support
- Responsive design for various screen sizes