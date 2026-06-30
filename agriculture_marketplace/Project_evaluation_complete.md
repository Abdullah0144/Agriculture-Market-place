Mobile Application Development 1 FA25

COMSATS University Islamabad  
Wah Campus  

# Semester Project Documentation Form

| Instructor: Ashfaq Ahmed | Course: Mobile Application Development | Semester: FA25 |
|---|---|---|

**Project Title with group number:** Agriculture Marketplace - Group ___

**Team Members:** (Name and reg no)

| Name | Reg No | Role |
|---|---|---|
| _______________ | _______________ | _______________ |
| _______________ | _______________ | _______________ |

**Submission Date:** December 18, 2025

---

## SECTION 1 – DATABASE & DATA ARCHITECTURE

**i. Database Used:**
- ☐ Firebase Firestore  
- ☐ Firebase Realtime DB  
- ☑ Supabase  
- ☐ Hive  
- ☐ SQLite  
- ☐ Other: ____________________

**ii. Number of Tables / Collections:** 10

**iii. List Tables / Collections:** (Name and short description)

| Table Name | Description |
|---|---|
| products | Crop listings (title, price, quantity, image, farmer_id) |
| user_profiles | User info (name, email, role, profile_image, theme) |
| orders | Customer orders (status, total, payment_id, delivery_info) |
| order_items | Items in each order (product_id, quantity, price) |
| carts | User shopping carts |
| cart_items | Items in carts (product_id, quantity) |
| favorites | User wishlist (user_id, product_id) |
| payments | Payment records (amount, status, method) |
| conversations | Chat threads between users |
| messages | Chat messages (sender, content, timestamp) |

---

Mobile Application Development 2 FA25

**iv. Total Data Model Classes:** 4 (ProductModel, UserModel, OrderModel, ChatMessage)

**JSON Serialization:**
- ☑ Yes (Package: default - manual fromJson/toJson)  Note: For builtin package write default else write the name  
- ☐ No  

**v. CRUD Operations Implemented:**
- ☑ Create  
- ☑ Read  
- ☑ Update  
- ☑ Delete  
- ☑ Real-time Sync  
- ☐ Batch Operations  

**vi. Brief Database Architecture Explanation:**
PostgreSQL via Supabase with Row Level Security (RLS). UUID primary keys, foreign key constraints with cascading deletes. JSONB metadata fields for extensibility. Real-time subscriptions for chat messages and auth state changes.

---

## SECTION 2 – FRONTEND, SCREENS & NAVIGATION

**i. Total Screens Built:** 25+

**ii. Screen Inventory Table**

| Screen Name | DB Connected (Y/N) | C,R,U,D ? | Animations Used | Status (Completed/Partial/Pending) |
|---|---|---|---|---|
| Login | ☑ Y ☐ N | R | ☑ Y ☐ N | Completed |
| Signup | ☑ Y ☐ N | C,R | ☑ Y ☐ N | Completed |
| Splash | ☐ Y ☑ N | - | ☑ Y ☐ N | Completed |
| Role Selection | ☐ Y ☑ N | - | ☑ Y ☐ N | Completed |
| Farmer Home | ☑ Y ☐ N | R | ☑ Y ☐ N | Completed |

---

Mobile Application Development 3 FA25

| Screen Name | DB Connected (Y/N) | C,R,U,D ? | Animations Used | Status (Completed/Partial/Pending) |
|---|---|---|---|---|
| Post Crop | ☑ Y ☐ N | C | ☑ Y ☐ N | Completed |
| Edit Crop | ☑ Y ☐ N | U,D | ☑ Y ☐ N | Completed |
| Customer Home | ☑ Y ☐ N | R | ☑ Y ☐ N | Completed |
| Crop Detail | ☑ Y ☐ N | R | ☑ Y ☐ N | Completed |
| Cart | ☑ Y ☐ N | R,U,D | ☑ Y ☐ N | Completed |
| Checkout | ☑ Y ☐ N | C,R | ☑ Y ☐ N | Completed |
| Payment | ☑ Y ☐ N | C | ☑ Y ☐ N | Completed |
| Order History | ☑ Y ☐ N | R | ☑ Y ☐ N | Completed |
| Wishlist | ☑ Y ☐ N | R,D | ☑ Y ☐ N | Completed |
| Chat | ☑ Y ☐ N | C,R | ☑ Y ☐ N | Completed |
| Settings | ☑ Y ☐ N | R,U | ☑ Y ☐ N | Completed |

**iii. Navigation Structure (Routes / Flowchart explanation):**
Centralized RouteGenerator class with named routes. MaterialPageRoute for all transitions. Routes: /splash → /role-selection → /login or /signup → /farmer-home or /customer-home. Nested routes for cart → checkout → payment → confirmation. Pop scope protection on home screens.

---

## SECTION 3 – CODE QUALITY & ERROR HANDLING

**i. Error Handling Strategy:**
- ☑ Try-Catch Blocks  
- ☑ Custom Exception Classes  
- ☑ Error Callbacks  
- ☐ Result/Failure Pattern  
- ☑ Multiple Methods  

**ii. Examples of Major Error Handling Implementations (2–3): (e.g Validation and DB error etc)**

1. Auth Error Handling: AuthService catches AuthException from Supabase, shows user-friendly messages for invalid credentials, email already exists, weak password. Auto-login fallback if profile creation fails during signup.

2. Order Validation: OrdersProvider validates user authentication, checks for empty cart, handles foreign key constraint violations, detects session expiry and prompts re-login.

3. Payment Form Validation: Validates card number (Luhn algorithm), expiry date format, CVV length before processing. Shows specific error messages per field.  

---

Mobile Application Development 4 FA25

## SECTION 4 – DESIGN, UI/UX & RESPONSIVENESS

**i. Design System:**
- ☑ Material Design  
- ☐ Cupertino  
- ☑ Custom Theme  
- ☑ Hybrid  

**ii.Responsive Layout:**
- ☑ Yes (Explain Techniques: MediaQuery for screen dimensions, Flexible/Expanded widgets, responsive padding with AppSpacing constants)  
- ☐ No  

**iii. Accessibility:**
- ☑ Yes (Describe: Semantic labels on buttons, sufficient color contrast, touch targets min 48px)  
- ☐ No  

**iv. UI Consistency:**
- ☑ Common Theme  
- ☑ Reusable Widgets  
- ☑ Design System  
- ☐ Mixed/Ad-hoc  

---

## SECTION 5 – ANIMATIONS & VISUAL EFFECTS

**i. Animations Included:**
- ☑ Yes  
- ☐ No  

**ii. Types of Animations Used:**
- ☑ Page Transitions  
- ☑ Implicit Animations  
- ☑ Explicit Animations (AnimationController)  
- ☐ Lottie Animations  
- ☐ Hero Animations  
- ☐ Custom Animations  

**Examples:**
1. Splash Screen: Fade + Scale animation on logo using AnimationController
2. Loading states: CircularProgressIndicator with smooth transitions
3. Card interactions: Material ripple effects on tap
4. State changes: AnimatedBuilder for smooth UI updates

---

Mobile Application Development 5 FA25

## SECTION 6 – ADVANCED & SPECIAL FEATURES

**i. State Management:**
- ☑ Provider  
- ☐ Riverpod  
- ☐ Bloc  
- ☐ Cubit  
- ☐ GetX  
- ☐ MobX  
- ☐ SetState only  
- ☐ Other: ____________________

**ii.Authentication:**
- ☑ Yes  
- ☐ No  

Type: ☑ Email/Password ☐ Social Login ☐ OTP ☐ Biometric ☐ Other: _______

**iii. Real-time Features:**
- ☑ Live Chat  
- ☐ Live Notifications  
- ☑ Live Database Sync  
- ☐ None  

**iv. API Integration:**
- ☑ Yes  
- ☐ No  

APIs Used: Supabase REST API, Supabase Storage API, Supabase Auth API, Stripe API (prepared)

**v. Offline Support:**
- ☑ Yes  
- ☐ No  

Explanation(if any): SharedPreferences for local theme caching. Demo mode allows browsing without Supabase connection. Cached network images for offline viewing.

**vi. Performance Optimization Techniques Used:**
- ☑ Using const keyword  
- ☑ Image Caching  
- ☐ Memoization  
- ☑ Code Refactoring  
- ☑ Other: Theme caching, lazy service initialization, debounced search

**Custom / Innovative Features:**
1. Role-based access: Separate Farmer/Customer flows with RLS at database level
2. Mock payment system: Simulates Stripe with test card validation (Luhn algorithm)
3. Image compression: Auto-compress before upload to reduce storage/bandwidth
4. Order number format: User-friendly ORD-YYYYMMDD-XXXX from UUIDs
5. Graceful degradation: App works in demo mode without backend connection

---

Mobile Application Development 6 FA25

## SECTION 7 – TEAM CONTRIBUTION REPORT

| Student reg no & name | Role | Responsibilities |
|---|---|---|
| _______________ | Backend/Database Lead | Supabase setup, migrations, RLS policies, auth service |
| _______________ | Frontend Lead | UI screens, theme system, reusable widgets |
| _______________ | Features Lead | Cart, orders, payment, chat functionality |

---

## SECTION 8 – TEACHER EVALUATION & GRADING RUBRIC

### SECTION A – TECHNICAL IMPLEMENTATION (40 marks)

| Criteria | Max Marks | Awarded | Feedback |
|---|---:|---:|---|
| Database Architecture & Schema | 8 | /8 |  |
| Data Models & Serialization | 7 | /7 |  |
| Screen Development & Navigation | 8 | /8 |  |
| Database Connectivity (CRUD) | 8 | /8 |  |
| Error Handling & Validation | 9 | /9 |  |

Subtotal A: ______ / 40

---

### SECTION B – CODE QUALITY & ARCHITECTURE (20 marks)

| Criteria | Max | Awarded | Feedback |
|---|---:|---:|---|
| Folder Structure, Clean Code | 5 | /5 |  |
| State Management Approach | 5 | /5 |  |
| Reusability (Widgets, Services) | 5 | /5 |  |
| Documentation & Comments | 5 | /5 |  |

Subtotal B: ______ / 20

---

Mobile Application Development 7 FA25

### SECTION C – UI/UX & PRESENTATION (15 marks)

| Criteria | Max | Awarded | Feedback |
|---|---:|---:|---|
| UI Quality & Consistency | 5 | /5 |  |
| Animations & Effects | 5 | /5 |  |
| Responsiveness & Accessibility | 5 | /5 |  |

Subtotal C: ______ / 15

---

### SECTION D – ADVANCED FEATURES & INNOVATION (15 marks)

| Criteria | Max | Awarded | Feedback |
|---|---:|---:|---|
| Completeness of All Features | 5 | /5 |  |
| Advanced Tech (Realtime, Auth, API, Offline) | 5 | /5 |  |
| Creativity & Innovation | 5 | /5 |  |

Subtotal D: ______ / 15

---

### SECTION E – INDIVIDUAL STUDENT MARKING (30 marks per student)

**Student 1**  
Name: _______________________________________  
Registration Number: ___________________________  
Contribution Rating (tick one): ☐ Excellent ☐ Good ☐ Satisfactory ☐ Needs Improvement  
Specific Contributions: ____________________________________________  
Marks: _____ / 30  

---

**Student 2**  
Name: _______________________________________  
Registration Number: ___________________________  
Contribution Rating (tick one): ☐ Excellent ☐ Good ☐ Satisfactory ☐ Needs Improvement  
Specific Contributions: ____________________________________________  
Marks: _____ / 30  

---

Mobile Application Development 8 FA25

**Student 3**  
Name: _______________________________________  
Registration Number: ___________________________  
Contribution Rating (tick one): ☐ Excellent ☐ Good ☐ Satisfactory ☐ Needs Improvement  
Specific Contributions: ____________________________________________  
Marks: _____ / 30  

---

# FINAL EVALUATION SUMMARY

| Component | Marks |
|---|---|
| Technical Implementation | ____ / 40 |
| Code Quality & Architecture | ____ / 20 |
| UI/UX | ____ / 15 |
| Advanced Features | ____ / 15 |
| Project Total | ____ / 90 |
| Individual Contribution | _____  _____  _____ |

Date: ____________________  

Evaluator Signature: ____________________
